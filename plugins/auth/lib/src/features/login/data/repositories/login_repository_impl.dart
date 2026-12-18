import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../company/data/models/company_data.dart';
import '../../domain/login_branding.dart';
import '../../domain/login_notice.dart';
import '../../domain/repositories/login_repository.dart';
import '../datasources/login_remote_data_source.dart';
import '../models/auth_session_data.dart';
import '../models/login_exchange.dart';
import '../storage/installed_session_storage.dart';

final class LoginRepositoryImpl implements LoginRepository {
  LoginRepositoryImpl({
    required this._remote,
    required this._local,
    required this._sessions,
    this.onInvalidated,
  });

  final LoginRemoteDataSource _remote;
  final InstalledSessionStorage _local;
  final SessionStore _sessions;
  final void Function()? onInvalidated;
  bool _busy = false;
  bool _disposed = false;
  int _epoch = 0;
  AuthMfaRequired? currentChallenge;
  ({String company, int epoch, int generation})? _challengeOwner;
  ({
    AuthSessionData session,
    String company,
    int epoch,
    int generation,
    bool adding,
  })?
  _pendingSession;
  CompanyData? stagedCompany;
  Future<void> Function(AuthSessionData)? commitStagedCompany;
  bool preserveGroupOnSignIn = false;
  bool get addingAccount => stagedCompany != null || preserveGroupOnSignIn;
  @override
  void cancelPendingOperations() {
    _epoch++;
    currentChallenge = null;
    _challengeOwner = null;
  }

  @override
  bool get hasActiveSession => _local.hasActiveSession;

  @override
  Future<LoginBranding> branding() => _local.readBranding();

  @override
  Future<LoginNotice?> notice() async {
    try {
      final notice = await _remote.notice(_local.readCompany());
      return notice != null && _local.isNoticeVisible(notice) ? notice : null;
    } on Object catch (error, stack) {
      reportUnexpectedError(error.runtimeType, stack);
      return null;
    }
  }

  @override
  Future<void> dismissNotice(LoginNotice notice) =>
      _local.dismissNotice(notice);

  @override
  Future<Result<AuthSignInOutcome>> signIn({
    required String username,
    required String password,
  }) async {
    if (_busy || _pendingSession != null) {
      return const FailureResult(ConflictFailure());
    }
    _busy = true;
    try {
      final normalizedUsername = username.trim();
      if (normalizedUsername.isEmpty || password.isEmpty) {
        return const FailureResult(
          ValidationFailure(code: 'AUTH_CREDENTIALS_REQUIRED'),
        );
      }
      _epoch++;
      currentChallenge = null;
      _challengeOwner = null;
      return await _guard(() async {
        final company = stagedCompany ?? _local.readCompany();
        final epoch = _epoch;
        final generation = _sessions.version;
        final exchange = await _remote.signIn(
          company: company,
          username: normalizedUsername,
          password: password,
          deviceToken: _local.deviceTokenFor(company.code, normalizedUsername),
        );
        _ensureOperation(epoch, generation, company.code);
        if (exchange case LoginMfaChallenge()) {
          _challengeOwner = (
            company: company.code,
            epoch: epoch,
            generation: generation,
          );
          return currentChallenge = AuthMfaRequired(
            transactionId: exchange.transactionId,
            receiver: exchange.receiver,
            expiresInSeconds: exchange.expiresInSeconds,
          );
        }
        return _completeSession(
          session: (exchange as LoginSession).session,
          companyCode: company.code,
          epoch: epoch,
          generation: generation,
        );
      });
    } finally {
      _busy = false;
    }
  }

  @override
  Future<Result<AuthSessionReady>> verifyOtp({
    required String transactionId,
    required String otp,
  }) async {
    if (_busy || _pendingSession != null) {
      return const FailureResult(ConflictFailure());
    }
    _busy = true;
    try {
      if (transactionId.trim().isEmpty || otp.trim().isEmpty) {
        return const FailureResult(ValidationFailure(code: 'OTP_REQUIRED'));
      }
      return await _guard(() async {
        _ensureMfa(transactionId);
        final company = stagedCompany ?? _local.readCompany();
        final epoch = _epoch;
        final generation = _sessions.version;
        final session = await _remote.verifyOtp(
          company: company,
          transactionId: transactionId,
          otp: otp.trim(),
        );
        _ensureOperation(epoch, generation, company.code);
        return _completeSession(
          session: session,
          companyCode: company.code,
          epoch: epoch,
          generation: generation,
        );
      });
    } finally {
      _busy = false;
    }
  }

