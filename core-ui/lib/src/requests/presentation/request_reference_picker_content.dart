import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:skeletonizer/skeletonizer.dart' show Bone;

import '../../design_system/components/buttons/app_icon_button.dart';
import '../../design_system/components/feedback/app_skeleton.dart';
import '../../design_system/components/inputs/app_checkbox_theme.dart';
import '../../design_system/components/inputs/app_text_form_field.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/patterns/app_empty_view.dart';
import '../../design_system/patterns/app_error_view.dart';
import '../../localization/failure_localization.dart';
import '../../localization/l10n/app_localizations.dart';
import '../application/request_list_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_components.dart';

/// Reusable reference search and selection with no Scaffold or navigation.
/// Supply bounded height (for example Expanded in a page or picker sheet).
class RequestReferencePickerContent extends StatefulWidget {
  const RequestReferencePickerContent({
    super.key,
    required this.onSelected,
    required this.repository,
    required this.kind,
    this.filters = const {},
    this.isEligible,
    this.selectedIds,
  });
  final ValueChanged<RequestReference> onSelected;
  final RequestReferenceRepository repository;
  final RequestReferenceKind kind;
  final Map<String, Object?> filters;
  final bool Function(RequestReference)? isEligible;

  /// When supplied, rows toggle a checkbox instead of picking a single value.
  final Set<int>? selectedIds;

  @override
  State<RequestReferencePickerContent> createState() =>
      _RequestReferencePickerContentState();
}

class _RequestReferencePickerContentState
    extends State<RequestReferencePickerContent> {
  static const _avatarSize = 40.0;
  late final RequestListCubit<RequestReference> _list;
  final _search = TextEditingController();
  final _scroll = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _list = RequestListCubit(
      initialQuery: RequestQuery(),
      load: (query) => widget.repository.list(
        widget.kind,
        search: query.search,
        page: query.page,
        size: query.size,
        filters: widget.filters,
      ),
    );
    _scroll.addListener(_loadNextPage);
    unawaited(_list.refresh());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    _scroll
      ..removeListener(_loadNextPage)
      ..dispose();
    unawaited(_list.close());
    super.dispose();
  }

  void _loadNextPage() {
    if (!_scroll.hasClients ||
        _scroll.position.extentAfter > 240 ||
        _list.state.loading ||
        !_list.state.hasNext ||
        _list.state.failure != null) {
      return;
    }
    unawaited(_list.nextPage());
  }

  void _searchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) unawaited(_list.setQuery(search: value));
    });
  }

  void _searchSubmitted(String value) {
    _searchDebounce?.cancel();
    unawaited(_list.setQuery(search: value));
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _search.clear();
    unawaited(_list.setQuery(search: ''));
  }

  bool get _showsEmployeeAvatar =>
      widget.kind == RequestReferenceKind.employee ||
      widget.kind == RequestReferenceKind.subordinate;

  Widget _skeletonRow() => ListTile(
    leading: _showsEmployeeAvatar ? const Bone.circle(size: _avatarSize) : null,
    title: const Bone.text(width: 144),
    subtitle: Bone.text(
      width: switch (widget.kind) {
        RequestReferenceKind.workingLocation ||
        RequestReferenceKind.shift => 168,
        _ => 64,
      },
    ),
  );

  Widget _referenceRow(BuildContext context, RequestReference item) {
    final avatar = _showsEmployeeAvatar
        ? RequestEmployeeAvatar(name: item.label, size: _avatarSize)
        : null;
    final title = Text(item.label);
    final subtitleLabel = item.subtitle ?? item.code;
    final subtitle = subtitleLabel == null || subtitleLabel.trim().isEmpty
        ? null
        : Text(subtitleLabel);
    final enabled = item.eligible && (widget.isEligible?.call(item) ?? true);

    if (widget.selectedIds case final selectedIds?) {
      final colors = context.appColors;
      final theme = Theme.of(context);
      final label = avatar == null
          ? title
          : Row(
              spacing: AppSpacing.sm,
              children: [
                avatar,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      if (subtitle != null)
                        DefaultTextStyle.merge(
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: enabled
                                ? colors.mutedForeground
                                : theme.disabledColor,
                          ),
                          child: subtitle,
                        ),
                    ],
                  ),
                ),
              ],
            );
      return AppCheckboxTheme(
        child: CheckboxListTile(
          value: selectedIds.contains(item.id),
          title: label,
          subtitle: avatar == null ? subtitle : null,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: enabled ? (_) => widget.onSelected(item) : null,
        ),
      );
    }

    return ListTile(
      leading: avatar,
      title: title,
      subtitle: subtitle,
      enabled: enabled,
      onTap: () => widget.onSelected(item),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xs,
        ),
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _search,
          builder: (context, value, _) {
            final strings = RequestLocalizations.of(context);
            return AppTextFormField(
              controller: _search,
              label: strings.search,
              labelVisible: false,
              hint: strings.search,
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: value.text.isEmpty
                  ? null
                  : AppIconButton.ghost(
                      icon: Icons.close,
                      tooltip: strings.clearSearch,
                      onPressed: _clearSearch,
                      size: 40,
                      iconSize: 18,
                    ),
              textInputAction: TextInputAction.search,
              onChanged: _searchChanged,
              onFieldSubmitted: _searchSubmitted,
            );
          },
        ),
      ),
      Expanded(
        child:
            BlocBuilder<
              RequestListCubit<RequestReference>,
              RequestListState<RequestReference>
            >(
              bloc: _list,
              builder: (context, state) {
                final strings = RequestLocalizations.of(context);
                if (state.loading && state.items.isEmpty) {
                  return AppSkeleton(
                    child: ListView.builder(
                      primary: false,
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      itemCount: 5,
                      itemBuilder: (_, _) => _skeletonRow(),
                    ),
                  );
                }
                if (state.failure != null && state.items.isEmpty) {
                  return Center(
                    child: AppErrorView(
                      message: state.failure!.localizedMessage(
                        AppLocalizations.of(context),
                      ),
                      actionLabel: strings.retry,
                      onAction: _list.refresh,
                    ),
                  );
                }
                if (state.items.isEmpty) {
                  return Center(child: AppEmptyView(title: strings.empty));
                }
                return ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  itemCount: state.items.length + 1,
                  itemBuilder: (context, index) {
                    if (index < state.items.length) {
                      return _referenceRow(context, state.items[index]);
                    }
                    return Column(
                      children: [
                        if (state.loading) AppSkeleton(child: _skeletonRow()),
                        if (state.failure != null)
                          AppErrorView(
                            message: state.failure!.localizedMessage(
                              AppLocalizations.of(context),
                            ),
                            actionLabel: strings.retry,
                            onAction: () => state.items.isEmpty
                                ? _list.refresh()
                                : _list.nextPage(),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
      ),
    ],
  );
}
