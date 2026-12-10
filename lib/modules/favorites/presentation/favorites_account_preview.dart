import 'package:flutter/widgets.dart';

import 'components/luum_favorites_panel.dart';
import 'controllers/favorites_controller.dart';

/// Scoped to the signed-in profile; disposal clears all visible private data.
class FavoritesAccountPreview extends StatefulWidget {
  const FavoritesAccountPreview({super.key, required this.loader});
  final FavoritesLoader loader;
  @override
  State<FavoritesAccountPreview> createState() =>
      _FavoritesAccountPreviewState();
}

class _FavoritesAccountPreviewState extends State<FavoritesAccountPreview> {
  late final FavoritesController _controller = FavoritesController(
    widget.loader,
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
