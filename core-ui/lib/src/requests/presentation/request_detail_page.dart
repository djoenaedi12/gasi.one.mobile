import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../custom_fields/custom_fields_section.dart';
import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/surfaces/app_form_section.dart';
import '../../design_system/patterns/app_error_view.dart';
import '../../localization/failure_localization.dart';
import '../../localization/l10n/app_localizations.dart';
import '../application/request_detail_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_components.dart';
import 'request_screen_skeleton.dart';
import 'request_workflow_timeline.dart';

class RequestDetailPage<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft
>
    extends StatelessWidget {
  const RequestDetailPage({
    super.key,
    required this.repository,
    required this.attachments,
    required this.contextProvider,
    required this.requestId,
    required this.mode,
    required this.fieldsBuilder,
    required this.skeletonSections,
  });

  final WorkflowRequestRepository<T, D> repository;
  final AttachmentRepository attachments;
  final BusinessContextProvider contextProvider;
  final int requestId;
  final RequestMode mode;
  final Widget Function(
    BuildContext,
    T,
    Future<Result<List<int>>> Function(RequestAttachment),
  )
  fieldsBuilder;
  final List<RequestSkeletonSection> skeletonSections;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = RequestDetailCubit<T, D>(
        repository: repository,
        attachments: attachments,
        contextProvider: contextProvider,
        requestId: requestId,
        mode: mode,
        allowApprovalActions: false,
      );
      unawaited(cubit.load());
      return cubit;
    },
    child: BlocBuilder<RequestDetailCubit<T, D>, RequestDetailState<T>>(
      builder: _buildDetail,
    ),
  );

  Widget _buildDetail(BuildContext context, RequestDetailState<T> state) {
    final strings = RequestLocalizations.of(context);
    final cubit = context.read<RequestDetailCubit<T, D>>();
    return switch (state) {
      RequestDetailLoading<T>() => RequestDetailScaffold(
        title: strings.requestDetails,
        sections: [
          RequestScreenSkeleton.detail(fieldSections: skeletonSections),
        ],
      ),
      RequestDetailFailed<T>(:final failure) => Scaffold(
        appBar: buildRequestAppBar(
          context,
          title: strings.requestDetails,
          showDivider: true,
        ),
        body: AppErrorView(
          message: failure.localizedMessage(AppLocalizations.of(context)),
          actionLabel: RequestLocalizations.of(context).retry,
          onAction: cubit.load,
        ),
      ),
      RequestDetailReady<T>() => _readyDetail(context, cubit, state),
    };
  }

  Widget _readyDetail(
    BuildContext context,
    RequestDetailCubit<T, D> cubit,
    RequestDetailReady<T> state,
  ) {
    final strings = RequestLocalizations.of(context);
    final labels = strings;
    final request = state.request;
    final fields = switch (state.fields) {
      Success<List<CustomFieldDefinition>>(:final data) => data,
      FailureResult<List<CustomFieldDefinition>>() =>
        const <CustomFieldDefinition>[],
    };

    return RequestDetailScaffold(
      title: strings.requestDetails,
      metadata: request.metadata,
      history: request.workflowDetails,
      sections: [
        fieldsBuilder(context, request, cubit.download),
        if (request.customValues.isNotEmpty)
          AppFormSection(
            title: strings.additionalInformation,
            children: [
              CustomFieldsSection.readOnly(
                fields: fields,
                values: request.customValues,
                savedLabels: request.customFieldLabels,
              ),
              if (state.fields is FailureResult<List<CustomFieldDefinition>>)
                _retryTile(context, strings.loadCustomFieldsFailed, cubit.load),
            ],
          ),
        AppFormSection(
          title: labels.approvalFlow,
          children: [RequestWorkflowTimeline<T, D>(request: request)],
        ),
      ],
    );
  }

  Widget _retryTile(BuildContext context, String message, VoidCallback retry) =>
      ListTile(
        title: Text(message),
        trailing: AppButton.link(
          label: RequestLocalizations.of(context).retry,
          onPressed: retry,
        ),
      );
}
