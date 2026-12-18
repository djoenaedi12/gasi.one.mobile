import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_plugin_time_attendance/gasione_plugin_time_attendance.dart';

final class _Context implements BusinessContextProvider {
  @override
  ActiveBusinessContext? get activeContext => ActiveBusinessContext(
    company: const CompanyIdentity(
      code: 'ACME',
      baseUrl: 'https://tenant.test',
    ),
    employee: const EmployeeIdentity(id: 7, name: 'Employee'),
    username: 'employee',
    serverTimezone: '+07:00',
    isManager: false,
    permissions: const {},
    sessionId: 'one',
  );

  @override
  Stream<ActiveBusinessContext?> get contextChanges => const Stream.empty();
}

void main() {
  late ApiClient client;
  late TimeAttendanceFeatureModule module;

  setUp(() {
    final context = _Context();
    client = ApiClient(enableLogging: false, enableRetry: false);
    module = TimeAttendanceFeatureModule(
      api: RequestApi(client: client, context: context, headers: () => {}),
      context: context,
    );
  });

  tearDown(() => client.close());

  test('contributes the new attendance request routes', () {
    expect(module.id, 'time_attendance');
    expect(module.routes.keys, {
      TimeAttendanceRoutes.workFromHome,
      TimeAttendanceRoutes.flexHour,
      TimeAttendanceRoutes.correction,
      TimeAttendanceRoutes.correctionForm,
    });
    expect(module.publicRoutes, isEmpty);
    expect(module.notificationResolvers, isEmpty);
    expect(module.localizationsDelegates, isNotEmpty);
  });
}
