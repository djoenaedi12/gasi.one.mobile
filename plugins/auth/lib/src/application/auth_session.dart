import 'dart:async';
import 'dart:io';

import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../configuration/auth_directory_configuration.dart';
import '../features/accounts/application/account_session_manager.dart';
import '../features/accounts/data/storage/account_group_store.dart';
import '../features/accounts/data/storage/account_history_store.dart';
import '../features/accounts/domain/account_key.dart';
import '../features/company/data/datasources/company_local_data_source.dart';
import '../features/company/data/datasources/company_remote_data_source.dart';
import '../features/company/data/repositories/company_repository_impl.dart';
import '../features/company/domain/entities/company_history_entry.dart';
import '../features/login/data/datasources/login_remote_data_source.dart';
import '../features/login/data/repositories/login_repository_impl.dart';
import '../features/login/data/services/tenant_token_refresher.dart';
import '../features/login/data/storage/installed_session_storage.dart';
import '../features/login/domain/login_branding.dart';
import '../features/login/domain/login_notice.dart';
import '../features/login/domain/saved_account.dart';
import '../features/recovery/data/recovery_remote_data_source.dart';
import '../features/recovery/domain/recovery_repository.dart';
import '../features/verification/data/local_verification_service.dart';
import '../features/verification/domain/local_verification_repository.dart';
import '../navigation/auth_link_resolver.dart';

/// Owns auth repositories and credentials for one application shell.
/// Create once, pass to auth pages, and dispose when the shell closes.
/// Page navigation and feature registration do not belong to this service.
final class AuthSession implements AuthProvider {
  AuthSession({
    ApiClient Function(TokenStorage, TokenRefresher)? createApi,
    required AuthDirectoryConfiguration directory,
    required AppRuntime runtime,
    required SharedPreferences preferences,
    required String Function() language,
    Future<String> Function()? logoDirectory,
  }) {
    _preferences = preferences;
    _history = AccountHistoryStore(preferences);
    _sessions = InstalledSessionStorage(
      preferences,
      logoDirectory: logoDirectory,
    );
    _verification = LocalVerificationService(preferences);
    _refreshApi = ApiClient(enableRetry: false);
    final buildApi =
        createApi ??
        (tokens, refresh) => ApiClient(
          tokenStorage: tokens,
          refreshTokens: refresh,
          enableLogging: false,
        );
    _api = buildApi(
      _sessions,
      TenantTokenRefresher(
        api: _refreshApi,
        local: _sessions,
        runtime: runtime,
        language: language,
      ).call,
    );
    _remote = CompanyRemoteDataSource(
      api: _api,
      directory: directory,
      runtime: runtime,
      device: '${Platform.operatingSystem}/${Platform.operatingSystemVersion}',
      language: language,
    );
    final companyStorage = CompanyLocalDataSource(
      preferences,
      logoDirectory: logoDirectory,
    );
    _companies = CompanyRepositoryImpl(_remote, companyStorage);
    _login = LoginRepositoryImpl(
      remote: LoginRemoteDataSource(
        api: _api,
        runtime: runtime,
        device:
            '${Platform.operatingSystem}/${Platform.operatingSystemVersion}',
        language: language,
      ),
      local: _sessions,
      sessions: _api.sessionStore,
      onInvalidated: _notifySessionInvalidated,
    );
    _accounts = AccountSessionManager(
      preferences: preferences,
      companyStorage: companyStorage,
      remote: _remote,
      sessions: _sessions,
      sessionStore: _api.sessionStore,
      verification: _verification,
      login: _login,
    );
  }

  // Installed storage and repositories. These instances live for one app shell.
  late final SharedPreferences _preferences;
  late final AccountHistoryStore _history;
  bool get hasLocalVerification => _verification.method != null;
  bool get shouldOfferVerification {
    if (_accounts.isAddingAccount ||
        _verification.method != null ||
        _verification.skipped) {
      return false;
    }
    final company = _preferences.getString('code') ?? '';
    final username = _preferences.getString('username') ?? '';
    final all = _preferences.getStringList('accounts') ?? const <String>[];
    return all.isEmpty || all.contains('$company;$username');
  }

