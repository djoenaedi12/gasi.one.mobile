import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../shared/requests/presentation/attendance_form_cubit.dart';
import '../../domain/entities/work_from_home.dart';
import '../../domain/entities/work_from_home_draft.dart';
import '../../domain/repositories/work_from_home_repository.dart';

final class WorkFromHomeFormValues {
  const WorkFromHomeFormValues({
    this.dateFrom,
    this.dateTo,
    this.workingLocation,
    this.location = '',
    this.duration,
    this.durationFailed = false,
  });

  final DateTime? dateFrom;
  final DateTime? dateTo;
  final RequestReference? workingLocation;
  final String location;
  final double? duration;
  final bool durationFailed;

  WorkFromHomeFormValues copyWith({
    DateTime? dateFrom,
    DateTime? dateTo,
    RequestReference? Function()? workingLocation,
    String? location,
    double? Function()? duration,
    bool? durationFailed,
  }) => WorkFromHomeFormValues(
    dateFrom: dateFrom ?? this.dateFrom,
    dateTo: dateTo ?? this.dateTo,
    workingLocation: workingLocation == null
        ? this.workingLocation
        : workingLocation(),
    location: location ?? this.location,
    duration: duration == null ? this.duration : duration(),
    durationFailed: durationFailed ?? this.durationFailed,
  );
}

typedef _DurationInput = ({int employeeId, DateTime from, DateTime to});

final class WorkFromHomeFormCubit
    extends
        AttendanceFormCubit<
          WorkFromHome,
          WorkFromHomeDraft,
          WorkFromHomeFormValues
        > {
  WorkFromHomeFormCubit({
    required WorkFromHomeRepository repository,
    required super.contextProvider,
    this._runDurationRequest,
    super.request,
  }) : _repository = repository,
       super(
         repository: repository,
         entityType: 'WorkFromHome',
         initialValues: WorkFromHomeFormValues(
           dateFrom: request?.dateFrom,
           dateTo: request?.dateTo,
           workingLocation: request?.workingLocation,
           location: request?.location ?? '',
           duration: request?.duration,
         ),
       );

  static const durationUnavailable = 'WFH_DURATION_UNAVAILABLE';
  static const formUnavailable = 'WFH_FORM_UNAVAILABLE';

  final WorkFromHomeRepository _repository;
  final Future<Result<double>> Function(Future<Result<double>> Function())?
  _runDurationRequest;
  int _durationGeneration = 0;

  @override
  bool get reasonRequired => true;

  @override
  bool requiresReason(WorkflowAction action) => action == WorkflowAction.submit;

  @override
  bool get validValues =>
      state.values.duration != null && _durationInput(state) != null;

  @override
  bool get canSubmit => canSave && state.values.workingLocation != null;

  @override
  Failure get saveUnavailable => ValidationFailure(
    code: validValues ? formUnavailable : durationUnavailable,
  );

  @override
  bool get valuesChanged {
    final values = state.values;
    return values.dateFrom != initialValues.dateFrom ||
        values.dateTo != initialValues.dateTo ||
        values.workingLocation?.id != initialValues.workingLocation?.id ||
        values.location.trim() != initialValues.location.trim();
  }

  _DurationInput? _durationInput(
    RequestFormState<WorkFromHomeFormValues> form,
  ) {
    final from = form.values.dateFrom;
    final to = form.values.dateTo;
    final target = targetEmployee(form);
    if (!hasSession ||
        target == null ||
        from == null ||
        to == null ||
        to.isBefore(from)) {
      return null;
    }
    return (employeeId: target.id, from: from, to: to);
  }

  Future<void> setDateRange({required DateTime from, required DateTime to}) =>
      _calculateDuration(
        state.copyWith(
          values: state.values.copyWith(dateFrom: from, dateTo: to),
        ),
      );

  Future<void> setWorkingLocation(RequestReference? value) =>
      setValues(state.values.copyWith(workingLocation: () => value));

  Future<void> setLocation(String value) async {
    if (state.values.location != value) {
      await setValues(state.values.copyWith(location: value));
    }
  }

  @override
  Future<void> setValues(WorkFromHomeFormValues values) async {
    if (values.dateFrom != state.values.dateFrom ||
        values.dateTo != state.values.dateTo) {
      await _calculateDuration(state.copyWith(values: values));
      return;
    }
    await super.setValues(values);
  }

  @override
  WorkFromHomeFormValues valuesForTargetChange(WorkFromHomeFormValues values) =>
      values.copyWith(duration: () => null, durationFailed: false);

  @override
  Future<void> onTargetChanged() => calculateDuration();

  @override
  Future<void> onPrepared() async {
    if (state.values.duration == null) await calculateDuration();
  }

  Future<void> calculateDuration() => _calculateDuration(state);

  Future<void> _calculateDuration(
    RequestFormState<WorkFromHomeFormValues> updated,
  ) async {
    if (!hasSession) return;
    final generation = ++_durationGeneration;
    final input = _durationInput(updated);
    emit(updated.copyWith(values: valuesForTargetChange(updated.values)));
    if (input == null) return;

    Future<Result<double>> request() => _repository.calculateDuration(
      employeeId: input.employeeId,
      dateFrom: input.from,
      dateTo: input.to,
    );
    Result<double> result;
    try {
      result = await (_runDurationRequest?.call(request) ?? request());
    } catch (_) {
      result = const FailureResult(UnknownFailure());
    }
    if (!hasSession ||
        generation != _durationGeneration ||
        input != _durationInput(state)) {
      return;
    }
    if (result case Success<double>(:final data)) {
      emit(state.copyWith(values: state.values.copyWith(duration: () => data)));
    } else {
      emit(state.copyWith(values: state.values.copyWith(durationFailed: true)));
    }
  }

  @override
  WorkFromHomeDraft buildDraft(String description) =>
      WorkFromHomeDraft.fromCommon(
        buildAttendanceDraft(
          dateFrom: state.values.dateFrom!,
          dateTo: state.values.dateTo!,
          description: description,
        ),
        duration: state.values.duration!,
        workingLocation: state.values.workingLocation,
        location: state.values.location.trim(),
      );
}
