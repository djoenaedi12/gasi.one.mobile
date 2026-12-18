import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_auth/src/features/help/presentation/pages/sign_in_help_page.dart';
import 'package:gasione_plugin_auth/src/localization/l10n/auth_localizations.dart';

Widget _app(Widget home) => MaterialApp(
  theme: AppTheme.light(),
  locale: const Locale('en'),
  supportedLocales: const [Locale('en'), Locale('id')],
  localizationsDelegates: const [
    AuthLocalizations.delegate,
    AppLocalizations.delegate,
  ],
  home: home,
);

void main() {
  testWidgets('help displays and expands the sign-in FAQs', (tester) async {
    await tester.pumpWidget(_app(const SignInHelpPage()));

    expect(find.text('Help & Support'), findsOneWidget);
    expect(find.text('Trouble signing in'), findsOneWidget);
    expect(find.byType(ExpansionTile), findsNWidgets(7));
    expect(find.byType(AppCard), findsOneWidget);
    expect(find.text('Contact'), findsNothing);

    await tester.tap(find.text("I'm signing in for the first time."));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Open the activation link in the email from HR.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
