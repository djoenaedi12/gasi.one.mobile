abstract interface class PreferencesStorage {
  Future<String?> readString(String key);

  Future<void> writeString(String key, String value);
}
