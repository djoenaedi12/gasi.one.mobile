import 'dart:async';

import 'package:epeoplecare/legacy_epc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';
import 'package:gasione_plugin_business_context/gasione_plugin_business_context.dart';

import '../app_dependencies.dart';
import 'prepared_auth_provider.dart';
import 'session_state.dart';

export 'session_state.dart';

typedef AppIssueReporter = void Function(
  String operation,
  Object error,
  StackTrace stack,
);

/// Owns the authenticated session lifecycle across auth, business context,
/// and the temporary legacy compatibility adapter.
final class SessionCoordinator implements AuthProvider {
  SessionCoordinator._(
    this.auth,
    this.businessContext,
    this._legacy,
    this._onError,
    this._onSessionInvalidated,
  ) {
    _authInvalidations = auth.sessionInvalidations.listen((_) {
      _handlePrimarySessionInvalidated();
      _onSessionInvalidated();
    });
  }

  factory SessionCoordinator.create({
    required AppDependencies dependencies,
    required String language,
    required VoidCallback restartApp,
    required Future<void> Function(BuildContext, AuthStatus) onAuthenticated,
    required VoidCallback onSessionInvalidated,
    required AppIssueReporter onError,
  }) {
    final auth = AuthSession(
      createApi: dependencies.createAuthApi,
      directory: dependencies.authDirectory,
      runtime: dependencies.runtime,
      preferences: dependencies.preferences,
      language: () => dependencies.preferences.getString('language') ?? 'en',
      logoDirectory: dependencies.authLogoDirectory,
    );
    final legacy = LegacyEpcModule(
      preferences: dependencies.preferences,
      runtime: dependencies.runtime,
      notifications: dependencies.notifications,
      navigatorKey: dependencies.navigatorKey,
      language: language,
      restartApp: restartApp,
      directoryUrl: dependencies.authDirectory.baseUrl,
      directoryToken: auth.directoryToken,
      auth: auth,
      onError: onError,
    );
    final businessContext = BusinessContextService(
      api: auth.tenantApi,
      runtime: dependencies.runtime,
      notifications: dependencies.notifications,
      preferences: dependencies.preferences,
      baseUrl: () => dependencies.preferences.getString('url') ?? '',
      language: () => dependencies.preferences.getString('language') ?? 'en',
      onPushRegistered: legacy.installPushToken,
      onError: onError,
    );
    final coordinator = SessionCoordinator._(
      auth,
      businessContext,
      legacy,
      onError,
      onSessionInvalidated,
    );
    legacy.bindAccounts(
      switchAccount: coordinator.switchAccount,
      onAuthenticated: onAuthenticated,
    );
    legacy.bindSessionRecovery(coordinator.recoverLegacyBridge);
    return coordinator;
  }

  final AuthSession auth;
  final BusinessContextService businessContext;
  final LegacyEpcModule _legacy;
  final AppIssueReporter _onError;
  final VoidCallback _onSessionInvalidated;
  final ValueNotifier<SessionState> _state = ValueNotifier(
    const SessionState.initial(),
  );
  Future<void>? _legacyRecovery;
  late final StreamSubscription<void> _authInvalidations;
  bool _disposed = false;
  int _contextRevision = 0;

  ApiClient get api => auth.tenantApi;
  SessionState get state => _state.value;
  ValueListenable<SessionState> get stateListenable => _state;
  bool get isBusinessReady =>
      state.isAuthenticated &&
      auth.hasActiveSession &&
      state.businessSessionVersion == api.sessionStore.version &&
      businessContext.activeContext != null;
  bool get canOpenLegacyPages =>
      isBusinessReady && state.legacyBridge == LegacyBridgePhase.ready;

  /// Restores the installed auth session and all context needed by its page.
  @override
  Future<AuthStatus> restore() async {
    _updateState(
      phase: SessionPhase.restoring,
      legacyBridge: LegacyBridgePhase.detached,
      commitBusinessSession: false,
    );
    final rawStatus = await auth.restore();
    if (rawStatus == AuthStatus.authenticated) return _restoreBusinessSession();
    _applyAuthStatus(rawStatus);
    return rawStatus;
  }

