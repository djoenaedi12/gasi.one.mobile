import 'dart:async';
import 'dart:io';

import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../data/datasources/business_context_remote_data_source.dart';
import '../data/repositories/business_context_repository_impl.dart';
import '../data/services/api_device_policy_service.dart';
import '../data/services/backend_push_registration_service.dart';
import '../data/storage/installed_business_context_storage.dart';
import '../domain/entities/business_context.dart';
import '../domain/services/push_registration_service.dart';
import 'business_context_loader.dart';

final class BusinessContextService implements BusinessContextProvider {
  BusinessContextService({
    required ApiClient api,
    required AppRuntime runtime,
    required this.notifications,
    required SecurePreferences preferences,
    required String Function() baseUrl,
    required String Function() language,
    this.onPushRegistered,
    this.onError,
  }) {
    _api = api;
    _preferences = preferences;
    _baseUrl = baseUrl;
    _storage = InstalledBusinessContextStorage(preferences);
    final remote = BusinessContextRemoteDataSource(
      api: api,
      runtime: runtime,
      baseUrl: baseUrl,
      language: language,
      device: '${Platform.operatingSystem}/${Platform.operatingSystemVersion}',
    );
    final repository = BusinessContextRepositoryImpl(remote, _storage);
    _loader = BusinessContextLoader(
      repository,
      ApiDevicePolicyService(remote, runtime),
    );
    _push = BackendPushRegistrationService(remote);
  }

  final PushTokenProvider notifications;
  final void Function(String token)? onPushRegistered;
  final void Function(String operation, Object error, StackTrace stack)?
  onError;

  // Dependencies created once for the lifetime of this service.
  late final BusinessContextLoader _loader;
  late final PushRegistrationService _push;
  late final InstalledBusinessContextStorage _storage;
  late final ApiClient _api;
  late final SecurePreferences _preferences;
  late final String Function() _baseUrl;

  // Resources that must be released by dispose().
  StreamSubscription<String>? _tokenSubscription;
  final _changes = StreamController<ActiveBusinessContext?>.broadcast();

  // The business data currently visible to the application.
  BusinessContext? _current;
  ActiveBusinessContext? _activeContext;
  int? _activeSessionVersion;

  // Lifecycle and concurrency guards. A newer generation cancels older work.
  bool _started = false;
  bool _disposed = false;
  int _generation = 0;
  int _contextRevision = 0;

  @override
  Stream<ActiveBusinessContext?> get contextChanges => _changes.stream;

  @override
  ActiveBusinessContext? get activeContext => _activeContext;

  BusinessContext? get current => _current;

  /// Loads and publishes context for a newly authenticated session.
  Future<BusinessContext> load({
    required String username,
    required bool validateDevice,
    bool refreshCompanyParameters = false,
  }) => _load(
    username: username,
    validateDevice: validateDevice,
    refreshCompanyParameters: refreshCompanyParameters,
    preserveCurrent: false,
  );

  /// Refreshes an installed context without dropping the working snapshot
  /// unless the replacement is fully loaded.
  Future<BusinessContext> refresh({
    required String username,
    bool validateDevice = false,
  }) => _load(
    username: username,
    validateDevice: validateDevice,
    refreshCompanyParameters: false,
    preserveCurrent: true,
  );

