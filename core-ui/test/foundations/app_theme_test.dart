import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  for (final (theme, palette) in [
    (AppTheme.light(), AppColors.light),
    (AppTheme.dark(), AppColors.dark),
  ]) {
    testWidgets('components use the ${palette.brightness.name} base palette', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: AppButton.primary(label: 'Continue', onPressed: () {}),
          ),
        ),
      );
      final context = tester.element(find.byType(Scaffold));
      final resolvedTheme = Theme.of(context);
      expect(resolvedTheme.scaffoldBackgroundColor, palette.background);
      expect(resolvedTheme.dialogTheme.barrierColor, AppColors.scrim);
      expect(resolvedTheme.bottomSheetTheme.modalBarrierColor, AppColors.scrim);
      expect(resolvedTheme.colorScheme.onError, palette.destructiveForeground);
      expect(resolvedTheme.colorScheme.errorContainer, palette.destructiveSoft);
      expect(
        resolvedTheme.colorScheme.onErrorContainer,
        palette.destructiveText,
      );
      expect(context.appColors.primary, palette.primary);
      expect(context.semanticColors.success, palette.success);
      expect(context.semanticColors.onSuccess, palette.successForeground);
      expect(context.semanticColors.successContainer, palette.successSoft);
      expect(context.semanticColors.onSuccessContainer, palette.successText);
      expect(context.semanticColors.warningContainer, palette.warningSoft);
      expect(context.semanticColors.onWarningContainer, palette.warningText);
      expect(context.semanticColors.infoContainer, palette.infoSoft);
      expect(context.semanticColors.onInfoContainer, palette.infoText);
      final button = tester.widget<Material>(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.byType(Material),
        ),
      );
      expect(button.color, palette.primary);
      expect(button.textStyle!.fontWeight, FontWeight.w600);
      expect(tester.getSize(find.byType(FilledButton)).height, 50);
    });
  }
}
