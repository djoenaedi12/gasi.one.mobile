import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

sealed class RequestDetailState<T extends WorkflowRequest> {
  const RequestDetailState();
}

final class RequestDetailLoading<T extends WorkflowRequest>
    extends RequestDetailState<T> {
  const RequestDetailLoading();
}

final class RequestDetailFailed<T extends WorkflowRequest>
    extends RequestDetailState<T> {
  const RequestDetailFailed(this.failure);

  final Failure failure;
}

final class RequestDetailReady<T extends WorkflowRequest>
    extends RequestDetailState<T> {
  const RequestDetailReady({
    required this.request,
    this.fields = const Success([]),
    this.processing = false,
    this.preparingEdit = false,
  });

  final T request;
  final Result<List<CustomFieldDefinition>> fields;
  final bool processing;
  final bool preparingEdit;

  RequestDetailReady<T> copyWith({
    T? request,
    bool? processing,
    bool? preparingEdit,
  }) => RequestDetailReady<T>(
    request: request ?? this.request,
    fields: fields,
    processing: processing ?? this.processing,
    preparingEdit: preparingEdit ?? this.preparingEdit,
  );
}

final class RequestDetailCubit<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft
>
    extends Cubit<RequestDetailState<T>> {
  RequestDetailCubit({
    required this._repository,
    required this._attachments,
    required BusinessContextProvider contextProvider,
    required this.requestId,
    required this.mode,
    required this.allowApprovalActions,
    this.allowApprovalRevocation = false,
    bool previewOnly = false,
  }) : _contextProvider = contextProvider,
       _sessionId = contextProvider.activeContext?.sessionId,
       _isPreview = previewOnly,
       super(RequestDetailLoading<T>());

  static const noSendBackTarget = 'REQUEST_NO_SEND_BACK_TARGET';

  final WorkflowRequestRepository<T, D> _repository;
  final AttachmentRepository _attachments;
  final BusinessContextProvider _contextProvider;
  final String? _sessionId;
  final bool _isPreview;
  final int requestId;
  final RequestMode mode;
  final bool allowApprovalActions;
  final bool allowApprovalRevocation;
  bool _loading = false;

  bool get _hasSession =>
      !isClosed &&
      _sessionId != null &&
      _sessionId == _contextProvider.activeContext?.sessionId;

  bool canEdit(T request) =>
      _hasSession && mode == RequestMode.submission && request.canEdit;

  bool canCancel(T request) =>
      _hasSession && mode == RequestMode.submission && request.canCancel;

  List<WorkflowAction> actionsFor(T request) {
    if (!_hasSession || request.metadata.workflowId == null) return const [];
    if (mode == RequestMode.submission) {
      return [
        if (request.canPullBack) WorkflowAction.pullBack,
        if (request.canRevoke) WorkflowAction.revoke,
      ];
    }
    if (allowApprovalRevocation && request.canRevoke) {
      return const [WorkflowAction.revokeApproval];
    }
    return allowApprovalActions && request.isPendingApproval
        ? const [
            WorkflowAction.sendBack,
            WorkflowAction.reject,
            WorkflowAction.approve,
          ]
        : const [];
  }

  Future<void> load() async {
    final current = state;
    if (isClosed ||
        _loading ||
        current is RequestDetailReady<T> && current.processing) {
      return;
    }
    if (!_hasSession) {
      emit(RequestDetailFailed<T>(CancelledFailure()));
      return;
    }
    _loading = true;
    emit(RequestDetailLoading<T>());
    try {
      final result = await _repository.find(requestId);
      if (!_hasSession) return;
      switch (result) {
        case FailureResult<T>(:final failure):
          emit(RequestDetailFailed<T>(failure));
        case Success<T>(data: final request):
          final fields = _isPreview || request.customValues.isEmpty
              ? const Success<List<CustomFieldDefinition>>([])
              : await _repository.customFields();
          if (!_hasSession) return;
          emit(RequestDetailReady<T>(request: request, fields: fields));
      }
    } catch (_) {
      if (_hasSession) emit(RequestDetailFailed<T>(UnknownFailure()));
    } finally {
      _loading = false;
      if (!isClosed && !_hasSession) {
        emit(RequestDetailFailed<T>(CancelledFailure()));
      }
    }
  }

  Future<Result<List<int>>> download(RequestAttachment attachment) async {
    final current = state;
    if (!_hasSession ||
        current is! RequestDetailReady<T> ||
        !current.request.attachments.contains(attachment)) {
      return const FailureResult(CancelledFailure());
    }
    final result = await _attachments.download(attachment.name);
    return _hasSession ? result : const FailureResult(CancelledFailure());
  }

  Future<Result<List<WorkflowApprovalNode>>> approvalFlow() =>
      _readForSession(() => _repository.approvalFlow(requestId));

  Future<Result<PageResult<EmployeeIdentity>>> approvalOwners({
    required int workflowId,
    required int nodeId,
    required int page,
    required int size,
  }) => _readForSession(
    () => _repository.approvalOwners(
      workflowId: workflowId,
      nodeId: nodeId,
      page: page,
      size: size,
    ),
  );

  Future<Result<R>> _readForSession<R>(
    Future<Result<R>> Function() read,
  ) async {
    final cancelled = FailureResult<R>(const CancelledFailure());
    if (!_hasSession) return cancelled;
    final result = await read();
    return _hasSession ? result : cancelled;
  }

  Future<Result<T>> loadForPreviewEdit() => _runRequestAction(
    allowed: canEdit,
    refresh: true,
    preparingEdit: true,
    run: Success.new,
  );

  Future<Result<void>> cancel() => _runRequestAction(
    allowed: canCancel,
    refresh: true,
    run: _repository.cancel,
  );

  Future<Result<R>> _runRequestAction<R>({
    required bool Function(T) allowed,
    required bool refresh,
    required FutureOr<Result<R>> Function(T) run,
    bool preparingEdit = false,
  }) async {
    final cancelled = FailureResult<R>(const CancelledFailure());
    final current = state;
    if (current is! RequestDetailReady<T> ||
        current.processing ||
        !allowed(current.request)) {
      return cancelled;
    }
    var ready = current;
    emit(current.copyWith(processing: true, preparingEdit: preparingEdit));
    try {
      if (refresh) {
        final result = await _repository.find(requestId);
        if (!_hasSession) return cancelled;
        switch (result) {
          case FailureResult<T>(:final failure):
            return FailureResult(failure);
          case Success<T>(data: final request):
            ready = current.copyWith(request: request);
        }
        if (!allowed(ready.request)) {
          return FailureResult<R>(const ValidationFailure());
        }
      }
      final result = await run(ready.request);
      return _hasSession ? result : cancelled;
    } catch (_) {
      return _hasSession ? FailureResult<R>(const UnknownFailure()) : cancelled;
    } finally {
      if (!isClosed) {
        emit(
          _hasSession
              ? ready.copyWith(processing: false, preparingEdit: false)
              : RequestDetailFailed<T>(CancelledFailure()),
        );
      }
    }
  }

  Future<Result<void>> runAction(
    WorkflowAction action, {
    required Future<String?> Function(bool remarkRequired) confirm,
    Future<Result<void>> Function(Future<Result<void>> Function())?
    runOperation,
  }) => _runRequestAction(
    allowed: (request) => actionsFor(request).contains(action),
    refresh: _isPreview,
    run: (request) async {
      final remarkRequired = request.requiresRemark(action);
      final remark = await confirm(remarkRequired);
      if (!_hasSession || remark == null) {
        return const FailureResult(CancelledFailure());
      }
      if (remarkRequired && remark.trim().isEmpty) {
        return const FailureResult(ValidationFailure());
      }
      Future<Result<void>> execute() =>
          _executeWorkflow(request, action, remark);
      return runOperation == null ? execute() : runOperation(execute);
    },
  );

  Future<Result<void>> _executeWorkflow(
    T request,
    WorkflowAction action,
    String remark,
  ) async {
    const cancelled = FailureResult<void>(CancelledFailure());
    final workflowId = request.metadata.workflowId!;
    int? targetId;
    if (action == WorkflowAction.sendBack) {
      final target = await _repository.applicantSendBackTarget(workflowId);
      if (!_hasSession) return cancelled;
      switch (target) {
        case FailureResult<int?>(:final failure):
          return FailureResult(failure);
        case Success<int?>(data: null):
          return const FailureResult(ValidationFailure(code: noSendBackTarget));
        case Success<int?>(:final data):
          targetId = data;
      }
    }
    return _repository.execute(
      WorkflowCommand(
        action: action,
        workflowId: workflowId,
        workflowReference: request.workflowReference,
        remark: remark.trim(),
        sendBackDetailId: targetId,
        employeeId: action == WorkflowAction.revoke && request.assignment
            ? request.assignee?.id
            : null,
      ),
    );
  }
}
