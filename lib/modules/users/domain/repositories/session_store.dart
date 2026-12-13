import '../entities/user_session.dart';

/// Private credential storage. Never use a catalog or a plaintext file.
abstract interface class SessionStore {
  Future<UserSession?> read();
  Future<void> write(UserSession session);
  Future<void> clear();
}

/// Last confirmed email, independent of the authentication credential.
/// Never authorizes private access. Can be forgotten independently.
abstract interface class RememberedEmailStore {
  Future<String?> readEmail();
  Future<void> writeEmail(String email);
  Future<void> clearEmail();
}

/// No platform details or credential values are included in this error.
final class SessionStorageFailure implements Exception {
  const SessionStorageFailure();
}
