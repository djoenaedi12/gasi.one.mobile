import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  for (final palette in [AppColors.light, AppColors.dark]) {
    testWidgets('uses input tokens in ${palette.brightness.name} mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: palette.brightness),
          home: Scaffold(
            body: AppValueField(
              label: 'Company',
              value: 'PT GASI Semarang',
              trailing: AppButton.ghost(
                label: 'Change',
                compact: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final decoration = tester.widget<InputDecorator>(
        find.byType(InputDecorator),
      );
      expect(decoration.decoration.fillColor, palette.card);
      expect(decoration.decoration.enabledBorder, isA<OutlineInputBorder>());
      expect(find.text('Company'), findsOneWidget);
      expect(find.text('PT GASI Semarang'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);
      final rightInset =
          tester.getTopRight(find.byType(InputDecorator)).dx -
          tester.getTopRight(find.text('Change')).dx;
      expect(rightInset, greaterThanOrEqualTo(AppSpacing.sm));
      expect(tester.takeException(), isNull);
    });
  }
}
