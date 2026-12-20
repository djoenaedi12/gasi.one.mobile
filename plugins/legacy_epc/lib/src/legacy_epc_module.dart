import 'dart:async';
import 'dart:io';

import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/model/license.dart';
import 'package:epeoplecare/model/user.dart';
import 'package:epeoplecare/model/verification_type.dart';
import 'package:epeoplecare/provider/alert_provider.dart';
import 'package:epeoplecare/provider/appearance_setting_provider.dart';
import 'package:epeoplecare/provider/client_provider.dart';
import 'package:epeoplecare/provider/enum_provider.dart';
import 'package:epeoplecare/provider/preferences_provider.dart';
import 'package:epeoplecare/provider/session_provider.dart';
import 'package:epeoplecare/provider/string_provider.dart';
import 'package:epeoplecare/repository/parameter_repository.dart';
import 'package:epeoplecare/repository/repository.dart';
import 'package:epeoplecare/view/home_page.dart';
import 'package:flutter/material.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';
import 'package:gasione_plugin_business_context/gasione_plugin_business_context.dart';

import 'legacy_theme.dart';

/// TRANSITION[LEGACY-EPC]: hands the new session to existing EPC pages.
/// Auth and business-context services remain the owners of session restoration.
final class LegacyEpcModule {
  LegacyEpcModule({
    required SecurePreferences preferences,
    required this.auth,
    required AppRuntime runtime,
    required PushTokenProvider notifications,
    required GlobalKey<NavigatorState> navigatorKey,
    required String language,
    required this.restartApp,
    required this.directoryUrl,
    required this.directoryToken,
    this.onError,
  }) : _preferences = preferences {
    PreferencesProvider.bind(preferences);
    Config.runtime = runtime;
    Config.notifications = notifications;
    Config.navigatorKey = navigatorKey;
    Config.restartApp = restartApp;
    Config.language = language;
    final camera = preferences.getString('cameraPreference');
    Config.cameraPreference = camera?.isNotEmpty == true
        ? camera!
        : Platform.isIOS
        ? 'inapp'
        : 'system';
    Config.authProvider = auth;
    Config.companyRoute = AuthRoutes.company;
    Config.loginRoute = AuthRoutes.login;
    Config.verifyLocalPin = auth.verifyLocalPin;
    Config.openVerificationSettings = (context) => _openVerification(context);
    Config.openChangePin = (context) =>
        _openVerification(context, changePin: true);
    Config.onLegacySessionExpired = _requestSessionRecovery;
    clearSessionContext();
  }

  final AuthSession auth;
  final SecurePreferences _preferences;
  final VoidCallback restartApp;
  final String directoryUrl;
  final Future<String> Function() directoryToken;
  final void Function(String operation, Object error, StackTrace stack)?
  onError;
  bool _started = false;
  bool _disposed = false;
  int _handoff = 0;
  Future<void> Function()? _recoverSession;

  Future<void> _requestSessionRecovery() async {
    if (_disposed) return;
    await _recoverSession?.call();
  }

  void bindSessionRecovery(Future<void> Function() recoverSession) {
    _recoverSession = recoverSession;
  }

  void bindAccounts({
    required Future<Result<AuthStatus>> Function(AccountKey) switchAccount,
    required Future<void> Function(BuildContext, AuthStatus) onAuthenticated,
  }) {
    Config.openAccounts = (context) => showDialog<void>(
      context: context,
      builder: (_) => AuthAccountsDialog(
        session: auth,
        switchAccount: switchAccount,
        onAuthenticated: onAuthenticated,
      ),
    );
  }

