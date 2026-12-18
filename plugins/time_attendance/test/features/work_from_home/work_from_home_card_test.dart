import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/data/models/work_from_home_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/presentation/widgets/work_from_home_card.dart';
import 'package:gasione_plugin_time_attendance/src/localization/l10n/time_attendance_localizations.dart';

import 'work_from_home_model_test.dart';

Widget _app(WorkFromHomeCard card) => MaterialApp(
  theme: AppTheme.light(),
  localizationsDelegates: const [
    ...GlobalMaterialLocalizations.delegates,
    RequestLocalizations.delegate,
    TimeAttendanceLocalizations.delegate,
  ],
  supportedLocales: TimeAttendanceLocalizations.supportedLocales,
  home: Scaffold(body: card),
);

void main() {
  testWidgets('card presents the remote-work request summary', (tester) async {
    final request = WorkFromHomeModel.decode(
      workFromHomeJson(status: 'SUBMITTED'),
    );

    await tester.pumpWidget(_app(WorkFromHomeCard(request: request)));
    await tester.pumpAndSettle();

    final avatar = find.byType(RequestEmployeeAvatar);
    final name = find.text('Employee');
    final number = find.text('E007');
    final status = find.byType(RequestStatusBadge);
    final divider = find.byType(Divider);
    final dates = find.text('7 Dec 2026 – 8 Dec 2026');
    final days = find.text('2 days');
    final location = find.text('Home · Jakarta');
    final requestNumber = find.text('WFH-0011');
    final submitted = find.text('Submitted 7 Dec 2026 · 09:00');

    expect(find.text('Pending'), findsOneWidget);
    expect(tester.getCenter(avatar).dx, lessThan(tester.getCenter(name).dx));
    expect(tester.getCenter(number).dy, greaterThan(tester.getCenter(name).dy));
    expect(tester.getCenter(status).dx, greaterThan(tester.getCenter(name).dx));
    expect(
      tester.getTopLeft(divider).dy,
      greaterThan(tester.getBottomLeft(number).dy),
    );
    expect(
      tester.getTopLeft(dates).dy,
      greaterThan(tester.getBottomLeft(divider).dy),
    );
    expect(tester.getCenter(days).dx, greaterThan(tester.getCenter(dates).dx));
    expect(
      tester.getTopLeft(location).dy,
      greaterThan(tester.getBottomLeft(dates).dy),
    );
    expect(
      tester.getTopLeft(requestNumber).dy,
      greaterThan(tester.getBottomLeft(location).dy),
    );
    expect(
      tester.getTopLeft(submitted).dy,
      greaterThan(tester.getBottomLeft(requestNumber).dy),
    );
    expect(
      tester.getTopLeft(submitted).dx,
      tester.getTopLeft(requestNumber).dx,
    );
    expect(
      tester.getCenter(find.byIcon(Icons.chevron_right)).dy,
      tester.getCenter(submitted).dy,
    );
    expect(find.byIcon(Icons.schedule_outlined), findsNothing);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('card uses the assigned employee when assignment is active', (
    tester,
  ) async {
    final json = workFromHomeJson(status: 'SUBMITTED')
      ..['assignment'] = true
      ..['assignee'] = {'id': 9, 'name': 'Employee G', 'code': 'EMP107'};

    Future<void> showCard() async {
      await tester.pumpWidget(
        _app(WorkFromHomeCard(request: WorkFromHomeModel.decode(json))),
      );
      await tester.pumpAndSettle();
    }

    await showCard();
    expect(find.text('Employee G'), findsOneWidget);
    expect(find.text('EMP107'), findsOneWidget);
    expect(find.widgetWithText(CircleAvatar, 'EG'), findsOneWidget);
    expect(find.text('Employee'), findsNothing);

    json['assignment'] = false;
    await showCard();
    expect(find.text('Employee'), findsOneWidget);
    expect(find.text('E007'), findsOneWidget);

    json['assignment'] = true;
    json['assignee'] = null;
    await showCard();
    expect(find.text('Employee'), findsOneWidget);
    expect(find.text('E007'), findsOneWidget);
  });

  testWidgets('card handles missing submission time', (tester) async {
    final json = workFromHomeJson(status: 'SUBMITTED');

    Future<void> showCard() async {
      await tester.pumpWidget(
        _app(WorkFromHomeCard(request: WorkFromHomeModel.decode(json))),
      );
      await tester.pumpAndSettle();
    }

    await showCard();
    expect(find.text('Submitted 7 Dec 2026 · 09:00'), findsOneWidget);
    expect(find.byIcon(Icons.schedule_outlined), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);

    (json['workflow'] as Map).remove('apply_date');
    await showCard();
    expect(find.text('Employee'), findsOneWidget);
    expect(find.textContaining('Submitted '), findsNothing);
  });

  testWidgets('status badges use the semantic palette', (tester) async {
    const colors = AppColors.light;
    for (final (status, label, foreground, background) in [
      ('APPROVED', 'Approved', colors.successText, colors.successSoft),
      ('SUBMITTED', 'Pending', colors.warningText, colors.warningSoft),
      (
        'CANCELLED',
        'Cancelled',
        colors.destructiveText,
        colors.destructiveSoft,
      ),
      ('REVOKED', 'Revoked', colors.destructiveText, colors.destructiveSoft),
      ('DRAFTED', 'Draft', colors.mutedForeground, colors.muted),
    ]) {
      await tester.pumpWidget(
        _app(
          WorkFromHomeCard(
            request: WorkFromHomeModel.decode(workFromHomeJson(status: status)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final badge = find.byType(RequestStatusBadge);
      final text = find.descendant(of: badge, matching: find.text(label));
      final surface = find.descendant(
        of: badge,
        matching: find.byType(DecoratedBox),
      );
      final decoration =
          tester.widget<DecoratedBox>(surface).decoration as BoxDecoration;
      expect(decoration.color, background);
      expect(tester.widget<Text>(text).style?.color, foreground);
    }
  });
}