  Future<BusinessContext> _load({
    required String username,
    required bool validateDevice,
    required bool refreshCompanyParameters,
    required bool preserveCurrent,
  }) async {
    _ensureNotDisposed();

    // Capture every identity value before the asynchronous request starts.
    // They must still match when the request finishes.
    final generation = ++_generation;
    final company = _readCompanyIdentity();
    final sessionVersion = _api.sessionStore.version;

    if (!preserveCurrent) {
      _clearPublishedContext(notify: true);
    }

    void ensureCurrent() => _ensureLoadIsCurrent(
      generation: generation,
      company: company,
      sessionVersion: sessionVersion,
    );

    final context = await _loader.load(
      username: username,
      validateDevice: validateDevice,
      company: company,
      refreshCompanyParameters: refreshCompanyParameters,
      ensureCurrent: ensureCurrent,
    );
    ensureCurrent();

    _publishContext(
      context: context,
      company: company,
      sessionVersion: sessionVersion,
    );
    unawaited(_registerCurrentToken());
    return context;
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw const ApiException(ApiExceptionType.cancelled);
    }
  }

  CompanyIdentity _readCompanyIdentity() {
    return CompanyIdentity(
      code: _preferences.getString('code') ?? '',
      baseUrl: _baseUrl(),
    );
  }

  void _ensureLoadIsCurrent({
    required int generation,
    required CompanyIdentity company,
    required int sessionVersion,
  }) {
    final currentCompany = _readCompanyIdentity();
    final isCurrent =
        !_disposed &&
        generation == _generation &&
        _api.sessionStore.isCurrent(sessionVersion) &&
        currentCompany.code == company.code &&
        currentCompany.baseUrl == company.baseUrl;

    if (!isCurrent) {
      throw const ApiException(ApiExceptionType.cancelled);
    }
  }

  void _publishContext({
    required BusinessContext context,
    required CompanyIdentity company,
    required int sessionVersion,
  }) {
    final nextRevision = _contextRevision + 1;
    final activeContext = _toActiveContext(context, company, nextRevision);

    // Commit all related values together after validation is complete.
    _current = context;
    _contextRevision = nextRevision;
    _activeContext = activeContext;
    _activeSessionVersion = sessionVersion;
    _changes.add(activeContext);
  }

  void _clearPublishedContext({required bool notify}) {
    _current = null;
    _activeContext = null;
    _activeSessionVersion = null;
    if (notify && !_disposed) {
      _changes.add(null);
    }
  }

  /// Removes the visible context and cancels unfinished context work.
  void clear() {
    _generation++;
    _contextRevision++;
    _clearPublishedContext(notify: true);
  }

  /// Starts listening for push-token changes. Safe to call more than once.
  void start() {
    if (_started || _disposed) return;
    _started = true;
    _tokenSubscription = notifications.tokenRefreshes.listen((token) {
      if (_activeContext != null) {
        unawaited(_register(token));
      }
    });
  }

  Future<void> _registerCurrentToken() async {
    try {
      final token = await notifications.getToken();
      if (token != null && _activeContext != null) {
        await _register(token);
      }
    } catch (error, stack) {
      if (!_disposed) {
        onError?.call('push_registration', error.runtimeType, stack);
      }
    }
  }

  Future<void> _register(String token) async {
    final context = _activeContext;
    final sessionVersion = _activeSessionVersion;
    if (context == null || sessionVersion == null) return;

    try {
      if (!_canUseContext(context, sessionVersion)) return;

      await _push.register(
        token,
        baseUrl: context.company.baseUrl,
        sessionVersion: sessionVersion,
      );
      if (!_canUseContext(context, sessionVersion)) return;

      await _storage.savePushToken(token);
      if (!_canUseContext(context, sessionVersion)) return;

      onPushRegistered?.call(token);
    } catch (error, stack) {
      if (!_disposed) {
        onError?.call('push_registration', error.runtimeType, stack);
      }
    }
  }

  bool _canUseContext(ActiveBusinessContext context, int sessionVersion) {
    return !_disposed &&
        identical(_activeContext, context) &&
        _api.sessionStore.isCurrent(sessionVersion);
  }

  /// Releases listeners and prevents future state publication.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _generation++;
    _clearPublishedContext(notify: false);
    await _tokenSubscription?.cancel();
    await _changes.close();
  }

  ActiveBusinessContext _toActiveContext(
    BusinessContext context,
    CompanyIdentity company,
    int revision,
  ) {
    final employee = context.user.employee;
    if (employee == null) {
      throw const ApiException(ApiExceptionType.invalidResponse);
    }
    return ActiveBusinessContext(
      company: company,
      employee: employee,
      username: context.user.username,
      serverTimezone: context.serverTimezone,
      isManager: context.isManager,
      sessionId: 'business-context-$revision',
      permissions: {
        for (final permission in context.user.permissions)
          BusinessAccess(permission.entity, permission.action),
      },
    );
  }
}
