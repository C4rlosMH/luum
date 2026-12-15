import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/network/api_failure.dart';
import '../../application/session_service.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/session_store.dart';

/// Presentation state has no access to tokens or stored passwords.
final class SessionController extends ChangeNotifier {
  SessionController(this._service) {
    _message = _service.restoreNotice;
    _scheduleExpiry();
  }
  final SessionService _service;
  Timer? _expiry;
  bool _disposed = false;
  bool _busy = false;
  bool _registering = false;
  String? _message;
  String? _username;
  bool _usernameLoaded = false;

  bool get supportsUsername => _service.supportsUsername;
  bool get usernameLoaded => profile != null && _usernameLoaded;
  String? get username => usernameLoaded ? _username : null;

  void _clearUsername() {
    _username = null;
    _usernameLoaded = false;
  }

  Future<void> loadUsername() => _perform(() async {
    _clearUsername();
    _username = await _service.getUsername();
    _usernameLoaded = true;
    return null;
  });

  Future<void> saveUsername(String value) => _perform(() async {
    // On transport failure the remote write may have succeeded: require re-read.
    _clearUsername();
    _username = await _service.setUsername(value);
    _usernameLoaded = true;
    return 'Nombre de usuario guardado.';
  });

  bool get busy => _busy;
  bool get registering => _registering;
  String? get message => _message;
  UserProfile? get profile => _service.profile;
  String? get rememberedEmail => _service.rememberedEmail;

  Future<void> forgetEmail() => _perform(() async {
    await _service.forgetEmail();
    return 'Correo olvidado en este dispositivo.';
  });

  void toggleRegistration() {
    if (_busy || _disposed || profile != null) {
      return;
    }
    _registering = !_registering;
    _message = null;
    notifyListeners();
  }

  Future<void> submit(String email, String password) => _perform(() async {
    if (_registering) {
      await _service.register(email, password);
      _registering = false;
      return 'Solicitud aceptada. Intenta iniciar sesión; no confirma que se haya creado una cuenta nueva.';
    }
    _clearUsername();
    await _service.login(email, password);
    return _service.emailStorageFailed
        ? 'Sesión iniciada. No se pudo guardar el correo para el próximo acceso.'
        : null;
  });

  Future<void> refresh() => _perform(() async {
    await _service.refresh();
    return 'Perfil actualizado.';
  });

  Future<void> logout() => _perform(() async {
    try {
      _clearUsername();
      await _service.logout();
      return 'Sesión cerrada.';
    } on SessionStorageFailure {
      return 'Sesión cerrada en memoria; no se confirmó el borrado seguro. No reinicies para comprobar el cierre hasta resolverlo.';
    } on ApiFailure {
      return 'Sesión local cerrada; no se confirmó la revocación en Aura beh.';
    }
  });

  Future<void> _perform(Future<String?> Function() action) async {
    if (_busy || _disposed) {
      return;
    }
    _busy = true;
    _message = null;
    notifyListeners();
    try {
      _message = await action();
    } on SessionStorageFailure {
      _message = 'No se pudo confirmar el almacenamiento seguro de la sesión. Revisa el dispositivo y vuelve a intentarlo.';
    } on ApiFailure catch (error) {
      _message = switch (error.kind) {
        ApiFailureKind.unauthorized => 'Credenciales o sesión no válidas.',
        ApiFailureKind.invalidRequest => 'Revisa los datos. En el registro, utiliza al menos 12 caracteres de contraseña.',
        ApiFailureKind.conflict => 'Nombre de usuario no disponible.',
        ApiFailureKind.rateLimited =>
          'Demasiadas solicitudes. Intenta más tarde.',
        ApiFailureKind.connection ||
        ApiFailureKind.timeout => 'No se pudo conectar con Aura beh.',
        ApiFailureKind.security => 'No se pudo establecer una conexión segura.',
        _ => 'No se pudo completar la operación.',
      };
    } catch (_) {
      _message = 'No se pudo completar la operación.';
    } finally {
      _busy = false;
      if (!_disposed) {
        _scheduleExpiry();
        notifyListeners();
      }
    }
  }

  void _scheduleExpiry() {
    _expiry?.cancel();
    final remaining = _service.remaining;
    if (remaining != null) {
      _expiry = Timer(remaining, () {
        if (!_disposed) {
          if (profile == null) {
            _message = 'La sesión expiró.';
          } else {
            _scheduleExpiry();
          }
          notifyListeners();
        }
      });
    }
  }

  /// Re-evaluate authentication after an independent private read (e.g. 401).
  Future<T> readPrivate<T>(Future<T> Function() read) async {
    try {
      return await read();
    } finally {
      if (!_disposed) {
        _scheduleExpiry();
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _expiry?.cancel();
    _service.close();
    super.dispose();
  }
}
