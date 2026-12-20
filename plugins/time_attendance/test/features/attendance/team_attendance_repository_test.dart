import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_time_attendance/gasione_plugin_time_attendance.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/domain/team/team_attendance.dart';

import '../../support/attendance_test_api.dart';

void main() {
  test(
    'team schedules are paced and respect holiday and assigned requests',
    () async {
      const date = '2026-12-19';
      final context = AttendanceTestContext();
      final now = DateTime.parse('${date}T10:00:00+07:00').toLocal();
      final scheduleStarts = <Duration>[];
      final stopwatch = Stopwatch()..start();
      final client = AttendanceTestApi(
        respond: (call) {
          switch (Uri.parse(call.path).path) {
            case '/api/v1/employee/subordinate':
              return attendanceTestPage([
                for (var id = 8; id <= 13; id++)
                  {'id': id, 'name': 'Member $id'},
              ]);
            case '/api/v1/attendance':
              expect(call.values['employee.id'], [8, 9, 10, 11, 12, 13]);
              return attendanceTestPage([
                {
                  'attendance_date': date,
                  'attendance_record': '$date 09:00:00',
                  'attendance_status': 'CHECK_IN',
                  'employee': {'id': 11},
                },
              ]);
            case '/api/v1/attendance/correction':
              expect(call.values.containsKey('employee.id'), isFalse);
              return attendanceTestPage([
                {
                  'workflow_status': 'APPROVED',
                  'attendance_date': date,
                  'assignment': true,
                  'employee': {'id': 777},
                  'assignee': {'id': 11},
                  'correction_type': 'CHECK_IN',
                  'check_in': '$date 08:00:00',
                },
              ]);
            case '/api/v1/attendance/flex-hour':
              expect(call.values['effectiveDate.lte'], date);
              expect(call.values['expiryDate.gte'], date);
              expect(call.values.containsKey('employee.id'), isFalse);
              return attendanceTestPage([
                {
                  'workflow_status': 'APPROVED',
                  'effective_date': date,
                  'expiry_date': date,
                  'assignment': true,
                  'employee': {'id': 777},
                  'assignee': {'id': 10},
                  'shift': {
                    'name': 'Flex shift',
                    'schedule_in': '11:00:00',
                    'schedule_out': '19:00:00',
                  },
                },
              ]);
            case '/api/v1/public-holiday':
              return attendanceTestPage([
                {'date': date, 'description': 'Holiday'},
              ]);
            case '/api/v1/employee/schedule/generateShiftWithSchedule':
              expect(call.values['dateFrom'], date);
              expect(call.values['dateTo'], date);
              scheduleStarts.add(stopwatch.elapsed);
              final id = call.values['employee'];
              if (id == 12) {
                throw const ApiException(
                  ApiExceptionType.badResponse,
                  statusCode: 429,
                );
              }
              return [
                {
                  'date': date,
                  'schedule': {'override_public_holiday': id != 9},
                  'shift': {
                    'name': 'Office shift',
                    'schedule_in': '08:00:00',
                    'schedule_out': '17:00:00',
                  },
                },
              ];
            default:
              throw StateError('Unexpected API call: ${call.path}');
          }
        },
      );
      addTearDown(client.close);
      final module = TimeAttendanceFeatureModule(
        api: RequestApi(client: client, context: context, headers: () => {}),
        context: context,
      );
      final result = await module.teamAttendance.loadToday(
        active: context.activeContext!,
        now: now,
        isCancelled: () => false,
      );
      final snapshot = (result as Success<TeamAttendanceSnapshot>).data;
      final members = {
        for (final member in snapshot.members) member.employee.id: member,
      };
      expect(snapshot.members, hasLength(6));
      expect(snapshot.present, 1);
      expect(snapshot.noRecord, 2);
      expect(snapshot.lateOrEarlyOut, 0);
      expect(snapshot.incomplete, 0);
      expect(snapshot.unavailableSchedules, 2);
      expect(snapshot.followUpMembers.map((member) => member.employee.id), [8]);
      expect(members[9]!.entry.isNonWorkingDay, isTrue);
      expect(members[10]!.record.shift?.name, 'Flex shift');
      expect(
        members[11]!.record.checkIn,
        DateTime.parse('${date}T08:00:00+07:00').toLocal(),
      );
      expect(members[12]!.scheduleUnavailable, isTrue);
      expect(members[13]!.scheduleUnavailable, isTrue);
      expect(scheduleStarts, hasLength(5));
      for (var index = 1; index < scheduleStarts.length; index++) {
        expect(
          scheduleStarts[index] - scheduleStarts[index - 1],
          greaterThanOrEqualTo(const Duration(milliseconds: 190)),
        );
      }
    },
  );
}
