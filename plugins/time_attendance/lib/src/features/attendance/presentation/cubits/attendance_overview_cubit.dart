import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../shared/attendance/domain/attendance_record.dart';
import '../../../../shared/attendance/domain/attendance_record_repository.dart';
import '../../../../shared/attendance/domain/attendance_schedule_repository.dart';
import '../../../../shared/attendance/domain/attendance_shift.dart';
import '../../domain/attendance_calendar.dart';
import '../../domain/attendance_period_data.dart';
import '../../domain/attendance_period_summary.dart';
import '../attendance_summary_period.dart';

final class AttendanceOverviewState {
  const AttendanceOverviewState({
    required this.today,
    required this.period,
    this.todayResult,
    this.recentResult,
    this.periodResult,
    this.scheduleLoading = false,
    this.scheduleFailed = false,
  });

  final DateTime today;
  final AttendanceSummaryPeriod period;
  final Result<AttendanceRecord>? todayResult;
  final Result<Map<DateTime, AttendanceLogEntry>>? recentResult;
  final Result<AttendancePeriodData>? periodResult;
  final bool scheduleLoading;
  final bool scheduleFailed;

  Result<AttendancePeriodSummary>? get summaryResult => switch (periodResult) {
    Success(:final data) => Success(data.summary),
    FailureResult(:final failure) => FailureResult(failure),
    null => null,
  };

  AttendancePeriodData? get periodData => switch (periodResult) {
    Success(:final data) => data,
    _ => null,
  };

  List<DateTime> get recentDates => period.recentDates(today);
  bool get todayLoading => todayResult == null;
  bool get recentLoading => recentResult == null;

  Failure? get todayFailure => switch (todayResult) {
    FailureResult(:final failure) => failure,
    _ => null,
  };

  Failure? get recentFailure => switch (recentResult) {
    FailureResult(:final failure) => failure,
    _ => null,
  };

  AttendanceRecord get todayRecord => switch (todayResult) {
    Success(:final data) => data,
    _ => const AttendanceRecord(),
  };

  Map<DateTime, AttendanceLogEntry> get recentRecords => switch (recentResult) {
    Success(:final data) => data,
    _ => const {},
  };

  bool get canChoosePreviousPeriod =>
      period.canNavigate &&
      period.range.start.isAfter(AttendanceSummaryPeriod.firstDate);

  bool get canChooseNextPeriod =>
      period.canNavigate && !period.isCurrent(today);

  AttendanceOverviewState withToday(
    Result<AttendanceRecord> result, {
    bool scheduleLoading = false,
    bool scheduleFailed = false,
  }) => AttendanceOverviewState(
    today: today,
    period: period,
    todayResult: result,
    recentResult: recentResult,
    periodResult: periodResult,
    scheduleLoading: scheduleLoading,
    scheduleFailed: scheduleFailed,
  );

  AttendanceOverviewState withPeriod(
    AttendanceSummaryPeriod period, {
    required Result<Map<DateTime, AttendanceLogEntry>>? recent,
    required Result<AttendancePeriodData>? data,
  }) => AttendanceOverviewState(
    today: today,
    period: period,
    todayResult: todayResult,
    recentResult: recent,
    periodResult: data,
    scheduleLoading: scheduleLoading,
    scheduleFailed: scheduleFailed,
  );
}

final class AttendanceOverviewCubit extends Cubit<AttendanceOverviewState> {
  AttendanceOverviewCubit({
    required this._repository,
    required this._schedules,
    required this._calendarRepository,
    required this._contextProvider,
    this._subjectEmployeeId,
  }) : super(_initialState(DateTime.now()));

  final AttendanceRecordRepository _repository;
  final AttendanceScheduleRepository _schedules;
  final AttendanceCalendarRepository _calendarRepository;
  final BusinessContextProvider _contextProvider;
  final int? _subjectEmployeeId;
  int _generation = 0;
  int _periodGeneration = 0;
  ActiveBusinessContext? _recordsContext;

  static AttendanceOverviewState _initialState(DateTime date) =>
      AttendanceOverviewState(
        today: DateTime(date.year, date.month, date.day),
        period: AttendanceSummaryPeriod.month(date),
      );

  Future<void> load() async {
    if (isClosed) return;
    final generation = ++_generation;
    final periodGeneration = ++_periodGeneration;
    final active = _contextProvider.activeContext;
    _recordsContext = active;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final previousPeriod = state.period;
    final period = previousPeriod.isCurrent(state.today)
        ? switch (previousPeriod.kind) {
            AttendancePeriodKind.month => AttendanceSummaryPeriod.month(today),
            AttendancePeriodKind.year => AttendanceSummaryPeriod.year(today),
            AttendancePeriodKind.custom => previousPeriod,
          }
        : previousPeriod;
    emit(AttendanceOverviewState(today: today, period: period));
    if (active == null) {
      _emitCancelled();
      return;
    }

    final combined = state.recentDates.contains(today);
    await Future.wait([
      _loadPeriod(
        active,
        period,
        generation,
        periodGeneration,
        includeToday: _subjectEmployeeId == null && combined,
      ),
      if (_subjectEmployeeId == null && !combined)
        _loadToday(active, today, generation),
    ]);
  }

