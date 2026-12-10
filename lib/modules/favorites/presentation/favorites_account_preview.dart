import 'package:flutter/widgets.dart';

import 'components/luum_favorites_panel.dart';
import 'controllers/favorites_controller.dart';

/// Scoped to the signed-in profile; disposal clears all visible private data.
class FavoritesAccountPreview extends StatefulWidget {
  const FavoritesAccountPreview({
    super.key,
    required this.loader,
    this.loadPending,
    this.dispatchPending,
  });
  final FavoritesLoader loader;
  final PendingFavoritesLoader? loadPending;
  final PendingFavoritesDispatcher? dispatchPending;
  @override
  State<FavoritesAccountPreview> createState() =>
      _FavoritesAccountPreviewState();
}

class _FavoritesAccountPreviewState extends State<FavoritesAccountPreview> {
  late final FavoritesController _controller = FavoritesController(
    widget.loader,
    loadPending: widget.loadPending,
    dispatchPending: widget.dispatchPending,
  );
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      LuumFavoritesPanel(controller: _controller);
}
