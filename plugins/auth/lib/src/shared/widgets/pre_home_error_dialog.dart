import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

Future<void> showPreHomeErrorDialog(
  BuildContext context, {
  required String message,
}) => AppResultDialog.show<void>(
  context,
  barrierDismissible: false,
  builder: (dialogContext) => AppResultContent(
    status: AppResultStatus.failure,
    title: AppLocalizations.of(context).operationFailed,
    message: message,
    primaryActionLabel: MaterialLocalizations.of(context).closeButtonLabel,
    onPrimaryAction: () => Navigator.pop(dialogContext),
  ),
);
