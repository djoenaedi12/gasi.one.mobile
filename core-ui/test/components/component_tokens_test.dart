import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  for (final palette in [AppColors.light, AppColors.dark]) {
    final mode = palette.brightness.name;
    // Deliberately conflicting host styles: components must use their own tokens.
    ThemeData hostTheme({bool useMaterial3 = true}) => ThemeData(
      useMaterial3: useMaterial3,
      brightness: palette.brightness,
      colorSchemeSeed: Colors.purple,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(fontSize: 40),
        titleMedium: TextStyle(fontSize: 40),
        labelLarge: TextStyle(fontSize: 40),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.orange,
          foregroundColor: Colors.pink,
          minimumSize: const Size(0, 100),
        ),
      ),
      inputDecorationTheme: const InputDecorationThemeData(
        filled: true,
        fillColor: Colors.orange,
        enabledBorder: UnderlineInputBorder(),
      ),
    );

    testWidgets(
      'buttons own $mode colors, layout, and disabled/loading states',
      (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: hostTheme(),
            home: Scaffold(
              body: Column(
                children: [
                  AppButton.primary(label: 'Save', onPressed: () => presses++),
                  AppButton.secondary(label: 'Cancel', onPressed: () {}),
                  AppButton.destructive(label: 'Delete', onPressed: () {}),
                  AppButton.outline(label: 'Outline', onPressed: () {}),
                  AppButton.ghost(label: 'Ghost', onPressed: () {}),
                  AppButton.link(label: 'Link', onPressed: () {}),
                  const AppButton.primary(label: 'Disabled', onPressed: null),
                  AppButton.primary(
                    label: 'Loading',
                    isLoading: true,
                    onPressed: () => presses++,
                  ),
                ],
              ),
            ),
          ),
        );

        Material surface(String label) => tester.widget<Material>(
          find
              .descendant(
                of: find.ancestor(
                  of: find.text(label),
                  matching: find.byWidgetPredicate(
                    (widget) => widget is ButtonStyleButton,
                  ),
                ),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(surface('Save').color, palette.primary);
        expect(surface('Save').textStyle!.color, palette.primaryForeground);
        expect(surface('Save').textStyle!.fontSize, 14);
        expect(
          tester.getSize(find.widgetWithText(FilledButton, 'Save')).height,
          50,
        );
        expect(surface('Cancel').color, palette.secondary);
        expect(surface('Cancel').textStyle!.color, palette.secondaryForeground);
        expect(surface('Delete').color, palette.destructive);
        expect(
          surface('Delete').textStyle!.color,
          palette.destructiveForeground,
        );
        expect(surface('Outline').color, Colors.transparent);
        expect(surface('Ghost').color, Colors.transparent);
        expect(surface('Link').textStyle!.color, palette.link);
        expect(surface('Link').textStyle!.decoration, TextDecoration.underline);
        expect(surface('Disabled').color, isNot(palette.primary));
        expect(surface('Loading').color, isNot(surface('Disabled').color));
        expect(surface('Loading').textStyle!.color, palette.primaryForeground);
        await tester.tap(find.text('Save'));
        await tester.tap(find.text('Disabled'), warnIfMissed: false);
        await tester.tap(find.text('Loading'), warnIfMissed: false);
        expect(presses, 1);
        expect(tester.takeException(), isNull);
      },
    );

    for (final useMaterial3 in [false, true]) {
      for (final direction in TextDirection.values) {
        testWidgets(
          'input owns $mode colors in Material ${useMaterial3 ? 3 : 2} ${direction.name}',
          (tester) async {
            final controller = TextEditingController();
            addTearDown(controller.dispose);
            final formKey = GlobalKey<FormState>();
            await tester.pumpWidget(
              MaterialApp(
                theme: hostTheme(useMaterial3: useMaterial3),
                builder: (context, child) =>
                    Directionality(textDirection: direction, child: child!),
                home: Scaffold(
                  body: Form(
                    key: formKey,
                    child: AppTextFormField(
                      controller: controller,
                      label: 'Name',
                      hint: 'Enter name',
                      requiredIndicator: true,
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                  ),
                ),
              ),
            );
            InputDecoration decoration() => tester
                .widget<InputDecorator>(find.byType(InputDecorator))
                .decoration;
            expect(decoration().filled, true);
            expect(decoration().fillColor, palette.card);
            expect(decoration().enabledBorder, isA<OutlineInputBorder>());
            expect(
              decoration().enabledBorder!.borderSide.color,
              palette.border,
            );
            expect(decoration().focusedBorder!.borderSide.color, palette.ring);
            expect(
              decoration().disabledBorder!.borderSide.color,
              palette.border,
            );
            expect(decoration().hintStyle!.color, palette.subtleForeground);
            final editable = tester.widget<EditableText>(
              find.byType(EditableText),
            );
            final typography = AppTypography.of(
              tester.element(find.byType(EditableText)),
            );
            expect(editable.style.color, palette.foreground);
            expect(editable.style.fontSize, typography.bodyLarge!.fontSize);
            expect(editable.cursorColor, palette.ring);
            await tester.tap(find.byType(TextFormField));
            await tester.pumpAndSettle();
            expect(formKey.currentState!.validate(), false);
            await tester.pumpAndSettle();
            expect(
              decoration().focusedErrorBorder!.borderSide.color,
              palette.destructiveText,
            );
            expect(
              tester.widget<Text>(find.text('Required')).style!.color,
              palette.destructiveText,
            );
            // Validation errors stay aligned with the field outline and label.
            final errorRect = tester.getRect(find.text('Required'));
            final fieldRect = tester.getRect(find.byType(InputDecorator));
            expect(
              direction == TextDirection.ltr ? errorRect.left : errorRect.right,
              closeTo(
                direction == TextDirection.ltr
                    ? fieldRect.left
                    : fieldRect.right,
                1,
              ),
            );
            await tester.enterText(find.byType(TextFormField), 'Gasi');
            expect(formKey.currentState!.validate(), true);
            await tester.pumpAndSettle();
            expect(find.text('Required'), findsNothing);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('text and semantic colors work in $mode without AppTheme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: hostTheme(),
          home: const Column(
            children: [
              AppText('Title', variant: AppTextVariant.title),
              AppText('Saved', tone: AppTextTone.success),
              AppText('Invalid', tone: AppTextTone.error),
              AppLabel(text: 'Name', requiredIndicator: true),
            ],
          ),
        ),
      );
      final title = tester.widget<Text>(find.text('Title'));
      expect(title.style!.color, palette.foreground);
      expect(title.style!.fontWeight, FontWeight.w600);
      expect(
        tester.widget<Text>(find.text('Saved')).style!.color,
        palette.successText,
      );
      expect(
        tester.widget<Text>(find.text('Invalid')).style!.color,
        palette.destructiveText,
      );
      final label = tester.widget<Text>(find.text('Name *'));
      expect(label.style!.color, palette.foreground);
      expect(label.style!.fontSize, 14);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('active palette updates when the Flutter theme changes', (
    tester,
  ) async {
    Future<void> show(Brightness brightness) => tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: AppButton.primary(label: 'Save', onPressed: () {}),
      ),
    );
    await show(Brightness.light);
    await tester.pumpAndSettle();
    Material surface() => tester.widget<Material>(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.byType(Material),
      ),
    );
    expect(surface().color, AppColors.light.primary);
    await show(Brightness.dark);
    await tester.pumpAndSettle();
    expect(surface().color, AppColors.dark.primary);
  });
}
