import 'package:rafiq/core/helper/cache_helper.dart';

/// Reads and writes the device preferences (language and theme).
/// The keys are the same ones the old AppController used, so saved values survive.
class SettingsLocalDataSource {
  static const _languageKey = 'language';
  static const _darkModeKey = 'darkMode';

  String? readLanguage() {
    final value = CacheHelper.getData(key: _languageKey);
    return value is String ? value : null;
  }

  bool? readDarkMode() {
    final value = CacheHelper.getData(key: _darkModeKey);
    return value is bool ? value : null;
  }

  Future<void> saveLanguage(String languageCode) async {
    await CacheHelper.saveData(key: _languageKey, value: languageCode);
  }

  Future<void> saveDarkMode(bool isDarkMode) async {
    await CacheHelper.saveData(key: _darkModeKey, value: isDarkMode);
  }
}