  Future<void> _loadPeriod(
    ActiveBusinessContext active,
    AttendanceSummaryPeriod period,
    int generation,
    int periodGeneration, {
    bool includeToday = false,
  }) async {
    final dates = period.recentDates(state.today);
    final now = DateTime.now();
    final calendar = _readCalendar(active, period, now);
    final recent = dates.isEmpty
        ? Future.value(const Success<Map<DateTime, AttendanceRecord>>({}))
        : _readRecords(active, dates.last, dates.first);
    // Reuse the same transaction request for short periods.
    final summary = dates.isEmpty || dates.last == period.range.start
        ? recent
        : _readRecords(active, period.range.start, dates.first);

    await Future.wait([
      _applyRecent(
        active,
        dates,
        calendar,
        recent,
        generation,
        periodGeneration,
      ),
      _applySummary(
        active,
        period,
        now,
        calendar,
        summary,
        generation,
        periodGeneration,
      ),
      if (includeToday)
        _loadTodayFrom(
          active,
          dates.first,
          recent,
          generation,
          calendar: calendar,
        ),
    ]);
  }

  Future<Result<AttendanceCalendar>> _readCalendar(
    ActiveBusinessContext active,
    AttendanceSummaryPeriod period,
    DateTime now,
  ) async {
    try {
      return await _calendarRepository.findForPeriod(
        employeeId: _subjectEmployeeId ?? active.employee.id,
        dateFrom: period.range.start,
        dateTo: period.range.end,
        now: now,
      );
    } catch (_) {
      return const FailureResult(UnknownFailure());
    }
  }

  Future<Result<Map<DateTime, AttendanceRecord>>> _readRecords(
    ActiveBusinessContext active,
    DateTime from,
    DateTime to,
  ) async {
    try {
      return await _repository.findForPeriod(
        employeeId: _subjectEmployeeId ?? active.employee.id,
        dateFrom: from,
        dateTo: to,
      );
    } catch (_) {
      return const FailureResult(UnknownFailure());
    }
  }

  Future<void> _applyRecent(
    ActiveBusinessContext active,
    List<DateTime> dates,
    Future<Result<AttendanceCalendar>> calendar,
    Future<Result<Map<DateTime, AttendanceRecord>>> records,
    int generation,
    int periodGeneration,
  ) async {
    final (calendarResult, recordResult) = await (calendar, records).wait;
    if (!_canApply(active, generation) ||
        periodGeneration != _periodGeneration) {
      return;
    }
    final Result<Map<DateTime, AttendanceLogEntry>> result = switch ((
      calendarResult,
      recordResult,
    )) {
      (FailureResult(:final failure), _) => FailureResult(failure),
      (_, FailureResult(:final failure)) => FailureResult(failure),
      (Success(data: final schedule), Success(data: final records)) => Success({
        for (final date in dates) date: schedule.entryFor(date, records[date]),
      }),
    };
    emit(
      state.withPeriod(state.period, recent: result, data: state.periodResult),
    );
  }

  Future<void> _applySummary(
    ActiveBusinessContext active,
    AttendanceSummaryPeriod period,
    DateTime now,
    Future<Result<AttendanceCalendar>> calendar,
    Future<Result<Map<DateTime, AttendanceRecord>>> records,
    int generation,
    int periodGeneration,
  ) async {
    final (calendarResult, recordResult) = await (calendar, records).wait;
    if (!_canApply(active, generation) ||
        periodGeneration != _periodGeneration) {
      return;
    }
    final Result<AttendancePeriodData> result = switch ((
      calendarResult,
      recordResult,
    )) {
      (FailureResult(:final failure), _) => FailureResult(failure),
      (_, FailureResult(:final failure)) => FailureResult(failure),
      (Success(data: final schedule), Success(data: final records)) => Success(
        AttendancePeriodData(
          dates: period.dates(state.today),
          calendar: schedule,
          records: records,
          summary: AttendancePeriodSummary.calculate(
            calendar: schedule,
            records: records,
            now: now,
          ),
        ),
      ),
    };
    emit(
      state.withPeriod(state.period, recent: state.recentResult, data: result),
    );
  }

  Future<void> _loadToday(
    ActiveBusinessContext active,
    DateTime today,
    int generation,
  ) => _loadTodayFrom(
    active,
    today,
    _readRecords(active, today, today),
    generation,
  );

  Future<void> _loadTodayFrom(
    ActiveBusinessContext active,
    DateTime today,
    Future<Result<Map<DateTime, AttendanceRecord>>> records,
    int generation, {
    Future<Result<AttendanceCalendar>>? calendar,
  }) async {
    final result = await records;
    if (!_canApply(active, generation)) return;
    await _applyToday(active, today, result, generation, calendar: calendar);
  }

