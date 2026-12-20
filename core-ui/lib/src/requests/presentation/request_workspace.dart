import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/dialogs/app_modal_sheet.dart';
import '../../design_system/components/dialogs/app_sort_dialog.dart';
import '../../design_system/components/feedback/app_loading.dart';
import '../../design_system/components/navigation/app_page_tabs.dart';
import '../../design_system/patterns/app_result_content.dart';
import '../../localization/failure_localization.dart';
import '../../localization/l10n/app_localizations.dart';
import '../application/request_list_cubit.dart';
import '../application/request_selection_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_action_dialog.dart';
import 'request_components.dart';
import 'request_filters.dart';
import 'request_summary_dialog.dart';
import 'request_workspace_list.dart';
import 'request_workspace_toolbar.dart';
import 'request_workspace_widgets.dart';

/// Features compose concrete cards and modal content through builders.
class RequestWorkspace<T> extends StatefulWidget {
  const RequestWorkspace({
    super.key,
    required this.title,
    required this.context,
    required this.submission,
    required this.approval,
    required this.cardBuilder,
    required this.skeletonBuilder,
    required this.idOf,
    this.selection,
    this.bulkRejectRemarkRequired,
    this.filterBuilder,
    this.sortBuilder,
    this.summaryBuilder,
    this.onOpen,
    this.actionsBuilder,
    this.searchHint,
    this.filtersBuilder,
    this.moreFilterBuilder,
    this.submissionLabel,
    this.approvalLabel,
    this.showSubmissionCountFor,
    this.tabCounts,
    this.onRefresh,
    this.primaryActionBuilder,
    this.sortAction,
    this.sortOptionsBuilder,
    this.emptyState,
    this.filteredEmptyState,
  });
  final String title;
  final BusinessContextProvider context;
  final RequestListCubit<T> submission;
  final RequestListCubit<T> approval;
  final RequestSelectionCubit<T>? selection;
  final Future<Result<bool>> Function(Set<int> selectedIds)?
  bulkRejectRemarkRequired;
  final int Function(T) idOf;
  final Widget Function(BuildContext, T, RequestMode) cardBuilder;
  final Widget Function(BuildContext, RequestMode) skeletonBuilder;
  final Widget Function(BuildContext, RequestMode, RequestQuery)? filterBuilder;
  final Widget Function(BuildContext, RequestMode, RequestQuery)? sortBuilder;

  /// Builds the preview dialog shown before [onOpen] opens the full request.
  final Widget Function(BuildContext, T, RequestMode)? summaryBuilder;
  final void Function(T, RequestMode)? onOpen;
  final List<Widget> Function(BuildContext, RequestMode)? actionsBuilder;
  final String? searchHint;
  final List<RequestFilterDefinition> Function(
    BuildContext,
    RequestMode,
    RequestQuery,
  )?
  filtersBuilder;
  final RequestMoreFilterDefinition? Function(
    BuildContext,
    RequestMode,
    RequestQuery,
  )?
  moreFilterBuilder;
  final String? submissionLabel;
  final String? approvalLabel;

  /// Controls which submission queries can show their result count as a badge.
  final bool Function(RequestQuery query)? showSubmissionCountFor;

  /// Badge counts supplied by the feature, independent of the displayed lists.
  final ({int? submission, int? approval})? tabCounts;
  final Future<void> Function(RequestMode mode)? onRefresh;
  final RequestWorkspaceAction? Function(BuildContext, RequestMode)?
  primaryActionBuilder;
  final Future<List<String>?> Function(BuildContext, RequestMode, RequestQuery)?
  sortAction;
  final List<AppSortOption> Function(BuildContext, RequestMode)?
  sortOptionsBuilder;
  final Widget? emptyState;
  final Widget? filteredEmptyState;
  @override
  State<RequestWorkspace<T>> createState() => _RequestWorkspaceState<T>();
}

