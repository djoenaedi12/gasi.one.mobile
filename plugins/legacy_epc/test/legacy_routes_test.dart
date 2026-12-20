import 'package:epeoplecare/legacy_epc.dart';
import 'package:epeoplecare/model/screen_argument.dart';
import 'package:epeoplecare/module/attendance/view/attendance/attendance_page.dart';
import 'package:epeoplecare/module/attendance/view/correction/attendance_correction_page.dart';
import 'package:epeoplecare/module/attendance/view/flex_hour/flex_hour_page.dart';
import 'package:epeoplecare/module/attendance/view/wfh/work_from_home_page.dart';
import 'package:epeoplecare/module/benefit/view/enrollment/benefit_enrollment_page.dart';
import 'package:epeoplecare/src/legacy_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (path, pageType) in [
    ('/module/attendance', AttendancePage),
    ('/module/attendance/correction', AttendanceCorrectionPage),
    ('/module/attendance/flex-hour', FlexHourPage),
    ('/module/attendance/wfh', WorkFromHomePage),
    ('/module/benefit/enrollment', BenefitEnrollmentPage),
  ]) {
    testWidgets('$path keeps its existing page and route settings', (
      tester,
    ) async {
      final arguments = ScreenArgument('Attendance', Icons.access_time, null);
      final settings = RouteSettings(name: path, arguments: arguments);
      final route = buildLegacyRoute(settings) as MaterialPageRoute<void>;
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      final page = route.builder(
        tester.element(find.byType(SizedBox).first),
      ) as LegacyTheme;
      expect(page.child.runtimeType, pageType);
      expect(route.settings, same(settings));
      expect(route.settings.arguments, same(arguments));
    });
  }

  test('unowned routes accept new feature arguments without a legacy cast', () {
    expect(
      buildLegacyRoute(
        const RouteSettings(name: '/new-feature', arguments: {'id': 42}),
      ),
      isNull,
    );
  });
}
