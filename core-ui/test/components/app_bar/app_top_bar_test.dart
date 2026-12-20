import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  testWidgets('supports custom leading and preserves automatic route back', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            appBar: AppTopBar(
              title: 'Requests',
              showDivider: false,
              leading: IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) =>
                        const Scaffold(appBar: AppTopBar(title: 'Form')),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(Divider), findsNothing);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.byType(Divider), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Requests'), findsOneWidget);
  });
}
