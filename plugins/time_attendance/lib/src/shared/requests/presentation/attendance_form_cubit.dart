import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';
import '../domain/attendance_request_repository.dart';

enum AttendanceFormPhase { initial, loading, ready, failed }

final class AttendanceFormState<V extends Object> {
  AttendanceFormState({
    required this.values,
    this.assignment = false,
    this.assignee,
    List<RequestAttachment> attachments = const [],
    Map<int, String?> customValues = const {},
    List<AttendanceRequestExecutor> executors = const [],
    List<CustomFieldDefinition> fields = const [],
    this.phase = AttendanceFormPhase.initial,
    this.executorPhase = AttendanceFormPhase.initial,
    this.uploadingAttachment = false,
  }) : attachments = List.unmodifiable(attachments),
       customValues = Map.unmodifiable(customValues),
       executors = List.unmodifiable(executors),
       fields = List.unmodifiable(fields);

  final V values;
  final bool assignment;
  final EmployeeIdentity? assignee;
  final List<RequestAttachment> attachments;
  final Map<int, String?> customValues;
  final List<AttendanceRequestExecutor> executors;
  final List<CustomFieldDefinition> fields;
  final AttendanceFormPhase phase;
  final AttendanceFormPhase executorPhase;
  final bool uploadingAttachment;

  AttendanceFormState<V> copyWith({
    V? values,
    bool? assignment,
    EmployeeIdentity? Function()? assignee,
    List<RequestAttachment>? attachments,
    Map<int, String?>? customValues,
    List<AttendanceRequestExecutor>? executors,
    List<CustomFieldDefinition>? fields,
    AttendanceFormPhase? phase,
    AttendanceFormPhase? executorPhase,
    bool? uploadingAttachment,
  }) => AttendanceFormState<V>(
    values: values ?? this.values,
    assignment: assignment ?? this.assignment,
    assignee: assignee == null ? this.assignee : assignee(),
    attachments: attachments ?? this.attachments,
    customValues: customValues ?? this.customValues,
    executors: executors ?? this.executors,
    fields: fields ?? this.fields,
    phase: phase ?? this.phase,
    executorPhase: executorPhase ?? this.executorPhase,
    uploadingAttachment: uploadingAttachment ?? this.uploadingAttachment,
  );
}

/// Common form lifecycle for attendance requests with feature-specific values.
abstract class AttendanceFormCubit<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft,
  V extends Object
