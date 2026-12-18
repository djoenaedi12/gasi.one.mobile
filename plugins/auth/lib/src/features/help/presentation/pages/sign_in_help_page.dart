import 'package:flutter/material.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import '../../../../localization/l10n/auth_localizations.dart';
import '../../../../shared/widgets/pre_home_scaffold.dart';

class SignInHelpPage extends StatelessWidget {
  const SignInHelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AuthLocalizations.of(context);
    final faqs = [
      (strings.helpFirstSignInQuestion, strings.helpFirstSignInAnswer),
      (strings.helpForgotPasswordQuestion, strings.helpForgotPasswordAnswer),
      (strings.helpUsernameQuestion, strings.helpUsernameAnswer),
      (strings.helpCompanyCodeQuestion, strings.helpCompanyCodeAnswer),
      (
        strings.helpPasswordInsteadOfPinQuestion,
        strings.helpPasswordInsteadOfPinAnswer,
      ),
      (strings.helpTooManyAttemptsQuestion, strings.helpTooManyAttemptsAnswer),
      (
        strings.helpMultipleCompaniesQuestion,
        strings.helpMultipleCompaniesAnswer,
      ),
    ];
    return PreHomeScaffold(
      showHeader: false,
      appBar: AppTopBar(title: strings.helpSupport),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(strings.signInHelp),
          const SizedBox(height: AppSpacing.xs),
          _FaqGroup(items: faqs),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      AppText(text, variant: AppTextVariant.label, tone: AppTextTone.muted);
}

class _FaqGroup extends StatelessWidget {
  const _FaqGroup({required this.items});

  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            _FaqItem(question: items[index].$1, answer: items[index].$2),
            if (index < items.length - 1)
              Divider(height: 1, color: colors.border),
          ],
        ],
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.xl,
          AppSpacing.md,
        ),
        iconColor: colors.mutedForeground,
        collapsedIconColor: colors.mutedForeground,
        title: AppText(question, variant: AppTextVariant.title),
        expandedAlignment: Alignment.centerLeft,
        children: [AppText(answer, tone: AppTextTone.muted)],
      ),
    );
  }
}
