import '../../../../core/network/private_json_api_client.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/user_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_response.dart';

final class RemoteAuthRepository implements AuthRepository {
  const RemoteAuthRepository(this._api);
  final PrivateJsonApiClient _api;
  static const _prefix = '/api/v1/auth';

  @override
  Future<void> register(
    String email,
    String password, {
    required String language,
  }) async {
    AuthResponse.accepted(
      await _api.requestPrivateJson(
        '$_prefix/register',
        method: PrivateJsonMethod.post,
        expectedStatus: 202,
        body: {'email': email, 'password': password, 'language': language},
      ),
    );
  }

  @override
  Future<UserSession> login(String email, String password) async =>
      AuthResponse.session(
        await _api.requestPrivateJson(
          '$_prefix/login',
          method: PrivateJsonMethod.post,
          expectedStatus: 200,
          body: {'email': email, 'password': password},
        ),
      );

  @override
  Future<UserProfile> profile(String token) async => AuthResponse.profile(
    await _api.requestPrivateJson(
      '$_prefix/me',
      method: PrivateJsonMethod.get,
      expectedStatus: 200,
      bearer: token,
    ),
  );

  @override
  Future<void> logout(String token) async {
    await _api.requestPrivateJson(
      '$_prefix/logout',
      method: PrivateJsonMethod.post,
      expectedStatus: 204,
      bearer: token,
      body: const {},
    );
  }
}
