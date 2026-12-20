// TRANSITION[LEGACY-EPC]: this fixture exercises the current EPC shell.
// When it retires, retain equivalent restart/service-disposal coverage against
// the new shell; remove http from dev_dependencies only if no other tests use it.
import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione/app/app.dart';
import 'package:gasione/app/app_dependencies.dart';
import 'package:gasione/app/app_restart.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart' show AuthRoutes;
import 'package:gasione_plugin_auth/src/features/company/presentation/pages/company_page.dart';
import 'package:gasione_plugin_auth/src/features/login/presentation/pages/login_page.dart';
import 'package:gasione_plugin_auth/src/localization/l10n/auth_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FixtureApi extends ApiClient {
  _FixtureApi(TokenStorage storage)
    : super(tokenStorage: storage, enableRetry: false);
  int closes = 0;
  Completer<Map<String, dynamic>>? restoration;
  int restoreCalls = 0;
  SessionExpiredCallback? sessionExpiredHandler;

  @override
  void setSessionExpiredHandler(SessionExpiredCallback callback) {
    sessionExpiredHandler = callback;
    super.setSessionExpiredHandler(callback);
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? headers,
    dynamic cancelToken,
    bool authenticated = true,
    RequestRetryPolicy retryPolicy = RequestRetryPolicy.readOnly,
  }) {
    if (path.endsWith('/api/v1/system/announcement')) {
      return Future.value({
        'success': true,
        'data': {'content': <Object>[]},
      });
    }
    final pending = restoration;
    if (pending == null) throw StateError('Unexpected tenant GET in fixture');
    restoreCalls++;
    return pending.future;
  }

  @override
  void close() {
    closes++;
    super.close();
  }

  @override
  Future<Map<String, dynamic>> postForm(
    String path, {
    required Map<String, Object?> data,
    Map<String, Object?>? headers,
    dynamic cancelToken,
    bool authenticated = true,
    Set<int> acceptedStatusCodes = const {},
  }) async => {'access_token': 'fixture-access'};
}

class _Notifications extends Fake implements NotificationService {
  final tokens = StreamController<String>.broadcast();
  @override
  Stream<NotificationInteraction> get interactions => const Stream.empty();
  @override
  NotificationInteraction? getInitialInteraction() => null;
  int permissions = 0;
  int disposals = 0;

  @override
  Stream<String> get tokenRefreshes => tokens.stream;
  @override
  Future<String?> getToken() async => 'fixture-token';
  @override
  Future<AppNotificationPermissionStatus> requestPermission() async {
    permissions++;
    return AppNotificationPermissionStatus.authorized;
  }

  @override
  Future<void> dispose() async {
    disposals++;
    await tokens.close();
  }
}

Future<void> _mockLegacyTranslations(WidgetTester tester) async {
  final logo = await tester.runAsync(
    () => rootBundle.load('packages/epeoplecare/assets/img/logo.png'),
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  // The production locale files exceed Flutter's isolate-decoding threshold.
  // Keep this routing fixture small and synchronous inside the fake test clock.
  messenger.setMockMessageHandler('flutter/assets', (message) async {
    final key = utf8.decode(
      message!.buffer.asUint8List(message.offsetInBytes, message.lengthInBytes),
    );
    if (key == 'packages/epeoplecare/assets/img/logo.png' ||
        key == 'packages/gasione_core_ui/assets/branding/logo.png') {
      return logo;
    }
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage(<String, Object?>{});
    }
    if (key.endsWith('.json')) {
      final indonesian = key.endsWith('/id.json');
      return ByteData.sublistView(
        Uint8List.fromList(
          utf8.encode(
            jsonEncode({
              'Welcome to e-PeopleCare': indonesian
                  ? 'Selamat datang di e-PeopleCare'
                  : 'Welcome to e-PeopleCare',
              'Please Sign In With Your Company Code': indonesian
                  ? 'Silakan masuk dengan kode perusahaan Anda'
                  : 'Please Sign In With Your Company Code',
              'Welcome to': 'Welcome to {companyName}',
              'Forgot Password': 'Forgot Password',
              'Username': 'Username',
              'Password': 'Password',
              'Sign In': 'Sign In',
            }),
          ),
        ),
      );
    }
    return null;
  });
  for (final key in [
    'packages/epeoplecare/assets/i18n/en.json',
    'packages/epeoplecare/assets/i18n/id.json',
    'AssetManifest.bin',
  ]) {
    rootBundle.evict(key);
  }
  addTearDown(() {
    messenger.setMockMessageHandler('flutter/assets', null);
    for (final key in [
      'packages/epeoplecare/assets/i18n/en.json',
      'packages/epeoplecare/assets/i18n/id.json',
      'AssetManifest.bin',
    ]) {
      rootBundle.evict(key);
    }
  });
}

