import 'package:flutter/material.dart';

import '../../../../shared/requests/presentation/attendance_request_card.dart';
import '../../../../shared/requests/presentation/attendance_request_formatters.dart';
import '../../domain/entities/flex_hour.dart';

class FlexHourCard extends StatelessWidget {
  const FlexHourCard({super.key, required this.request});
  final FlexHour request;

  @override
  Widget build(BuildContext context) {
    return AttendanceRequestCard(
      request: request,
      detail: formatAttendanceReference(request.shift) ?? '',
      detailIcon: Icons.schedule_outlined,
    );
  }
}