  @override
  Future<Result<void>> resendOtp(String transactionId) async {
    if (_busy) return const FailureResult(ConflictFailure());
    _busy = true;
    try {
      if (transactionId.trim().isEmpty) {
        return const FailureResult(
          ValidationFailure(code: 'OTP_TRANSACTION_REQUIRED'),
        );
      }
      return await _guard(() async {
        _ensureMfa(transactionId);
        final company = stagedCompany ?? _local.readCompany();
        final epoch = _epoch;
        final generation = _sessions.version;
        final challenge = await _remote.resendOtp(
          company: company,
          transactionId: transactionId,
        );
        _ensureOperation(epoch, generation, company.code);
        if (challenge != null) {
          currentChallenge = AuthMfaRequired(
            transactionId: challenge.transactionId,
            receiver: challenge.receiver,
            expiresInSeconds: challenge.expiresInSeconds,
          );
        }
      });
    } finally {
      _busy = false;
    }
  }

  @override
  Future<Result<void>> recoverPassword(String username) async {
    if (_busy) return const FailureResult(ConflictFailure());
    _busy = true;
    try {
      final normalized = username.trim();
      if (normalized.isEmpty) {
        return const FailureResult(
          ValidationFailure(code: 'USERNAME_REQUIRED'),
        );
      }
      return await _guard(
        () => _remote.recoverPassword(
          company: stagedCompany ?? _local.readCompany(),
          username: normalized,
        ),
      );
    } finally {
      _busy = false;
    }
  }

  @override
  Future<Result<void>> verifyCredentials({
    required String username,
    required String password,
  }) async {
    if (_busy) return const FailureResult(ConflictFailure());
    _busy = true;
    try {
      if (username.trim().isEmpty || password.isEmpty) {
        return const FailureResult(
          ValidationFailure(code: 'AUTH_CREDENTIALS_REQUIRED'),
        );
      }
      return await _guard(() async {
        final company = stagedCompany ?? _local.readCompany();
        final epoch = _epoch;
        final generation = _sessions.version;
        final exchange = await _remote.signIn(
          company: company,
          username: username.trim(),
          password: password,
          deviceToken: _local.deviceToken,
        );
        _ensureOperation(epoch, generation, company.code);
        if (exchange is LoginMfaChallenge) {
          throw const ApiException(
            ApiExceptionType.badResponse,
            statusCode: 409,
            code: 'MFA_REQUIRED',
          );
        }
      });
    } finally {
      _busy = false;
    }
  }

  @override
  Future<Result<void>> signOut() async {
    if (_busy) return const FailureResult(ConflictFailure());
    _busy = true;
    try {
      return await _guard(() async {
        final credentials = _local.groupCredentials();
        for (final member in credentials) {
          if (member.token.isEmpty) continue;
          try {
            await _remote.signOut(
              company: member.company,
              accessToken: member.token,
            );
          } on ApiException catch (error) {
            // A previously revoked member can return 401 when a partial group
            // logout is retried. Other failures remain visible to the caller.
            if (error.statusCode != 401) rethrow;
          }
        }
        _ensureActive();
        await _local.clearActiveAndAccount(_sessions);
        currentChallenge = null;
        _challengeOwner = null;
        onInvalidated?.call();
      });
    } finally {
      _busy = false;
    }
  }

  @override
  Future<Result<void>> clearSession() {
    _pendingSession = null;
    onInvalidated?.call();
    _epoch++;
    currentChallenge = null;
    _challengeOwner = null;
    return _guard(() => _local.clearActive(_sessions));
  }

  @override
  Future<Result<void>> invalidateSession() async {
    _pendingSession = null;
    _epoch++;
    _sessions.invalidate();
    onInvalidated?.call();
    return const Success<void>(null);
  }

