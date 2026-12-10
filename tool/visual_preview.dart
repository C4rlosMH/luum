// Isolated visual preview. Run: flutter run -t tool/visual_preview.dart
// No production entry point, API, location, storage, or map provider is used.
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

void main() => runApp(const LuumVisualPreview());

abstract final class _Colors {
  static const purple = Color(0xFF633C78);
  static const ivory = Color(0xFFF2EBDD);
  static const gold = Color(0xFFD8B747);
  static const ink = Color(0xFF292629);
  static const white = Color(0xFFFFFFFF);
  static const sand = Color(0xFFE8DFD1);
  static const muted = Color(0xFF605A61);
}

class LuumVisualPreview extends StatelessWidget {
  const LuumVisualPreview({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    color: _Colors.ivory,
    textStyle: const TextStyle(color: _Colors.ink, fontSize: 16),
    builder: (context, child) => const _PreviewShell(),
  );
}

class _PreviewShell extends StatefulWidget {
  const _PreviewShell();

  @override
  State<_PreviewShell> createState() => _PreviewShellState();
}

class _PreviewShellState extends State<_PreviewShell> {
  int _index = 0;
  static const _labels = ['Inicio', 'Mapa', 'Itinerarios'];

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: _Colors.ivory,
    child: SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: _Header(),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: IndexedStack(
                    index: _index,
                    children: const [
                      _HomePreview(),
                      _MapPreview(),
                      _TripsPreview(),
                    ],
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 12,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(34),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xECF2EBDD),
                          border: Border.all(color: const Color(0xFFD3C9D0)),
                          borderRadius: BorderRadius.circular(34),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Row(
                            children: List.generate(_labels.length, (index) {
                              final selected = _index == index;
                              return Expanded(
                                child: Semantics(
                                  button: true,
                                  selected: selected,
                                  label: _labels[index],
                                  excludeSemantics: true,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() => _index = index),
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        minHeight: 54,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? _Colors.purple
                                            : const Color(0x00000000),
                                        borderRadius: BorderRadius.circular(28),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _Glyph(
                                            index: index,
                                            color: selected
                                                ? _Colors.gold
                                                : _Colors.ink,
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            _labels[index],
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: selected
                                                  ? _Colors.white
                                                  : _Colors.ink,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Text(
            'Lúum',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.7,
              color: _Colors.purple,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Tramo 1 · Vista de diseño',
              style: TextStyle(fontSize: 12, color: _Colors.muted),
            ),
          ),
          const _Glyph(index: 4, color: _Colors.purple),
        ],
      ),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFD3C9D0)),
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Row(
          children: [
            _Glyph(index: 3, color: _Colors.muted),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Buscar lugares, estaciones o eventos',
                style: TextStyle(fontSize: 13, color: _Colors.muted),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'MAQUETA · SIN DATOS REALES',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.3,
          color: _Colors.muted,
        ),
      ),
    ],
  );
}

class _HomePreview extends StatelessWidget {
  const _HomePreview();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 108),
    children: [
      const Text(
        'Descubre el territorio',
        style: TextStyle(
          fontSize: 32,
          height: 1.08,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.1,
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Exploración cultural alrededor de la red ferroviaria.',
        style: TextStyle(color: _Colors.muted, height: 1.4),
      ),
      const SizedBox(height: 18),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final item in ['Todo', 'Cultura', 'Naturaleza', 'Arqueología'])
            _Category(label: item, selected: item == 'Todo'),
        ],
      ),
      const SizedBox(height: 26),
      Container(
        decoration: BoxDecoration(
          color: _Colors.sand,
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Graphic(height: 164, label: 'Espacio para fotografía verificada'),
            Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DESTACADO',
                    style: TextStyle(
                      color: _Colors.purple,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Nombre del lugar',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.5,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Aquí aparecerá la descripción editorial del catálogo publicado.',
                    style: TextStyle(height: 1.4, color: _Colors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      const Text(
        'Explora por categoría',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 12),
      const _EditorialRow(
        title: 'Ficha de exploración',
        detail: 'Imagen lateral, categoría y descripción.',
      ),
      const SizedBox(height: 16),
      const _EditorialRow(
        title: 'Otra ficha editorial',
        detail: 'Variación de composición, no de datos.',
        reverse: true,
      ),
    ],
  );
}

class _Category extends StatelessWidget {
  const _Category({required this.label, required this.selected});
  final String label;
  final bool selected;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: selected ? const Color(0xFFE4D8E8) : _Colors.ivory,
      border: Border.all(
        color: selected ? _Colors.purple : const Color(0xFFD3C9D0),
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Text(
      label,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );
}

class _EditorialRow extends StatelessWidget {
  const _EditorialRow({
    required this.title,
    required this.detail,
    this.reverse = false,
  });
  final String title;
  final String detail;
  final bool reverse;
  @override
  Widget build(BuildContext context) {
    final picture = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: const SizedBox(width: 100, child: _Graphic(height: 100)),
    );
    final content = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: const TextStyle(color: _Colors.muted, height: 1.4),
          ),
        ],
      ),
    );
    return Row(
      children: reverse
          ? [content, const SizedBox(width: 14), picture]
          : [picture, const SizedBox(width: 14), content],
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 108),
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: const _Graphic(
          height: 340,
          label: 'Área cartográfica reservada\nSin trazados ni coordenadas ficticias',
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: _Colors.sand,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 4,
                width: 36,
                decoration: BoxDecoration(
                  color: _Colors.muted,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Exploración territorial',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Panel contextual de referencia. El mapa real y sus gestos se conectarán al servicio cartográfico aprobado.',
              style: TextStyle(height: 1.4, color: _Colors.muted),
            ),
          ],
        ),
      ),
    ],
  );
}

