import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:intl/intl.dart';

import '../../../localization/l10n/time_attendance_localizations.dart';
import '../domain/attendance_request.dart';

/// The common identity, status, dates and metadata of an attendance request.
class AttendanceRequestCard extends StatelessWidget {
  const AttendanceRequestCard({
    super.key,
    required this.request,
    required this.detail,
    this.detailIcon,
    this.duration,
  });

  final AttendanceRequest request;
  final String detail;
  final IconData? detailIcon;
  final String? duration;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final labels = RequestLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat('d MMM y', locale);
    final submitted = request.metadata.createdAt;
    return RequestListCard(
      employee: request.assignment
          ? request.assignee ?? request.metadata.employee
          : request.metadata.employee,
      statusBadge: RequestStatusBadge(
        status: request.metadata.status,
        label: request.isPendingApproval ? labels.status('PENDING') : null,
      ),
      primaryText: DateUtils.isSameDay(request.dateFrom, request.dateTo)
          ? date.format(request.dateFrom)
          : '${date.format(request.dateFrom)} – ${date.format(request.dateTo)}',
      primaryTrailingText: duration,
      detail: detail,
      detailIcon: detailIcon,
      requestNumber: request.metadata.number,
      submissionLabel: submitted == null
          ? null
          : strings.submittedAt(
              DateFormat('d MMM y · HH:mm', locale).format(submitted),
            ),
    );
  }
}

class AttendanceRequestCardSkeleton extends StatelessWidget {
  const AttendanceRequestCardSkeleton({
    super.key,
    required this.detail,
    this.detailIcon,
    this.duration,
    this.singleDate = false,
  });

  final String detail;
  final IconData? detailIcon;
  final String? duration;
  final bool singleDate;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return RequestListCard(
      employee: EmployeeIdentity(
        id: 0,
        name: strings.employee,
        number: 'EMP000',
      ),
      statusBadge: RequestStatusBadge(
        status: WorkflowStatus.submitted,
        label: RequestLocalizations.of(context).status('PENDING'),
      ),
      primaryText: singleDate ? '00 MMM 0000' : '00 MMM 0000 – 00 MMM 0000',
      primaryTrailingText: duration,
      detail: detail,
      detailIcon: detailIcon,
      requestNumber: 'REQ-00000000-000',
      submissionLabel: strings.submittedAt('00 MMM 0000 · 00:00'),
    );
  }
}
