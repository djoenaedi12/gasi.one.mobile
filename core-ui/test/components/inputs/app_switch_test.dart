import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  for (final palette in [AppColors.light, AppColors.dark]) {
    testWidgets('uses design tokens in ${palette.brightness.name} mode', (
      tester,
    ) async {
      var value = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: palette.brightness),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => AppSwitch(
                label: 'Notifications',
                subtitle: 'Receive application updates',
                value: value,
                onChanged: (nextValue) => setState(() => value = nextValue),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Receive application updates'), findsOneWidget);

      var control = tester.widget<Switch>(find.byType(Switch));
      expect(control.trackColor!.resolve({}), palette.surface);
      expect(control.trackOutlineColor!.resolve({}), palette.input);

      await tester.tap(find.byType(Switch));
      await tester.pump();

      expect(value, isTrue);
      control = tester.widget<Switch>(find.byType(Switch));
      expect(
        control.trackColor!.resolve({WidgetState.selected}),
        palette.primary,
      );
      expect(
        control.thumbColor!.resolve({WidgetState.selected}),
        palette.primaryForeground,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('supports a standalone disabled switch', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppSwitch(
            value: false,
            enabled: false,
            onChanged: (_) => calls++,
          ),
        ),
      ),
    );

    final control = tester.widget<Switch>(find.byType(Switch));
    expect(control.onChanged, isNull);
    await tester.tap(find.byType(Switch), warnIfMissed: false);
    expect(calls, 0);
    expect(tester.takeException(), isNull);
  });
}
