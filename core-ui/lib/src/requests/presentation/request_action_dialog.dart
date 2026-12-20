import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/dialogs/app_dialog.dart';
import '../../design_system/components/inputs/app_text_form_field.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_radius.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/patterns/app_result_content.dart';
import '../../design_system/patterns/app_result_dialog.dart';
import '../../localization/failure_localization.dart';
import '../../localization/l10n/app_localizations.dart';
import '../localization/request_localizations.dart';

enum RequestActionDialogTone { primary, neutral, destructive }

Future<void> showRequestResult(
  BuildContext context, {
  required AppResultStatus status,
  required String message,
  String? title,
}) async {
  final strings = AppLocalizations.of(context);
  final isSuccess = status == AppResultStatus.success;
  await AppResultDialog.show<void>(
    context,
    builder: (dialogContext) => AppResultContent(
      status: status,
      title:
          title ??
          (isSuccess ? strings.operationSuccessful : strings.operationFailed),
      message: message,
      primaryActionLabel: isSuccess
          ? RequestLocalizations.of(dialogContext).done
          : MaterialLocalizations.of(dialogContext).okButtonLabel,
      onPrimaryAction: () => Navigator.of(dialogContext).pop(),
      compact: isSuccess,
      showDivider: false,
    ),
  );
}

Future<bool> showRequestActionResult(
  BuildContext context,
  Result<void> result, {
  required String successTitle,
  required String successMessage,
  String? failureMessage,
}) async {
  switch (result) {
    case Success<void>():
      await showRequestResult(
        context,
        status: AppResultStatus.success,
        title: successTitle,
        message: successMessage,
      );
      return true;
    case FailureResult<void>(:final failure):
      if (failure is! CancelledFailure) {
        await showRequestResult(
          context,
          status: AppResultStatus.failure,
          message:
              failureMessage ??
              failure.localizedMessage(AppLocalizations.of(context)),
        );
      }
      return false;
  }
}

/// Returns the optional remark on confirmation, or null if dismissed.
Future<String?> showRequestActionDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String dismissLabel,
  required String confirmLabel,
  required RequestActionDialogTone tone,
  String? remarkHint,
  bool remarkRequired = false,
}) => showDialog<String>(
  context: context,
  builder: (_) => _RequestActionDialog(
    title: title,
    message: message,
    dismissLabel: dismissLabel,
    confirmLabel: confirmLabel,
    tone: tone,
    remarkHint: remarkHint,
    remarkRequired: remarkRequired,
  ),
);

class _RequestActionDialog extends StatefulWidget {
  const _RequestActionDialog({
    required this.title,
    required this.message,
    required this.dismissLabel,
    required this.confirmLabel,
    required this.tone,
    required this.remarkHint,
    required this.remarkRequired,
  });

  final String title;
  final String message;
  final String dismissLabel;
  final String confirmLabel;
  final RequestActionDialogTone tone;
  final String? remarkHint;
  final bool remarkRequired;

  @override
  State<_RequestActionDialog> createState() => _RequestActionDialogState();
}

class _RequestActionDialogState extends State<_RequestActionDialog> {
  final _remark = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _remark.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    final strings = RequestLocalizations.of(context);
    final remarkHint =
        widget.remarkHint ?? (widget.remarkRequired ? strings.remark : null);
    void confirm() {
      if (_form.currentState!.validate()) navigator.pop(_remark.text.trim());
    }

    final confirmButton = switch (widget.tone) {
      RequestActionDialogTone.primary => AppButton.primary(
        label: widget.confirmLabel,
        onPressed: confirm,
        compact: true,
      ),
      RequestActionDialogTone.neutral => AppButton.neutralOutline(
        label: widget.confirmLabel,
        onPressed: confirm,
        compact: true,
      ),
      RequestActionDialogTone.destructive => AppButton.destructiveOutline(
        label: widget.confirmLabel,
        onPressed: confirm,
        compact: true,
      ),
    };

    return AppDialog(
      maxWidth: 352,
      borderRadius: AppRadius.lg,
      header: AppConfirmationHeader(title: widget.title),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              AppText(widget.message, tone: AppTextTone.muted),
              if (remarkHint case final hint?)
                AppTextFormField(
                  controller: _remark,
                  label: hint,
                  hint: widget.remarkRequired ? '$hint *' : hint,
                  labelVisible: false,
                  validator: (value) =>
                      widget.remarkRequired &&
                          (value == null || value.trim().isEmpty)
                      ? AppLocalizations.of(context).requiredValue
                      : null,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 3,
                ),
              Row(
                spacing: AppSpacing.xs,
                children: [
                  Expanded(
                    child: AppButton.neutralOutline(
                      label: widget.dismissLabel,
                      onPressed: () => navigator.pop(),
                      compact: true,
                    ),
                  ),
                  Expanded(child: confirmButton),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
