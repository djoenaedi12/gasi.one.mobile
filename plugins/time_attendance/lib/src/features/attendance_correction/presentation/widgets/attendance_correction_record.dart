import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/presentation/attendance_time_formatters.dart';
import '../../../../shared/attendance/domain/attendance_record_repository.dart';
import '../../../../shared/attendance/presentation/attendance_record_cubit.dart';

class AttendanceCorrectionRecord extends StatefulWidget {
  const AttendanceCorrectionRecord({
    super.key,
    required this.repository,
    required this.employeeId,
    required this.date,
  });

  final AttendanceRecordRepository repository;
  final int? employeeId;
  final DateTime? date;

  @override
  State<AttendanceCorrectionRecord> createState() =>
      _AttendanceCorrectionRecordState();
}

class _AttendanceCorrectionRecordState
    extends State<AttendanceCorrectionRecord> {
  late final AttendanceRecordCubit _cubit = AttendanceRecordCubit(
    widget.repository,
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(AttendanceCorrectionRecord oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.employeeId != widget.employeeId ||
        oldWidget.date != widget.date) {
      _load();
    }
  }

  void _load() =>
      unawaited(_cubit.load(employeeId: widget.employeeId, date: widget.date));

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AttendanceRecordCubit, AttendanceRecordState>(
        bloc: _cubit,
        builder: (context, state) {
          if (state is AttendanceRecordIdle) return const SizedBox.shrink();
          final strings = TimeAttendanceLocalizations.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              AppText(
                strings.recordedAttendance,
                variant: AppTextVariant.label,
              ),
              switch (state) {
                AttendanceRecordLoading() => AppSkeleton(
                  child: _fields(strings, '00:00', '00:00'),
                ),
                AttendanceRecordReady(:final record) => _fields(
                  strings,
                  formatAttendanceTime(record.checkIn, widget.date, strings),
                  formatAttendanceTime(record.checkOut, widget.date, strings),
                ),
                AttendanceRecordFailed() => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      strings.recordedAttendanceUnavailable,
                      tone: AppTextTone.error,
                    ),
                    AppButton.link(
                      label: RequestLocalizations.of(context).retry,
                      onPressed: _load,
                    ),
                  ],
                ),
                AttendanceRecordIdle() => const SizedBox.shrink(),
              },
            ],
          );
        },
      );

  Widget _fields(
    TimeAttendanceLocalizations strings,
    String checkIn,
    String checkOut,
  ) => AppSummaryFields(
    fields: [
      (label: strings.checkIn, value: checkIn),
      (label: strings.checkOut, value: checkOut),
    ],
  );
}
