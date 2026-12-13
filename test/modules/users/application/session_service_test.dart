import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/users/application/session_service.dart';
import 'package:luum/modules/users/domain/entities/user_profile.dart';
import 'package:luum/modules/users/domain/entities/user_session.dart';
import 'package:luum/modules/users/domain/repositories/auth_repository.dart';
import 'package:luum/modules/users/domain/repositories/session_store.dart';

const _user = UserProfile(
  id: 'id1',
  email: 'demo@example.test',
  language: 'es',
);
final _token = List.filled(64, 'a').join();
final _now = DateTime.utc(2026, 12, 10);

final class _Repository implements AuthRepository {
  int registered = 0;
  int logins = 0;
  int logouts = 0;
  UserProfile current = _user;
  ApiFailure? profileFailure;
  ApiFailure? logoutFailure;
  Completer<UserSession>? pending;
  UserSession session = UserSession(
    user: _user,
    token: _token,
    expiresAt: _now.add(const Duration(days: 7)),
  );
  @override
  Future<void> register(
    String email,
    String password, {
    required String language,
  }) async {
    registered++;
  }

  @override
  Future<UserSession> login(String email, String password) async {
    logins++;
    return pending == null ? session : await pending!.future;
  }

  @override
  Future<UserProfile> profile(String token) async {
    expect(token, _token);
    final failure = profileFailure;
    if (failure != null) {
      throw failure;
    }
    return current;
  }

  @override
  Future<void> logout(String token) async {
    expect(token, _token);
    logouts++;
    final failure = logoutFailure;
    if (failure != null) {
      throw failure;
    }
  }
}

final class _Store implements SessionStore, RememberedEmailStore {
  String? email;
  bool failEmailWrite = false;

  @override
  Future<String?> readEmail() async => email;

  @override
  Future<void> writeEmail(String value) async {
    if (failEmailWrite) throw StateError('storage');
    email = value;
  }

  @override
  Future<void> clearEmail() async { email = null; }

  UserSession? saved;
  bool failWrite = false;
  int clears = 0;

  @override
  Future<UserSession?> read() async => saved;

  @override
  Future<void> write(UserSession session) async {
    if (failWrite) throw StateError('storage');
    saved = session;
  }

  @override
  Future<void> clear() async {
    clears++;
    saved = null;
  }
}

