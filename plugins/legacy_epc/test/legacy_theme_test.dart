import 'dart:async';

import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/provider/alert_provider.dart';
import 'package:epeoplecare/src/legacy_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  testWidgets('legacy alerts keep their theme above the base application', (
    tester,
  ) async {
    addTearDown(() => Config.navigatorKey = GlobalKey<NavigatorState>());
    final navigator = GlobalKey<NavigatorState>();
    Config.navigatorKey = navigator;
    final base = AppTheme.light();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigator, theme: base, home: const Scaffold()),
    );
    unawaited(
      AlertProvider.showAlertDialog(
        title: 'Legacy notice',
        message: 'Legacy message',
        actions: const [Text('OK')],
      ),
    );
    await tester.pumpAndSettle();
    final dialogTheme = Theme.of(tester.element(find.byType(AlertDialog)));
    expect(dialogTheme.textTheme.titleLarge!.fontWeight, FontWeight.w600);
    expect(dialogTheme.dialogTheme.backgroundColor, AppColors.light.popover);
    expect(
      DefaultTextStyle.of(tester.element(find.text('Legacy notice')))
          .style
          .fontWeight,
      FontWeight.w600,
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('Legacy message')))
          .style
          .fontWeight,
      FontWeight.w400,
    );
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).inputDecorationTheme,
      base.inputDecorationTheme,
    );
  });

  testWidgets('legacy defaults apply only while its page is open', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    const originalPage = Key('new-page');
    const legacyPage = Key('legacy-page');
    final base = AppTheme.light();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        theme: base,
        home: const Scaffold(key: originalPage),
      ),
    );
    ThemeData themeAt(Key key) => Theme.of(tester.element(find.byKey(key)));
    expect(themeAt(originalPage).filledButtonTheme, base.filledButtonTheme);
    navigator.currentState!.push<void>(
      MaterialPageRoute(
        builder: (_) => const LegacyTheme(child: Scaffold(key: legacyPage)),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      themeAt(legacyPage).filledButtonTheme.style!.shape!.resolve({}),
      isA<StadiumBorder>(),
    );
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(themeAt(originalPage).filledButtonTheme, base.filledButtonTheme);
    expect(
      themeAt(originalPage).inputDecorationTheme,
      base.inputDecorationTheme,
    );
  });

  testWidgets('disabled legacy inputs keep their underline border', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const LegacyTheme(
          child: Scaffold(
            body: TextField(
              enabled: false,
              decoration: InputDecoration(
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(width: 0.5, color: Colors.grey),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(width: 0.5, color: Colors.blue),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final decoration = tester
        .widget<InputDecorator>(find.byType(InputDecorator))
        .decoration;
    expect(decoration.enabled, isFalse);
    expect(decoration.border, isA<UnderlineInputBorder>());
    expect(decoration.disabledBorder, isNull);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).style.fontWeight,
      FontWeight.w400,
    );
  });

  testWidgets('legacy calendar weekday labels fit their allocated row', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: LegacyTheme(
          child: Scaffold(
            body: TableCalendar(
              firstDay: DateTime(2026, 1, 1),
              lastDay: DateTime(2026, 12, 31),
              focusedDay: DateTime(2026, 12, 18),
              locale: 'en_US',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final calendar = tester.widget<TableCalendar>(find.byType(TableCalendar));
    final label = tester.renderObject<RenderBox>(find.text('Mon'));
    expect(
      label.getMaxIntrinsicHeight(label.size.width),
      lessThanOrEqualTo(calendar.daysOfWeekHeight),
    );
    expect(tester.takeException(), isNull);
  });

  for (final (theme, palette) in [
    (LegacyTheme.apply(AppTheme.light()), AppColors.light),
    (LegacyTheme.apply(AppTheme.dark()), AppColors.dark),
  ]) {
    testWidgets(
      'native widgets retain ${palette.brightness.name} legacy defaults',
      (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Column(
                children: [
                  FilledButton(
                    onPressed: () {},
                    child: const Text('Native button'),
                  ),
                  TextFormField(controller: controller),
                  const Card(child: Text('Native card')),
                ],
              ),
            ),
          ),
        );
        final button = tester.widget<Material>(
          find.descendant(
            of: find.byType(FilledButton),
            matching: find.byType(Material),
          ),
        );
        expect(button.color, palette.primary);
        expect(button.shape, isA<StadiumBorder>());
        expect(button.textStyle!.fontWeight, FontWeight.w600);
        expect(tester.getSize(find.byType(FilledButton)).height, 50);
        final decoration = tester
            .widget<InputDecorator>(find.byType(InputDecorator))
            .decoration;
        expect(decoration.border, isA<UnderlineInputBorder>());
        expect(decoration.focusedBorder, isNull);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .style
              .fontWeight,
          FontWeight.w400,
        );
        final card = tester.widget<Material>(
          find.descendant(
            of: find.byType(Card),
            matching: find.byType(Material),
          ),
        );
        expect(card.color, palette.card);
        final context = tester.element(find.byType(Scaffold));
        expect(Theme.of(context).scaffoldBackgroundColor, palette.background);
        expect(context.semanticColors.success, palette.success);
      },
    );
  }
}
