import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/requests/presentation/attendance_request_formatters.dart';
import '../../../../shared/requests/presentation/attendance_request_detail_fields.dart';
import '../../domain/entities/work_from_home.dart';
import 'work_from_home_formatters.dart';

class WorkFromHomeDetailFields extends StatelessWidget {
  const WorkFromHomeDetailFields({
    super.key,
    required this.request,
    required this.download,
  });

  final WorkFromHome request;
  final Future<Result<List<int>>> Function(RequestAttachment) download;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return AttendanceRequestDetailFields(
      request: request,
      download: download,
      sections: [
        RequestFormSection(
          title: strings.dates,
          children: [
            RequestDetailValue(
              strings.dateRange,
              formatAttendanceDateRange(
                request.dateFrom,
                request.dateTo,
                strings,
              ),
            ),
            RequestDetailValue(
              strings.duration,
              formatWorkFromHomeDuration(request.duration, strings),
            ),
          ],
        ),
        RequestFormSection(
          title: strings.workLocationSection,
          children: [
            RequestDetailValue(
              strings.workingLocation,
              request.workingLocation?.label,
            ),
            RequestDetailValue(strings.location, request.location),
          ],
        ),
      ],
    );
  }
}
