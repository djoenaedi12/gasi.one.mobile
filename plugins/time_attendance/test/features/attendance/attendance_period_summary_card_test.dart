import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_time_attendance/gasione_plugin_time_attendance.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/domain/attendance_period_summary.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/attendance_summary_period.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/widgets/attendance_period_summary_card.dart';

void main() {
  testWidgets('summary captions and counts stay aligned at narrow widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final width in [320.0, 360.0, 390.0]) {
      tester.view.physicalSize = Size(width, 640);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...TimeAttendanceLocalizations.localizationsDelegates,
          ],
          supportedLocales: TimeAttendanceLocalizations.supportedLocales,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: AttendancePeriodSummaryCard(
                period: AttendanceSummaryPeriod.year(DateTime(2026)),
                result: const Success(
                  AttendancePeriodSummary(
                    elapsedWorkingDays: 240,
                    totalWorkingDays: 260,
                    present: 230,
                    noRecord: 10,
                    lateOrEarlyOut: 15,
                    incomplete: 7,
                  ),
                ),
                onSelectPeriod: () {},
                onPrevious: () {},
                onNext: null,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('230 / 10'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      final captions = [
        'Present / No record',
        'Late / Early Out',
        'Incomplete',
      ];
      final top = tester.getTopLeft(find.text(captions.first)).dy;
      for (final caption in captions) {
        final finder = find.text(caption);
        expect(finder, findsOneWidget);
        expect(tester.getTopLeft(finder).dy, closeTo(top, 0.01));
        expect(tester.widget<Text>(finder).maxLines, isNull);
      }
    }
  });
}
