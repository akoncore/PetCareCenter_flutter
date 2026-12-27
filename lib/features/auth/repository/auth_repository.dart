import '../model/user.dart';

abstract class AuthRepository {
  /// Logs in and stores the token securely.
  Future<User> login({required String email, required String password});

  /// Creates the account, then logs in.
  Future<User> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String role = 'owner',
    String? code,
  });

  /// Returns the current user when a stored token is still valid, otherwise null.
  Future<User?> restoreSession();

  /// Revokes the token on the server (best effort) and wipes it locally.
  Future<void> logout();
}