class _RequestWorkspaceState<T> extends State<RequestWorkspace<T>>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _search = TextEditingController();
  Timer? _debounce;
  StreamSubscription<ActiveBusinessContext?>? _context;
  ActiveBusinessContext? _session;
  int _inputRevision = 0;
  int _index = 0;
  RequestMode get _mode => RequestMode.values[_index];
  RequestListCubit<T> get _current =>
      _index == 0 ? widget.submission : widget.approval;
  @override
  void initState() {
    super.initState();
    _search.text = widget.submission.state.query.search;
    _tabs = TabController(length: 2, vsync: this)..addListener(_tabChanged);
    _session = widget.context.activeContext;
    _listenToContext();
    _scheduleInitialLoad();
  }

  @override
  void didUpdateWidget(covariant RequestWorkspace<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final cubitsChanged =
        oldWidget.submission != widget.submission ||
        oldWidget.approval != widget.approval ||
        oldWidget.selection != widget.selection;
    final contextChanged = oldWidget.context != widget.context;
    if (!cubitsChanged && !contextChanged) return;

    _inputRevision++;
    _debounce?.cancel();
    if (cubitsChanged) _search.text = _current.state.query.search;
    if (contextChanged) {
      unawaited(_context?.cancel());
      _listenToContext();
      _contextChanged(widget.context.activeContext);
    }
    _scheduleInitialLoad();
  }

  void _listenToContext() {
    final provider = widget.context;
    _context = provider.contextChanges.listen((value) {
      if (identical(widget.context, provider)) _contextChanged(value);
    });
  }

  void _scheduleInitialLoad() {
    final revision = _inputRevision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasSameInputs(revision) || _session == null) return;
      if (!widget.submission.state.initialized &&
          !widget.submission.state.loading) {
        unawaited(widget.submission.refresh());
      }
      if (!widget.approval.state.initialized &&
          !widget.approval.state.loading) {
        unawaited(widget.approval.refresh());
      }
    });
  }

  bool _hasSameInputs(int revision) => mounted && revision == _inputRevision;

  void _contextChanged(ActiveBusinessContext? value) {
    final previous = _session;
    if (!mounted ||
        (value?.sessionId == previous?.sessionId &&
            value?.company.code == previous?.company.code &&
            value?.company.baseUrl == previous?.company.baseUrl &&
            value?.username == previous?.username)) {
      return;
    }
    _inputRevision++;
    _session = value;
    _debounce?.cancel();
    _search.clear();
    widget.selection?.clear();
    widget.submission.clear();
    widget.approval.clear();
    if (value != null) {
      unawaited(widget.submission.refresh());
      unawaited(widget.approval.refresh());
    }
  }

  void _tabChanged() {
    if (_index == _tabs.index) return;
    _debounce?.cancel();
    widget.selection?.done();
    setState(() {
      _index = _tabs.index;
      _search.text = _current.state.query.search;
    });
  }

  void _searchChanged(String text) {
    _debounce?.cancel();
    widget.selection?.done();
    final cubit = _current;
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) unawaited(cubit.setQuery(search: text));
    });
  }

  Future<void> _clearSearch() async {
    _debounce?.cancel();
    widget.selection?.done();
    _search.clear();
    await _current.setQuery(search: '');
  }

  Future<void> _filter() async {
    final cubit = _current;
    final revision = _inputRevision;
    final builder = widget.filterBuilder!;
    final result = await showAppModalSheet<Map<String, Object?>>(
      context,
      builder: (context) =>
          builder(context, cubit.state.query.mode, cubit.state.query),
    );
    if (!_hasSameInputs(revision) || result == null) return;
    widget.selection?.done();
    await cubit.setQuery(filters: result);
  }

  Future<void> _applyFilterUpdate(
    RequestListCubit<T> cubit,
    RequestFilterUpdate update,
  ) async {
    widget.selection?.done();
    await cubit.setQuery(filters: update.applyTo(cubit.state.query.filters));
  }

  Future<void> _openFilter(
    Future<RequestFilterUpdate?> Function(BuildContext) open,
  ) async {
    final cubit = _current;
    final revision = _inputRevision;
    final update = await open(context);
    if (!_hasSameInputs(revision) || update == null) return;
    await _applyFilterUpdate(cubit, update);
  }

  Future<void> _resetControllerConstraints(RequestListCubit<T> cubit) async {
    _debounce?.cancel();
    widget.selection?.done();
    if (cubit == _current) _search.clear();
    await cubit.setQuery(search: '', filters: const {});
  }

  Future<void> _sort(List<AppSortOption> options) async {
    final cubit = _current;
    final revision = _inputRevision;
    final action = widget.sortAction;
    final result = options.isNotEmpty
        ? await showAppSortDialog(
            context,
            title: RequestLocalizations.of(context).sort,
            options: options,
            selected: cubit.state.query.sort,
          )
        : action != null
        ? await action(context, cubit.state.query.mode, cubit.state.query)
        : await showAppModalSheet<List<String>>(
            context,
            builder: (context) => widget.sortBuilder!(
              context,
              cubit.state.query.mode,
              cubit.state.query,
            ),
          );
    if (!_hasSameInputs(revision) || result == null) return;
    widget.selection?.done();
    await cubit.setQuery(sort: result);
  }

  Future<void> _open(T item, RequestMode mode) async {
    final summary = widget.summaryBuilder;
    if (summary == null) {
      widget.onOpen?.call(item, mode);
      return;
    }
    final revision = _inputRevision;
    final result = await showDialog<RequestSummaryResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) => summary(context, item, mode),
    );
    if (!_hasSameInputs(revision)) return;
    switch (result) {
      case RequestSummaryResult.viewDetails:
        widget.onOpen?.call(item, mode);
      case RequestSummaryResult.changed:
        await _refresh(mode);
      case null:
        break;
    }
  }

  Future<void> _refresh(RequestMode mode) =>
      widget.onRefresh?.call(mode) ??
      (mode == RequestMode.submission ? widget.submission : widget.approval)
          .refresh();

  Widget _buildSelectionBar(
    RequestListState<T> approval,
    RequestSelectionState<T> selection,
  ) {
    final cubit = widget.selection!;
    final selectableIds = approval.items
        .where(cubit.canSelect)
        .map(cubit.idOf)
        .toSet();
    final selectedIds = selection.selectedIds;
    final allSelected =
        selectedIds.isNotEmpty && selectedIds.containsAll(selectableIds);
    final canToggle =
        !selection.busy && (selectedIds.isNotEmpty || selectableIds.isNotEmpty);
    return RequestWorkspaceSelectionBar(
      selectedCount: selectedIds.length,
      allSelected: allSelected,
      onToggleAll: !canToggle
          ? null
          : allSelected
          ? cubit.deselectAll
          : () => cubit.selectAll(approval.items),
      onCancel: selection.busy ? null : cubit.done,
    );
  }

  Future<void> _bulk(WorkflowAction action) async {
    final selection = widget.selection!;
    final selected = selection.state;
    if (selected.busy || selected.selectedIds.isEmpty) return;
    final revision = _inputRevision;
    final strings = RequestLocalizations.of(context);
    final loadingLabel = AppLocalizations.of(context).loading;
    final count = selected.selectedIds.length;
    var remarkRequired = false;
    if (widget.bulkRejectRemarkRequired case final resolve?
        when action == WorkflowAction.reject) {
      final result = await AppLoading.run(
        () => resolve(selected.selectedIds),
        status: loadingLabel,
      );
      if (!mounted ||
          revision != _inputRevision ||
          !identical(selection.state, selected)) {
        return;
      }
      switch (result) {
        case Success<bool>(:final data):
          remarkRequired = data;
        case FailureResult<bool>(:final failure):
          if (failure is! CancelledFailure) {
            await showRequestResult(
              context,
              status: AppResultStatus.failure,
              message: failure.localizedMessage(AppLocalizations.of(context)),
            );
          }
          return;
      }
    }
    if (!mounted) return;
    final remark = action == WorkflowAction.reject
        ? await showRequestActionDialog(
            context,
            title: strings.bulkRejectTitle(count),
            message: strings.bulkRejectMessage,
            dismissLabel: strings.back,
            confirmLabel: strings.rejectAll,
            tone: RequestActionDialogTone.destructive,
            remarkHint: strings.rejectionReason,
            remarkRequired: remarkRequired,
          )
        : '';
    if (!_hasSameInputs(revision) ||
        !identical(selection.state, selected) ||
        remark == null) {
      return;
    }
    final result = await AppLoading.run(
      () => selection.run(action, remark: remark),
      status: loadingLabel,
    );
    if (!mounted || revision != _inputRevision) return;
    final succeeded = result.succeeded.length;
    final failed = result.failures.length;
    if (succeeded == 0 && failed == 0) return;
    await showRequestResult(
      context,
      status: failed == 0 ? AppResultStatus.success : AppResultStatus.failure,
      message: strings.bulkResult(succeeded, failed),
      title: failed == 0
          ? strings.actionSucceededTitle(action)
          : succeeded > 0
          ? strings.bulkPartialFailure
          : null,
    );
    if (_hasSameInputs(revision) && succeeded > 0) {
      await _refresh(RequestMode.approval);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    unawaited(_context?.cancel());
    _tabs.removeListener(_tabChanged);
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selection = widget.selection;
    if (selection == null) return _buildLists(context, null);

    return BlocBuilder<RequestSelectionCubit<T>, RequestSelectionState<T>>(
      bloc: selection,
      builder: _buildLists,
    );
  }

  Widget _buildLists(
    BuildContext context,
    RequestSelectionState<T>? selection,
  ) => BlocBuilder<RequestListCubit<T>, RequestListState<T>>(
    bloc: widget.submission,
    builder: (context, submission) =>
        BlocBuilder<RequestListCubit<T>, RequestListState<T>>(
          bloc: widget.approval,
          builder: (context, approval) =>
              _buildWorkspace(context, submission, approval, selection),
        ),
  );

  Widget _buildWorkspace(
    BuildContext context,
    RequestListState<T> submission,
    RequestListState<T> approval,
    RequestSelectionState<T>? selection,
  ) {
    final strings = RequestLocalizations.of(context);
    final list = _mode == RequestMode.submission ? submission : approval;
    final selecting =
        _mode == RequestMode.approval && selection?.selecting == true;
    final selectedCount = selection?.selectedIds.length ?? 0;
    final busy = selection?.busy == true;
    final filters =
        widget.filtersBuilder?.call(context, _mode, list.query) ??
        const <RequestFilterDefinition>[];
    final moreFilter = widget.moreFilterBuilder?.call(
      context,
      _mode,
      list.query,
    );
    final sortOptions =
        widget.sortOptionsBuilder?.call(context, _mode) ??
        const <AppSortOption>[];
    final AppSortOption? selectedSort = sortOptions.isEmpty
        ? null
        : sortOptions.firstWhere(
            (option) => option.matches(list.query.sort),
            orElse: () => sortOptions.first,
          );
    final primaryAction = selecting
        ? null
        : widget.primaryActionBuilder?.call(context, _mode);
    final showSubmissionCount =
        submission.initialized &&
        (!submission.loading || submission.items.isNotEmpty) &&
        submission.failure == null &&
        widget.showSubmissionCountFor?.call(submission.query) == true;
    final tabCounts =
        widget.tabCounts ??
        (
          submission: showSubmissionCount ? submission.totalElements : null,
          approval: approval.initialized ? approval.totalElements : null,
        );
    final showResultCount =
        list.initialized &&
        (list.items.isNotEmpty || (!list.loading && list.failure == null));
    return PopScope(
      canPop: !selecting && !busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.selection?.done();
      },
      child: Scaffold(
        appBar: buildRequestAppBar(
          context,
          title: widget.title,
          actions: selecting
              ? null
              : widget.actionsBuilder?.call(context, _mode),
        ),
        body: Column(
          children: [
            AppPageTabs(
              controller: _tabs,
              enabled: !busy,
              tabs: [
                AppPageTab(
                  label: widget.submissionLabel ?? strings.submission,
                  count: tabCounts.submission,
                ),
                AppPageTab(
                  label: widget.approvalLabel ?? strings.approval,
                  count: tabCounts.approval,
                ),
              ],
            ),
            RequestWorkspaceToolbar(
              search: _search,
              searchHint: widget.searchHint ?? strings.search,
              busy: busy,
              filters: filters,
              moreFilterActive: moreFilter?.active,
              hasFilters: list.query.filters.isNotEmpty,
              loadingResults: !selecting && list.loading && list.items.isEmpty,
              resultCount: !selecting && showResultCount
                  ? (loaded: list.items.length, total: list.totalElements)
                  : null,
              selectedSortLabel: selecting ? null : selectedSort?.label,
              onSearch: _searchChanged,
              onClearSearch: _clearSearch,
              onOpenMoreFilter: moreFilter == null
                  ? null
                  : () => _openFilter(moreFilter.open),
              onOpenSingleFilter: widget.filterBuilder == null ? null : _filter,
              onOpenFilter: (filter) => _openFilter(filter.open),
              onClearFilter: (update) => _applyFilterUpdate(_current, update),
              onReset: () => _resetControllerConstraints(_current),
              onSort:
                  !selecting &&
                      (sortOptions.isNotEmpty ||
                          widget.sortBuilder != null ||
                          widget.sortAction != null)
                  ? () => _sort(sortOptions)
                  : null,
            ),
            if (selecting) _buildSelectionBar(approval, selection!),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                physics: busy ? const NeverScrollableScrollPhysics() : null,
                children: [
                  RequestWorkspaceList<T>(
                    cubit: widget.submission,
                    list: submission,
                    mode: RequestMode.submission,
                    paginationEnabled: _mode == RequestMode.submission && !busy,
                    idOf: widget.idOf,
                    cardBuilder: widget.cardBuilder,
                    skeletonBuilder: (context) =>
                        widget.skeletonBuilder(context, RequestMode.submission),
                    onOpen: _open,
                    onRefresh: () => _refresh(RequestMode.submission),
                    onResetConstraints: () =>
                        _resetControllerConstraints(widget.submission),
                    emptyState: widget.emptyState,
                    filteredEmptyState: widget.filteredEmptyState,
                  ),
                  RequestWorkspaceList<T>(
                    cubit: widget.approval,
                    list: approval,
                    mode: RequestMode.approval,
                    paginationEnabled: _mode == RequestMode.approval && !busy,
                    selection: widget.selection,
                    selectionState: selection,
                    idOf: widget.idOf,
                    cardBuilder: widget.cardBuilder,
                    skeletonBuilder: (context) =>
                        widget.skeletonBuilder(context, RequestMode.approval),
                    onOpen: _open,
                    onRefresh: () => _refresh(RequestMode.approval),
                    onResetConstraints: () =>
                        _resetControllerConstraints(widget.approval),
                    emptyState: widget.emptyState,
                    filteredEmptyState: widget.filteredEmptyState,
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: selecting
            ? RequestWorkspaceBulkActionBar(
                busy: busy,
                hasSelection: selectedCount > 0,
                rejectLabel: strings.rejectSelection(selectedCount),
                approveLabel: strings.approveSelection(selectedCount),
                onReject: () => _bulk(WorkflowAction.reject),
                onApprove: () => _bulk(WorkflowAction.approve),
              )
            : primaryAction == null
            ? null
            : RequestWorkspacePrimaryActionBar(
                label: primaryAction.label,
                icon: primaryAction.icon,
                onPressed: primaryAction.onPressed,
              ),
      ),
    );
  }
}

final class RequestWorkspaceAction {
  const RequestWorkspaceAction({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
}
