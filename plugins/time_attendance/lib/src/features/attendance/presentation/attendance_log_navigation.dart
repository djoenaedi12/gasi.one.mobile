import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../time_attendance_routes.dart';
import '../domain/attendance_calendar.dart';
import 'cubits/attendance_overview_cubit.dart';
import 'widgets/attendance_log_dialog.dart';

Future<void> openAttendanceLog(
  BuildContext context, {
  required DateTime date,
  required AttendanceLogEntry entry,
  bool allowCorrection = true,
}) async {
  final cubit = context.read<AttendanceOverviewCubit>();
  final requestCorrection = await AttendanceLogDialog.show(
    context,
    date: date,
    today: cubit.state.today,
    record: entry.record,
    holiday: entry.holiday,
    allowCorrection: allowCorrection,
    download: (attachment) => cubit.downloadAttachment(date, attachment),
  );
  if (!allowCorrection || requestCorrection != true || !context.mounted) return;
  await Navigator.of(context)
      .pushNamed<void>(TimeAttendanceRoutes.correctionFormFor(date));
  if (context.mounted) await cubit.load();
}
