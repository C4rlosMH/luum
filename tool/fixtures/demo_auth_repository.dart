import 'package:luum/core/network/api_failure.dart';
import 'package:luum/modules/users/domain/entities/user_profile.dart';
import 'package:luum/modules/users/domain/entities/user_session.dart';
import 'package:luum/modules/users/domain/repositories/auth_repository.dart';

/// Synthetic preview only. Never imported by lib/ or production entrypoint.
final class DemoAuthRepository implements AuthRepository {
  static const account = UserProfile(
    id: '00000000-0000-4000-8000-000000000001',
    email: 'demo@example.test',
    language: 'es',
  );
  static final _token = List.filled(64, 'a').join();
  bool _active = false;
  @override
  Future<void> register(
    String email,
    String password, {
    required String language,
  }) async {}
  @override
  Future<UserSession> login(String email, String password) async {
    if (email != account.email || password != 'LuumDemo2026!') {
      throw ApiFailure.fromHttpStatus(401);
    }
    _active = true;
    return UserSession(
      user: account,
      token: _token,
      expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
    );
  }

  @override
  Future<UserProfile> profile(String token) async {
    if (!_active || token != _token) {
      throw ApiFailure.fromHttpStatus(401);
    }
    return account;
  }

  @override
  Future<void> logout(String token) async {
    _active = false;
  }
}
