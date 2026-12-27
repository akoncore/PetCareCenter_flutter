import '../../../core/exceptions/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../model/user.dart';
import 'auth_repository.dart';

/// Deterministic, offline auth. Demo login: demo@petcare.test / password123
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._tokens, {this.latency = Duration.zero});

  static const demoEmail = 'demo@petcare.test';
  static const demoPassword = 'password123';

  final TokenStorage _tokens;
  final Duration latency;

  final Map<String, ({String password, User user})> _accounts = {
    for (final role in ['staff', 'driver'])
      '$role@petcare.test': (
        password: demoPassword,
        user: User(
          id: role == 'staff' ? 2 : 3,
          email: '$role@petcare.test',
          firstName: 'Demo',
          lastName: role,
          role: role,
        ),
      ),
    demoEmail: (
      password: demoPassword,
      user: const User(id: 1, email: demoEmail, firstName: 'Demo', lastName: 'Owner'),
    ),
  };

  Future<void> _wait() => Future<void>.delayed(latency);

  @override
  Future<User> login({required String email, required String password}) async {
    await _wait();
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw ApiException(
        'Invalid login credentials.',
        kind: ApiErrorKind.validation,
        statusCode: 400,
        code: 'validation_error',
      );
    }
    await _tokens.saveTokens(accessToken: 'fake-token-${account.user.id}');
    return account.user;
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
    await _wait();
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw ApiException(
        'An account with this email already exists.',
        kind: ApiErrorKind.conflict,
        statusCode: 409,
        code: 'email_exists',
        fieldErrors: {
          'email': ['An account with this email already exists.'],
        },
      );
    }
    final user = User(
      id: _accounts.length + 1,
      email: key,
      firstName: firstName,
      lastName: lastName,
      role: role,
    );
    _accounts[key] = (password: password, user: user);
    return login(email: key, password: password);
  }

  @override
  Future<User?> restoreSession() async {
    final token = await _tokens.readAccessToken();
    if (token == null || !token.startsWith('fake-token-')) return null;
    final id = int.tryParse(token.substring('fake-token-'.length));
    for (final account in _accounts.values) {
      if (account.user.id == id) return account.user;
    }
    return null;
  }

  @override
  Future<void> logout() => _tokens.clear();
}
