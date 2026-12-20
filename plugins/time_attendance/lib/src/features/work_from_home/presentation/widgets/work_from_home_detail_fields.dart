import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/requests/presentation/attendance_request_formatters.dart';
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
    return RequestDetailFields(
      request: request,
      download: download,
      sections: [
        AppFormSection(
          title: strings.dates,
          children: [
            AppDetailValue(
              strings.dateRange,
              formatAttendanceDateRange(
                request.dateFrom,
                request.dateTo,
                strings,
              ),
            ),
            AppDetailValue(
              strings.duration,
              formatWorkFromHomeDuration(request.duration, strings),
            ),
          ],
        ),
        AppFormSection(
          title: strings.workLocationSection,
          children: [
            AppDetailValue(
              strings.workingLocation,
              request.workingLocation?.label,
            ),
            AppDetailValue(strings.location, request.location),
          ],
        ),
      ],
    );
  }
}
