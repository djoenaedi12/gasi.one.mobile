import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/domain/attendance_calendar.dart';
import 'package:gasione_plugin_time_attendance/src/features/attendance/presentation/cubits/attendance_overview_cubit.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/domain/attendance_record.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/domain/attendance_record_repository.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/domain/attendance_schedule_repository.dart';
import 'package:gasione_plugin_time_attendance/src/shared/attendance/domain/attendance_shift.dart';

import '../../support/attendance_test_api.dart';

class _PendingAttendanceRepository implements AttendanceRecordRepository {
  final requests = <Completer<Result<Map<DateTime, AttendanceRecord>>>>[];

  @override
  Future<Result<Map<DateTime, AttendanceRecord>>> findForPeriod({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
  }) {
    final request = Completer<Result<Map<DateTime, AttendanceRecord>>>();
    requests.add(request);
    return request.future;
  }

  @override
  Future<Result<AttendanceRecord>> findForDate({
    required int employeeId,
    required DateTime date,
  }) => throw UnimplementedError();

  @override
  Future<Result<List<int>>> downloadAttachment(RequestAttachment attachment) =>
      throw UnimplementedError();
}

class _ScheduleRepository implements AttendanceScheduleRepository {
  @override
  Future<Result<AttendanceShift?>> findForDate({
    required int employeeId,
    required DateTime date,
  }) async => const Success(null);
}

class _CalendarRepository implements AttendanceCalendarRepository {
  @override
  Future<Result<AttendanceCalendar>> findForPeriod({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
    required DateTime now,
  }) async {
    final today = DateTime(now.year, now.month, now.day);
    return Success(
      AttendanceCalendar(
        shifts: {
          if (!today.isBefore(dateFrom) && !today.isAfter(dateTo))
            today: const AttendanceShift(name: 'Scheduled shift'),
        },
      ),
    );
  }
}

void main() {
  test('only the newest recent period is applied while Today loads', () async {
    final repository = _PendingAttendanceRepository();
    final cubit = AttendanceOverviewCubit(
      repository: repository,
      schedules: _ScheduleRepository(),
      calendarRepository: _CalendarRepository(),
      contextProvider: AttendanceTestContext(),
    );
    addTearDown(cubit.close);

    Future<void> completeRequests(
      int from,
      int to,
      Result<Map<DateTime, AttendanceRecord>> result,
    ) async {
      for (final request in repository.requests.sublist(from, to)) {
        request.complete(result);
      }
    }

    final initial = cubit.load();
    final today = cubit.state.today;
    final initialCount = repository.requests.length;
    final previous = cubit.changePeriod(-1);
    final previousCount = repository.requests.length;
    final newest = cubit.changePeriod(-1);
    final newestCount = repository.requests.length;
    final newestDate = cubit.state.recentDates.first;
    final newestRecord = AttendanceRecord(
      checkInTransaction: AttendanceTransaction(time: newestDate),
    );
    expect(cubit.state.todayLoading, isTrue);
    expect(cubit.state.recentLoading, isTrue);

    await completeRequests(
      previousCount,
      newestCount,
      Success({newestDate: newestRecord}),
    );
    await newest;
    expect(cubit.state.recentRecords[newestDate]?.record.checkIn, newestDate);
    expect(cubit.state.recentLoading, isFalse);
    expect(cubit.state.todayLoading, isTrue);

    await completeRequests(
      initialCount,
      previousCount,
      const FailureResult(UnknownFailure()),
    );
    await previous;
    expect(cubit.state.recentFailure, isNull);
    expect(cubit.state.recentRecords[newestDate]?.record.checkIn, newestDate);

    final todayRecord = AttendanceRecord(
      checkInTransaction: AttendanceTransaction(time: today),
      shift: const AttendanceShift(name: 'Today shift'),
    );
    await completeRequests(0, initialCount, Success({today: todayRecord}));
    await initial;
    final scheduledToday = cubit.state.todayRecord;
    expect(scheduledToday.checkIn, todayRecord.checkIn);
    expect(scheduledToday.shift?.name, 'Scheduled shift');
    expect(cubit.state.recentRecords[newestDate]?.record.checkIn, newestDate);

    final failed = cubit.changePeriod(1);
    final failedCount = repository.requests.length;
    await completeRequests(
      newestCount,
      failedCount,
      const FailureResult(UnknownFailure()),
    );
    await failed;
    expect(cubit.state.recentFailure, isA<UnknownFailure>());
    expect(cubit.state.todayRecord, same(scheduledToday));

    final retry = cubit.selectPeriod(cubit.state.period);
    await completeRequests(
      failedCount,
      repository.requests.length,
      const Success({}),
    );
    await retry;
    expect(cubit.state.recentFailure, isNull);
    expect(
      cubit.state.recentRecords.values.every(
        (entry) => entry.record.checkIn == null,
      ),
      isTrue,
    );
    expect(cubit.state.todayRecord, same(scheduledToday));
  });
}
