import 'api_failure.dart';

/// Señal de cancelación de un solo uso, independiente del transporte.
/// Los listeners internos deben ser síncronos y no lanzar excepciones.
final class BinaryCancellation {
  bool _cancelled = false;
  final Set<void Function()> _listeners = {};

  bool get isCancelled => _cancelled;

  void throwIfCancelled() {
    if (_cancelled) throw const ApiFailure.cancelled();
  }

  /// Devuelve una función para desvincular el listener al terminar.
  void Function() listen(void Function() listener) {
    if (_cancelled) {
      listener();
      return () {};
    }
    _listeners.add(listener);
    return () {
      _listeners.remove(listener);
    };
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final listeners = _listeners.toList();
    _listeners.clear();
    for (final listener in listeners) {
      listener();
    }
  }
}
