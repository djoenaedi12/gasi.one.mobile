import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/data/attendance_record_repository_impl.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/domain/attendance_record.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/domain/attendance_record_repository.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/presentation/attendance_record_cubit.dart';

import '../../support/attendance_test_api.dart';

Map<String, Object?> _transaction(
  String status,
  String record, {
  String date = '2026-12-07',
  int employeeId = 7,
}) => {
  'attendance_date': date,
  'attendance_record': record,
  'attendance_status': status,
  'employee': {'id': employeeId},
};

final class _PendingRepository implements AttendanceRecordRepository {
  final requests = <Completer<Result<AttendanceRecord>>>[];

  @override
  Future<Result<AttendanceRecord>> findForDate({
    required int employeeId,
    required DateTime date,
  }) {
    final completer = Completer<Result<AttendanceRecord>>();
    requests.add(completer);
    return completer.future;
  }
}

void main() {
  test('reads first check-in and last check-out from paginated attendance transactions', () async {
    final client = AttendanceTestApi(
      respond: (call) {
        final page = call.values['page'] as int;
        return {
          'content': page == 0
              ? [
                  _transaction('CHECK_IN', '2026-12-07 23:00:00'),
                  _transaction('CHECK_OUT', '2026-12-08 05:00:00'),
                ]
              : [
                  _transaction('CHECK_IN', '2026-12-07 22:00:00'),
                  _transaction('CHECK_OUT', '2026-12-08 06:00:00'),
                  _transaction(
                    'CHECK_IN',
                    '2026-12-07 10:00:00',
                    employeeId: 9,
                  ),
                  _transaction(
                    'CHECK_OUT',
                    '2026-12-09 00:00:00',
                    date: '2026-12-08',
                  ),
                ],
          'number': page,
          'size': 100,
          'total_elements': 6,
          'total_pages': 2,
        };
      },
    );
    addTearDown(client.close);
    final repository = AttendanceRecordRepositoryImpl(
      RequestApi(
        client: client,
        context: AttendanceTestContext(),
        headers: () => {},
      ),
    );
    final result = await repository.findForDate(
      employeeId: 7,
      date: DateTime(2026, 12, 7),
    );
    final record = (result as Success<AttendanceRecord>).data;
    expect(
      record.checkIn,
      DateTime.parse('2026-12-07 22:00:00+07:00').toLocal(),
    );
    expect(
      record.checkOut,
      DateTime.parse('2026-12-08 06:00:00+07:00').toLocal(),
    );
    expect(client.calls, hasLength(2));
    expect(client.calls.first.path, endsWith('/api/v1/attendance'));
    expect(client.calls.first.values['employee.id'], 7);
    expect(client.calls.first.values['attendanceDate'], '2026-12-07');
  });

  test(
    'empty attendance results represent missing check-in and check-out',
    () async {
      final client = AttendanceTestApi(respond: (_) => attendanceTestPage([]));
      addTearDown(client.close);
      final repository = AttendanceRecordRepositoryImpl(
        RequestApi(
          client: client,
          context: AttendanceTestContext(),
          headers: () => {},
        ),
      );
      final result = await repository.findForDate(
        employeeId: 7,
        date: DateTime(2026, 12, 7),
      );
      final record = (result as Success<AttendanceRecord>).data;
      expect(record.checkIn, isNull);
      expect(record.checkOut, isNull);
    },
  );

  test(
    'a late attendance response cannot overwrite a newer date or assignee',
    () async {
      final repository = _PendingRepository();
      final cubit = AttendanceRecordCubit(repository);
      addTearDown(cubit.close);
      final previous = cubit.load(employeeId: 7, date: DateTime(2026, 12, 7));
      final latest = cubit.load(employeeId: 9, date: DateTime(2026, 12, 8));
      final actual = AttendanceRecord(checkIn: DateTime(2026, 12, 8, 8));
      repository.requests.last.complete(Success(actual));
      await latest;
      repository.requests.first.complete(
        Success(AttendanceRecord(checkIn: DateTime(2026, 12, 7, 9))),
      );
      await previous;
      expect((cubit.state as AttendanceRecordReady).record, same(actual));
      await cubit.load(employeeId: null, date: DateTime(2026, 12, 8));
      expect(cubit.state, isA<AttendanceRecordIdle>());
    },
  );
}
