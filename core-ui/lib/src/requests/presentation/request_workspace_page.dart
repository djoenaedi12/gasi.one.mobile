import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/dialogs/app_sort_dialog.dart';
import '../application/request_detail_cubit.dart';
import '../application/request_list_cubit.dart';
import '../application/request_pending_counts_cubit.dart';
import '../application/request_selection_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_detail_page.dart';
import 'request_filters.dart';
import 'request_preview_dialog.dart';
import 'request_screen_skeleton.dart';
import 'request_standard_filters.dart';
import 'request_workspace.dart';

class RequestWorkspacePage<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft
>
    extends StatefulWidget {
  const RequestWorkspacePage({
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
    required this.detailSkeletonSections,
    this.filtersBuilder,
    required this.summaryFields,
    this.additionalFiltersBuilder,
  });

  final WorkflowRequestRepository<T, D> repository;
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
  final List<RequestSkeletonSection> detailSkeletonSections;
  final List<RequestFilterDefinition> Function(
    BuildContext,
    RequestMode,
    RequestQuery,
  )?
  filtersBuilder;
  final List<({String label, String value})> Function(BuildContext, T)
  summaryFields;
  final List<RequestFilterDefinition> Function(BuildContext, RequestQuery)?
  additionalFiltersBuilder;

  @override
  State<RequestWorkspacePage<T, D>> createState() =>
      _RequestWorkspacePageState<T, D>();
}

class _RequestWorkspacePageState<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft
>
    extends State<RequestWorkspacePage<T, D>> {
  late final RequestListCubit<T> _submission;
  late final RequestListCubit<T> _approval;
  late final RequestSelectionCubit<T> _selection;
  late final RequestPendingCountsCubit<T, D> _pendingCounts;

  @override
  void initState() {
    super.initState();
    _pendingCounts = RequestPendingCountsCubit<T, D>(
      widget.repository,
      widget.contextProvider,
      loadInitially: false,
    );
    _submission = RequestListCubit(
      load: _pendingCounts.loadList,
      initialQuery: RequestQuery(
        mode: RequestMode.submission,
        sort: const ['updateTime,DESC'],
        filters: requestPendingFilters(RequestMode.submission),
      ),
    );
    _approval = RequestListCubit(
      load: _pendingCounts.loadList,
      initialQuery: RequestQuery(
        mode: RequestMode.approval,
        sort: const ['updateTime,DESC'],
        filters: requestPendingFilters(RequestMode.approval),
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
          workflowReference: item.workflowReference,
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
    await Future.wait([
      list.refresh(),
      _pendingCounts.refresh(refreshingList: list.state.query),
    ]);
  }

  bool get _isApprovalQueue =>
      !requestShowsApprovalHistory(_approval.state.query);

  Widget _preview(BuildContext context, T item, RequestMode mode) =>
      BlocProvider(
        create: (_) {
          final cubit = RequestDetailCubit<T, D>(
            repository: widget.repository,
            attachments: widget.attachments,
            contextProvider: widget.contextProvider,
            requestId: item.metadata.id,
            mode: mode,
            allowApprovalActions: _isApprovalQueue,
            allowApprovalRevocation: mode == RequestMode.approval,
            previewOnly: true,
          );
          unawaited(cubit.load());
          return cubit;
        },
        child: RequestPreviewDialog<T, D>(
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
          builder: (_) => RequestDetailPage<T, D>(
            repository: widget.repository,
            attachments: widget.attachments,
            contextProvider: widget.contextProvider,
            requestId: item.metadata.id,
            mode: mode,
            fieldsBuilder: widget.detailFieldsBuilder,
            skeletonSections: widget.detailSkeletonSections,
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
      BlocBuilder<RequestPendingCountsCubit<T, D>, RequestPendingCounts>(
        bloc: _pendingCounts,
        builder: _buildWorkspace,
      );

  Widget _buildWorkspace(BuildContext context, RequestPendingCounts counts) {
    final strings = RequestLocalizations.of(context);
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
        ...(widget.filtersBuilder?.call(context, mode, query) ??
            RequestStandardFilters.build(
              context,
              mode,
              query,
              references: widget.references,
            )),
        ...?widget.additionalFiltersBuilder?.call(context, query),
      ],
      submissionLabel: strings.submissions,
      approvalLabel: strings.approvals,
      tabCounts: counts,
      onRefresh: _refresh,
      sortOptionsBuilder: (_, _) => [
        AppSortOption(
          label: strings.newestFirst,
          sort: const ['updateTime,DESC'],
        ),
        AppSortOption(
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
