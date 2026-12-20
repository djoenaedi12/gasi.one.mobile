import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:intl/intl.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';
import '../../../../shared/attendance/domain/attendance_record.dart';
import '../../../../shared/attendance/presentation/attendance_time_formatters.dart';
import '../../domain/attendance_calendar.dart';
import 'attendance_log_status_badge.dart';

class AttendanceLogDialog extends StatelessWidget {
  const AttendanceLogDialog({
    super.key,
    required this.date,
    required this.today,
    required this.record,
    this.holiday,
    this.download,
    this.allowCorrection = true,
  });

  final DateTime date;
  final DateTime today;
  final AttendanceRecord record;
  final AttendanceHoliday? holiday;
  final bool allowCorrection;
  final Future<Result<List<int>>> Function(RequestAttachment)? download;

  static Future<bool?> show(
    BuildContext context, {
    required DateTime date,
    required DateTime today,
    required AttendanceRecord record,
    AttendanceHoliday? holiday,
    bool allowCorrection = true,
    Future<Result<List<int>>> Function(RequestAttachment)? download,
  }) => showDialog<bool>(
    context: context,
    builder: (_) => AttendanceLogDialog(
      date: date,
      today: today,
      record: record,
      holiday: holiday,
      allowCorrection: allowCorrection,
      download: download,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final holiday = this.holiday;
    final shiftInfo = holiday?.isObserved == true
        ? strings.attendanceDayOff
        : formatAttendanceShiftInfo(record.shift, date, strings);
    return AppDialog(
      header: AppDialogHeader(
        title: DateFormat('EEE, d MMM y', strings.localeName).format(date),
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
        actions: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 128),
            child: AttendanceLogStatusBadge(
              date: date,
              today: today,
              record: record,
              holiday: holiday,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            children: [
              AppSummaryFieldRow(label: strings.shift, value: shiftInfo ?? '—'),
              if (holiday != null) ...[
                Divider(height: 1, color: context.appColors.borderSubtle),
                AppSummaryFieldRow(
                  label: attendanceHolidayLabel(holiday, strings),
                  value: holiday.description ?? '—',
                ),
              ],
              Divider(height: 1, color: context.appColors.borderSubtle),
              _AttendanceTransactionDetails(
                label: strings.checkIn,
                date: date,
                transaction: record.checkInTransaction,
                download: download,
              ),
              Divider(height: 1, color: context.appColors.borderSubtle),
              _AttendanceTransactionDetails(
                label: strings.checkOut,
                date: date,
                transaction: record.checkOutTransaction,
                download: download,
              ),
            ],
          ),
        ),
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppDialogDivider(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: AppButton.outline(
                    label: MaterialLocalizations.of(context).closeButtonLabel,
                    compact: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xs,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                if (allowCorrection)
                  Expanded(
                    child: AppButton.primary(
                      label: strings.attendanceRequestCorrection,
                      compact: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xs,
                      ),
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceTransactionDetails extends StatelessWidget {
  const _AttendanceTransactionDetails({
    required this.label,
    required this.date,
    required this.transaction,
    required this.download,
  });

  final String label;
  final DateTime date;
  final AttendanceTransaction? transaction;
  final Future<Result<List<int>>> Function(RequestAttachment)? download;

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: AppSpacing.xs,
  );

  @override
  Widget build(BuildContext context) {
    final strings = TimeAttendanceLocalizations.of(context);
    final attachments = transaction?.attachments ?? const [];
    final download = this.download;
    return Column(
      children: [
        AppSummaryFieldRow(
          label: label,
          value: formatAttendanceTime(transaction?.time, date, strings),
          padding: _padding,
        ),
        AppSummaryFieldRow(
          label: strings.workingLocation,
          value: transaction?.workingLocation ?? '—',
          padding: _padding,
        ),
        AppSummaryFieldRow(
          label: strings.location,
          value: transaction?.mapAddress ?? '—',
          padding: _padding,
        ),
        if (download != null && attachments.isNotEmpty)
          AttachmentButton(attachments: attachments, download: download)
        else
          AppSummaryFieldRow(
            label: AppLocalizations.of(context).attachment,
            value: attachments.isEmpty
                ? AppLocalizations.of(context).noAttachments
                : attachments.map((attachment) => attachment.name).join(', '),
            padding: _padding,
          ),
      ],
    );
  }
}
