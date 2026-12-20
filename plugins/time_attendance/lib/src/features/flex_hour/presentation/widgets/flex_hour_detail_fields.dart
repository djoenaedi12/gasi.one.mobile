import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/requests/presentation/attendance_request_formatters.dart';
import '../../domain/entities/flex_hour.dart';

class FlexHourDetailFields extends StatelessWidget {
  const FlexHourDetailFields({
    required this.request,
    required this.download,
    super.key,
  });
  final FlexHour request;
  final Future<Result<List<int>>> Function(RequestAttachment) download;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return RequestDetailFields(
      request: request,
      download: download,
      sections: [
        AppFormSection(
          title: strings.workSchedule,
          children: [
            AppDetailValue(
              strings.effectivePeriod,
              formatAttendanceDateRange(
                request.dateFrom,
                request.dateTo,
                strings,
              ),
            ),
            AppDetailValue(
              strings.shift,
              formatAttendanceReference(request.shift),
            ),
          ],
        ),
      ],
    );
  }
}
