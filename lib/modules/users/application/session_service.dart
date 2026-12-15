import 'dart:async';

import '../../../core/network/api_failure.dart';
import '../domain/entities/user_profile.dart';
import '../domain/entities/user_session.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/session_store.dart';
import '../domain/repositories/username_repository.dart';

/// Optional encrypted session storage; no password, token in UI or public catalog.
/// Network verification remains explicit. Local restoration does not extend expiry.
final class SessionService {
  SessionService(this._repository, {DateTime Function()? now, this._store})
    : _now = now ?? DateTime.now;
  final AuthRepository _repository;
  final SessionStore? _store;
  final DateTime Function() _now;
  UserSession? _session;
  bool _busy = false;
  bool _closed = false;
  bool _restored = false;
  String? _rememberedEmail;
  String? _restoreNotice;
  bool _emailStorageFailed = false;

  String? get rememberedEmail => _rememberedEmail;
  String? get restoreNotice => _restoreNotice;
  bool get emailStorageFailed => _emailStorageFailed;

  RememberedEmailStore? get _emailStore {
    final Object? store = _store;
    return store is RememberedEmailStore ? store : null;
  }

  Future<void> _rememberEmail(String email) async {
    _rememberedEmail = email;
    final store = _emailStore;
    if (store == null) return;
    try {
      await store.writeEmail(email);
      _emailStorageFailed = false;
    } catch (_) {
      // Failure to remember an identifier does not invalidate a valid session.
      _emailStorageFailed = true;
    }
  }

  Future<void> forgetEmail() => _run(() async {
    if (_valid != null) throw StateError('Cierra la sesión primero.');
    final store = _emailStore;
    try {
      if (store != null) await store.clearEmail();
    } catch (_) {
      throw const SessionStorageFailure();
    }
    _rememberedEmail = null;
    _emailStorageFailed = false;
  });
  Future<void> _storageTail = Future<void>.value();

  Future<void> _storageWrite(Future<void> Function(SessionStore) action) {
    final store = _store;
    if (store == null) return Future<void>.value();
    final next = _storageTail.then((_) async {
      try {
        await action(store);
      } catch (_) {
        throw const SessionStorageFailure();
      }
    });
    // Serialize deletion with subsequent logins even if storage fails.
    _storageTail = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  Future<void> _clearStored() => _storageWrite((store) => store.clear());

  Future<void> _discard() {
    _session = null;
    return _clearStored();
  }

  /// Only called at composition time. No HTTP request or password persistence.
  Future<void> restore() => _run(() async {
    if (_restored) return;
    _restored = true;
    final store = _store;
    if (store == null || _valid != null) return;
    await _storageTail;
    final emailStore = _emailStore;
    if (emailStore != null) {
      try {
        _rememberedEmail = await emailStore.readEmail();
      } catch (_) {
        _emailStorageFailed = true;
      }
    }
    final UserSession? saved;
    try {
      saved = await store.read();
    } catch (_) {
      _restoreNotice = 'No se pudo leer la sesión guardada. Inicia sesión con tu cuenta existente.';
      throw const SessionStorageFailure();
    }
    if (_closed) return;
    if (saved == null) {
      _restoreNotice = 'No hay una sesión guardada. Si ya tienes cuenta, inicia sesión con ella.';
      return;
    }
    // Migrate the identifier from legacy session records, even if expired.
    await _rememberEmail(saved.user.email);
    if (_closed) return;
    if (!saved.expiresAt.isAfter(_now())) {
      _restoreNotice =
          'La sesión expiró. Inicia sesión con tu cuenta existente.';
      await _clearStored();
      return;
    }
    _session = saved;
  });

  UserSession? get _valid {
    final session = _session;
    if (session != null && !session.expiresAt.isAfter(_now())) {
      unawaited(_discard().catchError((Object _) {}));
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
    try {
      await _storageWrite((store) => store.write(session));
    } on SessionStorageFailure {
      try {
        await _clearStored();
      } catch (_) {
        // A partially written credential must not be considered confirmed.
      }
      try {
        await _repository.logout(session.token);
      } catch (_) {
        // The failed login is not exposed as an active session.
      }
      rethrow;
    }
    if (_closed) throw const ApiFailure.cancelled();
    if (!session.expiresAt.isAfter(_now())) {
      await _clearStored();
      throw const ApiFailure.invalidResponse();
    }
    _session = session;
    await _rememberEmail(session.user.email);
  });

  UsernameRepository? get _usernameRepository {
    final Object repository = _repository;
    return repository is UsernameRepository ? repository : null;
  }

  bool get supportsUsername => _usernameRepository != null;

  Future<String?> getUsername() => _run(() async {
    final repository = _usernameRepository;
    if (repository == null) throw StateError('Username no disponible.');
    return readAccount((session) => repository.getUsername(session.token));
  });

  Future<String> setUsername(String username) => _run(() async {
    final repository = _usernameRepository;
    if (repository == null) throw StateError('Username no disponible.');
    return readAccount(
      (session) => repository.setUsername(session.token, username),
    );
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
        await _discard();
        throw const ApiFailure.invalidResponse();
      }
      _session = UserSession(
        user: user,
        token: session.token,
        expiresAt: session.expiresAt,
      );
    } on ApiFailure catch (error) {
      if (error.kind == ApiFailureKind.unauthorized) {
        await _discard();
      }
      rethrow;
    }
  });

  /// Local logout is immediate. A transport error means remote revocation is unconfirmed.
  Future<void> logout() => _run(() async {
    final session = _valid;
    var clearFailed = false;
    try {
      await _discard();
    } on SessionStorageFailure {
      clearFailed = true;
    }
    try {
      if (session != null) await _repository.logout(session.token);
    } catch (_) {
      if (clearFailed) throw const SessionStorageFailure();
      rethrow;
    }
    if (clearFailed) throw const SessionStorageFailure();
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
          _valid?.token == session.token) {
        await _discard();
      }
      rethrow;
    }
  }

  void close() {
    _closed = true;
    _session = null;
  }
}
