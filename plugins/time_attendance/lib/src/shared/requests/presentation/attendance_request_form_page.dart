import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../localization/l10n/time_attendance_localizations.dart';
import '../domain/attendance_request.dart';
import '../domain/attendance_request_draft.dart';
import 'attendance_approval_flow.dart';
import 'attendance_form_cubit.dart';

/// Shared request form shell for attendance features with their own fields.
class AttendanceRequestFormPage<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft,
  V extends Object,
  C extends AttendanceFormCubit<T, D, V>
>
    extends StatefulWidget {
  const AttendanceRequestFormPage({
    super.key,
    required this.createCubit,
    required this.attachments,
    required this.title,
    required this.requestName,
    required this.fieldsBuilder,
    this.listenWhen,
    this.listener,
    this.saveFailureMessage,
    this.request,
  });

  final C Function() createCubit;
  final AttachmentRepository attachments;
  final String title;
  final String requestName;
  final Widget Function(BuildContext, C) fieldsBuilder;
  final bool Function(AttendanceFormState<V>, AttendanceFormState<V>)?
  listenWhen;
  final void Function(BuildContext, AttendanceFormState<V>)? listener;
  final String? Function(BuildContext, Failure)? saveFailureMessage;
  final T? request;

  @override
  State<AttendanceRequestFormPage<T, D, V, C>> createState() =>
      _AttendanceRequestFormPageState<T, D, V, C>();
}

class _AttendanceRequestFormPageState<
  T extends AttendanceRequest,
  D extends AttendanceRequestDraft,
  V extends Object,
  C extends AttendanceFormCubit<T, D, V>
