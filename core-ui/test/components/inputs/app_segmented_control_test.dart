import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  for (final palette in [AppColors.light, AppColors.dark]) {
    testWidgets('uses design tokens in ${palette.brightness.name} mode', (
      tester,
    ) async {
      String? selected;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: palette.brightness),
          home: Scaffold(
            body: Center(
              child: AppSegmentedControl<String>(
                value: 'en',
                options: const {'en': 'EN', 'id': 'ID'},
                onChanged: (value) => selected = value,
              ),
            ),
          ),
        ),
      );

      final activeMaterial = tester.widget<Material>(
        find
            .ancestor(of: find.text('EN'), matching: find.byType(Material))
            .first,
      );
      expect(activeMaterial.color, palette.primary);
      expect(
        tester.widget<Text>(find.text('EN')).style!.color,
        palette.primaryForeground,
      );
      expect(
        tester.widget<Text>(find.text('ID')).style!.color,
        palette.mutedForeground,
      );
      expect(
        tester.getSize(find.byType(AppSegmentedControl<String>)),
        const Size(104, 46),
      );

      await tester.tap(find.text('ID'));
      expect(selected, 'id');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('uses compact icon segments inside a narrow app bar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    var selected = 'list';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            appBar: AppTopBar(
              title: 'Attendance',
              actions: [
                Center(
                  child: AppSegmentedControl<String>(
                    value: selected,
                    options: const {
                      'list': 'List view',
                      'calendar': 'Calendar view',
                    },
                    icons: const {
                      'list': Icons.view_list_outlined,
                      'calendar': Icons.calendar_month_outlined,
                    },
                    onChanged: (value) => setState(() => selected = value),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final control = find.byType(AppSegmentedControl<String>);
    expect(tester.getSize(control), const Size(88, 46));
    expect(
      tester.widget<Icon>(find.byIcon(Icons.view_list_outlined)).color,
      AppColors.light.primaryForeground,
    );
    expect(
      tester.widget<Icon>(find.byIcon(Icons.calendar_month_outlined)).color,
      AppColors.light.mutedForeground,
    );
    await tester.tap(find.byTooltip('Calendar view'));
    await tester.pumpAndSettle();
    expect(selected, 'calendar');
    expect(
      tester.widget<Icon>(find.byIcon(Icons.calendar_month_outlined)).color,
      AppColors.light.primaryForeground,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not change while disabled', (tester) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppSegmentedControl<String>(
            value: 'en',
            options: const {'en': 'EN', 'id': 'ID'},
            enabled: false,
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('ID'), warnIfMissed: false);
    expect(selected, isNull);
    expect(tester.takeException(), isNull);
  });
}
