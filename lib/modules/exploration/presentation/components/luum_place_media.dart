import 'dart:io';

import 'package:flutter/widgets.dart';

import '../../../../core/design/luum_theme.dart';
import '../models/exploration_view_data.dart';
import 'luum_image_placeholder.dart';

/// Displays a resolved local image; never constructs a network or SQL request.
class LuumPlaceMedia extends StatelessWidget {
  const LuumPlaceMedia({
    super.key,
    required this.image,
    required this.height,
    this.maxDecodeWidth = 960,
  });
  final PlaceImageData? image;
  final double height;
  final int maxDecodeWidth;

  @override
  Widget build(BuildContext context) {
    final source = image;
    if (source == null || source.uri.scheme != 'file' || source.width < 1) {
      return LuumImagePlaceholder(height: height);
    }
    final p = LuumTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File.fromUri(source.uri),
            width: double.infinity,
            height: height,
            fit: BoxFit.cover,
            cacheWidth: source.width.clamp(1, maxDecodeWidth).toInt(),
            excludeFromSemantics: true,
            errorBuilder: (context, error, stack) =>
                LuumImagePlaceholder(height: height),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${source.attribution} · ${source.license}',
          style: TextStyle(
            fontSize: 10,
            height: 1.3,
            color: p.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
