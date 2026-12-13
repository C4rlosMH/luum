import 'package:flutter/widgets.dart';

import '../components/luum_detail_content.dart';
import '../components/luum_preview_scroll.dart';
import '../models/exploration_view_data.dart';

class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({
    super.key,
    required this.detail,
    required this.onBack,
    this.favoriteAction,
    this.itineraryAction,
  });
  final DetailViewData detail;
  final VoidCallback onBack;
  final Widget? favoriteAction;
  final Widget? itineraryAction;
  @override
  Widget build(BuildContext context) => LuumPreviewScroll(
    children: [
      LuumDetailContent(detail: detail, onBack: onBack),
      ?favoriteAction,
      ?itineraryAction,
    ],
  );
}
