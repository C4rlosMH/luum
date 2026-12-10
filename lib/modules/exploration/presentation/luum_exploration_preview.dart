import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/design/luum_components.dart';
import '../../../core/design/luum_tokens.dart';
import '../../favorites/presentation/controllers/favorites_controller.dart';
import '../../favorites/presentation/controllers/favorite_cards_controller.dart';
import '../../favorites/presentation/favorite_cards_scope.dart';
import '../../favorites/presentation/components/luum_card_favorite.dart';
import '../../favorites/presentation/controllers/favorite_action_controller.dart';
import '../../favorites/presentation/components/luum_favorite_action.dart';
import '../../users/presentation/account_preview.dart';
import '../../itineraries/presentation/itinerary_account_preview.dart';
import '../../itineraries/presentation/controllers/itinerary_list_controller.dart';
import '../../itineraries/presentation/controllers/itinerary_detail_controller.dart';
import 'components/luum_itineraries_placeholder.dart';
import '../../users/presentation/controllers/session_controller.dart';
import 'controllers/exploration_preview_controller.dart';
import 'screens/home_screen.dart';
import 'screens/itineraries_screen.dart';
import 'screens/map_screen.dart';
import 'screens/place_detail_screen.dart';

/// Demo composition root; screens mount components, controller owns reads.
/// Owns the supplied controller; the tool supplies cleanup of its private store.
class LuumExplorationPreview extends StatefulWidget {
  const LuumExplorationPreview({
    super.key,
    required this.controller,
    this.onClose,
    this.session,
    this.loadFavorites,
    this.loadFavoriteInventory,
    this.editFavorite,
    this.syncFavorite,
    this.loadPendingFavorites,
    this.dispatchPendingFavorites,
    this.loadItineraries,
    this.loadItineraryDetail,
    this.loadItineraryDrafts,
    this.saveItineraryDraft,
  });
  final ItineraryDraftLoader? loadItineraryDrafts;
  final ItineraryDraftSaver? saveItineraryDraft;
  final ItineraryLoader? loadItineraries;
  final ItineraryDetailLoader? loadItineraryDetail;
  final FavoriteSynchronizer? syncFavorite;
  final ExplorationPreviewController controller;
  final Future<void> Function()? onClose;

  /// Optional account controller, owned by this preview. Never gates public reads.
  final SessionController? session;
  final FavoritesLoader? loadFavorites;
  final FavoriteInventoryLoader? loadFavoriteInventory;
  final PendingFavoritesLoader? loadPendingFavorites;
  final PendingFavoritesDispatcher? dispatchPendingFavorites;
  final FavoriteEditor? editFavorite;
  @override
  State<LuumExplorationPreview> createState() => _LuumExplorationPreviewState();
}

class _LuumExplorationPreviewState extends State<LuumExplorationPreview> {
  bool _accountOpen = false;
  final _collapseSearch = ValueNotifier<int>(0);

  void _onScrollAway() => _collapseSearch.value++;

  void _showAccount(bool open) {
    setState(() => _accountOpen = open);
  }

  @override
  void dispose() {
    final controller = widget.controller;
    final close = widget.onClose;
    _collapseSearch.dispose();
    controller.dispose();
    widget.session?.dispose();
    if (close != null) {
      unawaited(
        controller.drained.then((_) => close()).catchError((Object error) {
          debugPrint('Cierre del almacén de prueba: ${error.runtimeType}');
        }),
      );
    }
    super.dispose();
  }

