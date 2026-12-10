import '../../../../core/network/api_failure.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/user_session.dart';

abstract final class AuthResponse {
  static Map<String, Object?> _object(Object? value, Set<String> keys) {
    if (value is! Map<String, Object?> ||
        value.length != keys.length ||
        !value.keys.every(keys.contains)) {
      throw const ApiFailure.invalidResponse();
    }
    return value;
  }

  static bool _matches(String value, String pattern) {
    final match = RegExp(pattern).matchAsPrefix(value);
    return match != null && match.end == value.length;
  }

  static UserProfile profile(Object? value) {
    final data = _object(value, {'id', 'email', 'language'});
    final id = data['id'];
    final email = data['email'];
    final language = data['language'];
    if (id is! String ||
        !_matches(
          id,
          r'[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}',
        ) ||
        email is! String ||
        email.isEmpty ||
        email.length > 254 ||
        !email.contains('@') ||
        email != email.trim().toLowerCase() ||
        RegExp(r'[\s\x00-\x1f]').hasMatch(email) ||
        language is! String ||
        !_matches(language, r'[a-z]{2}')) {
      throw const ApiFailure.invalidResponse();
    }
    return UserProfile(id: id, email: email, language: language);
  }

  static UserSession session(Object? value) {
    final data = _object(value, {'user', 'token', 'expiresAt'});
    final token = data['token'];
    final expiry = data['expiresAt'];
    if (token is! String ||
        !_matches(token, r'[a-f0-9]{64}') ||
        expiry is! String ||
        !_matches(expiry, r'\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z')) {
      throw const ApiFailure.invalidResponse();
    }
    final parsed = DateTime.tryParse(expiry);
    if (parsed == null || !parsed.isUtc || parsed.toIso8601String() != expiry) {
      throw const ApiFailure.invalidResponse();
    }
    return UserSession(
      user: profile(data['user']),
      token: token,
      expiresAt: parsed,
    );
  }

  static void accepted(Object? value) {
    if (_object(value, {'status'})['status'] != 'accepted') {
      throw const ApiFailure.invalidResponse();
    }
  }
}
