import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'preferences_storage.dart';

/// A typed cache of installed application preferences, backed by Secure Storage.
/// Open once during startup and share the instance with auth and legacy pages.
class SecurePreferences implements PreferencesStorage {
  SecurePreferences._(this._storage, this._values);

  static const _prefix = 'gasi.preferences.value.';
  static const _migrationKey = 'gasi.preferences.migration';
  static const _legacyMigrationKey = 'migrated_to_secure_storage';

  final FlutterSecureStorage _storage;
  final Map<String, Object> _values;
  Future<void> _pending = Future.value();

  static Future<SecurePreferences> open({
    FlutterSecureStorage storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
    ),
  }) async {
    var stored = await storage.readAll();
    if (stored[_migrationKey] != 'complete') {
      await _migrate(storage, stored);
      stored = await storage.readAll();
    }
    return SecurePreferences._(storage, {
      for (final entry in stored.entries)
        if (entry.key.startsWith(_prefix))
          entry.key.substring(_prefix.length): _decode(entry.value),
    });
  }

  static Future<void> _migrate(
    FlutterSecureStorage storage,
    Map<String, String> stored,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final marker = stored[_migrationKey];
    late final List<String> legacySecureKeys;
    if (marker == null) {
      // Latest EPC installations may already have string-encoded secure values.
      // Prefer the current installed session if both storage backends exist.
      final legacy =
          stored[_legacyMigrationKey] == 'true' &&
              !preferences.containsKey('isClient') &&
              !preferences.containsKey('isLogin')
          ? _legacySecureValues(stored)
          : <String, Object>{};
      legacySecureKeys = legacy.keys.toList();
      final values = <String, Object>{
        ...legacy,
        for (final key in preferences.getKeys()) key: preferences.get(key)!,
      };
      // Discard staged keys from a previous uncommitted attempt if the old
      // preference was removed before this retry.
      for (final key in stored.keys.toList()) {
        if (key.startsWith(_prefix) &&
            !values.containsKey(key.substring(_prefix.length))) {
          await storage.delete(key: key);
        }
      }
      for (final entry in values.entries) {
        await storage.write(
          key: '$_prefix${entry.key}',
          value: jsonEncode(entry.value),
        );
      }
      final copied = await storage.readAll();
      for (final entry in values.entries) {
        if (copied['$_prefix${entry.key}'] != jsonEncode(entry.value)) {
          throw StateError('Could not verify migrated preferences.');
        }
      }
      // Commit before removing the source. A retry after interruption only
      // finishes cleanup, so old session data cannot overwrite new values.
      await storage.write(
        key: _migrationKey,
        value: jsonEncode(legacySecureKeys),
      );
    } else {
      legacySecureKeys = List<String>.from(jsonDecode(marker) as List);
    }
    if (!await preferences.clear()) {
      throw StateError('Could not clear migrated preferences.');
    }
    for (final key in legacySecureKeys) {
      await storage.delete(key: key);
    }
    await storage.delete(key: _legacyMigrationKey);
    await storage.write(key: _migrationKey, value: 'complete');
  }

  static Map<String, Object> _legacySecureValues(Map<String, String> stored) {
    final values = <String, Object>{};
    final companies = <String>{
      '',
      ?stored['code'],
      for (final key in stored.keys)
        if (key.endsWith('isClient'))
          key.substring(0, key.length - 'isClient'.length),
    };
    final accounts = stored['accounts'];
    if (accounts != null && accounts.isNotEmpty) {
      for (final account in List<String>.from(jsonDecode(accounts) as List)) {
        companies.add(account.split(';').first);
      }
    }
    final integerKeys = {
      'sidebar_elevation',
      'mandatoryPhotoConsent',
      for (final company in companies) ...['${company}id', '${company}version'],
    };
    for (final entry in stored.entries) {
      final key = entry.key;
      final value = entry.value;
      if (key.startsWith('gasi.preferences.') ||
          key == _legacyMigrationKey ||
          key.startsWith('auth.pin.') ||
          key == 'auth.access_token' ||
          key == 'auth.refresh_token') {
        continue;
      }
      if (integerKeys.contains(key)) {
        values[key] = int.tryParse(value) ?? 0;
      } else if ([
            'navbar_border',
            'dark_mode',
            'auth.legacyVerificationMigrated',
          ].contains(key) ||
          key.startsWith('auth.skipped.')) {
        values[key] = value == 'true' || value == '1';
      } else if ([
        'accounts',
        'auth.group.members',
        'auth.companyHistory.v1',
      ].contains(key)) {
        values[key] = value.isEmpty
            ? <String>[]
            : List<String>.from(jsonDecode(value) as List);
      } else if (key.endsWith('isClient') || key.endsWith('isLogin')) {
        values[key] = value == 'true' || value == '1' ? '1' : '0';
      } else {
        values[key] = value;
      }
    }
    return values;
  }

  static Object _decode(String encoded) {
    final value = jsonDecode(encoded);
    if (value is List) return List<String>.from(value);
    if (value is String || value is num || value is bool) {
      return value as Object;
    }
    throw StateError('Invalid secure preference value.');
  }

  Object? get(String key) {
    final value = _values[key];
    return value is List<String> ? List<String>.of(value) : value;
  }

  String? getString(String key) => get(key) as String?;
  int? getInt(String key) => get(key) as int?;
  bool? getBool(String key) => get(key) as bool?;
  double? getDouble(String key) => get(key) as double?;
  List<String>? getStringList(String key) => get(key) as List<String>?;
  Set<String> getKeys() => _values.keys.toSet();
  bool containsKey(String key) => _values.containsKey(key);

  Future<bool> setString(String key, String value) => _write(key, value);
  Future<bool> setInt(String key, int value) => _write(key, value);
  Future<bool> setBool(String key, bool value) => _write(key, value);
  Future<bool> setDouble(String key, double value) => _write(key, value);
  Future<bool> setStringList(String key, List<String> value) =>
      _write(key, List<String>.of(value));
  Future<bool> remove(String key) => _write(key, null);

  @override
  Future<String?> readString(String key) async => getString(key);

  @override
  Future<void> writeString(String key, String value) async {
    await setString(key, value);
  }

  Future<bool> _write(String key, Object? value) {
    final operation = _pending.then((_) async {
      if (value == null) {
        await _storage.delete(key: '$_prefix$key');
        _values.remove(key);
      } else {
        await _storage.write(key: '$_prefix$key', value: jsonEncode(value));
        _values[key] = value;
      }
      return true;
    });
    _pending = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}