void main() {
  late DateTime now;
  late _Repository repository;
  late SessionService service;
  setUp(() {
    now = _now;
    repository = _Repository();
    service = SessionService(repository, now: () => now);
  });
  tearDown(() => service.close());
  Future<void> login() => service.login(_user.email, 'demo-password');

  test(
    'registro no crea sesión y contraseña corta no llega al servidor',
    () async {
      await expectLater(
        service.register(_user.email, 'short'),
        throwsA(isA<ApiFailure>()),
      );
      expect(repository.registered, 0);
      await service.register(_user.email, 'demo-password');
      expect(repository.registered, 1);
      expect(service.profile, isNull);
    },
  );
  test('login y expiración sin persistencia', () async {
    await login();
    expect(service.profile, _user);
    expect(service.remaining, const Duration(days: 7));
    now = now.add(const Duration(days: 7));
    expect(service.profile, isNull);
    expect(service.remaining, isNull);
  });
  test('rechaza sesión ya expirada', () async {
    now = now.add(const Duration(days: 8));
    await expectLater(login(), throwsA(isA<ApiFailure>()));
    expect(service.profile, isNull);
  });
  test(
    'refresh 401 descarta sesión; error de conexión no la sustituye',
    () async {
      await login();
      repository.profileFailure = const ApiFailure.connection();
      await expectLater(service.refresh(), throwsA(isA<ApiFailure>()));
      expect(service.profile, _user);
      repository.profileFailure = ApiFailure.fromHttpStatus(401);
      await expectLater(service.refresh(), throwsA(isA<ApiFailure>()));
      expect(service.profile, isNull);
    },
  );
  test('refresh de otra cuenta descarta sesión', () async {
    await login();
    repository.current = const UserProfile(
      id: 'id2',
      email: 'other@example.test',
      language: 'es',
    );
    await expectLater(service.refresh(), throwsA(isA<ApiFailure>()));
    expect(service.profile, isNull);
  });
  test('logout descarta local incluso si falla revocación', () async {
    await login();
    repository.logoutFailure = const ApiFailure.connection();
    final closing = service.logout();
    expect(service.profile, isNull);
    await expectLater(closing, throwsA(isA<ApiFailure>()));
    expect(repository.logouts, 1);
  });
  test('restaura localmente sin login y conserva el vencimiento', () async {
    final store = _Store();
    final first = SessionService(repository, now: () => now, store: store);
    await first.login(_user.email, 'demo-password');
    first.close();
    final second = SessionService(repository, now: () => now, store: store);
    await second.restore();
    expect(second.profile, _user);
    expect(second.remaining, const Duration(days: 7));
    expect(repository.logins, 1);
    second.close();
  });
  test('una sesión vencida no se restaura', () async {
    final store = _Store()..saved = repository.session;
    now = now.add(const Duration(days: 8));
    final reopened = SessionService(repository, now: () => now, store: store);
    await reopened.restore();
    expect(reopened.profile, isNull);
    expect(store.saved, isNull);
    reopened.close();
  });
  test('logout offline borra credencial persistida', () async {
    final store = _Store()..saved = repository.session;
    final reopened = SessionService(repository, now: () => now, store: store);
    await reopened.restore();
    repository.logoutFailure = const ApiFailure.connection();
    await expectLater(reopened.logout(), throwsA(isA<ApiFailure>()));
    expect(reopened.profile, isNull);
    expect(store.saved, isNull);
    reopened.close();
  });
  test('401 remoto elimina la sesión persistida', () async {
    final store = _Store()..saved = repository.session;
    final reopened = SessionService(repository, now: () => now, store: store);
    await reopened.restore();
    repository.profileFailure = ApiFailure.fromHttpStatus(401);
    await expectLater(reopened.refresh(), throwsA(isA<ApiFailure>()));
    expect(reopened.profile, isNull);
    expect(store.saved, isNull);
    reopened.close();
  });
  test('fallo de escritura no inicia sesión y pide revocación', () async {
    final store = _Store()..failWrite = true;
    final first = SessionService(repository, now: () => now, store: store);
    await expectLater(first.login(_user.email, 'demo-password'),
        throwsA(isA<SessionStorageFailure>()));
    expect(first.profile, isNull);
    expect(repository.logouts, 1);
    first.close();
  });
  test('correo persiste después de logout y puede olvidarse', () async {
    final store = _Store();
    final first = SessionService(repository, now: () => now, store: store);
    await first.login(_user.email, 'demo-password');
    await first.logout();
    first.close();
    final second = SessionService(repository, now: () => now, store: store);
    await second.restore();
    expect(second.profile, isNull);
    expect(second.rememberedEmail, _user.email);
    await second.forgetEmail();
    expect(second.rememberedEmail, isNull);
    expect(store.email, isNull);
    second.close();
  });
  test('migra correo de una sesión antigua aunque haya vencido', () async {
    final store = _Store()..saved = repository.session;
    now = now.add(const Duration(days: 8));
    final reopened = SessionService(repository, now: () => now, store: store);
    await reopened.restore();
    expect(reopened.profile, isNull);
    expect(reopened.rememberedEmail, _user.email);
    expect(store.email, _user.email);
    expect(store.saved, isNull);
    expect(reopened.restoreNotice, isNotNull);
    reopened.close();
  });
  test('fallo de recordar correo no invalida sesión confirmada', () async {
    final store = _Store()..failEmailWrite = true;
    final first = SessionService(repository, now: () => now, store: store);
    await first.login(_user.email, 'demo-password');
    expect(first.profile, _user);
    expect(first.emailStorageFailed, isTrue);
    expect(store.saved, isNotNull);
    first.close();
  });
  test('exclusión y cierre impiden resucitar sesión pendiente', () async {
    repository.pending = Completer<UserSession>();
    final opening = login();
    final expectation = expectLater(opening, throwsA(isA<ApiFailure>()));
    await expectLater(login(), throwsStateError);
    expect(repository.logins, 1);
    service.close();
    repository.pending!.complete(repository.session);
    await expectation;
    expect(service.profile, isNull);
  });
}
