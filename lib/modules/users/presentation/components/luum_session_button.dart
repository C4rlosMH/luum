import '../../../../core/design/components/luum_button.dart';

// Compatibility wrapper; the shared implementation lives in core.
class LuumSessionButton extends LuumButton {
  const LuumSessionButton(
    super.label, {
    super.key,
    required super.onPressed,
    super.enabled,
    super.primary,
  });
}