  Widget _home(
    ExplorationPreviewController c,
    Widget header,
    SessionController? session,
  ) {
    Widget screen(Widget Function(String)? action) => HomeScreen(
      controller: c,
      header: header,
      onScrollAway: _onScrollAway,
      favoriteAction: action,
      territoryInHeader: c.canRead && c.home != null,
    );
    final inventory = widget.loadFavoriteInventory;
    final edit = widget.editFavorite;
    if (session == null || inventory == null || edit == null) {
      return screen(null);
    }
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final profile = session.profile;
        if (profile == null || session.busy) {
          return screen(
            (_) => LuumCardFavorite(onPressed: () => _showAccount(true)),
          );
        }
        final sync = widget.syncFavorite;
        return FavoriteCardsScope(
          key: ValueKey(profile.id),
          load: ({required bool refresh}) =>
              session.readPrivate(() => inventory(refresh: refresh)),
          edit: (id, {bool? save, required bool refresh}) =>
              session.readPrivate(() => edit(id, save: save, refresh: refresh)),
          sync: sync == null
              ? null
              : (id) => session.readPrivate(() => sync(id)),
          builder: (context, action) => screen(action),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, child) {
      final c = widget.controller;
      final p = c.dark ? LuumPalette.dark : LuumPalette.light;
      final detail = c.detail;
      final session = widget.session;
      final showAccount = _accountOpen && session != null;
      return WidgetsApp(
        color: p.surface,
        debugShowCheckedModeBanner: false,
        textStyle: TextStyle(
          fontSize: 14,
          height: 1.4,
          color: p.onSurface,
          fontFamily: LuumTypography.localFontsEnabled
              ? LuumTypography.bodyFamily
              : null,
        ),
        builder: (context, child) => LuumTheme(
          palette: p,
          child: Builder(
            builder: (context) {
              final floatingHome =
                  !showAccount &&
                  c.destination == LuumDestination.inicio &&
                  detail == null;
              final header = LuumHeader(
                territory: c.territory,
                dark: c.dark,
                onToggleTheme: c.toggleTheme,
                onOpenSettings: session == null
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        _showAccount(!showAccount);
                      },
                collapseSearchOn: floatingHome ? _collapseSearch : null,
                territoryOptions: floatingHome && c.canRead && c.home != null
                    ? c.territoryOptions
                    : null,
                selectedTerritory: c.municipality,
                onSelectTerritory: floatingHome && c.canRead && c.home != null
                    ? c.selectAvailableMunicipality
                    : null,
                search: floatingHome && c.canRead
                    ? LuumSearchBar(
                        initialValue: c.query,
                        onChanged: c.search,
                        autofocus: true,
                      )
                    : null,
              );
              return LuumShell(
                header: floatingHome ? null : header,
                destination: c.destination,
                onSelected: (destination) {
                  FocusScope.of(context).unfocus();
                  if (showAccount) {
                    _showAccount(false);
                  }
                  c.selectDestination(destination);
                },
                body: _accountOpen && session != null
                    ? AccountPreview(
                        controller: session,
                        dark: c.dark,
                        loadFavorites: widget.loadFavorites,
                        loadPendingFavorites: widget.loadPendingFavorites,
                        dispatchPendingFavorites:
                            widget.dispatchPendingFavorites,
                        onBack: () {
                          FocusScope.of(context).unfocus();
                          _showAccount(false);
                        },
                        onToggleTheme: c.toggleTheme,
                      )
                    : switch (c.destination) {
                        LuumDestination.inicio =>
                          detail == null
                              ? _home(c, header, session)
                              : PlaceDetailScreen(
                                  detail: detail,
                                  onBack: c.back,
                                  favoriteAction:
                                      session == null ||
                                          widget.editFavorite == null
                                      ? null
                                      : ListenableBuilder(
                                          listenable: session,
                                          builder: (context, child) {
                                            final profile = session.profile;
                                            if (profile == null ||
                                                session.busy) {
                                              return const Text(
                                                'Inicia sesión desde Configuración para guardar lugares.',
                                              );
                                            }
                                            return LuumFavoriteAction(
                                              key: ValueKey(
                                                '${profile.id}:${detail.id}',
                                              ),
                                              poiId: detail.id,
                                              editor:
                                                  (
                                                    id, {
                                                    bool? save,
                                                    required bool refresh,
                                                  }) => session.readPrivate(
                                                    () => widget.editFavorite!(
                                                      id,
                                                      save: save,
                                                      refresh: refresh,
                                                    ),
                                                  ),
                                              synchronizer:
                                                  widget.syncFavorite == null
                                                  ? null
                                                  : (id) => session.readPrivate(
                                                      () =>
                                                          widget.syncFavorite!(
                                                            id,
                                                          ),
                                                    ),
                                            );
                                          },
                                        ),
                                ),
                        LuumDestination.mapa => MapScreen(controller: c),
                        LuumDestination.itinerarios => ItinerariesScreen(
                          content:
                              session == null || widget.loadItineraries == null
                              ? null
                              : ListenableBuilder(
                                  listenable: session,
                                  builder: (context, child) {
                                    final profile = session.profile;
                                    if (profile == null || session.busy) {
                                      return LuumItinerariesPlaceholder(
                                        onAccount: () => _showAccount(true),
                                      );
                                    }
                                    return ItineraryAccountPreview(
                                      key: ValueKey(profile.id),
                                      loader: ({required bool refresh}) =>
                                          session.readPrivate(
                                            () => widget.loadItineraries!(
                                              refresh: refresh,
                                            ),
                                          ),
                                      detailLoader:
                                          widget.loadItineraryDetail == null
                                          ? null
                                          : (id) => session.readPrivate(
                                              () => widget.loadItineraryDetail!(
                                                id,
                                              ),
                                            ),
                                      draftLoader:
                                          widget.loadItineraryDrafts == null
                                          ? null
                                          : () => session.readPrivate(
                                              widget.loadItineraryDrafts!,
                                            ),
                                      draftSaver:
                                          widget.saveItineraryDraft == null
                                          ? null
                                          : (
                                              id, {
                                              required name,
                                              startDate,
                                              endDate,
                                            }) => session.readPrivate(
                                              () => widget.saveItineraryDraft!(
                                                id,
                                                name: name,
                                                startDate: startDate,
                                                endDate: endDate,
                                              ),
                                            ),
                                    );
                                  },
                                ),
                        ),
                      },
              );
            },
          ),
        ),
      );
    },
  );
}
