import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  for (final (theme, palette) in [
    (AppTheme.light(), AppColors.light),
    (AppTheme.dark(), AppColors.dark),
  ]) {
    testWidgets(
      'approval markers use palette tokens in ${palette.brightness}',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: RequestApprovalTimeline(
                steps: [
                  RequestApprovalStep(
                    title: 'Applicant',
                    subtitle: 'Submitted',
                    state: RequestApprovalStepState.completed,
                  ),
                  RequestApprovalStep(
                    title: 'Approver 1',
                    subtitle: 'Waiting',
                    state: RequestApprovalStepState.waiting,
                  ),
                  RequestApprovalStep(
                    title: 'Approver 2',
                    subtitle: 'Pending',
                    state: RequestApprovalStepState.pending,
                  ),
                  RequestApprovalStep(
                    title: 'Approver 3',
                    subtitle: 'Rejected',
                    state: RequestApprovalStepState.stopped,
                  ),
                ],
              ),
            ),
          ),
        );

        final markers = tester
            .widgetList<Container>(
              find.descendant(
                of: find.byType(RequestApprovalTimeline),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Container &&
                      widget.decoration is BoxDecoration &&
                      (widget.decoration as BoxDecoration).shape ==
                          BoxShape.circle,
                ),
              ),
            )
            .map((marker) => marker.decoration as BoxDecoration)
            .toList();
        expect(markers.map((marker) => marker.color), [
          palette.successText,
          Colors.transparent,
          Colors.transparent,
          palette.destructiveText,
        ]);
        expect(markers.map((marker) => (marker.border as Border).top.color), [
          palette.successText,
          palette.successText,
          palette.input,
          palette.destructiveText,
        ]);
        expect(
          tester.widget<Icon>(find.byIcon(Icons.check)).color,
          palette.neutral,
        );
        expect(
          tester.widget<Icon>(find.byIcon(Icons.close)).color,
          palette.neutral,
        );
      },
    );
  }
}
