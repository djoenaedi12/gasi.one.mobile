import 'package:flutter/material.dart';

enum AttendancePeriodKind { month, year, custom }

final class AttendanceSummaryPeriod {
  const AttendanceSummaryPeriod._(this.kind, this.range);

  factory AttendanceSummaryPeriod.month(DateTime date) =>
      AttendanceSummaryPeriod._(
        AttendancePeriodKind.month,
        DateTimeRange(
          start: DateTime(date.year, date.month),
          end: DateTime(date.year, date.month + 1, 0),
        ),
      );

  factory AttendanceSummaryPeriod.year(DateTime date) =>
      AttendanceSummaryPeriod._(
        AttendancePeriodKind.year,
        DateTimeRange(
          start: DateTime(date.year),
          end: DateTime(date.year, 12, 31),
        ),
      );

  const AttendanceSummaryPeriod.custom(DateTimeRange range)
    : this._(AttendancePeriodKind.custom, range);

  static final firstDate = DateTime(1990);

  final AttendancePeriodKind kind;
  final DateTimeRange range;

  List<DateTime> recentDates(DateTime today) => dates(today, limit: 5);

  List<DateTime> dates(DateTime today, {int? limit}) {
    final end = range.end.isAfter(today) ? today : range.end;
    final dates = <DateTime>[];
    for (var offset = 0; limit == null || offset < limit; offset++) {
      final date = DateTime(end.year, end.month, end.day - offset);
      if (date.isBefore(range.start)) break;
      dates.add(date);
    }
    return dates;
  }

  bool get canNavigate => kind != AttendancePeriodKind.custom;

  bool isCurrent(DateTime today) => switch (kind) {
    AttendancePeriodKind.month =>
      range.start == DateTime(today.year, today.month),
    AttendancePeriodKind.year => range.start == DateTime(today.year),
    AttendancePeriodKind.custom => false,
  };

  AttendanceSummaryPeriod step(int offset) => switch (kind) {
    AttendancePeriodKind.month => AttendanceSummaryPeriod.month(
      DateTime(range.start.year, range.start.month + offset),
    ),
    AttendancePeriodKind.year => AttendanceSummaryPeriod.year(
      DateTime(range.start.year + offset),
    ),
    AttendancePeriodKind.custom => this,
  };
}
