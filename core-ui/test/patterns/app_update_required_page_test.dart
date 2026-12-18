import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  testWidgets('matches the centered update-required prototype state', (
    tester,
  ) async {
    var updatePressed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AppUpdateRequiredPage(
          installedVersion: '4.14.1 (128)',
          minimumVersion: '4.15.0',
          onUpdateNow: () => updatePressed = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final icon = tester.widget<Icon>(find.byIcon(Icons.download_rounded));
    expect(icon.color, AppColors.light.primary);
    final iconContainer = tester.widget<Container>(
      find.byKey(const Key('update-required-icon-container')),
    );
    expect(
      (iconContainer.decoration! as BoxDecoration).color,
      AppColors.light.secondary,
    );
    expect(find.text('Update Required'), findsOneWidget);
    expect(find.text('Your version'), findsOneWidget);
    expect(find.text('4.14.1 (128)'), findsOneWidget);
    expect(find.text('Minimum supported version'), findsOneWidget);
    expect(find.text('4.15.0'), findsOneWidget);

    final contentCenter = tester.getCenter(
      find.byKey(const Key('update-required-content')),
    );
    final actionTop = tester.getTopLeft(
      find.widgetWithText(AppButton, 'Update now'),
    );
    expect(contentCenter.dy, closeTo(actionTop.dy / 2, 1));

    await tester.tap(find.widgetWithText(AppButton, 'Update now'));
    expect(updatePressed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