void main() {
  testWidgets(
    'auth welcome restores dark status bar icons after a colored app bar',
    (tester) async {
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      addTearDown(tester.view.resetPadding);
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      await _mockLegacyTranslations(tester);
      final dependencies = AppDependencies(
        runtime: const AppRuntime(
          info: AppInfo(
            appName: 'GASI',
            packageName: 'test.gasi',
            version: '1.2.3',
            buildNumber: '4',
          ),
          deviceId: 'existing-device',
          security: DeviceSecurity(unsafeDevice: false, signatureValid: true),
        ),
        notifications: _Notifications(),
        preferences: await SecurePreferences.open(),
        createAuthApi: (tokens, refresh) => _FixtureApi(tokens),
      );
      await tester.pumpWidget(GasioneApp(dependencies: dependencies));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(CompanyPage), findsOneWidget);
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.dark,
      );

      final navigator = dependencies.navigatorKey.currentState!;
      unawaited(
        navigator.push<void>(
          MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(
                backgroundColor: Colors.blue.shade800,
                title: const Text('Legacy settings'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.light,
      );

      unawaited(
        navigator.pushNamedAndRemoveUntil<void>(
          AuthRoutes.welcome,
          (_) => false,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.dark,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets('required update blocks session restore before auth', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await _mockLegacyTranslations(tester);
    final notifications = _Notifications();
    var authClients = 0;
    final dependencies = AppDependencies(
      runtime: const AppRuntime(
        info: AppInfo(
          appName: 'GASI',
          packageName: 'com.gasi.ewf',
          version: '4.14.1',
          buildNumber: '128',
        ),
        deviceId: 'existing-device',
        security: DeviceSecurity(unsafeDevice: false, signatureValid: true),
      ),
      notifications: notifications,
      preferences: await SecurePreferences.open(),
      createAuthApi: (tokens, refresh) {
        authClients++;
        return _FixtureApi(tokens);
      },
      minimumSupportedVersion: '4.15.0',
    );

    await tester.pumpWidget(GasioneApp(dependencies: dependencies));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(AppUpdateRequiredPage), findsOneWidget);
    expect(find.text('4.14.1 (128)'), findsOneWidget);
    expect(find.text('4.15.0'), findsOneWidget);
    expect(find.byType(CompanyPage), findsNothing);
    expect(authClients, 0);
    expect(notifications.permissions, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(notifications.disposals, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving startup disposes services that finish later', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await _mockLegacyTranslations(tester);
    final preferences = await SecurePreferences.open();
    final notifications = _Notifications();
    final prepared = Completer<AppDependencies>();
    late GlobalKey<NavigatorState> navigator;
    var clients = 0;
    await tester.pumpWidget(
      GasioneApp(
        initialize: (key) {
          navigator = key;
          return prepared.future;
        },
      ),
    );
    await tester.pump();
    expect(find.byType(AppSplashPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    prepared.complete(
      AppDependencies(
        navigatorKey: navigator,
        runtime: const AppRuntime(
          info: AppInfo(
            appName: 'GASI',
            packageName: 'test.gasi',
            version: '1.2.3',
            buildNumber: '4',
          ),
          deviceId: 'existing-device',
          security: DeviceSecurity(unsafeDevice: false, signatureValid: true),
        ),
        notifications: notifications,
        preferences: preferences,
        createAuthApi: (tokens, refresh) {
          clients++;
          return _FixtureApi(tokens);
        },
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(clients, 0);
    expect(notifications.disposals, 1);
    expect(notifications.permissions, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'slow session restoration retries on the same client and closes on exit',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({
        'isClient': '1',
        'code': 'ACME',
        'name': 'Acme',
        'url': 'https://tenant.test',
        'client_id': 'client',
        'client_secret': 'secret',
        'isLogin': '1',
        'username': 'employee',
        'access_token': 'token',
        'refresh_token': 'refresh',
      });
      await EasyLocalization.ensureInitialized();
      await _mockLegacyTranslations(tester);
      final notifications = _Notifications();
      final pending = Completer<Map<String, dynamic>>();
      late _FixtureApi client;
      final dependencies = AppDependencies(
        runtime: const AppRuntime(
          info: AppInfo(
            appName: 'GASI',
            packageName: 'test.gasi',
            version: '1.2.3',
            buildNumber: '4',
          ),
          deviceId: 'existing-device',
          security: DeviceSecurity(unsafeDevice: false, signatureValid: true),
        ),
        notifications: notifications,
        preferences: await SecurePreferences.open(),
        createAuthApi: (tokens, refresh) =>
            client = _FixtureApi(tokens)..restoration = pending,
      );
      await http.runWithClient(
        () async {
          await tester.pumpWidget(GasioneApp(dependencies: dependencies));
          await tester.pump();
          final splash = tester.element(find.byType(AppSplashPage));
          final navigator = dependencies.navigatorKey.currentState;
          await tester.pump(const Duration(seconds: 5));
          expect(tester.element(find.byType(AppSplashPage)), same(splash));
          expect(dependencies.navigatorKey.currentState, same(navigator));
          expect(find.byType(MaterialApp), findsOneWidget);
          expect(client.restoreCalls, 1);
          expect(find.byType(CompanyPage), findsNothing);
          pending.completeError(
            const ApiException(
              ApiExceptionType.badResponse,
              statusCode: 503,
              message: 'Sensitive server details',
              transportError: (
                type: 'badResponse',
                cause: null,
                osErrorCode: null,
              ),
            ),
          );
          await tester.pump();
          expect(
            tester.takeException(),
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'startup failed (ApiException, type=badResponse, HTTP 503, '
                  'transport=badResponse)',
            ),
          );
          final retry = Completer<Map<String, dynamic>>();
          client.restoration = retry;
          await tester.tap(find.text('Retry'));
          await tester.pump();
          expect(client.restoreCalls, 2);
          expect(client.closes, 0);
          expect(notifications.permissions, 1);
          expect(tester.element(find.byType(AppSplashPage)), same(splash));
          expect(dependencies.navigatorKey.currentState, same(navigator));
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          expect(client.closes, 1);
          expect(notifications.disposals, 1);
          retry.completeError(const ApiException(ApiExceptionType.cancelled));
          await tester.pump();
          expect(tester.takeException(), isNull);
        },
        () => MockClient(
          (_) async => http.Response(
            jsonEncode({'success': true, 'data': '1.2.3'}),
            200,
          ),
        ),
      );
    },
  );

  for (final statusCode in [401, 403]) {
    testWidgets('rejected restored session opens login for HTTP $statusCode', (
      tester,
    ) async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({
        'isClient': '1',
        'code': 'ACME',
        'name': 'Acme',
        'url': 'https://tenant.test',
        'client_id': 'client',
        'client_secret': 'secret',
        'isLogin': '1',
        'username': 'employee',
        'access_token': 'token',
        'refresh_token': 'refresh',
      });
      await EasyLocalization.ensureInitialized();
      await _mockLegacyTranslations(tester);
      final pending = Completer<Map<String, dynamic>>();
      final preferences = await SecurePreferences.open();
      late _FixtureApi client;
      final dependencies = AppDependencies(
        runtime: const AppRuntime(
          info: AppInfo(
            appName: 'GASI',
            packageName: 'test.gasi',
            version: '1.2.3',
            buildNumber: '4',
          ),
          deviceId: 'existing-device',
          security: DeviceSecurity(unsafeDevice: false, signatureValid: true),
        ),
        notifications: _Notifications(),
        preferences: preferences,
        createAuthApi: (tokens, refresh) =>
            client = _FixtureApi(tokens)..restoration = pending,
      );
      await tester.pumpWidget(GasioneApp(dependencies: dependencies));
      await tester.pump();
      expect(client.restoreCalls, 1);
      if (statusCode == 401) {
        // A rejected token refresh invokes the expiry callback first.
        await client.sessionStore.expire(client.sessionStore.version);
        await client.sessionExpiredHandler!();
      }
      pending.completeError(
        ApiException(ApiExceptionType.badResponse, statusCode: statusCode),
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(AppSplashPage), findsNothing);
      expect(find.text('Retry'), findsNothing);
      expect(dependencies.navigatorKey.currentState!.canPop(), isFalse);
      expect(preferences.getString('isLogin'), '0');
      expect(preferences.getString('access_token'), isNull);
      expect(preferences.getString('code'), 'ACME');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }

  testWidgets('failed service preparation retries in the same application', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await _mockLegacyTranslations(tester);
    final preferences = await SecurePreferences.open();
    final notifications = _Notifications();
    var attempts = 0;
    await tester.pumpWidget(
      GasioneApp(
        initialize: (navigator) async {
          attempts++;
          if (attempts == 1) throw StateError('private initialization failure');
          return AppDependencies(
            navigatorKey: navigator,
            runtime: const AppRuntime(
              info: AppInfo(
                appName: 'GASI',
                packageName: 'test.gasi',
                version: '1.2.3',
                buildNumber: '4',
              ),
              deviceId: 'existing-device',
              security: DeviceSecurity(
                unsafeDevice: true,
                signatureValid: true,
              ),
            ),
            notifications: notifications,
            preferences: preferences,
          );
        },
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isA<StateError>());
    final splash = tester.element(find.byType(AppSplashPage));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('private'), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(attempts, 2);
    expect(tester.element(find.byType(AppSplashPage)), same(splash));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Device Does Not Meet Security Standard'), findsOneWidget);
    expect(
      tester.state<NavigatorState>(find.byType(Navigator)),
      same(navigator),
    );
    expect(notifications.permissions, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(notifications.disposals, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'blocked device never creates legacy shell or starts its services',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      await _mockLegacyTranslations(tester);
      final notifications = _Notifications();
      final dependencies = AppDependencies(
        runtime: const AppRuntime(
          info: AppInfo(
            appName: 'GASI',
            packageName: 'test.gasi',
            version: '1.2.3',
            buildNumber: '4',
          ),
          deviceId: 'existing-device',
          security: DeviceSecurity(unsafeDevice: true, signatureValid: true),
        ),
        notifications: notifications,
        preferences: await SecurePreferences.open(),
        initialLocale: const Locale('en'),
      );
      await http.runWithClient(
        () async {
          await tester.pumpWidget(GasioneApp(dependencies: dependencies));
          await tester.pump(const Duration(seconds: 2));
          await tester.pumpAndSettle();
          expect(
            find.text('Device Does Not Meet Security Standard'),
            findsOneWidget,
          );
          final blockedContext = tester.element(find.byType(Scaffold));
          expect(Theme.of(blockedContext).brightness, Brightness.light);
          expect(
            Theme.of(blockedContext).colorScheme.primary,
            AppColors.light.primary,
          );
          expect(find.byType(CompanyPage), findsNothing);
          expect(dependencies.navigatorKey.currentState, isNotNull);
          expect(notifications.permissions, 0);
          expect(notifications.tokens.hasListener, false);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          expect(notifications.disposals, 1);
          expect(tester.takeException(), isNull);
        },
        () => MockClient(
          (_) => throw StateError('Blocked app started an API call'),
        ),
      );
    },
  );

  for (final language in ['en', 'id']) {
    testWidgets(
      'soft restart retains light core theme and language $language',
      (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        FlutterSecureStorage.setMockInitialValues({});
        SharedPreferences.setMockInitialValues({
          'language': language,
          'cameraPreference': 'system',
        });
        await EasyLocalization.ensureInitialized();
        await _mockLegacyTranslations(tester);
        final preferences = await SecurePreferences.open();
        final notifications = _Notifications();
        final clients = <_FixtureApi>[];
        late AppDependencies dependencies;
        await http.runWithClient(
          () async {
            final services = Completer<AppDependencies>();
            var initializationCalls = 0;
            await tester.pumpWidget(
              GasioneApp(
                initialize: (navigatorKey) {
                  initializationCalls++;
                  dependencies = AppDependencies(
                    navigatorKey: navigatorKey,
                    runtime: const AppRuntime(
                      info: AppInfo(
                        appName: 'GASI',
                        packageName: 'test.gasi',
                        version: '1.2.3',
                        buildNumber: '4',
                      ),
                      deviceId: 'existing-device',
                      security: DeviceSecurity(
                        unsafeDevice: false,
                        signatureValid: true,
                      ),
                    ),
                    notifications: notifications,
                    createAuthApi: (tokens, refresh) {
                      final client = _FixtureApi(tokens);
                      clients.add(client);
                      return client;
                    },
                    preferences: preferences,
                    initialLocale: Locale(language),
                  );
                  return services.future;
                },
              ),
            );
            await tester.pump();
            final splash = tester.element(find.byType(AppSplashPage));
            expect(
              Localizations.of<AuthLocalizations>(splash, AuthLocalizations),
              isNotNull,
            );
            final application = tester.element(find.byType(MaterialApp));
            final navigator = tester.state<NavigatorState>(
              find.byType(Navigator),
            );
            expect(find.byType(CompanyPage), findsNothing);
            services.complete(dependencies);
            await tester.pump();
            await tester.pump();
            expect(tester.element(find.byType(AppSplashPage)), same(splash));
            expect(tester.element(find.byType(MaterialApp)), same(application));
            expect(
              tester.state<NavigatorState>(find.byType(Navigator)),
              same(navigator),
            );
            await tester.pump(const Duration(seconds: 2));
            await tester.pumpAndSettle();
            expect(find.byType(CompanyPage), findsOneWidget);
            final pageTheme = Theme.of(
              tester.element(find.byType(CompanyPage)),
            );
            expect(pageTheme.colorScheme.primary, AppColors.light.primary);
            expect(pageTheme.primaryColor, AppColors.light.primary);
            expect(
              pageTheme.filledButtonTheme,
              AppTheme.light().filledButtonTheme,
            );
            expect(
              pageTheme.inputDecorationTheme,
              AppTheme.light().inputDecorationTheme,
            );
            expect(
              pageTheme.scaffoldBackgroundColor,
              AppColors.light.background,
            );
            expect(pageTheme.extension<AppSemanticColors>(), isNotNull);
            expect(pageTheme.brightness, Brightness.light);
            expect(
              Localizations.localeOf(tester.element(find.byType(CompanyPage)))
                  .languageCode,
              language,
            );
            expect(
              find.text(
                language == 'id'
                    ? 'Di perusahaan mana Anda bekerja?'
                    : 'Which company do you work for?',
              ),
              findsOneWidget,
            );
            expect(initializationCalls, 1);
            expect(find.byType(MaterialApp), findsOneWidget);
            expect(dependencies.navigatorKey.currentState, isNotNull);
            expect(notifications.permissions, 1);
            expect(notifications.disposals, 0);
            expect(clients, hasLength(1));
            final selectedLanguage = language == 'en' ? 'id' : 'en';
            await tester.tap(find.text(selectedLanguage.toUpperCase()));
            await tester.pumpAndSettle();
            expect(preferences.getString('language'), selectedLanguage);
            await preferences.setString('cameraPreference', 'inapp');
            AppRestart.restart(tester.element(find.byType(Scaffold).first));
            await tester.pump();
            await tester.pump(const Duration(seconds: 2));
            await tester.pumpAndSettle();
            expect(clients, hasLength(2));
            expect(clients.first.closes, 1);
            expect(clients.last.closes, 0);
            expect(find.byType(MaterialApp), findsOneWidget);
            expect(dependencies.navigatorKey.currentState, isNotNull);
            expect(preferences.getString('cameraPreference'), 'inapp');
            final restartedTheme = Theme.of(
              tester.element(find.byType(CompanyPage)),
            );
            expect(restartedTheme.brightness, Brightness.light);
            expect(
              Localizations.localeOf(tester.element(find.byType(CompanyPage)))
                  .languageCode,
              selectedLanguage,
            );
            expect(restartedTheme.colorScheme.primary, AppColors.light.primary);
            expect(find.byType(CompanyPage), findsOneWidget);
            expect(initializationCalls, 1);
            expect(notifications.permissions, 1);
            expect(notifications.disposals, 0);
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump();
            expect(notifications.disposals, 1);
            expect(clients.last.closes, 1);
            expect(tester.takeException(), isNull);
          },
          () => MockClient((request) async {
            final data = request.url.path.endsWith('/oauth/token')
                ? <String, Object>{
                    'access_token': 'fixture-access',
                    'refresh_token': 'fixture-refresh',
                    'token_type': 'bearer',
                    'scope': '',
                    'username': 'fixture',
                  }
                : <String, Object>{'success': true, 'data': '1.2.3'};
            return http.Response(jsonEncode(data), 200);
          }),
        );
      },
    );
  }
}