  Future<void> _loadBusinessContext({
    required bool validateDevice,
    bool refreshCompanyParameters = false,
  }) async {
    final revision = ++_contextRevision;
    final sessionVersion = api.sessionStore.version;
    _updateState(legacyBridge: LegacyBridgePhase.installing);
    try {
      await auth.synchronizeVerification();
      _ensureCurrent(revision, sessionVersion);
      final snapshot = await businessContext.load(
        username: auth.username,
        validateDevice: validateDevice,
        refreshCompanyParameters: refreshCompanyParameters,
      );
      await auth.rememberDisplayName(
        snapshot.user.username,
        snapshot.user.name,
      );
    } catch (_) {
      if (_isCurrent(revision, sessionVersion)) {
        _updateState(legacyBridge: LegacyBridgePhase.unavailable);
      }
      rethrow;
    }
    _ensureCurrent(revision, sessionVersion);
  }

  void _completeBusinessSession(AuthStatus status) {
    _applyAuthStatus(status);
    final snapshot = businessContext.current;
    if (snapshot != null) unawaited(_installLegacyContext(snapshot));
  }

  Future<void> _installLegacyContext(BusinessContext snapshot) async {
    final revision = _contextRevision;
    final sessionVersion = api.sessionStore.version;
    try {
      await _legacy.installBusinessContext(snapshot);
      if (_isCurrent(revision, sessionVersion)) {
        _updateState(legacyBridge: LegacyBridgePhase.ready);
      }
    } catch (error, stack) {
      if (!_isCurrent(revision, sessionVersion)) return;
      _legacy.clearSessionContext();
      _updateState(legacyBridge: LegacyBridgePhase.unavailable);
      _onError('legacy_session_handoff', error, stack);
    } finally {
      if (!_disposed &&
          revision == _contextRevision &&
          state.legacyBridge == LegacyBridgePhase.installing) {
        _legacy.clearSessionContext();
        _updateState(
          legacyBridge: LegacyBridgePhase.detached,
          commitBusinessSession: false,
        );
      }
    }
  }

  bool _isCurrent(int revision, int sessionVersion) =>
      !_disposed &&
      revision == _contextRevision &&
      api.sessionStore.isCurrent(sessionVersion);

  void _ensureCurrent(int revision, int sessionVersion) {
    if (!_isCurrent(revision, sessionVersion)) {
      throw const ApiException(ApiExceptionType.cancelled);
    }
  }

  Future<AuthStatus> _restoreBusinessSession() async {
    if (!auth.hasSelectedCompany) {
      _applyAuthStatus(AuthStatus.companyRequired);
      return AuthStatus.companyRequired;
    }
    if (!auth.hasActiveSession || auth.username.isEmpty) {
      _applyAuthStatus(AuthStatus.loginRequired);
      return AuthStatus.loginRequired;
    }
    if (kDebugMode) debugPrint('[license] session=startup_restore');
    final sessionVersion = api.sessionStore.version;
    try {
      await _loadBusinessContext(validateDevice: false);
    } on ApiException catch (error) {
      if (_disposed) rethrow;
      // A failed token refresh may already have invalidated the session.
      if (state.phase == SessionPhase.loginRequired) {
        return AuthStatus.loginRequired;
      }
      if (!api.sessionStore.isCurrent(sessionVersion) ||
          (error.statusCode != 401 && error.statusCode != 403)) {
        rethrow;
      }

      // A restored session rejected by the server needs fresh credentials.
      final cleared = await clearSession();
      if (cleared is FailureResult<void>) {
        api.sessionStore.invalidate();
        _onError('startup_session_clear', cleared.failure, StackTrace.current);
      }
      return AuthStatus.loginRequired;
    }
    await auth.ensureActiveAccountGroup();
    final status = auth.hasLocalVerification
        ? AuthStatus.verificationRequired
        : AuthStatus.loginRequired;
    _completeBusinessSession(status);
    return status;
  }

