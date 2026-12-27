import 'package:portfolio/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thin typed wrapper around [SharedPreferences] for portfolio preferences.
class LocalStorage {
  const LocalStorage(this._preferences);

  final SharedPreferences _preferences;

  bool isDarkMode() => _preferences.getBool(StorageKeys.isDarkMode) ?? true;

  Future<bool> setDarkMode(bool isDark) {
    return _preferences.setBool(StorageKeys.isDarkMode, isDark);
  }
}
