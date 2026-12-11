import 'package:flutter/material.dart';

import '../storage/settings_storage.dart';

/// Dark-mode setting, persisted with SharedPreferences.
class ThemeController extends ChangeNotifier {
  ThemeController(this._storage);

  final SettingsStorage _storage;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  Future<void> load() async {
    final stored = await _storage.readThemeMode();
    _mode = ThemeMode.values.firstWhere((m) => m.name == stored, orElse: () => ThemeMode.system);
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _storage.writeThemeMode(mode.name);
  }
}
