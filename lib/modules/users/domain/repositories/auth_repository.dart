import '../entities/user_profile.dart';
import '../entities/user_session.dart';

abstract interface class AuthRepository {
  Future<void> register(
    String email,
    String password, {
    required String language,
  });
  Future<UserSession> login(String email, String password);
  Future<UserProfile> profile(String token);
  Future<void> logout(String token);
}
