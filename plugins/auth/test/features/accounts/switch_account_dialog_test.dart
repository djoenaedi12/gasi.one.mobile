import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/src/features/accounts/domain/account_key.dart';
import 'package:gasione_plugin_auth/src/features/accounts/presentation/dialogs/switch_account_dialog.dart';
import 'package:gasione_plugin_auth/src/features/login/domain/saved_account.dart';
import 'package:gasione_plugin_auth/src/localization/l10n/auth_localizations.dart';

const _agus = SavedAccount(
  key: AccountKey('GASI', 'agus'),
  displayName: 'Agus Setiawan',
  companyName: 'PT GASI Semarang',
);
const _asep = SavedAccount(
  key: AccountKey('EPC', 'asep'),
  displayName: 'Asep',
  companyName: 'PT EPC Indonesia',
);

Widget _app({
  Future<Result<void>> Function(BuildContext, AccountKey)? onSwitch,
  Future<void> Function(BuildContext)? onAdd,
}) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: const [Locale('en'), Locale('id')],
  localizationsDelegates: const [
    AuthLocalizations.delegate,
    AppLocalizations.delegate,
  ],
  theme: AppTheme.light(),
  home: Scaffold(
    body: Builder(
      builder: (context) => TextButton(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => SwitchAccountDialog(
            accounts: const [_agus, _asep],
            active: _agus.key,
            onSwitch: onSwitch ?? (_, _) async => const Success(null),
            onAdd: onAdd ?? (_) async {},
          ),
        ),
        child: const Text('Open accounts'),
      ),
    ),
  ),
);

Future<void> _openAccounts(WidgetTester tester) async {
  await tester.tap(find.text('Open accounts'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders the accounts in a core-ui dialog', (tester) async {
    await tester.pumpWidget(_app());
    await _openAccounts(tester);

    expect(find.byType(AppDialog), findsOneWidget);
    expect(find.text('Accounts'), findsOneWidget);
    expect(find.byType(AppDialogHeader), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('agus'), findsOneWidget);
    expect(find.text('PT GASI Semarang'), findsOneWidget);
    expect(find.text('asep'), findsOneWidget);
    expect(find.text('PT EPC Indonesia'), findsOneWidget);
    expect(find.byType(CircleAvatar), findsNWidgets(2));
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Add account'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
  });

  testWidgets('keeps the new switch and add-account callbacks', (tester) async {
    AccountKey? switched;
    var added = false;
    await tester.pumpWidget(
      _app(
        onSwitch: (_, account) async {
          switched = account;
          return const Success(null);
        },
        onAdd: (_) async => added = true,
      ),
    );
    await _openAccounts(tester);

    await tester.tap(find.text('asep'));
    await tester.pump();
    expect(switched, _asep.key);

    await tester.tap(find.text('Add account'));
    await tester.pump();
    expect(added, isTrue);
  });

  testWidgets('keeps the dialog open while an account switch is in progress', (
    tester,
  ) async {
    final pending = Completer<Result<void>>();
    await tester.pumpWidget(_app(onSwitch: (_, _) => pending.future));
    await _openAccounts(tester);
    await tester.tap(find.text('asep'));
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(find.byType(AppDialog), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Add account'))
          .onPressed,
      isNull,
    );

    pending.complete(const FailureResult(NetworkFailure()));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
  });
}