  Future<void> _applyToday(
    ActiveBusinessContext active,
    DateTime today,
    Result<Map<DateTime, AttendanceRecord>> result,
    int generation, {
    Future<Result<AttendanceCalendar>>? calendar,
  }) async {
    switch (result) {
      case FailureResult(:final failure):
        emit(state.withToday(FailureResult(failure)));
      case Success(:final data):
        final record = (data[today] ?? const AttendanceRecord()).withShift(
          null,
        );
        emit(state.withToday(Success(record), scheduleLoading: true));
        await _loadSchedule(
          active,
          today,
          record,
          generation,
          calendar: calendar,
        );
    }
  }

  Future<void> _loadSchedule(
    ActiveBusinessContext active,
    DateTime today,
    AttendanceRecord record,
    int generation, {
    Future<Result<AttendanceCalendar>>? calendar,
  }) async {
    // The selected period already loads the effective schedule when it includes today.
    if (calendar != null) {
      final result = await calendar;
      if (!_canApply(active, generation)) return;
      if (result case Success(:final data)) {
        emit(state.withToday(Success(record.withShift(data.shifts[today]))));
        return;
      }
    }

    Result<AttendanceShift?> result;
    try {
      result = await _schedules.findForDate(
        employeeId: _subjectEmployeeId ?? active.employee.id,
        date: today,
      );
    } catch (_) {
      result = const FailureResult(UnknownFailure());
    }
    if (!_canApply(active, generation)) return;

    emit(
      state.withToday(
        Success(switch (result) {
          Success(:final data) => record.withShift(data),
          _ => record,
        }),
        scheduleFailed: result is FailureResult<AttendanceShift?>,
      ),
    );
  }

  Future<Result<List<int>>> downloadAttachment(
    DateTime date,
    RequestAttachment attachment,
  ) async {
    final active = _recordsContext;
    final records = [
      state.recentRecords[date]?.record,
      state.periodData?.entryFor(date).record,
    ];
    final hasAttachment = records.whereType<AttendanceRecord>().any(
      (record) =>
          record.checkInAttachments.contains(attachment) ||
          record.checkOutAttachments.contains(attachment),
    );
    if (isClosed ||
        active == null ||
        !_hasSameSession(active) ||
        !hasAttachment) {
      return const FailureResult(CancelledFailure());
    }

    try {
      final result = await _repository.downloadAttachment(attachment);
      return !isClosed && _hasSameSession(active)
          ? result
          : const FailureResult(CancelledFailure());
    } catch (_) {
      return const FailureResult(UnknownFailure());
    }
  }

  bool _hasSameSession(ActiveBusinessContext active) {
    final current = _contextProvider.activeContext;
    return current?.sessionId == active.sessionId &&
        current?.company.code == active.company.code &&
        current?.company.baseUrl == active.company.baseUrl &&
        current?.employee.id == active.employee.id;
  }

  bool _canApply(ActiveBusinessContext active, int generation) {
    if (isClosed || generation != _generation) return false;
    if (_hasSameSession(active)) return true;
    _emitCancelled();
    return false;
  }

  void _emitCancelled() {
    _generation++;
    _periodGeneration++;
    _recordsContext = null;
    emit(
      AttendanceOverviewState(
        today: state.today,
        period: state.period,
        todayResult: const FailureResult(CancelledFailure()),
        recentResult: const FailureResult(CancelledFailure()),
        periodResult: const FailureResult(CancelledFailure()),
      ),
    );
  }

  Future<void> selectPeriod(AttendanceSummaryPeriod period) async {
    if (isClosed) return;
    if (period.range.start.isBefore(AttendanceSummaryPeriod.firstDate) ||
        period.range.start.isAfter(state.today)) {
      return;
    }
    final active = _recordsContext;
    if (active == null || !_hasSameSession(active)) {
      emit(state.withPeriod(period, recent: null, data: null));
      await load();
      return;
    }
    if (period.range == state.period.range &&
        state.recentFailure == null &&
        state.summaryResult is! FailureResult) {
      emit(
        state.withPeriod(
          period,
          recent: state.recentResult,
          data: state.periodResult,
        ),
      );
      return;
    }

    await _reloadPeriod(active, period);
  }

  Future<void> refreshPeriod() async {
    if (isClosed) return;
    final active = _recordsContext;
    if (active == null || !_hasSameSession(active)) {
      await load();
      return;
    }
    await _reloadPeriod(active, state.period);
  }

  Future<void> _reloadPeriod(
    ActiveBusinessContext active,
    AttendanceSummaryPeriod period,
  ) async {
    final periodGeneration = ++_periodGeneration;
    emit(state.withPeriod(period, recent: null, data: null));
    await _loadPeriod(active, period, _generation, periodGeneration);
  }

  Future<void> changePeriod(int offset) async {
    if (!state.period.canNavigate) return;
    await selectPeriod(state.period.step(offset));
  }
}
