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

final class _PendingRepository extends Fake
    implements AttendanceRecordRepository {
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
                  {
                    ..._transaction('CHECK_IN', '2026-12-07 23:00:00'),
                    'attachment': 'later-in.jpg',
                  },
                  {
                    ..._transaction('CHECK_OUT', '2026-12-08 05:00:00'),
                    'attachment': 'earlier-out.jpg',
                  },
                ]
              : [
                  {
                    ..._transaction('CHECK_IN', '2026-12-07 22:00:00'),
                    'attachment': 'first-in.jpg',
                    'working_location': {'name': 'Main office'},
                    'location_str': 'First location',
                  },
                  {
                    ..._transaction('CHECK_OUT', '2026-12-08 06:00:00'),
                    'working_location': {'name': 'Client site'},
                    'location_str': 'Second location',
                    'medias': [
                      {
                        'id': 81,
                        'name': 'last-out.png',
                        'content_type': 'image/png',
                        'size': 50,
                      },
                    ],
                  },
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
    expect(record.checkInAttachments.single.name, 'first-in.jpg');
    expect(record.checkInTransaction?.workingLocation, 'Main office');
    expect(record.checkInTransaction?.location, 'First location');
    expect(record.checkOutTransaction?.workingLocation, 'Client site');
    expect(record.checkOutTransaction?.location, 'Second location');
    expect(record.workingLocation, 'Client site');
    expect(record.checkOutAttachments.single.name, 'last-out.png');
    expect(
      record.withShift(record.shift).checkInAttachments.single.name,
      'first-in.jpg',
    );
    expect(client.calls, hasLength(2));
    expect(client.calls.first.path, endsWith('/api/v1/attendance'));
    expect(client.calls.first.values['employee.id'], 7);
    expect(client.calls.first.values['attendanceDate'], '2026-12-07');
  });

  test('groups the recent period by attendance date and uses actual shift and location', () async {
    final client = AttendanceTestApi(
      respond: (_) => attendanceTestPage([
        {
          ..._transaction('CHECK_IN', '2026-12-07 08:06:00'),
          'shift': {
            'schedule_in': '08:00:00',
            'schedule_out': '17:00:00',
            'dispensation': true,
            'clock_in_dispensation': 5,
          },
          'working_location': {'name': 'Main office'},
          'location_str': 'Main office address',
        },
        _transaction('CHECK_OUT', '2026-12-07 17:05:00'),
        {
          ..._transaction(
            'CHECK_IN',
            '2026-12-08 21:55:00',
            date: '2026-12-08',
          ),
          'shift': {
            'schedule_in': '22:00:00',
            'schedule_out': '06:00:00',
            'cross_day': true,
            'dispensation': false,
          },
        },
        _transaction('CHECK_OUT', '2026-12-09 06:05:00', date: '2026-12-08'),
        _transaction(
          'CHECK_IN',
          '2026-12-08 10:00:00',
          date: '2026-12-08',
          employeeId: 9,
        ),
        _transaction('CHECK_IN', '2026-12-06 10:00:00', date: '2026-12-06'),
      ]),
    );
    addTearDown(client.close);
    final repository = AttendanceRecordRepositoryImpl(
      RequestApi(
        client: client,
        context: AttendanceTestContext(),
        headers: () => {},
      ),
    );
    final result = await repository.findForPeriod(
      employeeId: 7,
      dateFrom: DateTime(2026, 12, 7),
      dateTo: DateTime(2026, 12, 11),
    );
    final records = (result as Success<Map<DateTime, AttendanceRecord>>).data;
    expect(records.keys, {DateTime(2026, 12, 7), DateTime(2026, 12, 8)});
    expect(records[DateTime(2026, 12, 7)]?.late, isTrue);
    expect(
      records[DateTime(2026, 12, 7)]?.checkInTransaction?.workingLocation,
      'Main office',
    );
    expect(
      records[DateTime(2026, 12, 7)]?.checkInTransaction?.location,
      'Main office address',
    );
    expect(records[DateTime(2026, 12, 8)]?.late, isFalse);
    expect(
      records[DateTime(2026, 12, 8)]?.checkOut,
      DateTime.parse('2026-12-09 06:05:00+07:00').toLocal(),
    );
    expect(
      records[DateTime(2026, 12, 8)]?.scheduledCheckOut,
      DateTime.parse('2026-12-09 06:00:00+07:00').toLocal(),
    );
    expect(client.calls.single.values['attendanceDate.gte'], '2026-12-07');
    expect(client.calls.single.values['attendanceDate.lte'], '2026-12-11');
  });

  test(
    'status uses the latest transaction while keeping the earliest check-in',
    () async {
      final client = AttendanceTestApi(
        respond: (_) => attendanceTestPage([
          _transaction('CHECK_IN', '2026-12-07 08:00:00'),
          _transaction('CHECK_OUT', '2026-12-07 12:00:00'),
          _transaction('CHECK_IN', '2026-12-07 13:00:00'),
        ]),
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
      expect(record.status, AttendanceRecordStatus.checkedIn);
      expect(
        record.checkIn,
        DateTime.parse('2026-12-07 08:00:00+07:00').toLocal(),
      );
      expect(
        record.checkOut,
        DateTime.parse('2026-12-07 12:00:00+07:00').toLocal(),
      );
    },
  );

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
    'map address uses location_str without exposing raw coordinates',
    () async {
      final client = AttendanceTestApi(
        respond: (_) => attendanceTestPage([
          {
            ..._transaction('CHECK_IN', '2026-12-07 08:00:00'),
            'location': '-6.291,106.784',
          },
          {
            ..._transaction('CHECK_OUT', '2026-12-07 17:00:00'),
            'location_str': '-6.292, 106.785',
            'location': '-6.292,106.785',
          },
        ]),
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
      expect(record.checkInTransaction?.location, isNull);
      expect(record.checkOutTransaction?.location, isNull);
      expect(record.location, isNull);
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
      final actual = AttendanceRecord(
        checkInTransaction: AttendanceTransaction(
          time: DateTime(2026, 12, 8, 8),
        ),
      );
      repository.requests.last.complete(Success(actual));
      await latest;
      repository.requests.first.complete(
        Success(
          AttendanceRecord(
            checkInTransaction: AttendanceTransaction(
              time: DateTime(2026, 12, 7, 9),
            ),
          ),
        ),
      );
      await previous;
      expect((cubit.state as AttendanceRecordReady).record, same(actual));
      await cubit.load(employeeId: null, date: DateTime(2026, 12, 8));
      expect(cubit.state, isA<AttendanceRecordIdle>());
    },
  );
}
