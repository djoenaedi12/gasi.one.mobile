import 'dart:io';

import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../accounts/data/storage/account_group_store.dart';
import '../../../accounts/domain/account_key.dart';
import '../../../company/data/models/company_data.dart';
import '../../domain/login_branding.dart';
import '../../domain/login_notice.dart';
import '../models/auth_session_data.dart';

/// COMPAT[INSTALLED-DATA]: the original preference keys remain the single
/// authoritative session store while legacy business repositories still read
/// them. The flag is committed last so partial writes never restore a session.
final class InstalledSessionStorage implements TokenStorage {
  InstalledSessionStorage(this._preferences, {this._logoDirectory});

  static const _sessionKeys = [
    'access_token',
    'refresh_token',
    'token_type',
    'scope',
    'jti',
    'username',
    'device_token',
  ];

  final SharedPreferences _preferences;
  final Future<String> Function()? _logoDirectory;

  @override
  Future<String?> readAccessToken() async =>
      _preferences.getString('access_token');

  @override
  Future<String?> readRefreshToken() async =>
      _preferences.getString('refresh_token');

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _write('access_token', accessToken);
    await _write('refresh_token', refreshToken);
    final company = _preferences.getString('code');
    final username = _preferences.getString('username');
    if (_preferences.getString('isLogin') == '1' &&
        company != null &&
        username != null) {
      await _write('$company;${username}access_token', accessToken);
      await _write('$company;${username}refresh_token', refreshToken);
    }
  }

  @override
  Future<void> clearTokens() async {
    await _remove('access_token');
    await _remove('refresh_token');
  }

  bool get hasActiveSession =>
      _preferences.getString('isLogin') == '1' &&
      (_preferences.getString('access_token')?.isNotEmpty ?? false);

  String get deviceToken => _preferences.getString('device_token') ?? '';
  String deviceTokenFor(String company, String username) {
    if (_preferences.getString('code') == company &&
        _preferences.getString('username') == username) {
      return deviceToken;
    }
    return _preferences.getString('$company;${username}device_token') ?? '';
  }

  CompanyData readCompany() => CompanyData.fromJson({
    for (final key in const [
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
    ])
      key: _preferences.get(key),
  });

  Future<LoginBranding> readBranding() async {
    final company = readCompany();
    final appName = _preferences.getString('app_name')?.trim();
    final welcome = _preferences.getString('welcome_page_mobile')?.trim();
    String? logoPath;
    if ((_preferences.getString('app_logo')?.isNotEmpty ?? false) &&
        _logoDirectory != null) {
      final candidate = '${await _logoDirectory()}/logo.jpg';
      if (await File(candidate).exists()) logoPath = candidate;
    }
    return LoginBranding(
      companyName: company.name,
      appName: appName?.isNotEmpty == true ? appName! : 'e-PeopleCare',
      welcomeText: welcome?.isNotEmpty == true ? welcome! : '',
      logoPath: logoPath,
    );
  }

  bool isNoticeVisible(LoginNotice notice) =>
      _preferences.getString('sa${notice.id}${notice.version}') != '0';

  Future<void> dismissNotice(LoginNotice notice) =>
      _write('sa${notice.id}${notice.version}', '0');

  Future<int> saveActive(
    AuthSessionData session,
    SessionStore sessions, {
    int? version,
  }) async {
    version ??= sessions.beginSession();
    await _write('isLogin', '0');
    try {
      for (final entry in session.toPreferences().entries) {
        if (entry.key == 'access_token' || entry.key == 'refresh_token') {
          continue;
        }
        if (!sessions.isCurrent(version)) {
          throw const ApiException(ApiExceptionType.cancelled);
        }
        await _write(entry.key, entry.value);
      }
      final saved = await sessions.saveTokens(
        version: version,
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );
      if (!saved) throw const ApiException(ApiExceptionType.cancelled);
      if (!sessions.isCurrent(version)) {
        throw const ApiException(ApiExceptionType.cancelled);
      }
      await _write('isLogin', '1');
      if (!sessions.isCurrent(version)) {
        throw const ApiException(ApiExceptionType.cancelled);
      }
      return version;
    } catch (_) {
      if (sessions.isCurrent(version)) await clearActive(sessions);
      rethrow;
    }
  }

  Future<void> saveAccountCopy(
    AuthSessionData session,
    String companyCode, {
    void Function()? ensureActive,
    bool adding = false,
  }) async {
    final prefix = '$companyCode;${session.username}';
    await _write('auth.lastAccount.$companyCode', session.username);
    ensureActive?.call();
    await _write('${prefix}isLogin', '0');
    for (final entry in session.toPreferences().entries) {
      ensureActive?.call();
      await _write('$prefix${entry.key}', entry.value);
    }
    ensureActive?.call();
    await _write('${prefix}isLogin', '1');
    ensureActive?.call();
    final accounts = [...?_preferences.getStringList('accounts')];
    if (!accounts.contains(prefix)) {
      accounts.add(prefix);
      if (!await _preferences.setStringList('accounts', accounts)) {
        throw StateError('Could not save the installed account index.');
      }
    }
    ensureActive?.call();
    await AccountGroupStore(_preferences)
        .record(AccountKey(companyCode, session.username), adding: adding);
  }

  Future<void> clearActive(SessionStore sessions) async {
    await _write('isLogin', '0');
    await sessions.clearTokens();
    for (final key in _sessionKeys) {
      if (key != 'access_token' && key != 'refresh_token') await _remove(key);
    }
  }

  // Sign out retains the account index and display metadata for Welcome back.
  Future<void> clearActiveAndAccount(SessionStore sessions) async {
    final group = AccountGroupStore(_preferences).read();
    final activeCompany = _preferences.getString('code') ?? '';
    final username = _preferences.getString('username') ?? '';
    final keys =
        group?.members ??
        [
          if (activeCompany.isNotEmpty && username.isNotEmpty)
            AccountKey(activeCompany, username),
        ];
    if (username.isNotEmpty) {
      await _write('auth.lastAccount.$activeCompany', username);
    }
    await clearActive(sessions);
    for (final account in keys) {
      for (final key in _sessionKeys) {
        await _remove('${account.installedPrefix}$key');
      }
      await _write('${account.installedPrefix}isLogin', '0');
    }
    await AccountGroupStore(_preferences).clear();
  }

  List<({CompanyData company, String token})> groupCredentials() {
    final activeCompany = readCompany();
    final activeUser = _preferences.getString('username') ?? '';
    final members =
        AccountGroupStore(_preferences).read()?.members ??
        [AccountKey(activeCompany.code, activeUser)];
    return [
      for (final key in members)
        (
          company: key.companyCode == activeCompany.code
              ? activeCompany
              : CompanyData.fromJson({
                  for (final field in const [
                    'id',
                    'version',
                    'code',
                    'name',
                    'url',
                    'client_id',
                    'client_secret',
                  ])
                    field: _preferences.get('${key.companyCode}$field'),
                }),
          token:
              key.companyCode == activeCompany.code &&
                  key.username == activeUser
              ? _preferences.getString('access_token') ?? ''
              : _preferences.getString('${key.installedPrefix}access_token') ??
                    '',
        ),
    ];
  }

  Future<void> _write(String key, String value) async {
    if (!await _preferences.setString(key, value)) {
      throw StateError('Could not update installed authentication data.');
    }
  }

  Future<void> _remove(String key) async {
    if (_preferences.containsKey(key) && !await _preferences.remove(key)) {
      throw StateError('Could not remove installed authentication data.');
    }
  }
}