  Future<Result<AuthStatus>> _prepareBusinessSession() async {
    final prepared = await guardResult(() async {
      if (!auth.hasSelectedCompany ||
          !auth.hasActiveSession ||
          auth.username.isEmpty) {
        throw const ApiException(ApiExceptionType.invalidResponse);
      }
      clearContext();
      if (kDebugMode) debugPrint('[license] session=login');
      await _loadBusinessContext(
        validateDevice: true,
        refreshCompanyParameters: true,
      );
      final status = auth.shouldOfferVerification
          ? AuthStatus.verificationSetupRequired
          : AuthStatus.authenticated;
      await auth.commitPreparedSession();
      _completeBusinessSession(status);
      return status;
    });
    if (prepared is FailureResult<AuthStatus>) {
      await _rollbackPreparedSession();
    }
    return prepared;
  }

  Future<void> _rollbackPreparedSession() async {
    final restored = await auth.rollbackPreparedSession();
    if (!restored) return;
    try {
      await _loadBusinessContext(validateDevice: false);
      _completeBusinessSession(AuthStatus.authenticated);
    } catch (error, stack) {
      _onError('session_rollback_restore', error, stack);
    }
  }

  @override
  Future<Result<void>> selectCompany(String code) => auth.selectCompany(code);

  @override
  Future<Result<void>> clearCompany() => auth.clearCompany();

  late final _preparedAuth = PreparedAuthProvider(
    delegate: auth,
    prepareSession: _prepareBusinessSession,
  );

  @override
  Future<Result<AuthSignInOutcome>> signIn({
    required String username,
    required String password,
  }) => _preparedAuth.signIn(username: username, password: password);

  @override
  Future<Result<AuthSessionReady>> verifyOtp({
    required String transactionId,
    required String otp,
  }) => _preparedAuth.verifyOtp(transactionId: transactionId, otp: otp);

  @override
  Future<Result<void>> resendOtp(String transactionId) =>
      auth.resendOtp(transactionId);

  @override
  Future<Result<void>> recoverPassword(String username) =>
      auth.recoverPassword(username);

  @override
  Future<Result<void>> verifyCredentials({
    required String username,
    required String password,
  }) => auth.verifyCredentials(username: username, password: password);

  @override
  Future<Result<void>> signOut() => auth.signOut();

  @override
  Future<Result<void>> clearSession() => auth.clearSession();

  AuthProvider beginAddAccount() => PreparedAuthProvider(
    delegate: auth.beginAddAccount(),
    prepareSession: _prepareBusinessSession,
  );

  Future<Result<AuthStatus>> switchAccount(AccountKey account) async {
    // Fail closed while auth storage and business data move to another tenant.
    // No consumer may observe an old employee with a new company/token.
    if (kDebugMode) debugPrint('[license] session=account_switch');
    clearContext();
    final result = await auth.switchAccount(account);
    if (result is Success<AuthStatus>) {
      if (result.data != AuthStatus.authenticated) {
        auth.commitAccountSwitch();
        _applyAuthStatus(result.data);
        return result;
      }
      final prepared = await guardResult(() async {
        await _loadBusinessContext(validateDevice: false);
        await auth.ensureActiveAccountGroup();
        auth.commitAccountSwitch();
        _completeBusinessSession(AuthStatus.authenticated);
        return AuthStatus.authenticated;
      });
      if (prepared is FailureResult<AuthStatus>) {
        final restored = await auth.rollbackAccountSwitch();
        if (restored) {
          try {
            await _loadBusinessContext(validateDevice: false);
            _completeBusinessSession(AuthStatus.authenticated);
          } catch (error, stack) {
            _onError('account_switch_rollback', error, stack);
          }
        }
      }
      return prepared;
    }
    if (auth.hasActiveSession && auth.username.isNotEmpty) {
      try {
        await _loadBusinessContext(validateDevice: false);
        _completeBusinessSession(AuthStatus.authenticated);
      } catch (error, stack) {
        _onError('account_switch_failure_restore', error, stack);
      }
    }
    return result;
  }

  void acceptAuthStatus(AuthStatus status) {
    if (status == AuthStatus.authenticated &&
        (!auth.hasActiveSession || businessContext.activeContext == null)) {
      throw StateError('The authenticated session is not ready.');
    }
    _applyAuthStatus(status);
  }

