import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:epeoplecare/legacy_epc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';
import 'package:gasione_plugin_time_attendance/gasione_plugin_time_attendance.dart';

import 'app_dependencies.dart';
import 'app_restart.dart';
import 'navigation/app_routes.dart';
import 'navigation/notification_navigation_coordinator.dart';
import 'session/session_coordinator.dart';
import 'startup/app_update_policy.dart';
import 'startup/device_access_gate.dart';
import 'startup/official_store.dart';
import 'startup/startup_gate.dart';

/// Renders startup, authentication, and the authenticated application area.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.loadDependencies,
    required this.navigatorKey,
  });

  final Future<AppDependencies> Function() loadDependencies;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppDependencies? _dependencies;
  SessionCoordinator? _session;
  Map<String, WidgetBuilder> _pages = const {};
  // Auth can be the first destination after startup, so its strings must be
  // available before the asynchronous session installs the complete module.
  AppFeatureRegistry _features = AppFeatureRegistry([
    const FeatureModule(
      id: 'auth',
      localizationsDelegates: [AuthLocalizations.delegate],
      supportedLocales: AuthLocalizations.supportedLocales,
    ),
  ]);
  PickerRegistry _pickers = PickerRegistry(const []);
  NotificationNavigationCoordinator? _notificationNavigation;
  AppUpdateRequirement? _requiredUpdate;
  bool _backgroundServicesScheduled = false;

  AppDependencies get dependencies => _dependencies!;
  SessionCoordinator get session => _session!;
  NotificationNavigationCoordinator get notificationNavigation =>
      _notificationNavigation!;

  Future<AuthStatus?> _initialize() async {
    try {
      final prepared = await widget.loadDependencies();
      if (!mounted) throw const ApiException(ApiExceptionType.cancelled);
      await _installDependencies(prepared);
      if (!mounted) throw const ApiException(ApiExceptionType.cancelled);
      if (!DeviceAccessGate.allows(prepared.runtime.security)) return null;
      final update = const AppUpdatePolicy().evaluate(
        installed: prepared.runtime.info,
        minimumVersion: prepared.minimumSupportedVersion,
      );
      if (update != null) {
        setState(() => _requiredUpdate = update);
        return null;
      }
      if (_session == null) _installSession();
      _startBackgroundServicesAfterFirstFrame(session);
      return await session.restore();
    } catch (error, stack) {
      if (mounted) _reportIssue('startup', error, stack);
      rethrow;
    }
  }

  Future<void> _installDependencies(AppDependencies prepared) async {
    if (_dependencies != null) return;
    setState(() => _dependencies = prepared);
    final language = prepared.preferences.getString('language');
    final locale = const ['en', 'id'].contains(language)
        ? Locale(language!)
        : prepared.initialLocale;
    if (locale != null && locale != context.locale) {
      await context.setLocale(locale);
    }
  }

  void _installSession() {
    final created = SessionCoordinator.create(
      dependencies: dependencies,
      language: context.locale.languageCode,
      restartApp: () => AppRestart.restart(context),
      onAuthenticated: _openPostLogin,
      onSessionInvalidated: _onPrimarySessionInvalidated,
      onError: _reportIssue,
    );
    _configureNavigation(created);
    _configureSessionExpiry(created);
    setState(() => _session = created);
  }

  void _configureNavigation(SessionCoordinator session) {
    final auth = AuthFeatureModule(
      session: session.auth,
      auth: session,
      beginAddAccount: session.beginAddAccount,
      welcome: (_) {
        session.enterLogin();
        _onPrimarySessionInvalidated();
        return _destination(AuthStatus.loginRequired);
      },
      onAuthenticated: _openPostLogin,
      onLanguageChanged: _changeLanguage,
      onLoginEntered: () {
        session.enterLogin();
        _onPrimarySessionInvalidated();
      },
      onCompanyEntered: _enterCompany,
    );
    final requestApi = RequestApi(
      client: session.api,
      context: session.businessContext,
      headers: dependencies.requestHeaders,
    );
    final requests = FeatureModule(
      id: 'requests',
      pickers: [
        attachmentPicker(),
        ...referencePickers(ApiRequestReferenceRepository(requestApi)),
      ],
      localizationsDelegates: const [RequestLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
    );
    _features = AppFeatureRegistry([
      auth,
      requests,
      TimeAttendanceFeatureModule(
        api: requestApi,
        context: session.businessContext,
      ),
    ]);
    _pages = _features.routes;
    _pickers = PickerRegistry(_features.pickers);

    _notificationNavigation = NotificationNavigationCoordinator(
      context: session.businessContext,
      interactions: dependencies.notifications.interactions,
      initialInteraction: dependencies.notifications.getInitialInteraction,
      resolvers: _features.notificationResolvers,
      isRegisteredRoute: (route) => _pages.containsKey(appRoutePath(route)),
      navigate: (destination) {
        unawaited(
          dependencies.navigatorKey.currentState?.pushNamed<void>(
            destination.route,
            arguments: destination.arguments,
          ),
        );
      },
      schedule: (callback) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) callback();
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      },
      onError: _reportIssue,
    );
  }

  void _configureSessionExpiry(SessionCoordinator session) {
    session.api.setSessionExpiredHandler(() async {
      final restoring = session.state.phase == SessionPhase.restoring;
      await session.clearSession();
      // StartupGate uses restore's result to open the login page.
      if (!mounted || restoring) return;
      unawaited(
        dependencies.navigatorKey.currentState?.pushNamedAndRemoveUntil<void>(
          AuthRoutes.login,
          (_) => false,
        ),
      );
    });
  }

  // Background work does not decide the first page. StartupGate waits for
  // _initialize to restore the session before rendering a destination.
  void _startBackgroundServicesAfterFirstFrame(SessionCoordinator session) {
    if (_backgroundServicesScheduled) return;
    _backgroundServicesScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(_session, session)) return;
      session.start();
      notificationNavigation.start();
      unawaited(
        dependencies.requestNotificationPermission().catchError(
          (Object error, StackTrace stack) =>
              _reportIssue('notification_permission', error, stack),
        ),
      );
    });
  }

  Future<void> _openPostLogin(BuildContext context, AuthStatus status) async {
    if (!mounted || !context.mounted) return;
    if (status == AuthStatus.loginRequired) {
      session.enterLogin();
    } else {
      session.acceptAuthStatus(status);
    }

    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => _destination(status)),
      (_) => false,
    );
    notificationNavigation.setReady(session.isBusinessReady);
  }

  Future<void> _changeLanguage(BuildContext context, String language) async {
    if (!await dependencies.preferences.setString('language', language)) {
      throw StateError('Could not save language preference.');
    }
    if (!mounted || !context.mounted) return;
    await context.setLocale(Locale(language));
    session.setLanguage(language);
  }

  void _enterCompany() {
    session.enterCompany();
    _onPrimarySessionInvalidated();
    session.showCompanyNotices();
  }

  void _onPrimarySessionInvalidated() {
    _notificationNavigation?.setReady(false);
  }

  Widget _destination(AuthStatus status) => status == AuthStatus.authenticated
      ? _legacyPage(session, (_) => session.buildHome())
      : AuthPage(
          session: session.auth,
          auth: session,
          status: status,
          onAuthenticated: _openPostLogin,
          onLanguageChanged: _changeLanguage,
          onCompanyEntered: _enterCompany,
        );

  Route<dynamic>? _guardRoute(RouteSettings settings) {
    final activeSession = _session;
    if (activeSession == null) return null;
    final isPublic = isPublicFeatureRoute(
      settings.name,
      _features.publicRoutes,
    );
    if (!isPublic && !activeSession.state.isAuthenticated) {
      final status = activeSession.state.phase == SessionPhase.restoring
          ? !activeSession.auth.hasSelectedCompany
                ? AuthStatus.companyRequired
                : AuthStatus.loginRequired
          : activeSession.state.authStatus;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => _destination(status),
      );
    }
    if (!isPublic &&
        _pages.containsKey(appRoutePath(settings.name)) &&
        !activeSession.isBusinessReady) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (context) =>
            _unavailable(context, () => AppRestart.restart(context)),
      );
    }
    return buildAppRoute(
      settings,
      pages: _pages,
      fallback: (settings) => buildLegacyRoute(
        settings,
        guard: (page) => _legacyPage(activeSession, page),
      ),
    );
  }

  Widget _legacyPage(SessionCoordinator activeSession, WidgetBuilder page) =>
      ValueListenableBuilder<SessionState>(
        valueListenable: activeSession.stateListenable,
        builder: (context, state, _) {
          if (activeSession.canOpenLegacyPages) {
            return page(context);
          }
          if (state.isAuthenticated &&
              (state.legacyBridge == LegacyBridgePhase.installing ||
                  state.legacyBridge == LegacyBridgePhase.recovering)) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return _unavailable(context, () {
            if (activeSession.isBusinessReady) {
              unawaited(activeSession.recoverLegacyBridge());
            } else {
              AppRestart.restart(context);
            }
          });
        },
      );

  Widget _unavailable(BuildContext context, VoidCallback retry) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      body: AppErrorView(
        message: strings.appPreparationFailed,
        actionLabel: strings.retry,
        onAction: retry,
      ),
    );
  }

  @override
  void dispose() {
    final activeSession = _session;
    if (activeSession != null) {
      unawaited(_notificationNavigation?.dispose());
      activeSession.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    navigatorKey: widget.navigatorKey,
    localizationsDelegates: [
      ...context.localizationDelegates,
      ..._features.localizationsDelegates,
      AppLocalizations.delegate,
    ],
    supportedLocales: {
      ...AppLocalizations.supportedLocales,
      ..._features.supportedLocales,
    },
    locale: context.locale,
    theme: AppTheme.light(),
    home: StartupGate<AuthStatus?>(
      initialize: _initialize,
      appVersion: _dependencies?.runtime.info.version,
      builder: (status) => DeviceAccessGate(
        security: dependencies.runtime.security,
        child: _requiredUpdate != null
            ? AppUpdateRequiredPage(
                installedVersion: _requiredUpdate!.installedVersion,
                minimumVersion: _requiredUpdate!.minimumVersion,
                onUpdateNow: openOfficialStore,
              )
            : status == null
            ? const SizedBox.shrink()
            : _destination(status),
      ),
    ),
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      // Pages without an AppBar still need a status bar style after navigation.
      // An AppBar supplies its own overlay style whenever one is visible.
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: context.appColors.brightness,
        statusBarIconBrightness:
            context.appColors.brightness == Brightness.light
            ? Brightness.dark
            : Brightness.light,
      ),
      child: SafeArea(
        bottom: true,
        top: false,
        child: PickerScope(
          launcher: _pickers,
          child: AppLoading.init()(context, child),
        ),
      ),
    ),
    onGenerateRoute: _guardRoute,
  );
}

void _reportIssue(String operation, Object error, StackTrace stack) {
  // Preserve useful stack diagnostics without logging server payloads or tokens.
  final details = switch (error) {
    ApiException(:final type, :final statusCode, :final transportError) => [
      '${error.runtimeType}',
      'type=${type.name}',
      if (statusCode != null) 'HTTP $statusCode',
      if (transportError case (
        :final type,
        :final cause,
        :final osErrorCode,
      )) ...[
        'transport=$type',
        if (cause != null) 'cause=$cause',
        if (osErrorCode != null) 'errno=$osErrorCode',
      ],
    ].join(', '),
    _ => error.runtimeType.toString(),
  };
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: StateError('$operation failed ($details)'),
      stack: stack,
      library: 'gasione',
    ),
  );
}
