import 'package:shared_preferences/shared_preferences.dart';

/// Simple, non-sensitive settings. Tokens never go here.
abstract class SettingsStorage {
  Future<String?> readThemeMode();
  Future<void> writeThemeMode(String value);
}

class SharedPrefsSettingsStorage implements SettingsStorage {
  static const _themeKey = 'theme_mode';

  @override
  Future<String?> readThemeMode() async =>
      (await SharedPreferences.getInstance()).getString(_themeKey);

  @override
  Future<void> writeThemeMode(String value) async =>
      (await SharedPreferences.getInstance()).setString(_themeKey, value);
}

class InMemorySettingsStorage implements SettingsStorage {
  String? _theme;

  @override
  Future<String?> readThemeMode() async => _theme;

  @override
  Future<void> writeThemeMode(String value) async => _theme = value;
}
