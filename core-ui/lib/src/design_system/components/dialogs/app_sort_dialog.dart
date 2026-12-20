import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../foundations/app_colors.dart';
import '../../foundations/app_spacing.dart';
import '../typography/app_text.dart';
import 'app_dialog.dart';

final class AppSortOption {
  const AppSortOption({required this.label, required this.sort});

  final String label;
  final List<String> sort;

  bool matches(List<String> value) => listEquals(sort, value);
}

Future<List<String>?> showAppSortDialog(
  BuildContext context, {
  required String title,
  required List<AppSortOption> options,
  required List<String> selected,
}) => showDialog<List<String>>(
  context: context,
  builder: (_) =>
      _AppSortDialog(title: title, options: options, selected: selected),
);

class _AppSortDialog extends StatelessWidget {
  const _AppSortDialog({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<AppSortOption> options;
  final List<String> selected;

  @override
  Widget build(BuildContext context) {
    final selectedOption = options.firstWhere(
      (option) => option.matches(selected),
      orElse: () => options.first,
    );
    return AppDialog(
      header: AppDialogHeader(title: title),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          20,
          AppSpacing.xxs,
          20,
          AppSpacing.md,
        ),
        child: RadioGroup<AppSortOption>(
          groupValue: selectedOption,
          onChanged: (value) {
            if (value != null) Navigator.pop(context, value.sort);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in options)
                _AppSortOptionTile(
                  option: option,
                  selected: option == selectedOption,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppSortOptionTile extends StatelessWidget {
  const _AppSortOptionTile({required this.option, required this.selected});

  final AppSortOption option;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: () => Navigator.pop(context, option.sort),
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              IgnorePointer(
                child: Radio<AppSortOption>(
                  value: option,
                  activeColor: colors.primary,
                  fillColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? colors.primary
                        : colors.mutedForeground,
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
              ),
              Expanded(child: AppText(option.label)),
            ],
          ),
        ),
      ),
    );
  }
}
