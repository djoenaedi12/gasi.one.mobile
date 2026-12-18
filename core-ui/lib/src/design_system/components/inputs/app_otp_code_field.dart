import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_radius.dart';
import '../../foundations/app_spacing.dart';
import '../../foundations/app_typography.dart';
import '../typography/app_text.dart';

/// A single accessible input supports typing and pasting across code cells.
class AppOtpCodeField extends StatefulWidget {
  const AppOtpCodeField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    required this.onSubmitted,
    this.enabled = true,
    this.length = 6,
  }) : assert(length > 0);
  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator;
  final VoidCallback onSubmitted;
  final bool enabled;
  final int length;
  @override
  State<AppOtpCodeField> createState() => _AppOtpCodeFieldState();
}

class _AppOtpCodeFieldState extends State<AppOtpCodeField> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      height: 92,
      child: Stack(
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, _) {
              final activeIndex = value.text.length.clamp(0, widget.length - 1);
              return ExcludeSemantics(
                child: Row(
                  children: [
                    for (var i = 0; i < widget.length; i++)
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          height: 56,
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxs,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.card,
                            border: Border.all(
                              color: _focusNode.hasFocus && i == activeIndex
                                  ? colors.ring
                                  : colors.border,
                              width: _focusNode.hasFocus && i == activeIndex
                                  ? 2
                                  : 1,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: AppText(
                            i < value.text.length ? value.text[i] : '',
                            variant: AppTextVariant.titleLarge,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(widget.length),
            ],
            style: const TextStyle(color: Colors.transparent, height: 2),
            cursorColor: Colors.transparent,
            decoration: InputDecoration(
              labelText: widget.label,
              floatingLabelBehavior: FloatingLabelBehavior.never,
              labelStyle: const TextStyle(color: Colors.transparent),
              errorStyle: AppTypography.of(context).bodySmall
                  ?.copyWith(color: colors.destructiveText),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
            ),
            validator: widget.validator,
            onFieldSubmitted: (_) => widget.onSubmitted(),
          ),
        ],
      ),
    );
  }
}
