import 'package:flutter/material.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../domain/entities/work_from_home.dart';
import '../../../../shared/requests/presentation/attendance_request_card.dart';

class WorkFromHomeCard extends StatelessWidget {
  const WorkFromHomeCard({super.key, required this.request});

  final WorkFromHome request;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final duration = request.duration == request.duration.truncateToDouble()
        ? request.duration.toInt().toString()
        : request.duration.toString();
    final location = [
      if (request.workingLocation?.label case final String value)
        if (value.isNotEmpty) value,
      if (request.location.isNotEmpty) request.location,
    ].join(' · ');
    return AttendanceRequestCard(
      request: request,
      duration:
          '$duration ${request.duration == 1 ? strings.day : strings.days}',
      detail: location,
      detailIcon: Icons.home_outlined,
    );
  }
}
