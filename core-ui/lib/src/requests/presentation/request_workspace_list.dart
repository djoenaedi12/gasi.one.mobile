import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/inputs/app_checkbox_theme.dart';
import '../../design_system/patterns/app_error_view.dart';
import '../../localization/failure_localization.dart';
import '../../localization/l10n/app_localizations.dart';
import '../application/request_list_cubit.dart';
import '../application/request_selection_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_empty_state.dart';
import 'request_workspace_widgets.dart';

class RequestWorkspaceList<T> extends StatefulWidget {
  const RequestWorkspaceList({
    required this.cubit,
    required this.list,
    required this.mode,
    required this.paginationEnabled,
    required this.idOf,
    required this.cardBuilder,
    required this.skeletonBuilder,
    required this.onOpen,
    required this.onRefresh,
    required this.onResetConstraints,
    this.emptyState,
    this.filteredEmptyState,
    this.selection,
    this.selectionState,
    super.key,
  });

  final RequestListCubit<T> cubit;
  final RequestListState<T> list;
  final RequestMode mode;
  final bool paginationEnabled;
  final RequestSelectionCubit<T>? selection;
  final RequestSelectionState<T>? selectionState;
  final int Function(T) idOf;
  final Widget Function(BuildContext, T, RequestMode) cardBuilder;
  final WidgetBuilder skeletonBuilder;
  final Future<void> Function(T, RequestMode) onOpen;
  final Future<void> Function() onRefresh;
  final VoidCallback onResetConstraints;
  final Widget? emptyState;
  final Widget? filteredEmptyState;

  @override
  State<RequestWorkspaceList<T>> createState() =>
      _RequestWorkspaceListState<T>();
}

class _RequestWorkspaceListState<T> extends State<RequestWorkspaceList<T>> {
  static const _prefetchExtent = 240.0;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadNextPage);
    _checkAfterLayout();
  }

  @override
  void didUpdateWidget(covariant RequestWorkspaceList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.paginationEnabled &&
        (!oldWidget.paginationEnabled || oldWidget.list != widget.list)) {
      _checkAfterLayout();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _checkAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadNextPage();
    });
  }

  void _loadNextPage() {
    final cubit = widget.cubit;
    final list = cubit.state;
    if (!widget.paginationEnabled ||
        !list.initialized ||
        list.loading ||
        !list.hasNext ||
        list.failure != null ||
        !_scroll.hasClients ||
        !_scroll.position.hasContentDimensions ||
        _scroll.position.extentAfter > _prefetchExtent) {
      return;
    }
    unawaited(cubit.nextPage());
  }

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    final list = widget.list;
    final hasItems = list.items.isNotEmpty;
    final failure = list.failure;
    final errorView = failure == null
        ? null
        : AppErrorView(
            message: failure.localizedMessage(AppLocalizations.of(context)),
            actionLabel: strings.retry,
            onAction: hasItems ? widget.cubit.nextPage : widget.onRefresh,
          );

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) _loadNextPage();
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () async {
          final selection = widget.selection;
          if (selection?.state.busy == true) return;
          selection?.done();
          await widget.onRefresh();
        },
        child: CustomScrollView(
          key: PageStorageKey(widget.mode),
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (!hasItems && list.loading)
              SliverToBoxAdapter(
                child: RequestWorkspaceListSkeleton(
                  itemBuilder: widget.skeletonBuilder,
                ),
              )
            else if (!hasItems)
              SliverFillRemaining(
                hasScrollBody: false,
                child: errorView ?? _resolveEmptyState(),
              )
            else ...[
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildItem(context, list.items[index]),
                  childCount: list.items.length,
                ),
              ),
              if (errorView != null)
                SliverToBoxAdapter(child: errorView)
              else if (list.loading)
                SliverToBoxAdapter(
                  child: RequestWorkspaceListSkeleton(
                    itemBuilder: widget.skeletonBuilder,
                    itemCount: 1,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, T item) {
    final selectionCubit = widget.selection;
    final currentSelection = widget.selectionState;
    final busy = currentSelection?.busy == true;
    final selecting = currentSelection?.selecting == true;
    return InkWell(
      onLongPress: selectionCubit == null || busy
          ? null
          : () => selectionCubit.toggle(item),
      onTap: selecting
          ? () => selectionCubit?.toggle(item)
          : () => widget.onOpen(item, widget.mode),
      child: Row(
        children: [
          if (selecting && selectionCubit != null)
            AppCheckboxTheme(
              child: Checkbox(
                value: currentSelection!.selectedIds.contains(
                  widget.idOf(item),
                ),
                onChanged: busy || !selectionCubit.canSelect(item)
                    ? null
                    : (_) => selectionCubit.toggle(item),
              ),
            ),
          Expanded(child: widget.cardBuilder(context, item, widget.mode)),
        ],
      ),
    );
  }

  Widget _resolveEmptyState() {
    final list = widget.list;
    final filtered =
        list.query.search.trim().isNotEmpty || list.query.filters.isNotEmpty;
    final configured = filtered
        ? widget.filteredEmptyState ?? widget.emptyState
        : widget.emptyState;
    return configured ??
        RequestEmptyState(
          filtered: filtered,
          onReset: filtered ? widget.onResetConstraints : null,
        );
  }
}
