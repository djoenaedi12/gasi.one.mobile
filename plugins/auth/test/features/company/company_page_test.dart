import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';
import 'package:gasione_plugin_auth/src/features/company/domain/entities/company_history_entry.dart';
import 'package:gasione_plugin_auth/src/features/company/presentation/pages/company_page.dart';

class _Auth extends Fake implements AuthProvider {
  _Auth(this.select);
  final Future<Result<void>> Function(String) select;
  @override
  Future<Result<void>> selectCompany(String code) => select(code);
}

class _Assets extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage(<String, Object?>{})!;
    }
    return ByteData.sublistView(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jGIoAAAAASUVORK5CYII=',
      ),
    );
  }
}

Widget _app({
  required AuthProvider auth,
  Future<void> Function(BuildContext)? onSelected,
  Future<void> Function(BuildContext, String)? onLanguageChanged,
  List<CompanyHistoryEntry> Function()? loadHistory,
  Locale locale = const Locale('en'),
}) => DefaultAssetBundle(
  bundle: _Assets(),
  child: MaterialApp(
    builder: AppLoading.init(),
    locale: locale,
    supportedLocales: AuthLocalizations.supportedLocales,
    localizationsDelegates: [
      AuthLocalizations.delegate,
      ...AppLocalizations.localizationsDelegates,
    ],
    home: CompanyPage(
      auth: auth,
      onSelected: onSelected ?? (_) async {},
      onLanguageChanged: onLanguageChanged ?? (_, _) async {},
      loadHistory: loadHistory,
    ),
  ),
);

void main() {
  testWidgets('empty code is validated before provider call', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _app(
        auth: _Auth((_) async {
          calls++;
          return const Success<void>(null);
        }),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Enter your company code.'), findsOneWidget);
    expect(calls, 0);
  });

  testWidgets(
    'uppercase entry blocks duplicate submit and hands off after persistence',
    (tester) async {
      final selection = Completer<Result<void>>();
      final codes = <String>[];
      var handoffs = 0;
      await tester.pumpWidget(
        _app(
          auth: _Auth((code) {
            codes.add(code);
            return selection.future;
          }),
          onSelected: (_) async {
            handoffs++;
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'acme');
      await tester.tap(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pump();
      expect(codes, ['ACME']);
      expect(handoffs, 0);
      expect(
        tester.widget<AppTextFormField>(find.byType(AppTextFormField)).enabled,
        isFalse,
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      selection.complete(const Success<void>(null));
      await tester.pumpAndSettle();
      expect(handoffs, 1);
    },
  );

  testWidgets('API failure opens a result dialog and permits retry', (
    tester,
  ) async {
    var calls = 0;
    final retry = Completer<Result<void>>();
    await tester.pumpWidget(
      _app(
        auth: _Auth((_) async {
          calls++;
          if (calls == 1) return const FailureResult(NetworkFailure());
          return retry.future;
        }),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'ACME');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to connect. Check your internet connection.'),
      findsOneWidget,
    );
    expect(find.byType(AppResultContent), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      'ACME',
    );
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(calls, 2);
    retry.complete(const FailureResult(NotFoundFailure()));
    await tester.pumpAndSettle();
    expect(find.text('Company code not found.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AppResultContent), findsNothing);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      'ACME',
    );
  });

  testWidgets('a cancelled request does not show an error dialog', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        auth: _Auth((_) async => const FailureResult<void>(CancelledFailure())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'ACME');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(AppResultContent), findsNothing);
    expect(find.text('The request was cancelled.'), findsNothing);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      'ACME',
    );
  });

  testWidgets('recent company uses the shared AppCard', (tester) async {
    await tester.pumpWidget(
      _app(
        auth: _Auth((_) async => const Success<void>(null)),
        loadHistory: () => [
          CompanyHistoryEntry(
            code: 'ACME',
            name: 'Acme',
            lastUsedAt: DateTime(2026),
            accountCount: 1,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppCard), findsOneWidget);
  });

  testWidgets('a disposed page does not navigate after a late response', (
    tester,
  ) async {
    final response = Completer<Result<void>>();
    var handoffs = 0;
    await tester.pumpWidget(
      _app(
        auth: _Auth((_) => response.future),
        onSelected: (_) async {
          handoffs++;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'ACME');
    await tester.tap(find.text('Continue'));
    await tester.pumpWidget(const SizedBox.shrink());
    response.complete(const Success<void>(null));
    await tester.pumpAndSettle();
    expect(handoffs, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Indonesian labels and language selection are owned by auth', (
    tester,
  ) async {
    String? selectedLanguage;
    await tester.pumpWidget(
      _app(
        auth: _Auth((_) async => const Success<void>(null)),
        locale: const Locale('id'),
        onLanguageChanged: (_, language) async {
          selectedLanguage = language;
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kode perusahaan'), findsOneWidget);
    expect(find.text('Lanjutkan'), findsOneWidget);
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(selectedLanguage, 'en');
  });
}
