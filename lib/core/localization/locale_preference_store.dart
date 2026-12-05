import 'package:shared_preferences/shared_preferences.dart';

/// Persists the chosen language code. Reads are synchronous so the saved
/// language can be applied before the first frame.
abstract interface class LocalePreferenceStore {
  String? read();

  Future<bool> write(String languageCode);
}

class SharedPreferencesLocaleStore implements LocalePreferenceStore {
  const SharedPreferencesLocaleStore(this._preferences);

  static const storageKey = 'app_language';

  final SharedPreferences _preferences;

  @override
  String? read() => _preferences.getString(storageKey);

  @override
  Future<bool> write(String languageCode) =>
      _preferences.setString(storageKey, languageCode);
}
