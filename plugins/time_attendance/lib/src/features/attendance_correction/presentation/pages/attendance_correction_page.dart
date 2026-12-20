import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:intl/intl.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/presentation/attendance_time_formatters.dart';
import '../../../../shared/attendance/domain/attendance_record_repository.dart';
import '../../../../shared/requests/presentation/attendance_request_card.dart';
import '../../domain/entities/attendance_correction.dart';
import '../../domain/entities/attendance_correction_draft.dart';
import '../../domain/entities/attendance_correction_type.dart';
import '../../domain/entities/attendance_correction_type_filter.dart';
import '../../domain/repositories/attendance_correction_repository.dart';
import '../widgets/attendance_correction_card.dart';
import '../widgets/attendance_correction_detail_fields.dart';
import '../widgets/attendance_correction_formatters.dart';
import 'attendance_correction_form_page.dart';

class AttendanceCorrectionPage extends StatelessWidget {
  const AttendanceCorrectionPage({
    super.key,
    required this.repository,
    required this.attachments,
    required this.references,
    required this.contextProvider,
    required this.attendanceRecords,
  });

  final AttendanceCorrectionRepository repository;
  final AttachmentRepository attachments;
  final RequestReferenceRepository references;
  final BusinessContextProvider contextProvider;
  final AttendanceRecordRepository attendanceRecords;

  Widget _form(AttendanceCorrection? request) => AttendanceCorrectionFormPage(
    repository: repository,
    attachments: attachments,
    contextProvider: contextProvider,
    attendanceRecords: attendanceRecords,
    request: request,
  );

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return RequestWorkspacePage<
      AttendanceCorrection,
      AttendanceCorrectionDraft
    >(
      repository: repository,
      attachments: attachments,
      references: references,
      contextProvider: contextProvider,
      title: strings.attendanceCorrection,
      newRequestLabel: strings.newAttendanceCorrection,
      searchHint: strings.searchAttendanceCorrectionRequests,
      additionalFiltersBuilder: (_, query) => [_typeFilter(strings, query)],
      cardBuilder: (request) => AttendanceCorrectionCard(request: request),
      skeletonBuilder: (_) => AttendanceRequestCardSkeleton(
        detail: '${strings.checkInAndCheckOut} · 00:00 – 00:00',
        detailIcon: Icons.schedule_outlined,
        singleDate: true,
      ),
      formBuilder: _form,
      editTitle: strings.editAttendanceCorrection,
      detailFieldsBuilder: (_, request, download) =>
          AttendanceCorrectionDetailFields(
            request: request,
            download: download,
          ),
      detailSkeletonSections: [
        (title: strings.attendanceDetails, fieldCount: 4),
      ],
      summaryFields: (_, request) => [
        (
          label: strings.attendanceDate,
          value: DateFormat.yMMMd(strings.localeName)
              .format(request.attendanceDate),
        ),
        (
          label: strings.correctionType,
          value: formatCorrectionType(request.type, strings),
        ),
        if (request.type.includesCheckIn)
          (
            label: strings.checkIn,
            value: formatAttendanceTime(
              request.checkIn,
              request.attendanceDate,
              strings,
            ),
          ),
        if (request.type.includesCheckOut)
          (
            label: strings.checkOut,
            value: formatAttendanceTime(
              request.checkOut,
              request.attendanceDate,
              strings,
            ),
          ),
      ],
    );
  }

  RequestFilterDefinition _typeFilter(
    TimeAttendanceLocalizations strings,
    RequestQuery query,
  ) {
    final selected = AttendanceCorrectionTypeFilter.read(query);
    final options = [
      for (final type in AttendanceCorrectionType.values)
        AppChoiceOption(
          value: type.wireValue,
          label: formatCorrectionType(type, strings),
        ),
    ];
    final label = switch (selected.length) {
      0 => strings.correctionType,
      1 => options.firstWhere((option) => option.value == selected.first).label,
      _ => '${strings.correctionType} · ${selected.length}',
    };
    return RequestFilterDefinition.choice(
      title: strings.correctionType,
      label: label,
      selectionKey: AttendanceCorrectionTypeFilter.selectionKey,
      selected: selected,
      options: options,
    );
  }
}
