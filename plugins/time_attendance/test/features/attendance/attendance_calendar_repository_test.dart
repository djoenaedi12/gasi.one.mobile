import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/data/attendance_calendar_repository_impl.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/domain/attendance_calendar.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/domain/attendance_period_summary.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/domain/attendance_record.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/data/attendance_record_repository_impl.dart';

import '../../support/attendance_test_api.dart';

void main() {
  test(
    'summarizes working dates, holidays, flex and approved corrections',
    () async {
      const shift = {
        'name': 'Regular',
        'schedule_in': '08:00:00',
        'schedule_out': '17:00:00',
      };
      final client = AttendanceTestApi(
        respond: (call) => switch (Uri.parse(call.path).path) {
          '/api/v1/employee/schedule/generateShiftSchedule' => [
            for (var day = 14; day <= 21; day++)
              {
                'date': '2026-12-$day',
                'shift': {
                  ...shift,
                  if (day == 19) ...{
                    'cross_day': true,
                    'schedule_in': '22:00:00',
                    'schedule_out': '06:00:00',
                  },
                  if (day == 20) 'day_off': true,
                },
              },
          ],
          '/api/v1/employee/schedule/generateSchedule' => [
            {
              'date': '2026-12-17',
              'schedule': {'override_public_holiday': true},
            },
          ],
          '/api/v1/public-holiday' => attendanceTestPage([
            {'date': '2026-12-15', 'description': 'Public holiday'},
            {'date': '2026-12-17', 'description': 'Working holiday'},
          ]),
          '/api/v1/attendance/flex-hour/getbyemployeeworkflowstatusanddate' => [
            {
              'effective_date': '2026-12-18',
              'expiry_date': '2026-12-18',
              'shift': {
                'name': 'Flex',
                'schedule_in': '09:00:00',
                'schedule_out': '18:00:00',
                'dispensation': true,
                'clock_in_dispensation': 10,
                'clock_out_dispensation': 5,
              },
            },
          ],
          '/api/v1/attendance' => attendanceTestPage([
            for (final (day, time, status) in [
              (14, '08:15:00', 'CHECK_IN'),
              (16, '17:00:00', 'CHECK_OUT'),
              (18, '09:05:00', 'CHECK_IN'),
              (18, '17:49:00', 'CHECK_OUT'),
            ])
              {
                'attendance_date': '2026-12-$day',
                'attendance_record': '2026-12-$day $time',
                'attendance_status': status,
                'employee': {'id': 7},
                'shift': {
                  'name': 'Recorded shift',
                  'schedule_in': '10:00:00',
                  'schedule_out': '19:00:00',
                },
              },
          ]),
          '/api/v1/attendance/correction' => attendanceTestPage([
            {
              'attendance_date': '2026-12-14',
              'workflow_status': 'APPROVED',
              'correction_type': 'CHECK_OUT',
              'check_out': '2026-12-14 16:30:00',
            },
            {
              'attendance_date': '2026-12-17',
              'workflow_status': 'SUBMITTED',
              'correction_type': 'BOTH',
              'check_in': '2026-12-17 08:00:00',
              'check_out': '2026-12-17 17:00:00',
            },
          ]),
          _ => throw StateError('Unexpected request: ${call.path}'),
        },
      );
      addTearDown(client.close);
      final api = RequestApi(
        client: client,
        context: AttendanceTestContext(),
        headers: () => {},
      );
      final repository = AttendanceCalendarRepositoryImpl(api);
      final from = DateTime(2026, 12, 14);
      final to = DateTime(2026, 12, 21);
      final now = DateTime.parse('2026-12-19T12:00:00+07:00').toLocal();
      final calendarResult = await repository.findForPeriod(
        employeeId: 7,
        dateFrom: from,
        dateTo: to,
        now: now,
      );
      final recordsResult = await AttendanceRecordRepositoryImpl(api)
          .findForPeriod(
            employeeId: 7,
            dateFrom: from,
            dateTo: DateTime(2026, 12, 19),
          );
      expect(calendarResult, isA<Success<AttendanceCalendar>>());
      final calendar = (calendarResult as Success<AttendanceCalendar>).data;
      final records =
          (recordsResult as Success<Map<DateTime, AttendanceRecord>>).data;
      final summary = AttendancePeriodSummary.calculate(
        calendar: calendar,
        records: records,
        now: now,
      );
      final correctedDate = DateTime(2026, 12, 14);
      final corrected = calendar.entryFor(
        correctedDate,
        records[correctedDate],
      );
      expect(corrected.record.shift?.name, 'Regular');
      expect(
        corrected.record.checkOut,
        DateTime.parse('2026-12-14T16:30:00+07:00').toLocal(),
      );
      expect(corrected.record.status, AttendanceRecordStatus.checkedOut);
      expect(
        calendar.entryFor(DateTime(2026, 12, 15), null).isNonWorkingDay,
        isTrue,
      );
      final workingHoliday = calendar.entryFor(DateTime(2026, 12, 17), null);
      expect(workingHoliday.holiday?.description, 'Working holiday');
      expect(workingHoliday.isNonWorkingDay, isFalse);
      expect(workingHoliday.record.status, AttendanceRecordStatus.notCheckedIn);
      expect(
        calendar.entryFor(DateTime(2026, 12, 18), null).record.shift?.name,
        'Flex',
      );
      expect(summary.elapsedWorkingDays, 5);
      expect(summary.totalWorkingDays, 6);
      expect(summary.present, 3);
      expect(summary.lateOrEarlyOut, 2);
      expect(summary.incomplete, 1);
      expect(summary.noRecord, 1);
      final attendance = client.calls.singleWhere(
        (call) => call.path.endsWith('/api/v1/attendance'),
      );
      expect(attendance.values['attendanceDate.lte'], '2026-12-19');
      expect(client.calls, hasLength(6));
    },
  );
}
