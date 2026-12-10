import '../../../core/network/api_failure.dart';
import '../domain/entities/user_profile.dart';
import '../domain/entities/user_session.dart';
import '../domain/repositories/auth_repository.dart';

/// Volatile session only. No token/password in UI, disk, logs or public catalog.
/// One operation at a time; caller owns lifetime. Not a persistent session store.
final class SessionService {
  SessionService(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final AuthRepository _repository;
  final DateTime Function() _now;
  UserSession? _session;
  bool _busy = false;
  bool _closed = false;

  UserSession? get _valid {
    final session = _session;
    if (session != null && !session.expiresAt.isAfter(_now())) {
      _session = null;
    }
    return _session;
  }

  UserProfile? get profile => _valid?.user;
  Duration? get remaining => _valid?.expiresAt.difference(_now());

  Future<T> _run<T>(Future<T> Function() operation) async {
    if (_busy || _closed) {
      throw StateError('Operación de sesión no disponible.');
    }
    _busy = true;
    try {
      return await operation();
    } finally {
      _busy = false;
    }
  }

  void _validate(String email, String password) {
    // Server owns canonical email and registration validation. No password normalization.
    if (email.trim().isEmpty ||
        email.length > 512 ||
        password.isEmpty ||
        password.length > 128) {
      throw ApiFailure.fromHttpStatus(400);
    }
  }

  Future<void> register(
    String email,
    String password, {
    String language = 'es',
  }) => _run(() async {
    if (_valid != null) {
      throw StateError('Cierra la sesión primero.');
    }
    _validate(email, password);
    if (password.runes.length < 12 ||
        language.length != 2 ||
        !RegExp(r'^[a-z]{2}$').hasMatch(language)) {
      throw ApiFailure.fromHttpStatus(400);
    }
    await _repository.register(email, password, language: language);
  });

  Future<void> login(String email, String password) => _run(() async {
    if (_valid != null) {
      throw StateError('Cierra la sesión primero.');
    }
    _validate(email, password);
    final session = await _repository.login(email, password);
    if (_closed) {
      throw const ApiFailure.cancelled();
    }
    if (!session.expiresAt.isAfter(_now())) {
      throw const ApiFailure.invalidResponse();
    }
    _session = session;
  });

  Future<void> refresh() => _run(() async {
    final session = _valid;
    if (session == null) {
      throw ApiFailure.fromHttpStatus(401);
    }
    try {
      final user = await _repository.profile(session.token);
      if (_closed || _valid == null) {
        throw const ApiFailure.cancelled();
      }
      if (user.id != session.user.id) {
        _session = null;
        throw const ApiFailure.invalidResponse();
      }
      _session = UserSession(
        user: user,
        token: session.token,
        expiresAt: session.expiresAt,
      );
    } on ApiFailure catch (error) {
      if (error.kind == ApiFailureKind.unauthorized) {
        _session = null;
      }
      rethrow;
    }
  });

  /// Local logout is immediate. A transport error means remote revocation is unconfirmed.
  Future<void> logout() => _run(() async {
    final session = _valid;
    _session = null;
    if (session != null) {
      await _repository.logout(session.token);
    }
  });

  /// Application/data only: a read is tied to the exact session captured.
  /// Logout is never blocked by this read. A stale response cannot be returned.
  Future<T> readAccount<T>(Future<T> Function(UserSession session) read) async {
    final session = _valid;
    if (session == null || _closed) {
      throw ApiFailure.fromHttpStatus(401);
    }
    try {
      final result = await read(session);
      if (_closed || !identical(_valid, session)) {
        throw const ApiFailure.cancelled();
      }
      return result;
    } on ApiFailure catch (error) {
      if (error.kind == ApiFailureKind.unauthorized &&
          identical(_valid, session)) {
        _session = null;
      }
      rethrow;
    }
  }

  void close() {
    _closed = true;
    _session = null;
  }
}
