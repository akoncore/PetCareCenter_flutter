import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists auth tokens.
///
/// The PetCare backend uses DRF TokenAuthentication: a single opaque token and
/// no refresh token. The refresh slot is kept so a future JWT backend can reuse
/// the same contract.
abstract class TokenStorage {
  Future<String?> readAccessToken();
  Future<String?> readRefreshToken();
  Future<void> saveTokens({required String accessToken, String? refreshToken});

  /// Last known profile JSON, so a stored session can be restored offline.
  Future<void> saveProfile(String json);
  Future<String?> readProfile();

  Future<void> clear();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _profileKey = 'profile';

  final FlutterSecureStorage _storage;
  String? _cachedAccess;
  bool _loaded = false;

  @override
  Future<String?> readAccessToken() async {
    if (_loaded) return _cachedAccess;
    _cachedAccess = await _storage.read(key: _accessKey);
    _loaded = true;
    return _cachedAccess;
  }

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  @override
  Future<void> saveTokens({required String accessToken, String? refreshToken}) async {
    await _storage.write(key: _accessKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshKey, value: refreshToken);
    } else {
      await _storage.delete(key: _refreshKey);
    }
    _cachedAccess = accessToken;
    _loaded = true;
  }

  @override
  Future<void> saveProfile(String json) => _storage.write(key: _profileKey, value: json);

  @override
  Future<String?> readProfile() => _storage.read(key: _profileKey);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _profileKey);
    _cachedAccess = null;
    _loaded = true;
  }
}

/// Used by tests (and available for fakes): same behaviour, no platform channel.
class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage({String? accessToken}) : _access = accessToken;

  String? _access;
  String? _refresh;
  String? _profile;

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> saveTokens({required String accessToken, String? refreshToken}) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<void> saveProfile(String json) async => _profile = json;

  @override
  Future<String?> readProfile() async => _profile;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
    _profile = null;
  }
}
