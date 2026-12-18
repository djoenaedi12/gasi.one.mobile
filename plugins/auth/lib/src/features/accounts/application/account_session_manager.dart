import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../company/data/datasources/company_local_data_source.dart';
import '../../company/data/datasources/company_remote_data_source.dart';
import '../../company/data/models/company_data.dart';
import '../../login/data/models/auth_session_data.dart';
import '../../login/data/repositories/login_repository_impl.dart';
import '../../login/data/storage/installed_session_storage.dart';
import '../../verification/data/local_verification_service.dart';
import '../data/storage/account_group_store.dart';
import '../domain/account_key.dart';
import 'staged_auth_provider.dart';

/// Owns the snapshots and credential transitions for adding or switching accounts.
final class AccountSessionManager {
  AccountSessionManager({
    required SharedPreferences preferences,
    required this._companyStorage,
    required this._remote,
    required this._sessions,
    required this._sessionStore,
    required this._verification,
    required this._login,
  }) : _preferences = preferences,
       _group = AccountGroupStore(preferences);

  final SharedPreferences _preferences;
  final CompanyLocalDataSource _companyStorage;
  final CompanyRemoteDataSource _remote;
  final InstalledSessionStorage _sessions;
  final SessionStore _sessionStore;
  final LocalVerificationService _verification;
  final LoginRepositoryImpl _login;
  final AccountGroupStore _group;

  StagedAuthProvider? _addProvider;
  CompanySelectionSnapshot? _rollbackSnapshot;
  CompanySelectionSnapshot? _switchRollbackSnapshot;
  bool _disposed = false;

  bool get isAddingAccount => _addProvider != null;

  Future<void> commitPreparedSession() async {
    await _login.commitPreparedSession();
    _rollbackSnapshot = null;
  }

  Future<bool> rollbackPreparedSession() async {
    await _login.rollbackPreparedSession();
    final snapshot = _rollbackSnapshot;
    _rollbackSnapshot = null;
    if (snapshot == null) return false;
    await _companyStorage.restoreSnapshot(snapshot, _sessionStore);
    await _verification.synchronizeInstalledMethod();
    return _login.hasActiveSession;
  }

  void closeAddAccount() {
    _login.cancelPendingOperations();
    _login.stagedCompany = null;
    _login.commitStagedCompany = null;
    _addProvider = null;
    _rollbackSnapshot = null;
  }

  Future<void> ensureActiveAccountGroup() async {
    if (!_sessions.hasActiveSession || _group.read() != null) {
      return;
    }
    final code = _preferences.getString('code');
    final username = _preferences.getString('username');
    if (code != null && username != null) {
      await _group.record(AccountKey(code, username));
    }
  }

  Future<Result<AuthStatus>> switchAccount(
    AccountKey account, {
    required Future<Result<void>> Function() clearSession,
  }) => guardResult(() async {
    final members = _group.read()?.members ?? const <AccountKey>[];
    if (!members.contains(account)) {
      throw const ApiException(ApiExceptionType.badResponse, statusCode: 403);
    }
    if (_preferences.getString('code') == account.companyCode &&
        _preferences.getString('username') == account.username &&
        _sessions.hasActiveSession) {
      return AuthStatus.authenticated;
    }
    final company = CompanyData.fromJson({
      for (final field in CompanyLocalDataSource.companyKeys)
        field: _preferences.get('${account.companyCode}$field'),
    });
    final prefix = account.installedPrefix;
    final valid =
        _preferences.getString('${prefix}isLogin') == '1' &&
        (_preferences.getString('${prefix}access_token')?.isNotEmpty ?? false);
    final session = valid
        ? AuthSessionData.fromJson({
            for (final key in const [
              'access_token',
              'refresh_token',
              'token_type',
              'scope',
              'username',
              'jti',
              'device_token',
            ])
              key: _preferences.get('$prefix$key'),
          })
        : null;
    final appearance = await _remote.appearance(company);
    final logo =
        appearance?['app_logo'] is String &&
            (appearance!['app_logo'] as String).isNotEmpty
        ? await _remote.logo(company)
        : null;
    _login.cancelPendingOperations();
    final generation = _sessionStore.beginSession();
    await _sessionStore.readAccessToken();
    final snapshot = await _companyStorage.snapshot();
    try {
      await _companyStorage.saveSelection(
        company,
        appearance,
        logo,
        ensureActive: () {
          if (_disposed || !_sessionStore.isCurrent(generation)) {
            throw const ApiException(ApiExceptionType.cancelled);
          }
        },
      );
      await _preferences.setString(
        'auth.lastAccount.${account.companyCode}',
        account.username,
      );
      if (session == null) {
        _switchRollbackSnapshot = null;
        _login.preserveGroupOnSignIn = true;
        return AuthStatus.loginRequired;
      }
      await _sessions.saveActive(session, _sessionStore, version: generation);
      await _verification.synchronizeInstalledMethod();
      await _group.record(account, adding: true);
      _switchRollbackSnapshot = snapshot;
      return AuthStatus.authenticated;
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await clearSession();
        _login.preserveGroupOnSignIn = true;
        return AuthStatus.loginRequired;
      }
      _switchRollbackSnapshot = null;
      await _companyStorage.restoreSnapshot(snapshot, _sessionStore);
      rethrow;
    } catch (_) {
      _switchRollbackSnapshot = null;
      await _companyStorage.restoreSnapshot(snapshot, _sessionStore);
      rethrow;
    }
  });

  AuthProvider beginAddAccount(AuthProvider delegate) {
    return _addProvider ??= StagedAuthProvider(
      delegate: delegate,
      select: (code) => guardResult(() async {
        await ensureActiveAccountGroup();
        final normalized = code.trim().toUpperCase();
        if (normalized.isEmpty) {
          throw const ApiException(
            ApiExceptionType.badResponse,
            statusCode: 400,
            code: 'COMPANY_CODE_REQUIRED',
          );
        }
        final company = await _remote.lookup(normalized);
        final appearance = await _remote.appearance(company);
        final logo =
            appearance?['app_logo'] is String &&
                (appearance!['app_logo'] as String).isNotEmpty
            ? await _remote.logo(company)
            : null;
        if (_disposed || _addProvider == null) {
          throw const ApiException(ApiExceptionType.cancelled);
        }
        _login.stagedCompany = company;
        _login.commitStagedCompany = (session) async {
          _rollbackSnapshot = await _companyStorage.snapshot();
          await _verification.inheritTo(
            AccountKey(company.code, session.username),
          );
          await _companyStorage.saveSelection(
            company,
            appearance,
            logo,
            ensureActive: () {
              if (_disposed || _addProvider == null) {
                throw const ApiException(ApiExceptionType.cancelled);
              }
            },
          );
        };
      }),
      clear: () async {
        _login.stagedCompany = null;
        _login.commitStagedCompany = null;
      },
      rollback: () async {
        final snapshot = _rollbackSnapshot;
        _rollbackSnapshot = null;
        if (snapshot == null) return;
        await _companyStorage.restoreSnapshot(snapshot, _sessionStore);
      },
    );
  }

  void commitAccountSwitch() => _switchRollbackSnapshot = null;

  Future<bool> rollbackAccountSwitch() async {
    final snapshot = _switchRollbackSnapshot;
    _switchRollbackSnapshot = null;
    if (snapshot == null) return false;
    await _companyStorage.restoreSnapshot(snapshot, _sessionStore);
    await _verification.synchronizeInstalledMethod();
    return _login.hasActiveSession;
  }

  void dispose() {
    _disposed = true;
  }
}
