import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  for (final (theme, palette) in [
    (AppTheme.light(), AppColors.light),
    (AppTheme.dark(), AppColors.dark),
  ]) {
    testWidgets('uses the ${palette.brightness.name} outlined flat surface', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: AppCard(onTap: () => taps++, child: const Text('Open')),
          ),
        ),
      );

      final card = tester.widget<Card>(find.byType(Card));
      final shape = card.shape! as RoundedRectangleBorder;
      expect(card.color, palette.card);
      expect(card.elevation, 0);
      expect(card.shadowColor, Colors.transparent);
      expect(card.surfaceTintColor, Colors.transparent);
      expect(card.clipBehavior, Clip.antiAlias);
      expect(shape.side.color, palette.border);
      expect(shape.side.width, 1);
      expect(shape.borderRadius, BorderRadius.circular(AppRadius.lg));

      await tester.tap(find.text('Open'));
      expect(taps, 1);
    });
  }
}