  List<CompanyHistoryEntry> companyHistory() => _history.history();
  List<SavedAccount> savedAccounts() =>
      _history.accounts(_preferences.getString('code') ?? '');

  late final ApiClient _api;
  late final ApiClient _refreshApi;
  bool _disposed = false;
  late final CompanyRemoteDataSource _remote;
  late final CompanyRepositoryImpl _companies;
  late final AccountSessionManager _accounts;
  final _sessionInvalidations = StreamController<void>.broadcast(sync: true);

  late final InstalledSessionStorage _sessions;
  late final LoginRepositoryImpl _login;
  late final LocalVerificationService _verification;

  /// Shared tenant client for host composition. Business plugins receive it
  /// from platform-app and never import the auth plugin directly.
  ApiClient get tenantApi => _api;
  Stream<void> get sessionInvalidations => _sessionInvalidations.stream;

  Future<AuthStatus>? _restoration;
  bool _changingCompany = false;

  @override
  Future<AuthStatus> restore() => _restoration ??= _restore();

  Future<AuthStatus> _restore() async {
    try {
      final result = await _companies.restoreCompany();
      if (result is FailureResult<void>) {
        throw StateError('Company restoration failed.');
      }
      if (!_companies.hasSelectedCompany) return AuthStatus.companyRequired;
      return _login.hasActiveSession
          ? AuthStatus.authenticated
          : AuthStatus.loginRequired;
    } catch (_) {
      _restoration = null;
      rethrow;
    }
  }

  @override
  Future<Result<void>> selectCompany(String code) =>
      _changeCompany(() => _companies.selectCompany(code));

  @override
  Future<Result<void>> clearCompany() =>
      _changeCompany(_companies.clearCompany);

