import 'package:flutter/widgets.dart';

class LuumSectionHeading extends StatelessWidget {
  const LuumSectionHeading(this.value, {super.key, this.size = 25});
  final String value;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    value,
    style: TextStyle(fontSize: size, height: 1.12, fontWeight: FontWeight.w700),
  );
}