>
    extends Cubit<AttendanceFormState<V>> {
  AttendanceFormCubit({
    required this._repository,
    required BusinessContextProvider contextProvider,
    required this.entityType,
    required this.initialValues,
    this.request,
  }) : _contextProvider = contextProvider,
       _active = contextProvider.activeContext,
       super(
         AttendanceFormState<V>(
           values: initialValues,
           assignment: request?.assignment ?? false,
           assignee: request?.assignee,
           attachments: request?.attachments ?? const [],
           customValues: request?.customValues ?? const {},
           executors: request?.executors ?? const [],
         ),
       );

  final AttendanceRequestRepository<T, D> _repository;
  final BusinessContextProvider _contextProvider;
  final ActiveBusinessContext? _active;
  final String entityType;
  final T? request;
  final V initialValues;
  Map<int, String?>? _initialCustomValues;
  final _originalApproverIds = <int, int?>{};
  int _executorGeneration = 0;
  bool _saving = false;

  EmployeeIdentity? get employee => _active?.employee;
  bool get canAssign =>
      _active?.isManager == true ||
      _active?.permits(entityType, 'RequestForOther') == true;
  @protected
  bool get hasSession =>
      !isClosed &&
      _active != null &&
      _active.sessionId == _contextProvider.activeContext?.sessionId;

  @protected
  EmployeeIdentity? targetEmployee(AttendanceFormState<V> form) =>
      form.assignment ? form.assignee : employee;

  bool get canSave =>
      hasSession &&
      !_saving &&
      state.phase == AttendanceFormPhase.ready &&
      state.executorPhase == AttendanceFormPhase.ready &&
      !state.uploadingAttachment &&
      targetEmployee(state) != null &&
      validValues;

  bool get reasonRequired => false;

  bool get canSubmit => canSave;

  bool requiresReason(WorkflowAction action) => reasonRequired;

  bool isReasonValid(
    String? value, {
    WorkflowAction action = WorkflowAction.submit,
  }) => !requiresReason(action) || value?.trim().isNotEmpty == true;

  @protected
  Failure get saveUnavailable => const ValidationFailure();

  @protected
  V valuesForTargetChange(V values) => values;

  @protected
  Future<void> onTargetChanged() async {}

  @protected
  Future<void> onPrepared() async {}

  @protected
  bool get validValues;

  @protected
  bool get valuesChanged => state.values != initialValues;

  bool get hasUnsavedChanges {
    return valuesChanged ||
        state.assignment != (request?.assignment ?? false) ||
        (state.assignment && state.assignee?.id != request?.assignee?.id) ||
        state.uploadingAttachment ||
        !listEquals(
          state.attachments.map((item) => item.id).toList(),
          request?.attachments.map((item) => item.id).toList() ?? const [],
        ) ||
        !mapEquals(
          _filledValues(state.customValues),
          _filledValues(
            _initialCustomValues ?? request?.customValues ?? const {},
          ),
        ) ||
        _originalApproverIds.isNotEmpty;
  }

  Map<int, String> _filledValues(Map<int, String?> values) => {
    for (final entry in values.entries)
      if (entry.value case final value? when value.isNotEmpty) entry.key: value,
  };

  Future<void> setValues(V values) async {
    if (!hasSession) return;
    emit(state.copyWith(values: values));
  }

  Future<void> setAssignment(bool value) => _changeTarget(
    state.copyWith(assignment: value, assignee: value ? null : () => null),
  );

  Future<void> setAssignee(EmployeeIdentity? value) =>
      _changeTarget(state.copyWith(assignee: () => value));

  Future<void> _changeTarget(AttendanceFormState<V> updated) async {
    if (!hasSession) return;
    final changed = targetEmployee(state)?.id != targetEmployee(updated)?.id;
    if (!changed) {
      emit(updated);
      return;
    }
    _originalApproverIds.clear();
    emit(
      updated.copyWith(
        values: valuesForTargetChange(updated.values),
        executorPhase: AttendanceFormPhase.loading,
      ),
    );
    await Future.wait([_loadExecutors(reset: true), onTargetChanged()]);
  }

  void setAttachments(List<RequestAttachment> value) {
    if (isClosed) return;
    emit(state.copyWith(attachments: value));
  }

  void setUploadingAttachment(bool value) {
    if (isClosed) return;
    emit(state.copyWith(uploadingAttachment: value));
  }

  void setCustomValue(int id, String? value) {
    if (!hasSession) return;
    emit(state.copyWith(customValues: {...state.customValues, id: value}));
  }

  void setExecutor(int nodeId, EmployeeIdentity? employee) {
    if (!hasSession) return;
    final executor = state.executors
        .where((item) => item.nodeId == nodeId && item.editable)
        .firstOrNull;
    if (executor == null || executor.employee?.id == employee?.id) return;
    final original = _originalApproverIds.putIfAbsent(
      nodeId,
      () => executor.employee?.id,
    );
    if (original == employee?.id) _originalApproverIds.remove(nodeId);
    emit(
      state.copyWith(
        executors: [
          for (final item in state.executors)
            if (item.nodeId == nodeId && item.editable)
              item.copyWith(employee: employee)
            else
              item,
        ],
      ),
    );
  }

  Future<void> prepare() async {
    if (isClosed || state.phase == AttendanceFormPhase.loading) return;
    if (!hasSession) {
      emit(state.copyWith(phase: AttendanceFormPhase.failed));
      return;
    }
    emit(state.copyWith(phase: AttendanceFormPhase.loading));
    try {
      final result = await _repository.customFields();
      if (isClosed) return;
      if (!hasSession || result is! Success<List<CustomFieldDefinition>>) {
        emit(state.copyWith(phase: AttendanceFormPhase.failed));
        return;
      }
      final values = {...state.customValues};
      for (final field in result.data) {
        values.putIfAbsent(field.id, () => field.defaultValue);
      }
      _initialCustomValues ??= Map.unmodifiable(values);
      emit(
        state.copyWith(
          phase: AttendanceFormPhase.ready,
          fields: result.data,
          customValues: values,
        ),
      );
      await Future.wait([_loadExecutors(), onPrepared()]);
    } catch (_) {
      if (!isClosed) emit(state.copyWith(phase: AttendanceFormPhase.failed));
    }
  }

  Future<void> retryExecutors() => _loadExecutors();

  Future<void> _loadExecutors({bool reset = false}) async {
    if (isClosed) return;
    final generation = ++_executorGeneration;
    final previous = reset
        ? const <AttendanceRequestExecutor>[]
        : state.executors;
    final targetId = targetEmployee(state)?.id;
    if (!hasSession || targetId == null) {
      emit(
        state.copyWith(
          executorPhase: hasSession
              ? AttendanceFormPhase.ready
              : AttendanceFormPhase.failed,
          executors: const [],
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        executorPhase: AttendanceFormPhase.loading,
        executors: previous,
      ),
    );
    try {
      final result = await _repository.overrideExecutors(targetId);
      if (isClosed || generation != _executorGeneration) return;
      if (!hasSession || result is! Success<List<AttendanceRequestExecutor>>) {
        emit(state.copyWith(executorPhase: AttendanceFormPhase.failed));
        return;
      }
      final employees = {
        for (final item in previous) item.nodeId: item.employee,
      };
      emit(
        state.copyWith(
          executorPhase: AttendanceFormPhase.ready,
          executors: [
            for (final item in result.data)
              item.copyWith(employee: employees[item.nodeId] ?? item.employee),
          ],
        ),
      );
    } catch (_) {
      if (!isClosed && generation == _executorGeneration) {
        emit(state.copyWith(executorPhase: AttendanceFormPhase.failed));
      }
    }
  }

  Future<Result<void>> save({
    required WorkflowAction action,
    required String description,
  }) async {
    if (!canSave) return FailureResult(saveUnavailable);
    if ((action == WorkflowAction.submit && !canSubmit) ||
        !isReasonValid(description, action: action)) {
      return const FailureResult(ValidationFailure());
    }
    _saving = true;
    try {
      final draft = buildDraft(description.trim());
      final request = this.request;
      final result = request == null
          ? await _repository.create(draft, action: action)
          : await _repository.update(
              request.metadata.id,
              draft,
              action: action,
            );
      if (!hasSession) return const FailureResult(CancelledFailure());
      if (result case FailureResult<T>(:final failure)
          when kDebugMode && failure is! CancelledFailure) {
        final method = request == null ? 'POST' : 'PUT';
        final status = failure.statusCode?.toString() ?? 'unavailable';
        debugPrint(
          '[$entityType] ${action.name} $method failed '
          '(HTTP $status, ${failure.runtimeType})',
        );
      }
      return switch (result) {
        Success<T>() => const Success<void>(null),
        FailureResult<T>(:final failure) => FailureResult(failure),
      };
    } catch (_) {
      return const FailureResult(UnknownFailure());
    } finally {
      _saving = false;
    }
  }

  @protected
  AttendanceRequestDraft buildCommonDraft({
    required DateTime dateFrom,
    required DateTime dateTo,
    required String description,
  }) => AttendanceRequestDraft(
    employee: request?.metadata.employee ?? employee!,
    dateFrom: dateFrom,
    dateTo: dateTo,
    description: description,
    assignment: state.assignment,
    assignee: state.assignment ? state.assignee : null,
    attachments: state.attachments,
    customValues: state.customValues,
    customValueIds: request?.customValueIds ?? const {},
    executors: state.executors,
    legacyAttachment: request?.legacyAttachment,
    requestId: request?.metadata.id,
    requestNumber: request?.metadata.number,
    workflowId: request?.metadata.workflowId,
    version: request?.version,
  );

  @protected
  D buildDraft(String description);
}
