import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../accounts/data/storage/account_history_store.dart';
import '../models/company_data.dart';

class CompanyLocalDataSource {
  CompanyLocalDataSource(
    this._preferences, {
    Future<String> Function()? logoDirectory,
  }) : _logoDirectory = logoDirectory ?? _defaultLogoDirectory;

  final SharedPreferences _preferences;
  final Future<String> Function() _logoDirectory;

  // COMPAT[INSTALLED-DATA]: these are the installed preference keys, shared with
  // remaining legacy readers. There is no parallel company/session store.
  static const companyKeys = [
    'id',
    'version',
    'creator',
    'creation_time',
    'updater',
    'update_time',
    'code',
    'name',
    'url',
    'image',
    'client_id',
    'client_secret',
  ];
  static const appearanceKeys = [
    'app_name',
    'app_logo',
    'sidebar_theme',
    'sidebar_variant',
    'sidebar_elevation',
    'navbar_theme',
    'navbar_variant',
    'navbar_border',
    'dark_mode',
    'custom_style',
    'welcome_page_web',
    'welcome_page_mobile',
    'color_mobile',
    'accent_color_mobile',
  ];
  static const _sessionKeys = [
    'isLogin',
    'access_token',
    'refresh_token',
    'token_type',
    'scope',
    'jti',
    'username',
    'device_token',
    'fcmToken',
    'license',
    'expiry_date',
    'modules',
    'company_code',
    'host_name',
  ];

  CompanyData? readCompany() {
    if (_preferences.getString('isClient') != '1') return null;
    return CompanyData.fromJson({
      for (final key in companyKeys) key: _preferences.get(key),
    });
  }

  Map<String, Object> _appearanceValues(Map<String, dynamic>? json) {
    if (json == null) return const {};
    final values = <String, Object>{};
    for (final key in appearanceKeys) {
      final value = json[key];
      if (['navbar_border', 'dark_mode'].contains(key)) {
        if (value != null && value is! bool) {
          throw const ApiException(ApiExceptionType.invalidResponse);
        }
        values[key] = value as bool? ?? false;
      } else if (key == 'sidebar_elevation') {
        if (value != null && value is! int) {
          throw const ApiException(ApiExceptionType.invalidResponse);
        }
        values[key] = value as int? ?? 0;
      } else {
        if (value != null && value is! String) {
          throw const ApiException(ApiExceptionType.invalidResponse);
        }
        values[key] = value as String? ?? '';
      }
    }
    return values;
  }

  Future<void> saveSelection(
    CompanyData company,
    Map<String, dynamic>? appearance,
    Uint8List? logo, {
    required void Function() ensureActive,
  }) async {
    final branding = _appearanceValues(appearance);
    ensureActive();
    // Commit flag last: interrupted/failed writes must never enter login with
    // a partially changed tenant. All remote work has completed before this.
    await _write('isClient', '0');
    try {
      for (final key in [..._sessionKeys, ...appearanceKeys]) {
        ensureActive();
        await _remove(key, operation: 'save_company_selection');
      }
      ensureActive();
      final file = File('${await _logoDirectory()}/logo.jpg');
      ensureActive();
      if (logo != null) {
        await file.parent.create(recursive: true);
        await file.writeAsBytes(logo, flush: true);
      } else if (await file.exists()) {
        await file.delete();
      }
      for (final entry in {...branding, ...company.values}.entries) {
        ensureActive();
        await _write(entry.key, entry.value);
      }
      ensureActive();
      for (final entry in company.values.entries) {
        ensureActive();
        await _write('${company.code}${entry.key}', entry.value);
      }
      await _write('${company.code}isClient', '1');
      await AccountHistoryStore(_preferences)
          .rememberCompany(company.code, company.name);
      ensureActive();
      await _write('isClient', '1');
    } catch (error, stack) {
      // SharedPreferences also has an in-memory cache: reset the flag if its
      // final native write failed. A disposed operation cannot affect a new one.
      ensureActive();
      await _write('isClient', '0');
      Error.throwWithStackTrace(error, stack);
    }
  }

