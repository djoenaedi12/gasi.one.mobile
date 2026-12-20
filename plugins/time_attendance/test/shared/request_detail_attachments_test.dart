import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/data/models/attendance_correction_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance_correction/presentation/widgets/attendance_correction_detail_fields.dart';
import 'package:gasione_plugin_time_attendance/src/features/flex_hour/data/models/flex_hour_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/flex_hour/presentation/widgets/flex_hour_detail_fields.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/data/models/work_from_home_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/presentation/widgets/work_from_home_detail_fields.dart';
import 'package:gasione_plugin_time_attendance/src/localization/l10n/time_attendance_localizations.dart';

import '../features/attendance_correction/attendance_correction_fixture.dart';
import '../features/flex_hour/flex_hour_fixture.dart';
import '../features/work_from_home/work_from_home_model_test.dart'
    show workFromHomeJson;

void main() {
  testWidgets(
    'details show an empty attachment message for all attendance features',
    (tester) async {
      Future<Result<List<int>>> download(RequestAttachment attachment) async =>
          throw StateError('No attachment should be downloaded.');
      Map<String, dynamic> emptyAttachments(Map<String, dynamic> json) => {
        ...json,
        'attachment': null,
        'medias': [],
      };
      final fields = [
        WorkFromHomeDetailFields(
          request: WorkFromHomeModel.decode(
            emptyAttachments(workFromHomeJson()),
          ),
          download: download,
        ),
        FlexHourDetailFields(
          request: FlexHourModel.decode(emptyAttachments(flexHourJson())),
          download: download,
        ),
        AttendanceCorrectionDetailFields(
          request: AttendanceCorrectionModel.decode(
            emptyAttachments(correctionJson()),
          ),
          download: download,
        ),
      ];
      for (final details in fields) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              AppLocalizations.delegate,
              RequestLocalizations.delegate,
              TimeAttendanceLocalizations.delegate,
            ],
            supportedLocales: TimeAttendanceLocalizations.supportedLocales,
            home: Scaffold(body: SingleChildScrollView(child: details)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Attachments'), findsOneWidget);
        expect(find.text('No attachments'), findsOneWidget);
        expect(find.byType(ExpansionTile), findsNothing);
      }
    },
  );

  testWidgets('details display attached files with the read-only label style', (
    tester,
  ) async {
    Future<Result<List<int>>> download(RequestAttachment attachment) async =>
        const FailureResult(NetworkFailure());
    final fields = [
      WorkFromHomeDetailFields(
        request: WorkFromHomeModel.decode(workFromHomeJson()),
        download: download,
      ),
      FlexHourDetailFields(
        request: FlexHourModel.decode(flexHourJson()),
        download: download,
      ),
      AttendanceCorrectionDetailFields(
        request: AttendanceCorrectionModel.decode(correctionJson()),
        download: download,
      ),
    ];
    for (final details in fields) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
            RequestLocalizations.delegate,
            TimeAttendanceLocalizations.delegate,
          ],
          supportedLocales: TimeAttendanceLocalizations.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: details)),
        ),
      );
      await tester.pumpAndSettle();
      final label = tester.widget<AppText>(
        find.widgetWithText(AppText, 'Attachments'),
      );
      expect(label.variant, AppTextVariant.bodySmall);
      expect(label.tone, AppTextTone.muted);
      expect(find.text('evidence.pdf'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('evidence.pdf')).dy -
            tester.getBottomLeft(find.text('Attachments')).dy,
        closeTo(AppSpacing.xs, 1),
      );
      expect(find.byType(ExpansionTile), findsNothing);
      expect(find.byIcon(Icons.attach_file), findsNothing);
    }
  });
}
