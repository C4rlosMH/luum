/// Optional authenticated capability; the legacy session/profile contract stays intact.
abstract interface class UsernameRepository {
  Future<String?> getUsername(String token);
  Future<String> setUsername(String token, String username);
}