  void enterLogin() {
    clearContext();
    _applyAuthStatus(AuthStatus.loginRequired);
  }

  void enterCompany() {
    clearContext();
    _applyAuthStatus(AuthStatus.companyRequired);
  }

  void _handlePrimarySessionInvalidated() {
    clearContext();
    _applyAuthStatus(AuthStatus.loginRequired);
  }

  Future<void> recoverLegacyBridge() {
    final active = _legacyRecovery;
    if (active != null) return active;
    late final Future<void> tracked;
    tracked = _recoverLegacySession().whenComplete(() {
      if (identical(_legacyRecovery, tracked)) _legacyRecovery = null;
    });
    _legacyRecovery = tracked;
    return tracked;
  }

  Future<void> _recoverLegacySession() async {
    if (_disposed ||
        !isBusinessReady ||
        state.legacyBridge == LegacyBridgePhase.installing) {
      return;
    }
    final revision = _contextRevision;
    final sessionVersion = api.sessionStore.version;
    _updateState(legacyBridge: LegacyBridgePhase.recovering);
    try {
      await auth.synchronizeVerification();
      _ensureCurrent(revision, sessionVersion);
      if (kDebugMode) debugPrint('[license] session=legacy_recovery');
      final snapshot = await businessContext.refresh(username: auth.username);
      _ensureCurrent(revision, sessionVersion);
      await _legacy.installBusinessContext(snapshot);
      await auth.rememberDisplayName(
        snapshot.user.username,
        snapshot.user.name,
      );
      if (_isCurrent(revision, sessionVersion) && isBusinessReady) {
        _updateState(legacyBridge: LegacyBridgePhase.ready);
      }
    } catch (error, stack) {
      if (!_isCurrent(revision, sessionVersion)) return;
      _legacy.clearSessionContext();
      _updateState(legacyBridge: LegacyBridgePhase.unavailable);
      _onError('legacy_session_recovery', error, stack);
    }
  }

  void _applyAuthStatus(AuthStatus status) {
    _updateState(
      phase: _phaseFor(status),
      commitBusinessSession: status == AuthStatus.authenticated,
    );
  }

  SessionPhase _phaseFor(AuthStatus status) {
    switch (status) {
      case AuthStatus.companyRequired:
        return SessionPhase.companyRequired;
      case AuthStatus.loginRequired:
        return SessionPhase.loginRequired;
      case AuthStatus.verificationRequired:
        return SessionPhase.verificationRequired;
      case AuthStatus.verificationSetupRequired:
        return SessionPhase.verificationSetupRequired;
      case AuthStatus.authenticated:
        return SessionPhase.authenticated;
    }
  }

  void _updateState({
    SessionPhase? phase,
    LegacyBridgePhase? legacyBridge,
    bool? commitBusinessSession,
  }) {
    if (_disposed) return;
    final current = state;
    final next = SessionState(
      phase: phase ?? current.phase,
      legacyBridge: legacyBridge ?? current.legacyBridge,
      businessSessionVersion: switch (commitBusinessSession) {
        true => api.sessionStore.version,
        false => null,
        null => current.businessSessionVersion,
      },
    );
    if (next.phase == current.phase &&
        next.legacyBridge == current.legacyBridge &&
        next.businessSessionVersion == current.businessSessionVersion) {
      return;
    }
    _state.value = next;
  }

  void start() {
    if (_disposed) return;
    businessContext.start();
  }

  void clearContext() {
    _contextRevision++;
    _legacyRecovery = null;
    _legacy.clearSessionContext();
    businessContext.clear();
    _updateState(
      legacyBridge: LegacyBridgePhase.detached,
      commitBusinessSession: false,
    );
  }

  Widget buildHome() => _legacy.buildHome();
  void showCompanyNotices() => _legacy.showCompanyNotices();
  void setLanguage(String language) => _legacy.setLanguage(language);

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_authInvalidations.cancel());
    unawaited(
      businessContext.dispose().catchError(
        (Object error, StackTrace stack) =>
            _onError('session_dispose', error, stack),
      ),
    );
    auth.dispose();
    _legacy.dispose();
    _state.dispose();
  }
}