>
    extends State<AttendanceRequestFormPage<T, D, V, C>> {
  final _description = TextEditingController();
  late final C _cubit;

  @override
  void initState() {
    super.initState();
    _description.text = widget.request?.description ?? '';
    _cubit = widget.createCubit();
    unawaited(_cubit.prepare());
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    _description.dispose();
    super.dispose();
  }

  Future<RequestReference?> _pickReference(
    PickerKey<RequestReference> key,
    String title, {
    Map<String, Object?> arguments = const {},
  }) => PickerScope.of(context).open(
    context,
    key,
    request: PickerRequest(title: title, arguments: arguments),
  );

  Future<EmployeeIdentity?> _pickEmployee(
    PickerKey<RequestReference> key,
    String title, {
    Map<String, Object?> arguments = const {},
  }) async {
    final value = await _pickReference(key, title, arguments: arguments);
    return value == null
        ? null
        : EmployeeIdentity(
            id: value.id,
            name: value.label,
            number: value.code,
            version: value.version,
          );
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<C, AttendanceFormState<V>>(
    bloc: _cubit,
    listenWhen: widget.listenWhen,
    listener: (context, state) => widget.listener?.call(context, state),
    builder: _buildForm,
  );

  Widget _buildForm(BuildContext context, AttendanceFormState<V> state) {
    final strings = TimeAttendanceLocalizations.of(context);
    final labels = RequestLocalizations.of(context);
    final request = widget.request;
    final title = widget.title;
    if (state.phase == AttendanceFormPhase.initial ||
        state.phase == AttendanceFormPhase.loading) {
      return Scaffold(
        appBar: buildRequestAppBar(context, title: title),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (state.phase == AttendanceFormPhase.failed) {
      return Scaffold(
        appBar: buildRequestAppBar(context, title: title),
        body: AppErrorView(
          message: strings.loadFormFailed,
          actionLabel: labels.retry,
          onAction: _cubit.prepare,
        ),
      );
    }
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _description,
      builder: (context, _, _) => RequestFormScaffold(
        title: title,
        onSave: _save,
        submitSuccessMessage: labels.requestInProgress(widget.requestName),
        actions: const [WorkflowAction.submit],
        hasUnsavedChanges:
            _cubit.hasUnsavedChanges ||
            _description.text.trim() != (request?.description.trim() ?? ''),
        saveEnabled:
            _cubit.canSave &&
            _cubit.isReasonValid(
              _description.text,
              action: WorkflowAction.draft,
            ),
        submitEnabled:
            _cubit.canSubmit && _cubit.isReasonValid(_description.text),
        sections: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              if (request != null)
                RequestMetadataView(metadata: request.metadata),
              if (_cubit.canAssign || state.assignment)
                _assignmentSection(state, strings),
              widget.fieldsBuilder(context, _cubit),
              RequestFormSection(
                title: strings.reasonAndAttachment,
                children: [
                  AppTextFormField(
                    controller: _description,
                    label: strings.reason,
                    hint: strings.reasonHint,
                    requiredIndicator: _cubit.reasonRequired,
                    validator: (value) =>
                        _cubit.isReasonValid(
                          value,
                          action: WorkflowAction.draft,
                        )
                        ? null
                        : strings.requiredField,
                    autovalidateMode:
                        _cubit.requiresReason(WorkflowAction.draft)
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,
                    minLines: 3,
                    maxLines: 4,
                    maxLength: 100,
                  ),
                  RequestAttachmentsField(
                    key: ValueKey('${_cubit.entityType}-attachments'),
                    repository: widget.attachments,
                    pickers: PickerScope.of(context),
                    attachments: state.attachments,
                    onChanged: _cubit.setAttachments,
                    onUploadingChanged: _cubit.setUploadingAttachment,
                  ),
                ],
              ),
              if (state.fields.isNotEmpty)
                RequestFormSection(
                  title: strings.additionalInformation,
                  children: [
                    RequestCustomFieldsSection(
                      fields: state.fields,
                      values: state.customValues,
                      editing: request != null,
                      onChanged: _cubit.setCustomValue,
                    ),
                  ],
                ),
              _approvalSection(context, state, strings),
            ],
          ),
        ],
      ),
    );
  }

  Future<Result<void>> _save(WorkflowAction action) async {
    final result = await _cubit.save(
      action: action,
      description: _description.text,
    );
    if (result case FailureResult<void>(:final failure) when mounted) {
      final message = widget.saveFailureMessage?.call(context, failure);
      if (message != null) {
        return FailureResult(ValidationFailure(message: message));
      }
    }
    return result;
  }

  Widget _assignmentSection(
    AttendanceFormState<V> state,
    TimeAttendanceLocalizations strings,
  ) => RequestFormSection(
    title: strings.requestedFor,
    children: [
      AppSwitch(
        value: state.assignment,
        label: strings.assignment,
        enabled: _cubit.canAssign,
        onChanged: _cubit.setAssignment,
      ),
      if (state.assignment)
        AppPickerFormField<EmployeeIdentity>(
          label: strings.assignee,
          hint: strings.chooseAssignee,
          value: state.assignee,
          labelOf: (value) => value.name,
          requiredIndicator: true,
          enabled: _cubit.canAssign,
          validator: (value) => value == null ? strings.requiredField : null,
          onPick: (_) => _pickEmployee(
            RequestPickerKeys.subordinate,
            strings.assignee,
            arguments: {
              'subordinate': _cubit.employee?.id,
              'entity': _cubit.entityType,
            },
          ),
          onChanged: _cubit.setAssignee,
        ),
    ],
  );

  Widget _approvalSection(
    BuildContext context,
    AttendanceFormState<V> state,
    TimeAttendanceLocalizations strings,
  ) {
    final labels = RequestLocalizations.of(context);
    return RequestFormSection(
      title: labels.approvalFlow,
      children: [
        switch (state.executorPhase) {
          AttendanceFormPhase.initial ||
          AttendanceFormPhase.loading => const LinearProgressIndicator(),
          AttendanceFormPhase.failed => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(labels.approvalFlowUnavailable, tone: AppTextTone.error),
              AppButton.link(
                label: labels.retry,
                onPressed: _cubit.retryExecutors,
              ),
            ],
          ),
          AttendanceFormPhase.ready when state.executors.isEmpty => AppText(
            strings.approvalFlowAfterSubmit,
            tone: AppTextTone.muted,
          ),
          AttendanceFormPhase.ready => AttendanceApprovalFlow(
            applicant: widget.request?.metadata.employee ?? _cubit.employee,
            executors: state.executors,
            onPick: (executor) async {
              final selected = await _pickEmployee(
                RequestPickerKeys.employee,
                executor.nodeName,
              );
              if (mounted && selected != null) {
                _cubit.setExecutor(executor.nodeId, selected);
              }
            },
          ),
        },
      ],
    );
  }
}
