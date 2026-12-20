import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../domain/attendance_calendar.dart';
import '../../domain/attendance_period_data.dart';
import 'attendance_log_row.dart';

class AttendanceFullLogCard extends StatelessWidget {
  const AttendanceFullLogCard({
    super.key,
    required this.today,
    required this.data,
    required this.onRecordTap,
  });

  final DateTime today;
  final AttendancePeriodData data;
  final void Function(DateTime, AttendanceLogEntry) onRecordTap;

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    return AppSliverCard(
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: AppText(
              strings.attendanceLog,
              variant: AppTextVariant.title,
            ),
          ),
          SliverList.separated(
            itemCount: data.dates.length,
            separatorBuilder: (context, index) =>
                Divider(height: 1, color: context.appColors.border),
            itemBuilder: (context, index) {
              final date = data.dates[index];
              final entry = data.entryFor(date);
              return Material(
                type: MaterialType.transparency,
                child: AttendanceLogRow(
                  date: date,
                  today: today,
                  entry: entry,
                  onTap: () => onRecordTap(date, entry),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
