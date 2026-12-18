import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../localization/l10n/time_attendance_localizations.dart';
import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';
import '../domain/attendance_request_repository.dart';
import '../domain/attendance_request_query.dart';
import 'attendance_detail_cubit.dart';
import 'attendance_pending_counts_cubit.dart';
import 'attendance_request_filters.dart';
import 'attendance_request_detail_page.dart';
import 'attendance_request_preview_dialog.dart';

class AttendanceRequestWorkspacePage<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft
>
    extends StatefulWidget {
  const AttendanceRequestWorkspacePage({
    super.key,
    required this.repository,
    required this.attachments,
    required this.references,
    required this.contextProvider,
    required this.title,
    required this.newRequestLabel,
    required this.searchHint,
    required this.cardBuilder,
    required this.skeletonBuilder,
    required this.formBuilder,
    required this.editTitle,
    required this.detailFieldsBuilder,
    required this.summaryFields,
    this.additionalFiltersBuilder,
  });

  final AttendanceRequestRepository<T, D> repository;
  final AttachmentRepository attachments;
  final RequestReferenceRepository references;
  final BusinessContextProvider contextProvider;
  final String title;
  final String newRequestLabel;
  final String searchHint;
  final Widget Function(T) cardBuilder;
  final WidgetBuilder skeletonBuilder;
  final Widget Function(T?) formBuilder;
  final String editTitle;
  final Widget Function(
    BuildContext,
    T,
    Future<Result<List<int>>> Function(RequestAttachment),
  )
  detailFieldsBuilder;
  final List<({String label, String value})> Function(BuildContext, T)
  summaryFields;
  final List<RequestFilterDefinition> Function(BuildContext, RequestQuery)?
  additionalFiltersBuilder;

  @override
  State<AttendanceRequestWorkspacePage<T, D>> createState() =>
      _AttendanceRequestWorkspacePageState<T, D>();
}

