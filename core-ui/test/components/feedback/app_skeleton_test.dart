import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

void main() {
  for (final (name, theme, platformBrightness, palette) in [
    ('light', AppTheme.light(), Brightness.dark, AppColors.light),
    ('dark', AppTheme.dark(), Brightness.light, AppColors.dark),
  ]) {
    testWidgets(
      'skeleton uses the $name app palette on the opposite system theme',
      (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue =
            platformBrightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(body: AppSkeleton(child: Text('Loading'))),
          ),
        );

        final skeleton = tester.widget<Skeletonizer>(
          find.bySubtype<Skeletonizer>(),
        );
        final effect = skeleton.effect! as ShimmerEffect;
        expect(effect.colors, [
          palette.borderSubtle,
          Color.alphaBlend(
            palette.card.withValues(alpha: 0.7),
            palette.borderSubtle,
          ),
          palette.borderSubtle,
        ]);
      },
    );
  }
}
