import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/user_session.dart';
import '../../domain/repositories/session_store.dart';
import '../models/auth_response.dart';

/// Android encrypted storage, scoped to the exact HTTPS origin.
final class SecureSessionStore implements SessionStore, RememberedEmailStore {
  SecureSessionStore(Uri origin)
    : _key =
          'luum.session.v1.${sha256.convert(utf8.encode(origin.toString()))}' {
    if (origin.scheme != 'https' || origin.host.isEmpty) {
      throw ArgumentError('Se requiere un origen HTTPS.');
    }
  }

  final String _key;
  final _storage = const FlutterSecureStorage();
  String get _emailKey => '$_key.remembered-email.v1';

  @override
  Future<String?> readEmail() async {
    final email = await _storage.read(key: _emailKey);
    if (email == null) return null;
    if (!_validEmail(email)) throw const SessionStorageFailure();
    return email;
  }

  @override
  Future<void> writeEmail(String email) {
    if (!_validEmail(email)) throw const SessionStorageFailure();
    return _storage.write(key: _emailKey, value: email);
  }

  @override
  Future<void> clearEmail() => _storage.delete(key: _emailKey);

  static bool _validEmail(String email) =>
      email.isNotEmpty &&
      email.length <= 254 &&
      email == email.trim().toLowerCase() &&
      email.contains('@') &&
      !RegExp(r'[\s\x00-\x1f]').hasMatch(email);

  @override
  Future<UserSession?> read() async {
    final value = await _storage.read(key: _key);
    if (value == null || value == 'closed') return null;
    try {
      if (value.length > 4096) throw const FormatException();
      return AuthResponse.session(jsonDecode(value));
    } catch (_) {
      // Do not destroy an unreadable record during startup. A new confirmed
      // login may replace it; never treat it as a valid session.
      throw const SessionStorageFailure();
    }
  }

  @override
  Future<void> write(UserSession session) => _storage.write(
    key: _key,
    value: jsonEncode({
      'user': {
        'id': session.user.id,
        'email': session.user.email,
        'language': session.user.language,
      },
      'token': session.token,
      'expiresAt': session.expiresAt.toUtc().toIso8601String(),
    }),
  );

  @override
  Future<void> clear() async {
    // Replace the credential first: if deletion then fails, the stored value
    // cannot be interpreted as a session. If replacement fails, try deletion.
    try {
      await _storage.write(key: _key, value: 'closed');
    } catch (_) {
      await _storage.delete(key: _key);
      return;
    }
    await _storage.delete(key: _key);
  }
}