  Future<AuthSessionReady> _completeSession({
    required AuthSessionData session,
    required String companyCode,
    required int epoch,
    required int generation,
  }) async {
    _ensureOperation(epoch, generation, companyCode);
    final committed = _sessions.beginSession();
    // Drain older serialized token writes before changing the installed tenant.
    await _sessions.readAccessToken();
    _ensureOperation(epoch, committed, companyCode);
    await commitStagedCompany?.call(session);
    _ensureOperation(epoch, committed, companyCode);
    try {
      await _local.saveActive(session, _sessions, version: committed);
      _ensureOperation(epoch, committed, companyCode);
      _pendingSession = (
        session: session,
        company: companyCode,
        epoch: epoch,
        generation: committed,
        adding: addingAccount,
      );
      currentChallenge = null;
      return const AuthSessionReady(AuthStatus.authenticated);
    } catch (_) {
      _pendingSession = null;
      if (_sessions.isCurrent(committed)) {
        await _local.clearActive(_sessions);
        onInvalidated?.call();
      }
      rethrow;
    }
  }

  Future<void> commitPreparedSession() async {
    final pending = _pendingSession;
    if (pending == null) return;
    _ensureOperation(pending.epoch, pending.generation, pending.company);
    await _local.saveAccountCopy(
      pending.session,
      pending.company,
      ensureActive: () =>
          _ensureOperation(pending.epoch, pending.generation, pending.company),
      adding: pending.adding,
    );
    if (_pendingSession == pending) {
      _pendingSession = null;
      preserveGroupOnSignIn = false;
    }
  }

  Future<void> rollbackPreparedSession() async {
    final pending = _pendingSession;
    _pendingSession = null;
    if (pending != null && _sessions.isCurrent(pending.generation)) {
      await _local.clearActive(_sessions);
      onInvalidated?.call();
    }
  }

  Future<Result<T>> _guard<T>(Future<T> Function() operation) async {
    try {
      return Success(await operation());
    } on ApiException catch (error) {
      final normalized = _normalizedFailure(error);
      return FailureResult(FailureMapper.from(normalized));
    } on Object catch (error, stack) {
      reportUnexpectedError(error.runtimeType, stack);
      return const FailureResult(UnknownFailure());
    }
  }

  ApiException _normalizedFailure(ApiException error) {
    final message = error.message?.toLowerCase() ?? '';
    if (error.statusCode == 401 ||
        message.contains('username not found') ||
        message.contains('bad credentials') ||
        message.contains('bad client credentials')) {
      return const ApiException(
        ApiExceptionType.badResponse,
        statusCode: 401,
        code: 'INVALID_CREDENTIALS',
      );
    }
    final authCode = _authErrorCode(error);
    if (authCode != null) {
      return ApiException(
        ApiExceptionType.badResponse,
        statusCode: error.statusCode ?? 400,
        code: authCode,
      );
    }
    return error;
  }

  String? _authErrorCode(ApiException error) {
    const codes = {
      'OTP_INVALID',
      'OTP_LOCKED',
      'OTP_EXPIRED',
      'RESEND_INVALID',
    };
    final candidates = [error.code, error.message];
    for (final candidate in candidates) {
      if (candidate == null) continue;
      final upper = candidate.toUpperCase();
      for (final code in codes) {
        if (upper.contains(code)) return code;
      }
    }
    return null;
  }

  void _ensureMfa(String transactionId) {
    final owner = _challengeOwner;
    if (owner == null || currentChallenge?.transactionId != transactionId) {
      throw const ApiException(
        ApiExceptionType.badResponse,
        statusCode: 400,
        code: 'RESEND_INVALID',
      );
    }
    _ensureOperation(owner.epoch, owner.generation, owner.company);
  }

  void _ensureOperation(int epoch, int generation, String company) {
    _ensureActive();
    if (_epoch != epoch ||
        !_sessions.isCurrent(generation) ||
        (stagedCompany ?? _local.readCompany()).code != company) {
      throw const ApiException(ApiExceptionType.cancelled);
    }
  }

  void _ensureActive() {
    if (_disposed) throw const ApiException(ApiExceptionType.cancelled);
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    _pendingSession = null;
  }
}
