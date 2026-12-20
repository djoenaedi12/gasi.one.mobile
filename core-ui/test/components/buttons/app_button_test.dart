import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  testWidgets('link places the chevron after the label in reading order', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: Scaffold(
              body: AppButton.link(
                label: 'View all',
                icon: Icons.chevron_right,
                iconAlignment: IconAlignment.end,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final label = tester.getRect(find.text('View all'));
      final icon = tester.getRect(find.byIcon(Icons.chevron_right));
      if (direction == TextDirection.ltr) {
        expect(icon.left, greaterThan(label.right));
      } else {
        expect(icon.right, lessThan(label.left));
      }
    }
  });

  testWidgets('long labels wrap beside an icon within narrow button bounds', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              child: AppButton.primary(
                label: 'Continue to confirmation',
                icon: Icons.check,
                expand: true,
                onPressed: () => presses++,
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final button = tester.getRect(find.byType(FilledButton));
    final label = tester.getRect(find.text('Continue to confirmation'));
    expect(label.left, greaterThanOrEqualTo(button.left));
    expect(label.right, lessThanOrEqualTo(button.right));
    await tester.tap(find.text('Continue to confirmation'));
    expect(presses, 1);
  });

  testWidgets('maps semantic variants to their Material button types', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppButton.primary(label: 'Primary', onPressed: () {}),
              AppButton.secondary(label: 'Secondary', onPressed: () {}),
              AppButton.destructive(label: 'Delete', onPressed: () {}),
              AppButton.destructiveOutline(
                label: 'Cancel request',
                onPressed: () {},
              ),
              AppButton.successOutline(label: 'Approve', onPressed: () {}),
              AppButton.outline(label: 'Outline', onPressed: () {}),
              AppButton.ghost(label: 'Ghost', onPressed: () {}),
              AppButton.link(label: 'Link', onPressed: () {}),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(FilledButton), findsNWidgets(3));
    expect(find.byType(OutlinedButton), findsNWidgets(3));
    expect(find.byType(TextButton), findsNWidgets(2));

    final deleteButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Delete'),
    );
    expect(
      deleteButton.style?.backgroundColor?.resolve({}),
      AppColors.light.destructive,
    );

    final cancelButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Cancel request'),
    );
    expect(
      cancelButton.style?.backgroundColor?.resolve({}),
      Colors.transparent,
    );
    expect(
      cancelButton.style?.foregroundColor?.resolve({}),
      AppColors.light.destructiveText,
    );
    expect(
      cancelButton.style?.side?.resolve({})?.color,
      AppColors.light.destructiveText,
    );

    final approveButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Approve'),
    );
    expect(
      approveButton.style?.backgroundColor?.resolve({}),
      Colors.transparent,
    );
    expect(
      approveButton.style?.foregroundColor?.resolve({}),
      AppColors.light.successText,
    );
    expect(
      approveButton.style?.side?.resolve({})?.color,
      AppColors.light.successText,
    );

    final linkButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Link'),
    );
    expect(
      linkButton.style?.textStyle?.resolve({})?.decoration,
      TextDecoration.underline,
    );
  });

  testWidgets('shows progress and disables interaction while loading', (
    tester,
  ) async {
    var pressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton.primary(
            label: 'Save',
            isLoading: true,
            onPressed: () => pressed = true,
          ),
        ),
      ),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(
      button.style?.backgroundColor?.resolve({WidgetState.disabled}),
      isNot(AppColors.light.primary),
    );
    expect(pressed, isFalse);
  });
}
