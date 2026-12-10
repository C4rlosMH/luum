import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/design/luum_components.dart';
import '../../../core/design/luum_tokens.dart';
import '../../favorites/presentation/controllers/favorites_controller.dart';
import '../../users/presentation/account_preview.dart';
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
  });
  final ExplorationPreviewController controller;
  final Future<void> Function()? onClose;

  /// Optional account controller, owned by this preview. Never gates public reads.
  final SessionController? session;
  final FavoritesLoader? loadFavorites;
  @override
  State<LuumExplorationPreview> createState() => _LuumExplorationPreviewState();
}

class _LuumExplorationPreviewState extends State<LuumExplorationPreview> {
  bool _accountOpen = false;

  void _showAccount(bool open) {
    setState(() => _accountOpen = open);
  }

  @override
  void dispose() {
    final controller = widget.controller;
    final close = widget.onClose;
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
        textStyle: TextStyle(fontSize: 14, height: 1.4, color: p.onSurface),
        builder: (context, child) => LuumTheme(
          palette: p,
          child: Builder(
            builder: (context) => LuumShell(
              header: LuumHeader(
                territory: c.territory,
                dark: c.dark,
                onToggleTheme: c.toggleTheme,
                onOpenSettings: session == null
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        _showAccount(!showAccount);
                      },
                search:
                    !showAccount &&
                        c.destination == LuumDestination.inicio &&
                        detail == null &&
                        c.canRead
                    ? LuumSearchBar(initialValue: c.query, onChanged: c.search)
                    : null,
              ),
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
                      onBack: () {
                        FocusScope.of(context).unfocus();
                        _showAccount(false);
                      },
                      onToggleTheme: c.toggleTheme,
                    )
                  : switch (c.destination) {
                      LuumDestination.inicio =>
                        detail == null
                            ? HomeScreen(controller: c)
                            : PlaceDetailScreen(detail: detail, onBack: c.back),
                      LuumDestination.mapa => MapScreen(controller: c),
                      LuumDestination.itinerarios => const ItinerariesScreen(),
                    },
            ),
          ),
        ),
      );
    },
  );
}
