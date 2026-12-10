/// Public projection of the authenticated account (no credentials).
final class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.language,
  });
  final String id;
  final String email;
  final String language;
}
