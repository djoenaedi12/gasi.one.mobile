import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_spacing.dart';
import '../typography/app_text.dart';

class AppPinDots extends StatelessWidget {
  const AppPinDots({super.key, required this.filledCount, this.length = 6});

  final int filledCount;
  final int length;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: '$filledCount / $length',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var index = 0; index < length; index++)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Icon(
                Icons.circle,
                size: 14,
                color: index < filledCount ? colors.primary : colors.input,
              ),
            ),
        ],
      ),
    );
  }
}

class AppNumericPinPad extends StatelessWidget {
  const AppNumericPinPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.enabled = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final bool enabled;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['', '0', 'back'],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        children: [
          for (final row in _rows)
            Row(
              children: [
                for (final value in row)
                  Expanded(
                    child: SizedBox(
                      height: 88,
                      child: value.isEmpty
                          ? const SizedBox.shrink()
                          : TextButton(
                              onPressed: !enabled
                                  ? null
                                  : value == 'back'
                                  ? onBackspace
                                  : () => onDigit(value),
                              child: value == 'back'
                                  ? Icon(
                                      Icons.backspace_outlined,
                                      color: colors.mutedForeground,
                                    )
                                  : AppText(
                                      value,
                                      variant: AppTextVariant.headingMedium,
                                      tone: enabled
                                          ? AppTextTone.standard
                                          : AppTextTone.muted,
                                    ),
                            ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
