import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  testWidgets('navigates within date bounds and returns the selected date', (
    tester,
  ) async {
    var selected = DateTime(2026, 12, 10);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AppCalendar(
              firstDate: DateTime(2026, 12),
              lastDate: DateTime(2027, 1, 15),
              selectedDate: selected,
              onDateSelected: (date) => setState(() => selected = date),
              markersForDate: (date) => date.day == 10
                  ? [
                      AppCalendarMarker(
                        label: 'Recorded',
                        color: context.appColors.successText,
                      ),
                    ]
                  : const [],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsOneWidget);
    final calendar = find.byType(AppCalendar);
    await tester.tap(find.descendant(of: calendar, matching: find.text('5')));
    await tester.pumpAndSettle();
    expect(selected, DateTime(2027, 1, 5));
    await tester.tap(find.descendant(of: calendar, matching: find.text('20')));
    await tester.pumpAndSettle();
    expect(selected, DateTime(2027, 1, 5));
    final next = tester.widget<AppIconButton>(
      find.byWidgetPredicate(
        (widget) => widget is AppIconButton && widget.tooltip == 'Next month',
      ),
    );
    expect(next.onPressed, isNull);
  });
  testWidgets('status markers stay below the selected date circle', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final width in [320.0, 390.0]) {
      tester.view.physicalSize = Size(width, 640);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: AppCalendar(
                firstDate: DateTime(2026, 12),
                lastDate: DateTime(2026, 12, 31),
                selectedDate: DateTime(2026, 12, 10),
                onDateSelected: (_) {},
                markersForDate: (date) => date.day == 10
                    ? const [
                        AppCalendarMarker(
                          label: 'Recorded',
                          color: Colors.green,
                        ),
                      ]
                    : const [],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final selectedDecoration = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color ==
                AppColors.light.accent &&
            (widget.decoration as BoxDecoration).shape == BoxShape.circle,
      );
      final marker = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color == Colors.green,
      );
      final circle = tester.getRect(selectedDecoration);
      final dot = tester.getRect(marker);
      expect(dot.top, greaterThanOrEqualTo(circle.bottom + 2));
      expect(tester.takeException(), isNull);
    }
  });
}
