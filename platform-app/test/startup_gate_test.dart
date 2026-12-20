import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione/app/startup/startup_gate.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light(),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  for (final (deviceLocale, message, retryLabel) in [
    (
      const Locale('id'),
      'Aplikasi belum dapat disiapkan. Silakan coba lagi.',
      'Coba lagi',
    ),
    (
      const Locale('fr'),
      'Unable to prepare the application. Please try again.',
      'Retry',
    ),
  ]) {
    testWidgets('startup failure and retry use device locale $deviceLocale', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = [deviceLocale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final retry = Completer<String>();
      var attempts = 0;
      await tester.pumpWidget(
        _app(
          StartupGate<String>(
            initialize: () {
              attempts++;
              if (attempts == 1) throw StateError('private startup details');
              return retry.future;
            },
            builder: Text.new,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      final splash = tester.element(find.byType(AppSplashPage));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      expect(find.text(message), findsOneWidget);
      expect(find.textContaining('private'), findsNothing);
      await tester.tap(find.text(retryLabel));
      await tester.tap(find.text(retryLabel));
      await tester.pump();
      expect(attempts, 2);
      expect(tester.element(find.byType(AppSplashPage)), same(splash));
      expect(find.text(retryLabel), findsNothing);
      retry.complete('Ready');
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Ready'), findsOneWidget);
      expect(
        tester.state<NavigatorState>(find.byType(Navigator)),
        same(navigator),
      );
    });
  }

  testWidgets('startup shows connection guidance when API retries fail', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        StartupGate<String>(
          initialize: () async => throw const ApiException(
            ApiExceptionType.network,
            message: 'private transport details',
          ),
          builder: Text.new,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to connect. Check your internet connection.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('private'), findsNothing);
  });

  testWidgets('startup shows forbidden guidance for an HTTP 403', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        StartupGate<String>(
          initialize: () async => throw const ApiException(
            ApiExceptionType.badResponse,
            statusCode: 403,
            message: 'private server response',
          ),
          builder: Text.new,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final strings = AppLocalizations.of(
      tester.element(find.byType(AppSplashPage)),
    );
    expect(find.text(strings.forbiddenError), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('private server response'), findsNothing);
  });

  testWidgets('rebuilding startup does not run preparation twice', (
    tester,
  ) async {
    var calls = 0;
    final result = Completer<String>();
    Future<String> initialize() {
      calls++;
      return result.future;
    }

    Widget app() =>
        _app(StartupGate<String>(initialize: initialize, builder: Text.new));
    await tester.pumpWidget(app());
    final splash = tester.element(find.byType(AppSplashPage));
    await tester.pumpWidget(app());
    expect(calls, 1);
    expect(tester.element(find.byType(AppSplashPage)), same(splash));
    result.complete('Ready');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Ready'), findsOneWidget);
  });

  testWidgets('fast startup keeps its splash for exactly two seconds', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        StartupGate<String>(
          initialize: () async => 'Ready',
          appVersion: '4.15.0',
          builder: Text.new,
        ),
      ),
    );
    final application = tester.element(find.byType(MaterialApp));
    await tester.pump();
    expect(find.text('Version 4.15.0'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1999));
    expect(find.text('Ready'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('Ready'), findsOneWidget);
    expect(tester.element(find.byType(MaterialApp)), same(application));
  });

  testWidgets(
    'slow startup leaves immediately when the complete process finishes',
    (tester) async {
      final result = Completer<String>();
      await tester.pumpWidget(
        _app(
          StartupGate<String>(
            initialize: () => result.future,
            builder: Text.new,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(AppSplashPage), findsOneWidget);
      result.complete('Ready');
      await tester.pump();
      expect(find.text('Ready'), findsOneWidget);
      expect(find.byType(AppSplashPage), findsNothing);
    },
  );

  testWidgets(
    'abandoning startup cancels its timer and ignores late completion',
    (tester) async {
      final result = Completer<String>();
      await tester.pumpWidget(
        _app(
          StartupGate<String>(
            initialize: () => result.future,
            builder: Text.new,
          ),
        ),
      );
      await tester.pumpWidget(const SizedBox());
      result.complete('Ready');
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    },
  );
}
