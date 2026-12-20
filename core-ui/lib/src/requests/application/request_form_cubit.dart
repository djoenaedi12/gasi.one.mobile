import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

enum RequestFormPhase { initial, loading, ready, failed }

final class RequestFormState<V extends Object> {
  RequestFormState({
    required this.values,
    this.assignment = false,
    this.assignee,
    List<RequestAttachment> attachments = const [],
    Map<int, String?> customValues = const {},
    List<WorkflowOverrideExecutor> executors = const [],
    List<CustomFieldDefinition> fields = const [],
    this.phase = RequestFormPhase.initial,
    this.executorPhase = RequestFormPhase.initial,
    this.uploadingAttachment = false,
    this.saving = false,
  }) : attachments = List.unmodifiable(attachments),
       customValues = Map.unmodifiable(customValues),
       executors = List.unmodifiable(executors),
       fields = List.unmodifiable(fields);

  final V values;
  final bool assignment;
  final EmployeeIdentity? assignee;
  final List<RequestAttachment> attachments;
  final Map<int, String?> customValues;
  final List<WorkflowOverrideExecutor> executors;
  final List<CustomFieldDefinition> fields;
  final RequestFormPhase phase;
  final RequestFormPhase executorPhase;
  final bool uploadingAttachment;
  final bool saving;

  RequestFormState<V> copyWith({
    V? values,
    bool? assignment,
    EmployeeIdentity? Function()? assignee,
    List<RequestAttachment>? attachments,
    Map<int, String?>? customValues,
    List<WorkflowOverrideExecutor>? executors,
    List<CustomFieldDefinition>? fields,
    RequestFormPhase? phase,
    RequestFormPhase? executorPhase,
    bool? uploadingAttachment,
    bool? saving,
  }) => RequestFormState<V>(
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
    saving: saving ?? this.saving,
  );
}

/// Common form lifecycle for workflow requests with feature-specific values.
abstract class RequestFormCubit<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft,
  V extends Object
