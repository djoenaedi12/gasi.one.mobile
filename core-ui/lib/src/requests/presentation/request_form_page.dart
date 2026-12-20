import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../attachments/attachments_field.dart';
import '../../custom_fields/custom_fields_section.dart';
import '../../design_system/components/app_bar/app_top_bar.dart';
import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/feedback/app_field_skeleton.dart';
import '../../design_system/components/inputs/app_picker_form_field.dart';
import '../../design_system/components/inputs/app_switch.dart';
import '../../design_system/components/inputs/app_text_form_field.dart';
import '../../design_system/components/surfaces/app_form_section.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/patterns/app_error_view.dart';
import '../../pickers/picker_scope.dart';
import '../application/request_form_cubit.dart';
import '../localization/request_localizations.dart';
import 'request_components.dart';
import 'request_form_scaffold.dart';
import 'request_override_fields.dart';
import 'request_page_skeleton.dart';
import 'request_screen_skeleton.dart';

/// Shared request form shell with feature-supplied fields.
class RequestFormPage<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft,
  V extends Object,
  C extends RequestFormCubit<T, D, V>
>
    extends StatefulWidget {
  const RequestFormPage({
    super.key,
    required this.createCubit,
    required this.attachments,
    required this.title,
    required this.requestName,
    required this.fieldsBuilder,
    required this.skeletonSections,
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
  final List<RequestSkeletonSection> skeletonSections;
  final bool Function(RequestFormState<V>, RequestFormState<V>)? listenWhen;
  final void Function(BuildContext, RequestFormState<V>)? listener;
  final String? Function(BuildContext, Failure)? saveFailureMessage;
  final T? request;

  @override
  State<RequestFormPage<T, D, V, C>> createState() =>
      _RequestFormPageState<T, D, V, C>();
}

class _RequestFormPageState<
  T extends WorkflowRequest,
  D extends WorkflowRequestDraft,
  V extends Object,
  C extends RequestFormCubit<T, D, V>
>
    extends State<RequestFormPage<T, D, V, C>> {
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
  Widget build(BuildContext context) => BlocConsumer<C, RequestFormState<V>>(
    bloc: _cubit,
    listenWhen: widget.listenWhen,
    listener: (context, state) => widget.listener?.call(context, state),
    builder: _buildForm,
  );

  Widget _buildForm(BuildContext context, RequestFormState<V> state) {
    final strings = RequestLocalizations.of(context);
    final labels = strings;
    final request = widget.request;
    final title = widget.title;
    if (state.phase == RequestFormPhase.initial ||
        state.phase == RequestFormPhase.loading) {
      return RequestFormScaffold(
        title: title,
        onSave: _save,
        actions: const [WorkflowAction.submit],
        saveEnabled: false,
        sections: [
          RequestScreenSkeleton.form(
            fieldSections: widget.skeletonSections,
            showMetadata: request != null,
            showRequestedFor: _cubit.canAssign || state.assignment,
            showAssignee: state.assignment,
            customFieldCount: state.customValues.length,
          ),
        ],
      );
    }
    if (state.phase == RequestFormPhase.failed) {
      return Scaffold(
        appBar: AppTopBar(title: title),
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
              AppFormSection(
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
                  AttachmentsField(
                    key: ValueKey('${_cubit.entityType}-attachments'),
                    repository: widget.attachments,
                    pickers: PickerScope.of(context),
                    attachments: state.attachments,
                    requirements: _cubit.attachmentRequirements,
                    onChanged: _cubit.setAttachments,
                    onUploadingChanged: _cubit.setUploadingAttachment,
                  ),
                ],
              ),
              if (state.fields.isNotEmpty)
                AppFormSection(
                  title: strings.additionalInformation,
                  children: [
                    CustomFieldsSection(
                      fields: state.fields,
                      values: state.customValues,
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
    RequestFormState<V> state,
    RequestLocalizations strings,
  ) => AppFormSection(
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
    RequestFormState<V> state,
    RequestLocalizations strings,
  ) {
    final labels = RequestLocalizations.of(context);
    return AppFormSection(
      title: labels.approvalFlow,
      children: [
        switch (state.executorPhase) {
          RequestFormPhase.initial ||
          RequestFormPhase.loading => RequestPageSkeleton(
            sections: [
              for (
                var i = 0;
                i < (state.executors.isEmpty ? 1 : state.executors.length);
                i++
              )
                const AppFieldSkeleton.input(),
            ],
          ),
          RequestFormPhase.failed => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(labels.approvalFlowUnavailable, tone: AppTextTone.error),
              AppButton.link(
                label: labels.retry,
                onPressed: _cubit.retryExecutors,
              ),
            ],
          ),
          RequestFormPhase.ready when state.executors.isEmpty => AppText(
            strings.approvalFlowAfterSubmit,
            tone: AppTextTone.muted,
          ),
          RequestFormPhase.ready => RequestOverrideFields(
            executors: state.executors,
            onPick: (executor) => _pickEmployee(
              RequestPickerKeys.employee,
              executor.nodeName,
              arguments: executor.node.overrideEmployeeFilters,
            ),
            onChanged: _cubit.setExecutor,
          ),
        },
      ],
    );
  }
}
