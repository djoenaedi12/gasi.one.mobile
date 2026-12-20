import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:skeletonizer/skeletonizer.dart' show Bone;

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/dialogs/app_dialog.dart';
import '../../design_system/components/feedback/app_skeleton.dart';
import '../../design_system/components/surfaces/app_initial_avatar.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/patterns/app_error_view.dart';
import '../../localization/failure_localization.dart';
import '../../localization/l10n/app_localizations.dart';
import '../application/request_list_cubit.dart';
import '../localization/request_localizations.dart';

Future<void> showRequestWorkflowOwnersDialog(
  BuildContext context, {
  required String nodeName,
  required Future<Result<PageResult<EmployeeIdentity>>> Function(RequestQuery)
  load,
}) => showDialog<void>(
  context: context,
  builder: (_) => BlocProvider(
    create: (_) {
      final cubit = RequestListCubit<EmployeeIdentity>(
        initialQuery: RequestQuery(),
        load: load,
      );
      unawaited(cubit.refresh());
      return cubit;
    },
    child: _OwnersDialog(nodeName: nodeName),
  ),
);

class _OwnersDialog extends StatelessWidget {
  const _OwnersDialog({required this.nodeName});

  final String nodeName;

  @override
  Widget build(BuildContext context) {
    final strings = RequestLocalizations.of(context);
    return AppDialog(
      header: AppDialogHeader(
        title: strings.approvers,
        subtitle: nodeName,
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      ),
      body:
          BlocBuilder<
            RequestListCubit<EmployeeIdentity>,
            RequestListState<EmployeeIdentity>
          >(builder: _body),
    );
  }

  Widget _body(BuildContext context, RequestListState<EmployeeIdentity> state) {
    final cubit = context.read<RequestListCubit<EmployeeIdentity>>();
    final strings = RequestLocalizations.of(context);
    final failure = state.failure;
    final items = state.items;
    if (items.isEmpty && failure != null) {
      return AppErrorView(
        message: failure.localizedMessage(AppLocalizations.of(context)),
        actionLabel: strings.retry,
        onAction: cubit.refresh,
      );
    }
    if (items.isEmpty && state.initialized && !state.loading) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: AppText(strings.noApprovers),
      );
    }
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (event) {
        if (!state.loading &&
            failure == null &&
            state.hasNext &&
            event.metrics.extentAfter < 100) {
          unawaited(cubit.nextPage());
        }
        return false;
      },
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: items.length + (state.hasNext || failure != null ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < items.length) {
            final employee = items[index];
            return ListTile(
              leading: AppInitialAvatar(name: employee.name),
              title: AppText(employee.name),
              subtitle: employee.number == null
                  ? null
                  : AppText(employee.number!, tone: AppTextTone.muted),
            );
          }
          if (state.loading || !state.initialized) {
            return AppSkeleton(
              child: Column(
                children: [
                  for (var i = 0; i < (items.isEmpty ? 3 : 1); i++)
                    const ListTile(
                      leading: Bone.circle(size: 40),
                      title: Bone.text(width: 120),
                    ),
                ],
              ),
            );
          }
          if (failure != null) {
            return AppErrorView(
              message: failure.localizedMessage(AppLocalizations.of(context)),
              actionLabel: strings.retry,
              onAction: cubit.nextPage,
            );
          }
          return Center(
            child: AppButton.ghost(
              label: strings.loadMore,
              onPressed: cubit.nextPage,
            ),
          );
        },
      ),
    );
  }
}
