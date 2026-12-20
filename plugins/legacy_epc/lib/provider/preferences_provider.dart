import 'package:gasione_core_starter/gasione_core_starter.dart';

class PreferencesProvider {
  static SecurePreferences? _preferences;

  /// The host and EPC providers share one hydrated secure preference cache.
  static void bind(SecurePreferences preferences) {
    _preferences = preferences;
  }

  static Future<SecurePreferences> get instance async =>
      _preferences ?? (throw StateError('Legacy preferences are not initialized.'));

  Future<bool> setSharedPref(String key, String value) async {
    return (await instance).setString(key, value);
  }

  Future<bool> setSharedPrefInt(String key, int value) async {
    return (await instance).setInt(key, value);
  }

  Future<String?> getSharedPref(String key) async {
    return (await instance).getString(key);
  }

  Future<int?> getSharedPrefInt(String key) async {
    return (await instance).getInt(key);
  }

  Future<bool> removeSharedPref(String key) async {
    return (await instance).remove(key);
  }
}
