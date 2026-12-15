import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/design/components/luum_surface.dart';
import '../../../../core/design/luum_theme.dart';
import '../../../../core/design/luum_tokens.dart';
import 'luum_map_controls.dart';
import '../../application/catalog_map_layers.dart';
import '../../../offline/application/catalog_exploration_coordinator.dart';

/// Provisional offline vector viewer. No tiles, routing or implied access.
/// Uses the same validated GeoJSON layers as a future map engine.
class LuumRailMap extends StatefulWidget {
  const LuumRailMap({
    super.key,
    required this.viewport,
    required this.onSelection,
  });
  final CatalogViewport viewport;
  final ValueChanged<LuumMapSelection?> onSelection;

  @override
  State<LuumRailMap> createState() => _LuumRailMapState();
}

typedef _Marker = ({String id, String name, Offset point, bool isPlace});

class _LuumRailMapState extends State<LuumRailMap> {
  final _camera = TransformationController();
  late List<List<Offset>> _lines;
  late List<_Marker> _markers;
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _readLayers();
  }

  @override
  void didUpdateWidget(covariant LuumRailMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewport != widget.viewport) {
      _camera.value = (_camera.value.clone()..setIdentity());
      _readLayers();
    }
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  static List<dynamic> _features(String json) =>
      (jsonDecode(json) as Map<String, dynamic>)['features'] as List<dynamic>;

  // Web Mercator projection, in radians. Pilot geography is within its range.
  static Offset _project(List<dynamic> coordinates) {
    final x = (coordinates[0] as num).toDouble() * math.pi / 180;
    final lat = (coordinates[1] as num).toDouble().clamp(
      -85.05112878,
      85.05112878,
    );
    final y = -math.log(math.tan(math.pi / 4 + lat * math.pi / 360));
    return Offset(x, y);
  }

  void _readLayers() {
    _lines = [];
    _markers = [];
    _invalid = false;
    try {
      final layers = CatalogMapLayers.fromViewport(widget.viewport);
      for (final feature in _features(layers.railGeoJson)) {
        for (final line
            in feature['geometry']['coordinates'] as List<dynamic>) {
          _lines.add([
            for (final point in line as List<dynamic>)
              _project(point as List<dynamic>),
          ]);
        }
      }
      for (final isPlace in [false, true]) {
        for (final feature in _features(
          isPlace ? layers.placesGeoJson : layers.stationsGeoJson,
        )) {
          _markers.add((
            id: feature['id'] as String,
            name: feature['properties']['name'] as String,
            point: _project(
              feature['geometry']['coordinates'] as List<dynamic>,
            ),
            isPlace: isPlace,
          ));
        }
      }
    } on FormatException {
      _invalid = true;
    }
  }

  void _zoom(double factor) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final current = _camera.value;
    final scale = current.getMaxScaleOnAxis();
    final next = (scale * factor).clamp(1.0, 16.0).toDouble();
    if (next == 1) {
      _camera.value = (current.clone()..setIdentity());
      return;
    }
    final ratio = next / scale;
    final center = box.size.center(Offset.zero);
    final matrix = current.clone();
    matrix.storage[0] = next;
    matrix.storage[5] = next;
    matrix.storage[10] = next;
    matrix.storage[12] = center.dx + (current.storage[12] - center.dx) * ratio;
    matrix.storage[13] = center.dy + (current.storage[13] - center.dy) * ratio;
    _camera.value = matrix;
  }

  @override
  Widget build(BuildContext context) {
    final palette = LuumTheme.of(context);
    if (_invalid) {
      return const LuumSurface(
        child: Text('No se pudo validar la geometría del catálogo.'),
      );
    }
    final points = [
      ..._lines.expand((line) => line),
      ..._markers.map((m) => m.point),
    ];
    if (points.isEmpty) {
      return const LuumSurface(
        child: Text('Sin geometría ni referencias en el catálogo.'),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            final projection = _FitProjection(points, size);
            return InteractiveViewer(
              transformationController: _camera,
              minScale: 1,
              maxScale: 16,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (event) {
                  final radius = 16 / _camera.value.getMaxScaleOnAxis();
                  _Marker? nearest;
                  var distance = radius;
                  for (final marker in _markers) {
                    final d =
                        (projection.screen(marker.point) - event.localPosition)
                            .distance;
                    if (d <= distance) {
                      nearest = marker;
                      distance = d;
                    }
                  }
                  widget.onSelection(
                    nearest == null
                        ? null
                        : (
                            id: nearest.id,
                            name: nearest.name,
                            place: nearest.isPlace,
                          ),
                  );
                },
                child: CustomPaint(
                  size: size,
                  painter: _RailPainter(_lines, _markers, projection, palette),
                ),
              ),
            );
          },
        ),
        Positioned(
          top: 8,
          right: 12,
          child: LuumMapCameraControls(
            onReset: () =>
                _camera.value = (_camera.value.clone()..setIdentity()),
            onZoomIn: () => _zoom(1.4),
            onZoomOut: () => _zoom(1 / 1.4),
          ),
        ),
        Positioned(
          bottom: 8,
          left: 8,
          right: 64,
          child: IgnorePointer(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: ColoredBox(
                color: palette.surfaceContainer,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Text(
                    'Visor vectorial local · Sin mapa base',
                    style: TextStyle(fontSize: 10),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FitProjection {
  _FitProjection(List<Offset> points, Size size) {
    var minX = points.first.dx, maxX = minX;
    var minY = points.first.dy, maxY = minY;
    for (final p in points) {
      minX = math.min(minX, p.dx);
      maxX = math.max(maxX, p.dx);
      minY = math.min(minY, p.dy);
      maxY = math.max(maxY, p.dy);
    }
    center = Offset((minX + maxX) / 2, (minY + maxY) / 2);
    origin = size.center(Offset.zero);
    scale = math.min(
      math.max(1.0, size.width - 28) / math.max(1e-9, maxX - minX),
      math.max(1.0, size.height - 28) / math.max(1e-9, maxY - minY),
    );
  }
  late final Offset center, origin;
  late final double scale;
  Offset screen(Offset p) => origin + (p - center) * scale;
}

class _RailPainter extends CustomPainter {
  _RailPainter(this.lines, this.markers, this.projection, this.palette);
  final List<List<Offset>> lines;
  final List<_Marker> markers;
  final _FitProjection projection;
  final LuumPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.surfaceDim);
    final rail = Paint()
      ..color = palette.primary
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    for (final line in lines) {
      final path = Path();
      for (var i = 0; i < line.length; i++) {
        final p = projection.screen(line[i]);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(path, rail);
    }
    for (final marker in markers) {
      final p = projection.screen(marker.point);
      if (marker.isPlace) {
        final diamond = Path()
          ..moveTo(p.dx, p.dy - 5)
          ..lineTo(p.dx + 5, p.dy)
          ..lineTo(p.dx, p.dy + 5)
          ..lineTo(p.dx - 5, p.dy)
          ..close();
        canvas.drawPath(diamond, Paint()..color = LuumBrand.gold);
        canvas.drawPath(
          diamond,
          Paint()
            ..color = palette.onSurface
            ..style = PaintingStyle.stroke,
        );
      } else {
        canvas.drawCircle(p, 4, Paint()..color = palette.primary);
        canvas.drawCircle(p, 2, Paint()..color = palette.onPrimary);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RailPainter oldDelegate) => true;
}
