import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/src/features/accounts/domain/account_key.dart';
import 'package:gasione_plugin_auth/src/features/accounts/presentation/sheets/switch_account_sheet.dart';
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
  home: Scaffold(
    body: SwitchAccountSheet(
      accounts: const [_agus, _asep],
      active: _agus.key,
      onSwitch: onSwitch ?? (_, _) async => const Success(null),
      onAdd: onAdd ?? (_) async {},
    ),
  ),
);

void main() {
  testWidgets('renders the legacy-style account sheet', (tester) async {
    await tester.pumpWidget(_app());

    expect(find.text('Accounts'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
    expect(find.text('agus'), findsOneWidget);
    expect(find.text('PT GASI Semarang'), findsOneWidget);
    expect(find.text('asep'), findsOneWidget);
    expect(find.text('PT EPC Indonesia'), findsOneWidget);
    expect(find.byType(CircleAvatar), findsNWidgets(2));
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Add account'), findsOneWidget);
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

    await tester.tap(find.text('asep'));
    await tester.pump();
    expect(switched, _asep.key);

    await tester.tap(find.text('Add account'));
    await tester.pump();
    expect(added, isTrue);
  });
}
