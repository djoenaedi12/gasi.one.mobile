import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/src/features/accounts/domain/account_key.dart';
import 'package:gasione_plugin_auth/src/features/login/domain/saved_account.dart';
import 'package:gasione_plugin_auth/src/features/login/presentation/pages/account_selection_page.dart';
import 'package:gasione_plugin_auth/src/localization/l10n/auth_localizations.dart';

Widget _app({required Future<void> Function(SavedAccount) onRemove}) =>
    MaterialApp(
      locale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('id')],
      localizationsDelegates: const [
        AuthLocalizations.delegate,
        AppLocalizations.delegate,
      ],
      home: AccountSelectionPage(
        accounts: const [
          SavedAccount(key: AccountKey('GASI', 'agus'), displayName: 'Agus'),
          SavedAccount(key: AccountKey('GASI', 'asep'), displayName: 'Asep'),
        ],
        companyName: 'PT GASI Semarang',
        onSelected: (_, _) async {},
        onRemove: onRemove,
        onDifferentUser: (_) async {},
        onChangeCompany: (_) async {},
        onLanguageChanged: (_, _) async {},
      ),
    );

void main() {
  testWidgets('renders the saved-account selection layout', (tester) async {
    await tester.pumpWidget(_app(onRemove: (_) async {}));

    expect(find.text('PT GASI Semarang'), findsOneWidget);
    expect(find.text('Who is signing in?'), findsOneWidget);
    expect(find.text('Agus'), findsOneWidget);
    expect(find.text('Asep'), findsOneWidget);
    expect(find.text('Sign in as a different user'), findsOneWidget);
    expect(find.text('Help'), findsOneWidget);
    expect(find.byType(AppCard), findsNWidgets(2));
  });

  testWidgets('confirms before removing an account', (tester) async {
    SavedAccount? removed;
    await tester.pumpWidget(
      _app(onRemove: (account) async => removed = account),
    );

    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('Remove this account from this device?'), findsOneWidget);
    expect(
      find.text(
        'Agus will no longer appear on this device. You can sign in again later.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Remove').last);
    await tester.pumpAndSettle();
    expect(removed?.username, 'agus');
  });
}