  /// URL/encoding repair for the same company must preserve its user session.
  Future<void> repairCompany(
    CompanyData company, {
    required void Function() ensureActive,
  }) async {
    for (final entry in company.values.entries) {
      ensureActive();
      if (_preferences.get(entry.key) == entry.value) continue;
      await _write(entry.key, entry.value);
    }
  }

  Future<void> clearCompany({required void Function() ensureActive}) async {
    await _write('isClient', '0');
    for (final key in [...companyKeys, ...appearanceKeys, ..._sessionKeys]) {
      ensureActive();
      await _remove(key, operation: 'clear_company');
    }
    // Account-prefixed records and local verification preferences are retained.
  }

  Future<CompanySelectionSnapshot> snapshot() async {
    final file = File('${await _logoDirectory()}/logo.jpg');
    return CompanySelectionSnapshot({
      for (final key in [
        ...companyKeys,
        ...appearanceKeys,
        ..._sessionKeys,
        'isClient',
        'verificationType',
        'pin',
        'auth.group.id',
        'auth.group.members',
        'auth.group.active',
      ])
        key: _preferences.get(key),
    }, await file.exists() ? await file.readAsBytes() : null);
  }

  Future<void> restoreSnapshot(
    CompanySelectionSnapshot snapshot,
    SessionStore sessions,
  ) async {
    final version = sessions.beginSession();
    await _write('isClient', '0');
    await _write('isLogin', '0');
    for (final entry in snapshot.values.entries) {
      if ([
        'isClient',
        'isLogin',
        'access_token',
        'refresh_token',
      ].contains(entry.key)) {
        continue;
      }
      if (entry.value case final Object value) {
        await _write(entry.key, value);
        if (kDebugMode && entry.key == 'license') {
          debugPrint(
            '[license] operation=restore_company_snapshot cache=restored',
          );
        }
      } else {
        await _remove(entry.key, operation: 'restore_company_snapshot');
      }
    }
    final file = File('${await _logoDirectory()}/logo.jpg');
    if (snapshot.logo case final logo?) {
      await file.parent.create(recursive: true);
      await file.writeAsBytes(logo, flush: true);
    } else if (await file.exists()) {
      await file.delete();
    }
    final access = snapshot.values['access_token'];
    final refresh = snapshot.values['refresh_token'];
    if (access is String && refresh is String) {
      final saved = await sessions.saveTokens(
        version: version,
        accessToken: access,
        refreshToken: refresh,
      );
      if (!saved) throw const ApiException(ApiExceptionType.cancelled);
    }
    await _write('isClient', snapshot.values['isClient'] ?? '0');
    await _write('isLogin', snapshot.values['isLogin'] ?? '0');
  }

  Future<void> _write(String key, Object value) async {
    final saved = switch (value) {
      String() => await _preferences.setString(key, value),
      int() => await _preferences.setInt(key, value),
      bool() => await _preferences.setBool(key, value),
      List<String>() => await _preferences.setStringList(key, value),
      _ => throw StateError('Unsupported company preference type.'),
    };
    if (!saved) throw StateError('Could not persist company preferences.');
  }

  Future<void> _remove(String key, {required String operation}) async {
    final traceLicense = kDebugMode && key == 'license';
    final hadLicense = traceLicense && _preferences.containsKey(key);
    if (!await _preferences.remove(key)) {
      throw StateError('Could not clear company preferences.');
    }
    if (traceLicense) {
      debugPrint(
        '[license] operation=$operation cache=${hadLicense ? 'removed' : 'absent'}',
      );
    }
  }

  static Future<String> _defaultLogoDirectory() async => Platform.isIOS
      ? (await getTemporaryDirectory()).path
      : (await getExternalStorageDirectory() ??
                (throw StateError('Company logo storage unavailable.')))
            .path;
}

final class CompanySelectionSnapshot {
  const CompanySelectionSnapshot(this.values, this.logo);
  final Map<String, Object?> values;
  final Uint8List? logo;
}
