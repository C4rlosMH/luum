import 'user_profile.dart';

/// Used only by data/application, never as a presentation model.
final class UserSession {
  const UserSession({
    required this.user,
    required this.token,
    required this.expiresAt,
  });
  final UserProfile user;
  final String token;
  final DateTime expiresAt;
}
