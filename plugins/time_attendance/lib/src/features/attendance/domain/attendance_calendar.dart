import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../shared/attendance/domain/attendance_record.dart';
import '../../../shared/attendance/domain/attendance_shift.dart';

final class AttendanceHoliday {
  const AttendanceHoliday({
    required this.isObserved,
    this.description,
    this.isCollectiveLeave = false,
  });

  final bool isObserved;
  final String? description;
  final bool isCollectiveLeave;
}

final class AttendanceLogEntry {
  const AttendanceLogEntry({
    this.record = const AttendanceRecord(),
    this.holiday,
  });

  final AttendanceRecord record;
  final AttendanceHoliday? holiday;

  bool get isNonWorkingDay =>
      holiday?.isObserved == true || record.shift?.dayOff == true;
}

final class AttendanceCorrectionTimes {
  const AttendanceCorrectionTimes({this.checkIn, this.checkOut});

  final DateTime? checkIn;
  final DateTime? checkOut;

  AttendanceRecord apply(AttendanceRecord record) => AttendanceRecord(
    shift: record.shift,
    checkInTransaction: _correct(record.checkInTransaction, checkIn),
    checkOutTransaction: _correct(record.checkOutTransaction, checkOut),
  );

  AttendanceTransaction? _correct(
    AttendanceTransaction? original,
    DateTime? corrected,
  ) => corrected == null
      ? original
      : AttendanceTransaction(
          time: corrected,
          workingLocation: original?.workingLocation,
          location: original?.location,
          attachments: original?.attachments ?? const [],
        );
}

/// The effective employee schedule and approved corrections for a period.
final class AttendanceCalendar {
  const AttendanceCalendar({
    this.shifts = const {},
    this.holidays = const {},
    this.corrections = const {},
  });

  final Map<DateTime, AttendanceShift> shifts;
  final Map<DateTime, AttendanceHoliday> holidays;
  final Map<DateTime, AttendanceCorrectionTimes> corrections;

  Map<DateTime, AttendanceShift> get workingSchedule => {
    for (final entry in shifts.entries)
      if (!entry.value.dayOff && holidays[entry.key]?.isObserved != true)
        entry.key: entry.value,
  };

  AttendanceLogEntry entryFor(DateTime date, AttendanceRecord? original) {
    final actual = original ?? const AttendanceRecord();
    final corrected = corrections[date]?.apply(actual) ?? actual;
    return AttendanceLogEntry(
      record: corrected.withShift(shifts[date]),
      holiday: holidays[date],
    );
  }
}

abstract interface class AttendanceCalendarRepository {
  Future<Result<AttendanceCalendar>> findForPeriod({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
    required DateTime now,
  });
}