  Future<Result<void>> _changeCompany(
    Future<Result<void>> Function() operation,
  ) async {
    if (_changingCompany) return const FailureResult(ConflictFailure());
    _changingCompany = true;
    _login.cancelPendingOperations();
    try {
      final invalidated = await _login.invalidateSession();
      if (invalidated is FailureResult<void>) return invalidated;
      _restoration = null;
      final result = await operation();
      if (result is Success<void>) {
        _restoration = null;
      }
      return result;
    } finally {
      _changingCompany = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Remote authentication
  // ---------------------------------------------------------------------------

  @override
  Future<Result<AuthSignInOutcome>> signIn({
    required String username,
    required String password,
  }) async {
    if (_changingCompany) return const FailureResult(ConflictFailure());
    final result = await _login.signIn(username: username, password: password);
    if (result is Success<AuthSignInOutcome>) _restoration = null;
    return result;
  }

  @override
  Future<Result<AuthSessionReady>> verifyOtp({
    required String transactionId,
    required String otp,
  }) async {
    if (_changingCompany) return const FailureResult(ConflictFailure());
    final result = await _login.verifyOtp(
      transactionId: transactionId,
      otp: otp,
    );
    if (result is Success<AuthSessionReady>) _restoration = null;
    return result;
  }

  @override
  Future<Result<void>> resendOtp(String transactionId) =>
      _login.resendOtp(transactionId);

  @override
  Future<Result<void>> recoverPassword(String username) =>
      _login.recoverPassword(username);

  @override
  Future<Result<void>> verifyCredentials({
    required String username,
    required String password,
  }) => _login.verifyCredentials(username: username, password: password);

  @override
  Future<Result<void>> signOut() async {
    final result = await _login.signOut();
    if (result is Success<void>) _restoration = null;
    return result;
  }

  @override
  Future<Result<void>> clearSession() async {
    final result = await _login.clearSession();
    if (result is Success<void>) _restoration = null;
    return result;
  }

  // ---------------------------------------------------------------------------
  // Current installed company and account
  // ---------------------------------------------------------------------------

  bool get hasSelectedCompany => _companies.hasSelectedCompany;
  bool get hasActiveSession => _login.hasActiveSession;
  String get companyCode => _preferences.getString('code') ?? '';

  Future<void> rememberDisplayName(String accountUsername, String name) async {
    if (!await _preferences.setString(
      '$companyCode;${accountUsername}display_name',
      name,
    )) {
      throw StateError('Could not save the account display name.');
    }
  }

  String get companyName => _preferences.getString('name') ?? '';
  String get username => _preferences.getString('username') ?? '';
  String? get lastUsername => _preferences.getString(
    'auth.lastAccount.${_preferences.getString('code') ?? ''}',
  );
  LocalVerificationRepository get verification => _verification;
  AuthMfaRequired? get currentChallenge => _login.currentChallenge;
  Future<LoginBranding> branding() => _login.branding();
  Future<LoginNotice?> notice() => _login.notice();
  Future<void> dismissNotice(LoginNotice notice) =>
      _login.dismissNotice(notice);
  RecoveryRepository get recovery =>
      RecoveryRemoteDataSource(_api, _sessions.readCompany);

  String? resetToken(Uri? link) {
    final tenant = Uri.tryParse(_preferences.getString('url') ?? '');
    if (tenant == null || link == null) return null;
    return const AuthLinkResolver().resolveReset(link, tenant: tenant)?.token;
  }

  List<SavedAccount> get groupAccounts {
    final members =
        AccountGroupStore(_preferences).read()?.members ??
        [AccountKey(_preferences.getString('code') ?? '', username)];
    return [
      for (final key in members)
        SavedAccount(
          key: key,
          displayName:
              _preferences.getString('${key.installedPrefix}display_name') ??
              key.username,
          companyName:
              _preferences.getString('${key.companyCode}name') ??
              (key.companyCode == companyCode
                  ? _preferences.getString('name')
                  : null) ??
              key.companyCode,
        ),
    ];
  }

  AccountKey? get activeAccount =>
      AccountGroupStore(_preferences).read()?.activeAccount;

  Future<void> removeAccount(SavedAccount account) async {
    await _verification.removeAccount(account.key);
    await _history.remove(account.key);
    await AccountGroupStore(_preferences).remove(account.key);
    if (_preferences.getString('code') == account.key.companyCode &&
        username == account.username) {
      final result = await clearSession();
      if (result is FailureResult<void>) {
        throw StateError('Could not clear removed account.');
      }
    }
  }

  LoginBranding get stagedBranding => LoginBranding(
    companyName: _login.stagedCompany?.name ?? '',
    appName: 'GASI:One',
    welcomeText: '',
  );

  Future<void> commitPreparedSession() => _accounts.commitPreparedSession();

  Future<bool> rollbackPreparedSession() => _accounts.rollbackPreparedSession();

  void closeAddAccount() => _accounts.closeAddAccount();

  Future<void> ensureActiveAccountGroup() =>
      _accounts.ensureActiveAccountGroup();

  Future<Result<AuthStatus>> switchAccount(AccountKey account) =>
      _accounts.switchAccount(account, clearSession: clearSession);

  Future<void> synchronizeVerification() =>
      _verification.synchronizeInstalledMethod();

  AuthProvider beginAddAccount() => _accounts.beginAddAccount(this);

  Future<bool> verifyLocalPin(String pin) => _verification.verifyPin(pin);

  void commitAccountSwitch() => _accounts.commitAccountSwitch();

  Future<bool> rollbackAccountSwitch() => _accounts.rollbackAccountSwitch();

  // TRANSITION[LEGACY-UPDATE]: used by the old version checker until it moves.
  // Its token belongs only to the directory, never to the user's SessionStore.
  Future<String> directoryToken() => _remote.directoryToken();

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void _notifySessionInvalidated() {
    if (!_disposed) _sessionInvalidations.add(null);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _accounts.dispose();
    _login.dispose();
    _companies.dispose();
    _api.close();
    _refreshApi.close();
    unawaited(_sessionInvalidations.close());
  }
}