class _AttendanceRequestWorkspacePageState<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft
>
    extends State<AttendanceRequestWorkspacePage<T, D>> {
  late final RequestListCubit<T> _submission;
  late final RequestListCubit<T> _approval;
  late final RequestSelectionCubit<T> _selection;
  late final AttendancePendingCountsCubit<T, D> _pendingCounts;

  @override
  void initState() {
    super.initState();
    _pendingCounts = AttendancePendingCountsCubit<T, D>(
      widget.repository,
      widget.contextProvider,
    );
    _submission = RequestListCubit(
      load: widget.repository.list,
      initialQuery: RequestQuery(
        mode: RequestMode.submission,
        sort: const ['updateTime,DESC'],
        filters: attendancePendingFilters(RequestMode.submission),
      ),
    );
    _approval = RequestListCubit(
      load: widget.repository.list,
      initialQuery: RequestQuery(
        mode: RequestMode.approval,
        sort: const ['updateTime,DESC'],
        filters: attendancePendingFilters(RequestMode.approval),
      ),
    );
    _selection = RequestSelectionCubit(
      idOf: (item) => item.metadata.id,
      canSelect: (item) =>
          item.metadata.workflowId != null && item.isPendingApproval,
      canExecute: (item, action) =>
          item.metadata.workflowId != null &&
          item.isPendingApproval &&
          const {
            WorkflowAction.approve,
            WorkflowAction.reject,
          }.contains(action),
      execute: (item, action, remark) => widget.repository.execute(
        WorkflowCommand(
          action: action,
          workflowId: item.metadata.workflowId!,
          remark: remark.trim(),
        ),
      ),
    );
  }

  Future<Result<bool>> _bulkRejectRemarkRequired(Set<int> selectedIds) async {
    final session = widget.contextProvider.activeContext?.sessionId;
    var remarkRequired = false;
    try {
      for (final id in selectedIds) {
        if (session == null ||
            widget.contextProvider.activeContext?.sessionId != session) {
          return const FailureResult(CancelledFailure());
        }
        final result = await widget.repository.find(id);
        if (!mounted ||
            widget.contextProvider.activeContext?.sessionId != session) {
          return const FailureResult(CancelledFailure());
        }
        switch (result) {
          case Success<T>(:final data):
            remarkRequired =
                remarkRequired || data.requiresRemark(WorkflowAction.reject);
          case FailureResult<T>(:final failure):
            return FailureResult(failure);
        }
      }
      return Success(remarkRequired);
    } catch (_) {
      return const FailureResult(UnknownFailure());
    }
  }

  Future<void> _refresh(RequestMode mode) async {
    final list = mode == RequestMode.submission ? _submission : _approval;
    await Future.wait([list.refresh(), _pendingCounts.refresh()]);
  }

  bool get _isApprovalQueue =>
      !attendanceShowsApprovalHistory(_approval.state.query);

  Widget _preview(BuildContext context, T item, RequestMode mode) =>
      BlocProvider(
        create: (_) {
          final cubit = AttendanceDetailCubit<T, D>(
            repository: widget.repository,
            attachments: widget.attachments,
            contextProvider: widget.contextProvider,
            requestId: item.metadata.id,
            mode: mode,
            allowApprovalActions: _isApprovalQueue,
            previewOnly: true,
          );
          unawaited(cubit.load());
          return cubit;
        },
        child: AttendanceRequestPreviewDialog<T, D>(
          title: widget.title,
          editTitle: widget.editTitle,
          editFormBuilder: widget.formBuilder,
          skeleton: widget.skeletonBuilder(context),
          summaryFields: widget.summaryFields,
        ),
      );

  Future<void> _open(T item, RequestMode mode) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => AttendanceRequestDetailPage<T, D>(
            repository: widget.repository,
            attachments: widget.attachments,
            contextProvider: widget.contextProvider,
            requestId: item.metadata.id,
            mode: mode,
            fieldsBuilder: widget.detailFieldsBuilder,
          ),
        ),
      );

  Future<void> _create() async {
    final changed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => widget.formBuilder(null)));
    if (!mounted || changed != true) return;
    await _refresh(RequestMode.submission);
  }

  @override
  void dispose() {
    unawaited(_submission.close());
    unawaited(_approval.close());
    unawaited(_selection.close());
    unawaited(_pendingCounts.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AttendancePendingCountsCubit<T, D>, AttendancePendingCounts>(
        bloc: _pendingCounts,
        builder: _buildWorkspace,
      );

  Widget _buildWorkspace(BuildContext context, AttendancePendingCounts counts) {
    final strings = TimeAttendanceLocalizations.of(context);
    return RequestWorkspace<T>(
      title: widget.title,
      context: widget.contextProvider,
      submission: _submission,
      approval: _approval,
      selection: _selection,
      bulkRejectRemarkRequired: _bulkRejectRemarkRequired,
      idOf: (item) => item.metadata.id,
      cardBuilder: (_, item, _) => widget.cardBuilder(item),
      skeletonBuilder: (context, _) => widget.skeletonBuilder(context),
      summaryBuilder: _preview,
      searchHint: widget.searchHint,
      filtersBuilder: (context, mode, query) => [
        ...AttendanceRequestFilters.build(
          context,
          mode,
          query,
          references: widget.references,
        ),
        ...?widget.additionalFiltersBuilder?.call(context, query),
      ],
      submissionLabel: strings.submissions,
      approvalLabel: strings.approvals,
      tabCounts: counts,
      onRefresh: _refresh,
      sortOptionsBuilder: (_, _) => [
        RequestSortOption(
          label: strings.newestFirst,
          sort: const ['updateTime,DESC'],
        ),
        RequestSortOption(
          label: strings.oldestFirst,
          sort: const ['updateTime,ASC'],
        ),
      ],
      onOpen: (item, mode) => unawaited(_open(item, mode)),
      primaryActionBuilder: (_, mode) => mode == RequestMode.submission
          ? RequestWorkspaceAction(
              label: widget.newRequestLabel,
              icon: Icons.add,
              onPressed: _create,
            )
          : null,
    );
  }
}
