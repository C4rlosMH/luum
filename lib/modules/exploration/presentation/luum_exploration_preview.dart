import 'dart:async';

import 'package:flutter/widgets.dart';

import 'models/exploration_view_data.dart';
import '../../../core/design/luum_components.dart';
import '../../../core/design/components/luum_button.dart';
import '../../../core/design/components/luum_section_heading.dart';
import '../../../core/design/luum_tokens.dart';
import '../../favorites/presentation/controllers/favorites_controller.dart';
import '../../favorites/presentation/controllers/favorite_cards_controller.dart';
import '../../favorites/presentation/favorite_cards_scope.dart';
import '../../favorites/presentation/components/luum_card_favorite.dart';
import '../../favorites/presentation/controllers/favorite_action_controller.dart';
import '../../favorites/presentation/components/luum_favorite_action.dart';
import '../../users/presentation/account_preview.dart';
import '../../offline/presentation/controllers/offline_status_controller.dart';
import '../../offline/presentation/offline_status_preview.dart';
import '../../offline/presentation/controllers/offline_publication_controller.dart';
import '../../offline/presentation/offline_publication_preview.dart';
import '../../itineraries/presentation/itinerary_account_preview.dart';
import '../../itineraries/domain/entities/itinerary_draft.dart';
import '../../itineraries/presentation/controllers/itinerary_list_controller.dart';
import '../../itineraries/presentation/controllers/itinerary_creation_controller.dart';
import '../../itineraries/presentation/controllers/itinerary_detail_controller.dart';
import 'components/luum_itineraries_placeholder.dart';
import 'components/luum_catalog_reload_panel.dart';
import 'components/luum_preview_scroll.dart';
import '../../users/presentation/controllers/session_controller.dart';
import 'controllers/exploration_preview_controller.dart';
import 'controllers/basemap_controller.dart';
import 'components/luum_basemap_panel.dart';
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
    this.synthetic = true,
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
    this.loadCreationStatus,
    this.prepareCreation,
    this.sendCreation,
    this.replacement,
    this.recoverItinerary,
    this.loadRecovery,
    this.loadOfflineStatus,
    this.loadOfflinePublication,
    this.loadOfflineOffer,
    this.installOfflineOffer,
    this.basemap,
  });
  final bool synthetic;
  final BasemapController? basemap;
  final OfflineStatusLoader? loadOfflineStatus;
  final OfflinePublicationLoader? loadOfflinePublication;
  final OfflineOfferLoader? loadOfflineOffer;
  final OfflineOfferInstaller? installOfflineOffer;
  final ItineraryDraftLoader? loadItineraryDrafts;
  final ItineraryDraftSaver? saveItineraryDraft;
  final ItineraryCreationStatusLoader? loadCreationStatus;
  final ItineraryCreationPreparer? prepareCreation;
  final ItineraryCreationSender? sendCreation;
  final ItineraryReplacementActions? replacement;
  final ItineraryRecoverer? recoverItinerary;
  final ItineraryRecoveryLoader? loadRecovery;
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
  bool _mapVisited = false;
  ({String owner, DraftPlace place})? _itinerarySeed;
  final _collapseSearch = ValueNotifier<int>(0);
  late final OfflinePublicationController? _publication =
      widget.loadOfflinePublication == null
      ? null
      : OfflinePublicationController(
          widget.loadOfflinePublication!,
          loadOffer: widget.loadOfflineOffer,
          installOffer: widget.installOfflineOffer,
        );

  void _onScrollAway() => _collapseSearch.value++;

  void _showAccount(bool open) {
    setState(() {
      _accountOpen = open;
      _itinerarySeed = null;
    });
  }

  void _planPlace(DetailViewData detail, SessionController session) {
    final profile = session.profile;
    if (session.busy) return;
    if (profile == null) {
      _showAccount(true);
      return;
    }
    setState(() {
      _itinerarySeed = (
        owner: profile.id,
        place: DraftPlace(id: detail.id, name: detail.name),
      );
    });
    widget.controller.selectDestination(LuumDestination.itinerarios);
  }

  @override
  void dispose() {
    final controller = widget.controller;
    final close = widget.onClose;
    final publication = _publication;
    publication?.dispose();
    widget.basemap?.dispose();
    _collapseSearch.dispose();
    controller.dispose();
    widget.session?.dispose();
    if (close != null) {
      unawaited(
        Future.wait<void>([
          controller.drained,
          if (publication != null) publication.drained,
          if (widget.basemap != null) widget.basemap!.drained,
        ]).then((_) => close()).catchError((Object error) {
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

  bool get _hasPublicSettings =>
      widget.controller.hasEditorialLanguageSettings ||
      widget.basemap != null ||
      widget.loadOfflineStatus != null ||
      widget.loadOfflinePublication != null ||
      widget.controller.reloader != null;

  Widget? _publicContent(ExplorationPreviewController c) => !_hasPublicSettings
      ? null
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (c.hasEditorialLanguageSettings) ...[
              const LuumSectionHeading('Idioma de las fichas culturales'),
              Text(
                c.editorialLanguage == 'es'
                    ? 'Actual: Español'
                    : 'Actual: English',
              ),
              const Text(
                'La interfaz y el catálogo de nombres conservan su idioma actual.',
              ),
              const SizedBox(height: 8),
              LuumButton(
                'Español',
                enabled:
                    !c.languageBusy &&
                    (c.editorialLanguage != 'es' || c.languageNotice != null),
                onPressed: () => unawaited(c.selectEditorialLanguage('es')),
              ),
              const SizedBox(height: 8),
              LuumButton(
                'English',
                enabled:
                    !c.languageBusy &&
                    (c.editorialLanguage != 'en' || c.languageNotice != null),
                onPressed: () => unawaited(c.selectEditorialLanguage('en')),
              ),
              if (c.languageBusy) const Text('Guardando idioma…'),
              if (c.languageNotice case final notice?) Text(notice),
              const SizedBox(height: 12),
            ],
            if (widget.loadOfflineStatus != null)
              OfflineStatusPreview(
                key: ValueKey(c.home?.packageId),
                load: widget.loadOfflineStatus!,
              ),
            if (widget.loadOfflineStatus != null && _publication != null)
              const SizedBox(height: 12),
            if (_publication != null)
              OfflinePublicationPreview(
                controller: _publication,
                synthetic: widget.synthetic,
                allowInstall: c.canReload,
              ),
            if (widget.basemap != null) ...[
              const SizedBox(height: 12),
              LuumBasemapPanel(controller: widget.basemap!),
            ],
            if (c.reloader != null) ...[
              const SizedBox(height: 12),
              LuumCatalogReloadPanel(
                busy: c.reloading,
                error: c.error,
                version: c.home?.version,
                onReload: () => unawaited(c.reloadCatalog()),
              ),
            ],
          ],
        );

  Widget _publicSettings(ExplorationPreviewController c) => LuumPreviewScroll(
    children: [
      const LuumSectionHeading('Configuración'),
      const SizedBox(height: 12),
      LuumButton('Volver a explorar', onPressed: () => _showAccount(false)),
      const SizedBox(height: 12),
      LuumButton('Cambiar tema', onPressed: c.toggleTheme),
      const SizedBox(height: 12),
      if (widget.loadOfflinePublication == null)
        const Text('Descarga remota pendiente de configurar mediante HTTPS.'),
      ?_publicContent(c),
    ],
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, child) {
      final c = widget.controller;
      final p = c.dark ? LuumPalette.dark : LuumPalette.light;
      final detail = c.detail;
      final session = widget.session;
      final showAccount =
          _accountOpen && (session != null || _hasPublicSettings);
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
                onOpenSettings: session == null && !_hasPublicSettings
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
              final mapVisible =
                  !showAccount && c.destination == LuumDestination.mapa;
              if (mapVisible) _mapVisited = true;
              return LuumPreviewOrigin(
                synthetic: widget.synthetic,
                child: LuumShell(
                  header: floatingHome ? null : header,
                  destination: c.destination,
                  onSelected: (destination) {
                    FocusScope.of(context).unfocus();
                    if (showAccount) {
                      _showAccount(false);
                    }
                    setState(() => _itinerarySeed = null);
                    c.selectDestination(destination);
                  },
                  // Keep only the expensive map alive after its first visit.
                  // Other screens retain their existing mounting semantics.
                  body: IndexedStack(
                    index: mapVisible ? 0 : 1,
                    sizing: StackFit.expand,
                    children: [
                      if (_mapVisited)
                        TickerMode(
                          enabled: mapVisible,
                          child: ExcludeFocus(
                            excluding: !mapVisible,
                            child: MapScreen(
                              controller: c,
                              basemap: widget.basemap,
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      if (mapVisible)
                        const SizedBox.shrink()
                      else if (showAccount && session != null)
                        AccountPreview(
                          controller: session,
                          synthetic: widget.synthetic,
                          dark: c.dark,
                          loadFavorites: widget.loadFavorites,
                          loadPendingFavorites: widget.loadPendingFavorites,
                          dispatchPendingFavorites:
                              widget.dispatchPendingFavorites,
                          onBack: () {
                            FocusScope.of(context).unfocus();
                            _showAccount(false);
                          },
                          publicContent: _publicContent(c),
                          onToggleTheme: c.toggleTheme,
                        )
                      else if (showAccount)
                        _publicSettings(c)
                      else
                        switch (c.destination) {
                          LuumDestination.inicio =>
                            detail == null
                                ? _home(c, header, session)
                                : PlaceDetailScreen(
                                    detail: detail,
                                    onBack: c.back,
                                    itineraryAction:
                                        session == null ||
                                            widget.loadItineraryDrafts ==
                                                null ||
                                            widget.saveItineraryDraft == null ||
                                            widget.loadItineraries == null
                                        ? null
                                        : ListenableBuilder(
                                            listenable: session,
                                            builder: (context, child) =>
                                                LuumButton(
                                                  session.profile == null
                                                      ? 'Inicia sesión para planificar'
                                                      : 'Agregar al itinerario',
                                                  enabled: !session.busy,
                                                  onPressed: () => _planPlace(
                                                    detail,
                                                    session,
                                                  ),
                                                ),
                                          ),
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
                                                      () =>
                                                          widget.editFavorite!(
                                                            id,
                                                            save: save,
                                                            refresh: refresh,
                                                          ),
                                                    ),
                                                synchronizer:
                                                    widget.syncFavorite == null
                                                    ? null
                                                    : (
                                                        id,
                                                      ) => session.readPrivate(
                                                        () => widget
                                                            .syncFavorite!(id),
                                                      ),
                                              );
                                            },
                                          ),
                                  ),
                          LuumDestination.mapa => const SizedBox.shrink(),
                          LuumDestination.itinerarios => ItinerariesScreen(
                            content:
                                session == null ||
                                    widget.loadItineraries == null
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
                                        initialPlace:
                                            _itinerarySeed?.owner == profile.id
                                            ? _itinerarySeed?.place
                                            : null,
                                        onConsumeInitialPlace: () {
                                          setState(() => _itinerarySeed = null);
                                        },
                                        availablePlaces: {
                                          for (final place
                                              in widget
                                                      .controller
                                                      .home
                                                      ?.places ??
                                                  const [])
                                            place.id: DraftPlace(
                                              id: place.id,
                                              name: place.name,
                                            ),
                                          for (final place
                                              in widget
                                                      .controller
                                                      .viewport
                                                      ?.places
                                                      .places ??
                                                  const [])
                                            place.id: DraftPlace(
                                              id: place.id,
                                              name: place.name,
                                            ),
                                        }.values.toList(growable: false),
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
                                                () =>
                                                    widget.loadItineraryDetail!(
                                                      id,
                                                    ),
                                              ),
                                        draftLoader:
                                            widget.loadItineraryDrafts == null
                                            ? null
                                            : () => session.readPrivate(
                                                widget.loadItineraryDrafts!,
                                              ),
                                        stationOptions:
                                            widget.controller.itineraryStations,
                                        loadCreationStatus:
                                            widget.loadCreationStatus == null
                                            ? null
                                            : (id) => session.readPrivate(
                                                () =>
                                                    widget.loadCreationStatus!(
                                                      id,
                                                    ),
                                              ),
                                        prepareCreation:
                                            widget.prepareCreation == null
                                            ? null
                                            : (draft, stations) =>
                                                  session.readPrivate(
                                                    () =>
                                                        widget.prepareCreation!(
                                                          draft,
                                                          stations,
                                                        ),
                                                  ),
                                        sendCreation:
                                            widget.sendCreation == null
                                            ? null
                                            : (id) => session.readPrivate(
                                                () => widget.sendCreation!(id),
                                              ),
                                        replacement: widget.replacement == null
                                            ? null
                                            : (
                                                load: (id) =>
                                                    session.readPrivate(
                                                      () => widget.replacement!
                                                          .load(id),
                                                    ),
                                                prepare: (draft, stations) =>
                                                    session.readPrivate(
                                                      () => widget.replacement!
                                                          .prepare(
                                                            draft,
                                                            stations,
                                                          ),
                                                    ),
                                                send: (id) =>
                                                    session.readPrivate(
                                                      () => widget.replacement!
                                                          .send(id),
                                                    ),
                                              ),
                                        recoverItinerary:
                                            widget.recoverItinerary == null
                                            ? null
                                            : (
                                                id,
                                                names,
                                              ) => session.readPrivate(
                                                () => widget.recoverItinerary!(
                                                  id,
                                                  names,
                                                ),
                                              ),
                                        loadRecovery:
                                            widget.loadRecovery == null
                                            ? null
                                            : (id) => session.readPrivate(
                                                () => widget.loadRecovery!(id),
                                              ),
                                        draftSaver:
                                            widget.saveItineraryDraft == null
                                            ? null
                                            : (
                                                id, {
                                                required name,
                                                startDate,
                                                endDate,
                                                required stops,
                                              }) => session.readPrivate(
                                                () =>
                                                    widget.saveItineraryDraft!(
                                                      id,
                                                      name: name,
                                                      startDate: startDate,
                                                      endDate: endDate,
                                                      stops: stops,
                                                    ),
                                              ),
                                      );
                                    },
                                  ),
                          ),
                        },
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  );
}
