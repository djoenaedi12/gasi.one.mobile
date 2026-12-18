import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione/app/navigation/app_routes.dart';

void main() {
  testWidgets(
    'direct routes preserve arguments, queries, and legacy fallback',
    (tester) async {
      RouteSettings? received;
      var fallbackCalls = 0;
      final pages = <String, WidgetBuilder>{
        '/feature': (context) {
          received = ModalRoute.of(context)!.settings;
          return const Text('Feature');
        },
      };
      await tester.pumpWidget(
        MaterialApp(
          home: const Text('Home'),
          onGenerateRoute: (settings) => buildAppRoute(
            settings,
            pages: pages,
            fallback: (settings) {
              fallbackCalls++;
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => const Text('Legacy'),
              );
            },
          ),
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(navigator.pushNamed('/feature?id=7', arguments: 8));
      await tester.pumpAndSettle();
      expect(find.text('Feature'), findsOneWidget);
      expect(received!.arguments, 8);
      expect(received!.name, '/feature?id=7');
      unawaited(navigator.pushNamed('/legacy'));
      await tester.pumpAndSettle();
      expect(find.text('Legacy'), findsOneWidget);
      expect(fallbackCalls, 1);
    },
  );

  test('only contributed public internal routes bypass the session guard', () {
    const publicRoutes = {
      '/auth/login',
      '/auth/company',
      '/auth/password/reset',
    };
    expect(
      isPublicFeatureRoute('/auth/login?reason=expired', publicRoutes),
      true,
    );
    expect(isPublicFeatureRoute('/auth/company', publicRoutes), true);
    expect(isPublicFeatureRoute('/auth/password/reset', publicRoutes), true);
    expect(isPublicFeatureRoute('/auth/add-account', publicRoutes), false);
    expect(isPublicFeatureRoute('/auth/not-a-page', publicRoutes), false);
    expect(isPublicFeatureRoute('/module/attendance', publicRoutes), false);
    expect(
      isPublicFeatureRoute('https://external.test/auth/login', publicRoutes),
      false,
    );
    expect(
      isPublicFeatureRoute('//external.test/auth/login', publicRoutes),
      false,
    );
    expect(appRoutePath('/module/attendance?id=7'), '/module/attendance');
  });
}
