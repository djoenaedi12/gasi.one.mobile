import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:intl/intl.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/requests/presentation/attendance_request_detail_fields.dart';
import '../../domain/entities/attendance_correction.dart';
import 'attendance_correction_formatters.dart';

class AttendanceCorrectionDetailFields extends StatelessWidget {
  const AttendanceCorrectionDetailFields({
    super.key,
    required this.request,
    required this.download,
  });

  final AttendanceCorrection request;
  final Future<Result<List<int>>> Function(RequestAttachment) download;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return AttendanceRequestDetailFields(
      request: request,
      download: download,
      sections: [
        RequestFormSection(
          title: strings.attendanceDetails,
          children: [
            RequestDetailValue(
              strings.attendanceDate,
              DateFormat.yMMMd(strings.localeName)
                  .format(request.attendanceDate),
            ),
            RequestDetailValue(
              strings.correctionType,
              formatCorrectionType(request.type, strings),
            ),
            if (request.type.includesCheckIn)
              RequestDetailValue(
                strings.checkIn,
                formatCorrectionTime(
                  request.checkIn,
                  request.attendanceDate,
                  strings,
                  includeDate: true,
                ),
              ),
            if (request.type.includesCheckOut)
              RequestDetailValue(
                strings.checkOut,
                formatCorrectionTime(
                  request.checkOut,
                  request.attendanceDate,
                  strings,
                  includeDate: true,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
