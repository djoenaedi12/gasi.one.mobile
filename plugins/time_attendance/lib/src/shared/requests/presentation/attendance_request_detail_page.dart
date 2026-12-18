import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../localization/l10n/time_attendance_localizations.dart';
import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';
import '../domain/attendance_request_repository.dart';
import 'attendance_detail_cubit.dart';
import 'attendance_approval_timeline.dart';

class AttendanceRequestDetailPage<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft
>
    extends StatelessWidget {
  const AttendanceRequestDetailPage({
    super.key,
    required this.repository,
    required this.attachments,
    required this.contextProvider,
    required this.requestId,
    required this.mode,
    required this.fieldsBuilder,
  });

  final AttendanceRequestRepository<T, D> repository;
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

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = AttendanceDetailCubit<T, D>(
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
    child: BlocBuilder<AttendanceDetailCubit<T, D>, AttendanceDetailState<T>>(
      builder: _buildDetail,
    ),
  );

  Widget _buildDetail(BuildContext context, AttendanceDetailState<T> state) {
    final strings = TimeAttendanceLocalizations.of(context);
    final cubit = context.read<AttendanceDetailCubit<T, D>>();
    return switch (state) {
      AttendanceDetailLoading<T>() => Scaffold(
        appBar: buildRequestAppBar(context, title: strings.requestDetails),
        body: const Center(child: CircularProgressIndicator()),
      ),
      AttendanceDetailFailed<T>(:final failure) => Scaffold(
        appBar: buildRequestAppBar(context, title: strings.requestDetails),
        body: AppErrorView(
          message: failure.localizedMessage(AppLocalizations.of(context)),
          actionLabel: RequestLocalizations.of(context).retry,
          onAction: cubit.load,
        ),
      ),
      AttendanceDetailReady<T>() => _readyDetail(context, cubit, state),
    };
  }

  Widget _readyDetail(
    BuildContext context,
    AttendanceDetailCubit<T, D> cubit,
    AttendanceDetailReady<T> state,
  ) {
    final strings = TimeAttendanceLocalizations.of(context);
    final labels = RequestLocalizations.of(context);
    final request = state.request;
    final fields = switch (state.fields) {
      Success<List<CustomFieldDefinition>>(:final data) => data,
      FailureResult<List<CustomFieldDefinition>>() =>
        const <CustomFieldDefinition>[],
    };

    return RequestDetailScaffold(
      title: strings.requestDetails,
      metadata: request.metadata,
      sections: [
        fieldsBuilder(context, request, cubit.download),
        if (request.customValues.isNotEmpty)
          RequestFormSection(
            title: strings.additionalInformation,
            children: [
              RequestCustomFieldsSection.readOnly(
                fields: fields,
                values: request.customValues,
                savedLabels: request.customFieldLabels,
              ),
              if (state.fields is FailureResult<List<CustomFieldDefinition>>)
                _retryTile(context, strings.loadCustomFieldsFailed, cubit.load),
            ],
          ),
        RequestFormSection(
          title: labels.approvalFlow,
          children: [AttendanceApprovalTimeline<T, D>(request: request)],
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
