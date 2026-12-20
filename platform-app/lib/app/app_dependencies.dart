import 'dart:io';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';

import '../firebase_options.dart';
import 'config/auth_directory.dart';

/// Shared services prepared during startup, before session restoration.
/// These instances survive an application shell restart.
class AppDependencies {
  AppDependencies({
    required this.runtime,
    required this.notifications,
    required this.preferences,
    this.initialLocale,
    this.createAuthApi,
    this.authLogoDirectory,
    this.minimumSupportedVersion = const String.fromEnvironment(
      'GASIONE_MINIMUM_SUPPORTED_VERSION',
      defaultValue: String.fromEnvironment('GASIONE_FORCE_UPDATE_VERSION'),
    ),
    GlobalKey<NavigatorState>? navigatorKey,
    AuthDirectoryConfiguration? authDirectory,
  }) : navigatorKey = navigatorKey ?? GlobalKey<NavigatorState>(),
       authDirectory = authDirectory ?? productionAuthDirectory();

  final AppRuntime runtime;
  final NotificationService notifications;
  final SecurePreferences preferences;
  Map<String, Object?> requestHeaders() => {
    'Device': '${Platform.operatingSystem}/${Platform.operatingSystemVersion}',
    'DeviceId': runtime.deviceId,
    'Version': runtime.info.version,
    'Accept-Language': preferences.getString('language') ?? 'en',
  };
  final AuthDirectoryConfiguration authDirectory;
  final ApiClient Function(TokenStorage, TokenRefresher)? createAuthApi;
  final Future<String> Function()? authLogoDirectory;
  final String minimumSupportedVersion;

  final Locale? initialLocale;
  final GlobalKey<NavigatorState> navigatorKey;
  Future<void>? _permissionRequest;
  bool _disposed = false;

  static Future<AppDependencies> initialize({
    GlobalKey<NavigatorState>? navigatorKey,
  }) async {
    // 1. Prepare native/UI prerequisites before reading application state.
    await _preparePlatform();

    // 2. Migrate installed preferences before restoring any application state.
    final preferences = await SecurePreferences.open();

    // 3. Read app/device information and evaluate device security.
    // The host checks this result before creating auth/context services.
    const useMockDeviceSecurity =
        kDebugMode && bool.fromEnvironment('DEV_MOCK_DEVICE_SECURITY');
    final runtime = await AppRuntimeService(
      preferences,
      checkSecurity: useMockDeviceSecurity ? _debugDeviceSecurity : null,
    ).load();

    // 4. Read presentation settings without restoring a user session yet.
    final initialLocale = _readSavedLocale(preferences);

    // 5. Prepare shared push services. Permission is requested by the shell.
    final notifications = await _initializeNotifications();

    return AppDependencies(
      runtime: runtime,
      notifications: notifications,
      preferences: preferences,
      initialLocale: initialLocale,
      navigatorKey: navigatorKey,
    );
  }

  static Future<DeviceSecurity> _debugDeviceSecurity() async =>
      const DeviceSecurityPolicy().evaluate(
        const DeviceSecurityReport(
          jailbroken: false,
          realDevice: true,
          developmentMode: false,
          externalStorage: false,
          signatureValid: true,
        ),
      );

  static Future<void> _preparePlatform() async {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    // COMPAT[ANDROID-CA]: preserve supported devices' certificate trust.
    final certificate = await rootBundle.load('assets/ca/isrgrootx1.pem');
    SecurityContext.defaultContext.setTrustedCertificatesBytes(
      certificate.buffer.asUint8List(
        certificate.offsetInBytes,
        certificate.lengthInBytes,
      ),
    );
  }

  static Locale? _readSavedLocale(SecurePreferences preferences) {
    final language =
        preferences.getString('language') ?? preferences.getString('locale');
    return const ['en', 'id'].contains(language) ? Locale(language!) : null;
  }

  static Future<NotificationService> _initializeNotifications() async {
    final notifications = FirebaseNotificationService(
      // COMPAT[NOTIFICATION-CHANNEL]: retain the installed channel and its user
      // settings beyond EPC removal; a channel change needs its own migration.
      androidChannel: const AndroidNotificationChannel(
        'your channel id',
        'GASI:One notifications',
        description: 'General GASI:One application notifications.',
        importance: Importance.max,
      ),
    );
    try {
      await notifications.initializePush(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return notifications;
    } catch (_) {
      await notifications.dispose();
      rethrow;
    }
  }

  Future<void> requestNotificationPermission() => _permissionRequest ??=
      notifications.requestPermission().then<void>((_) {});

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await notifications.dispose();
  }
}