  /// The only data handoff: read installed company/session and use the ready
  /// business snapshot. No login, user lookup, device binding, or push registration.
  Future<void> installBusinessContext(BusinessContext context) async {
    final attempt = ++_handoff;
    final version = auth.tenantApi.sessionStore.version;
    final companyCode = auth.companyCode;
    void checkSession() {
      if (_disposed ||
          attempt != _handoff ||
          !auth.tenantApi.sessionStore.isCurrent(version) ||
          !auth.hasSelectedCompany ||
          !auth.hasActiveSession ||
          auth.companyCode != companyCode ||
          auth.username != context.user.username) {
        throw StateError('The EPC session changed during handoff.');
      }
    }

    checkSession();
    final company = await ClientProvider().getClient('');
    final session = await SessionProvider().getSession('');
    final appearance = await AppearanceSettingProvider().getAppearanceSetting();
    checkSession();
    if (company == null ||
        session == null ||
        session.username != context.user.username) {
      throw StateError('The installed EPC session is incomplete.');
    }
    final user = User.fromJson(context.user.compatibilityPayload);
    if (user == null) throw StateError('The EPC user mapping failed.');
    await Repository().initData();
    checkSession();
    Config.client = company;
    Config.session = session;
    Config.user = user;
    final license = context.license;
    Config.license = license == null
        ? null
        : License(
            license.value,
            license.expiryDate,
            [...license.modules],
            license.companyCode,
            license.hostName,
          );
    Config.appearanceSetting = appearance;
    Config.DEFAULT_COLOR =
        StringProvider.hexToColor(appearance?.colorMobile ?? '') ??
        const Color(0xFF1E88E5);
    Config.DEFAULT_ACCENT_COLOR =
        StringProvider.hexToColor(appearance?.accentColorMobile ?? '') ??
        Colors.white;
    Config.serverTimezone = context.serverTimezone;
    Config.showDisabledMenu = context.showDisabledMenu;
    Config.switchAccount = context.switchAccountEnabled;
    Config.isManager = context.isManager;
    Config.fcmToken = _preferences.getString('fcmToken') ?? '';
    _synchronizeVerification();
  }

  void clearSessionContext() {
    _handoff++;
    Config.session = null;
    Config.user = null;
    Config.license = null;
  }

  void installPushToken(String token) => Config.fcmToken = token;

  void _synchronizeVerification() {
    final method = _preferences.getString('verificationType');
    Config.verificationType = method == null
        ? null
        : EnumProvider.fromString(VerificationType.values, method);
  }

  Future<void> _openVerification(
    BuildContext context, {
    bool changePin = false,
  }) async {
    if (changePin) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              AuthVerificationSettingsPage(session: auth, changePin: true),
        ),
      );
    } else {
      await showDialog<void>(
        context: context,
        builder: (_) => AuthVerificationSettingsDialog(session: auth),
      );
    }
    if (!_disposed) _synchronizeVerification();
  }

  Widget buildHome() {
    _synchronizeVerification();
    return const LegacyTheme(child: HomePage());
  }

  void setLanguage(String language) {
    Config.language = language;
    Repository().setLanguange(language);
  }

  void showCompanyNotices() {
    clearSessionContext();
    Config.client = null;
    Config.isManager = false;
    Config.switchAccount = false;
    AlertProvider.showUpdateAvailableDialog();
  }

  void start() {
    if (_started || _disposed) return;
    _started = true;
    unawaited(
      _checkForUpdates().catchError((Object error, StackTrace stack) {
        if (!_disposed) onError?.call('update_check', error, stack);
      }),
    );
  }

  // TRANSITION[LEGACY-UPDATE]: replace with the host update service, preserving
  // version policy and rate-limit behavior before retiring this implementation.
  Future<void> _checkForUpdates() async {
    try {
      final token = await directoryToken();
      if (_disposed) return;
      final version = await ParameterRepository(
        directoryUrl,
        '',
        '',
        Config.language,
      ).getMobileAppVersion(token);
      if (_disposed || version == null || version.isEmpty) return;
      Config.version = version;
      final available = version.split('.').map(int.tryParse).toList();
      final installed = Config.packageInfo.version
          .split('.')
          .map(int.tryParse)
          .toList();
      if (available.length != 3 ||
          installed.length != 3 ||
          available.contains(null) ||
          installed.contains(null)) {
        return;
      }
      Config.updateAvailable = false;
      for (var index = 0; index < 3; index++) {
        if (available[index]! > installed[index]!) {
          Config.updateAvailable = true;
          break;
        }
        if (available[index]! < installed[index]!) break;
      }
    } catch (error) {
      if (!_disposed && error.toString().contains('429: ')) {
        Config.showRateLimitPopup = true;
      }
      rethrow;
    }
  }

  void dispose() {
    _disposed = true;
    _handoff++;
    if (identical(Config.restartApp, restartApp)) Config.restartApp = null;
    if (identical(Config.authProvider, auth)) {
      clearSessionContext();
      Config.authProvider = null;
      Config.verifyLocalPin = null;
      Config.openVerificationSettings = null;
      Config.openChangePin = null;
      Config.openAccounts = null;
      Config.onLegacySessionExpired = null;
    }
    _recoverSession = null;
  }
}