class _TripsPreview extends StatelessWidget {
  const _TripsPreview();
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 108),
    children: const [
      Text(
        'Tus itinerarios',
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
      ),
      SizedBox(height: 10),
      Text(
        'Organiza tu próxima exploración.',
        style: TextStyle(color: _Colors.muted),
      ),
      SizedBox(height: 28),
      _Graphic(height: 200, label: 'Espacio de planificación'),
      SizedBox(height: 22),
      Text(
        'Aún no hay itinerarios',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      ),
      SizedBox(height: 8),
      Text(
        'Estado vacío de diseño. No crea ni guarda itinerarios reales.',
        style: TextStyle(color: _Colors.muted, height: 1.4),
      ),
    ],
  );
}

class _Graphic extends StatelessWidget {
  const _Graphic({required this.height, this.label});
  final double height;
  final String? label;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(
      painter: const _PatternPainter(),
      child: label == null
          ? null
          : Center(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _Colors.ivory,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  label!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _Colors.muted, fontSize: 13),
                ),
              ),
            ),
    ),
  );
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _Colors.sand);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..color = const Color(0x42633C78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = -5; i < 12; i++) {
      final y = i * 22.0;
      final path = Path()
        ..moveTo(-20, y)
        ..cubicTo(
          size.width * .35,
          y + 100,
          size.width * .65,
          y - 80,
          size.width + 20,
          y + 35,
        );
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) => false;
}

class _Glyph extends StatelessWidget {
  const _Glyph({required this.index, required this.color});
  final int index;
  final Color color;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 24,
    height: 24,
    child: CustomPaint(painter: _GlyphPainter(index, color)),
  );
}

// Provisional navigation symbols; not final LuumIcons assets.
class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.index, this.color);
  final int index;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    switch (index) {
      case 0:
        path.moveTo(3, 11);
        path.lineTo(12, 3);
        path.lineTo(21, 11);
        path.moveTo(5, 10);
        path.lineTo(5, 21);
        path.lineTo(19, 21);
        path.lineTo(19, 10);
        path.moveTo(10, 21);
        path.lineTo(10, 15);
        path.lineTo(14, 15);
        path.lineTo(14, 21);
        break;
      case 1:
        path.moveTo(3, 5);
        path.lineTo(9, 3);
        path.lineTo(15, 6);
        path.lineTo(21, 4);
        path.lineTo(21, 19);
        path.lineTo(15, 21);
        path.lineTo(9, 18);
        path.lineTo(3, 20);
        path.close();
        path.moveTo(9, 3);
        path.lineTo(9, 18);
        path.moveTo(15, 6);
        path.lineTo(15, 21);
        break;
      case 2:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5, 3, 14, 18),
            const Radius.circular(2),
          ),
          p,
        );
        for (final y in [8.0, 12.0, 16.0]) {
          path.moveTo(9, y);
          path.lineTo(15, y);
        }
        break;
      case 3:
        canvas.drawCircle(const Offset(10, 10), 6, p);
        path.moveTo(14.5, 14.5);
        path.lineTo(20, 20);
        break;
      case 4:
        for (final y in [6.0, 12.0, 18.0]) {
          path.moveTo(4, y);
          path.lineTo(20, y);
        }
        canvas.drawCircle(const Offset(8, 6), 2, p);
        canvas.drawCircle(const Offset(15, 12), 2, p);
        canvas.drawCircle(const Offset(10, 18), 2, p);
        break;
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) =>
      oldDelegate.index != index || oldDelegate.color != color;
}