>
    extends Cubit<RequestFormState<V>> {
  RequestFormCubit({
    required this._repository,
    required BusinessContextProvider contextProvider,
    required this.entityType,
    required this.initialValues,
    this.request,
  }) : _contextProvider = contextProvider,
       _active = contextProvider.activeContext,
       super(
         RequestFormState<V>(
           values: initialValues,
           assignment: request?.assignment ?? false,
           assignee: request?.assignee,
           attachments: request?.attachments ?? const [],
           customValues: request?.customValues ?? const {},
           executors: request?.executors ?? const [],
         ),
       );

  final WorkflowRequestRepository<T, D> _repository;
  final BusinessContextProvider _contextProvider;
  final ActiveBusinessContext? _active;
  final String entityType;
  final T? request;
  final V initialValues;
  Map<int, String?>? _initialCustomValues;
  final _originalApproverIds = <int, int?>{};
  int _executorGeneration = 0;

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
  EmployeeIdentity? targetEmployee(RequestFormState<V> form) =>
      form.assignment ? form.assignee : employee;

  bool get canSave =>
      hasSession &&
      !state.saving &&
      state.phase == RequestFormPhase.ready &&
      state.executorPhase == RequestFormPhase.ready &&
      !state.uploadingAttachment &&
      targetEmployee(state) != null &&
      validValues;

  List<RequestAttachmentRequirement> get attachmentRequirements =>
      request?.attachmentRequirements ?? const [];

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

  Future<void> _changeTarget(RequestFormState<V> updated) async {
    if (!hasSession) return;
    final changed = targetEmployee(state)?.id != targetEmployee(updated)?.id;
    if (!changed) {
      emit(updated);
      return;
    }
    emit(updated.copyWith(values: valuesForTargetChange(updated.values)));
    await onTargetChanged();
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
    if (!hasSession ||
        !state.fields.any((field) => field.id == id && field.editable)) {
      return;
    }
    emit(state.copyWith(customValues: {...state.customValues, id: value}));
  }

  void setExecutor(int nodeId, EmployeeIdentity? employee) {
    if (!hasSession || state.executorPhase != RequestFormPhase.ready) return;
    final executor = state.executors
        .where((item) => item.nodeId == nodeId)
        .firstOrNull;
    if (executor == null) return;
    final original = _originalApproverIds.putIfAbsent(
      nodeId,
      () => executor.employee?.id,
    );
    if (original == employee?.id) _originalApproverIds.remove(nodeId);
    emit(
      state.copyWith(
        executors: [
          for (final item in state.executors)
            if (item.nodeId == nodeId)
              item.copyWith(employee: employee)
            else
              item,
        ],
      ),
    );
  }

  Future<void> prepare() async {
    if (isClosed || state.phase == RequestFormPhase.loading) return;
    if (!hasSession) {
      emit(state.copyWith(phase: RequestFormPhase.failed));
      return;
    }
    emit(state.copyWith(phase: RequestFormPhase.loading));
    try {
      final result = await _repository.customFields();
      if (isClosed) return;
      if (!hasSession || result is! Success<List<CustomFieldDefinition>>) {
        emit(state.copyWith(phase: RequestFormPhase.failed));
        return;
      }
      final values = {...state.customValues};
      for (final field in result.data) {
        values.putIfAbsent(field.id, () => field.defaultValue);
      }
      _initialCustomValues ??= Map.unmodifiable(values);
      emit(
        state.copyWith(
          phase: RequestFormPhase.ready,
          fields: result.data,
          customValues: values,
        ),
      );
      await Future.wait([_loadExecutors(), onPrepared()]);
    } catch (_) {
      if (!isClosed) emit(state.copyWith(phase: RequestFormPhase.failed));
    }
  }

  Future<void> retryExecutors() => _loadExecutors();

  Future<void> _loadExecutors() async {
    if (isClosed) return;
    final generation = ++_executorGeneration;
    final previous = state.executors;
    final applicantId = (request?.metadata.employee ?? employee)?.id;
    if (!hasSession || applicantId == null) {
      emit(
        state.copyWith(
          executorPhase: hasSession
              ? RequestFormPhase.ready
              : RequestFormPhase.failed,
          executors: const [],
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        executorPhase: RequestFormPhase.loading,
        executors: previous,
      ),
    );
    try {
      final result = await _repository.overrideExecutors(applicantId);
      if (isClosed || generation != _executorGeneration) return;
      if (!hasSession || result is! Success<List<WorkflowOverrideExecutor>>) {
        emit(state.copyWith(executorPhase: RequestFormPhase.failed));
        return;
      }
      final saved = {for (final item in previous) item.nodeId: item};
      emit(
        state.copyWith(
          executorPhase: RequestFormPhase.ready,
          executors: [
            for (final item in result.data)
              item.copyWith(
                employee: saved[item.nodeId]?.employee ?? item.employee,
                id: saved[item.nodeId]?.id,
                version: saved[item.nodeId]?.version,
              ),
          ],
        ),
      );
    } catch (_) {
      if (!isClosed && generation == _executorGeneration) {
        emit(state.copyWith(executorPhase: RequestFormPhase.failed));
      }
    }
  }

  Future<Result<void>> save({
    required WorkflowAction action,
    required String description,
  }) async {
    if (!canSave) return FailureResult(saveUnavailable);
    if (RequestAttachmentRequirement.missingRequired(
          attachmentRequirements,
          state.attachments,
        ).isNotEmpty ||
        state.executors.any((item) => item.employee == null) ||
        (action == WorkflowAction.submit && !canSubmit) ||
        !isReasonValid(description, action: action)) {
      return const FailureResult(ValidationFailure());
    }
    emit(state.copyWith(saving: true));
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
      if (!isClosed) emit(state.copyWith(saving: false));
    }
  }

  @protected
  WorkflowRequestDraft buildCommonDraft({required String description}) =>
      WorkflowRequestDraft(
        employee: request?.metadata.employee ?? employee!,
        description: description,
        assignment: state.assignment,
        assignee: state.assignment ? state.assignee : null,
        attachments: state.attachments,
        customValues: state.customValues,
        customValueIds: request?.customValueIds ?? const {},
        customFieldDefinitions: {
          ...?request?.customFieldDefinitions,
          for (final field in state.fields) field.id: field,
        },
        customValueVersions: request?.customValueVersions ?? const {},
        executors: state.executors,
        legacyAttachment: request?.legacyAttachment,
        requestId: request?.metadata.id,
        requestNumber: request?.metadata.number,
        workflowId: request?.metadata.workflowId,
        workflowReference: request?.workflowReference ?? const {},
        version: request?.version,
      );

  @protected
  D buildDraft(String description);
}
