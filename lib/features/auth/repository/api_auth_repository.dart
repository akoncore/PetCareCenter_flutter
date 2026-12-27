import 'dart:convert';

import '../../../core/api/api_client.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../model/user.dart';
import 'auth_repository.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api, this._tokens);

  final ApiClient _api;
  final TokenStorage _tokens;

  @override
  Future<User> login({required String email, required String password}) async {
    final json = await _api.post('/auth/login/',
        data: {'email': email.trim().toLowerCase(), 'password': password}, auth: false);
    final map = json as Map<String, dynamic>;
    await _tokens.saveTokens(accessToken: map['token'] as String);
    final user = User.fromJson(map['user'] as Map<String, dynamic>);
    await _tokens.saveProfile(jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String role = 'owner',
    String? code,
  }) async {
    final response = await _api.post('/auth/register/',
        data: {
          'email': email.trim().toLowerCase(),
          'password': password,
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          if (role != 'owner') 'team_role': role == 'driver' ? 'clinic_transport' : 'clinic_staff',
          if (code != null) 'code': code,
        },
        auth: false);
    if (response is Map && response['code_required'] == true) {
      throw ApiException('Enter the six-digit code sent to your email.', code: 'code_required');
    }
    return login(email: email, password: password);
  }

  @override
  Future<User?> restoreSession() async {
    final token = await _tokens.readAccessToken();
    if (token == null || token.isEmpty) return null;
    try {
      final json = await _api.get('/auth/me/');
      final user = User.fromJson(json as Map<String, dynamic>);
      await _tokens.saveProfile(jsonEncode(user.toJson()));
      return user;
    } on ApiException catch (e) {
      if (e.isUnauthorized) return null; // token already cleared by the interceptor
      if (e.isNetwork) {
        // Offline start: keep the session with the last known profile.
        final cached = await _tokens.readProfile();
        if (cached != null) return User.fromJson(jsonDecode(cached) as Map<String, dynamic>);
      }
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _api.post('/auth/logout/');
    } on ApiException {
      // Signing out must work offline too; the local token is what matters.
    } finally {
      await _tokens.clear();
    }
  }
}
