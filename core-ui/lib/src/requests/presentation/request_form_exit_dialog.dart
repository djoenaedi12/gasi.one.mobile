import 'package:flutter/material.dart';

import '../../design_system/components/buttons/app_button.dart';
import '../../design_system/components/dialogs/app_dialog.dart';
import '../../design_system/components/typography/app_text.dart';
import '../../design_system/foundations/app_colors.dart';
import '../../design_system/foundations/app_radius.dart';
import '../../design_system/foundations/app_spacing.dart';
import '../../design_system/foundations/app_typography.dart';
import '../localization/request_localizations.dart';

enum RequestFormExitAction { saveDraft, discard }

Future<RequestFormExitAction?> showRequestFormExitDialog(
  BuildContext context, {
  required bool canSaveDraft,
}) => showDialog<RequestFormExitAction>(
  context: context,
  builder: (context) {
    final strings = RequestLocalizations.of(context);
    final colors = context.appColors;
    final navigator = Navigator.of(context);
    final labelStyle = AppTypography.of(context).labelLarge;
    ButtonStyle outlinedStyle(Color foreground, Color border) =>
        OutlinedButton.styleFrom(
          foregroundColor: foreground,
          side: BorderSide(color: border),
          shape: const StadiumBorder(),
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.sm,
          ),
          textStyle: labelStyle,
        );
    double buttonWidth(String label) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width.ceilToDouble() + AppSpacing.xs * 2;
      painter.dispose();
      return width;
    }

    final keepEditing = OutlinedButton(
      style: outlinedStyle(colors.foreground, colors.border),
      onPressed: () => navigator.pop(),
      child: Text(strings.keepEditing, textAlign: TextAlign.center),
    );
    final discard = OutlinedButton(
      style: outlinedStyle(colors.destructiveText, colors.destructiveText),
      onPressed: () => navigator.pop(RequestFormExitAction.discard),
      child: Text(strings.discard, textAlign: TextAlign.center),
    );
    final keepWidth = buttonWidth(strings.keepEditing);
    final discardWidth = buttonWidth(strings.discard);

    return AppDialog(
      maxWidth: 352,
      borderRadius: AppRadius.lg,
      header: AppConfirmationHeader(title: strings.discardChanges),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppText(
            strings.discardChangesMessage,
            tone: AppTextTone.muted,
          ),
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final available = constraints.maxWidth - AppSpacing.xs;
                if (keepWidth + discardWidth > available) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.xs,
                    children: [keepEditing, discard],
                  );
                }
                final leftWidth = (available / 2)
                    .clamp(keepWidth, available - discardWidth)
                    .toDouble();
                return Row(
                  spacing: AppSpacing.xs,
                  children: [
                    SizedBox(width: leftWidth, child: keepEditing),
                    Expanded(child: discard),
                  ],
                );
              },
            ),
            AppButton.primary(
              label: strings.saveDraft,
              onPressed: canSaveDraft
                  ? () => navigator.pop(RequestFormExitAction.saveDraft)
                  : null,
            ),
          ],
        ),
      ),
    );
  },
);
