import 'package:flutter/material.dart';

import 'package:epeoplecare/model/screen_argument.dart';
import 'package:epeoplecare/module/attendance/view/attendance/attendance_page.dart';
import 'package:epeoplecare/module/attendance/view/correction/attendance_correction_page.dart';
import 'package:epeoplecare/module/attendance/view/flex_hour/flex_hour_page.dart';
import 'package:epeoplecare/module/attendance/view/wfh/work_from_home_page.dart';
import 'package:epeoplecare/module/benefit/view/benefit_page.dart';
import 'package:epeoplecare/module/benefit/view/enrollment/benefit_enrollment_page.dart';
import 'package:epeoplecare/module/businesstrip/view/business_trip_page.dart';
import 'package:epeoplecare/module/cashadvance/view/ca_page.dart';
import 'package:epeoplecare/module/cashadvance/view/settlement/ca_settlement_page.dart';
import 'package:epeoplecare/module/leave/view/calendar/calendar_page.dart';
import 'package:epeoplecare/module/leave/view/leave/leave_page.dart';
import 'package:epeoplecare/module/leave/view/whereabout/whereabout_page.dart';
import 'package:epeoplecare/module/letter/view/letter_page.dart';
import 'package:epeoplecare/module/loan/view/change/loan_change_page.dart';
import 'package:epeoplecare/module/loan/view/loan_page.dart';
import 'package:epeoplecare/module/overtime/view/overtime/overtime_page.dart';
import 'package:epeoplecare/module/payroll/view/payroll/payroll_page.dart';
import 'package:epeoplecare/module/task/view/task_page.dart';

import 'legacy_theme.dart';

/// Routes still owned by EPC business modules.
/// TRANSITION[LEGACY-ROUTES]: remove each route when its new page is ready.
/// Home and check-in/out continue to use their existing implementation.
Route<dynamic>? buildLegacyRoute(
  RouteSettings settings, {
  Widget Function(WidgetBuilder page)? guard,
}) {
  final arguments = settings.arguments;
  final screen = arguments is ScreenArgument
      ? arguments
      : ScreenArgument('', null, null);
  final page = switch (settings.name) {
    '/module/attendance' => AttendancePage(
      title: screen.title,
      icon: screen.icon,
      attendanceTransaction: screen.attendanceTransaction,
    ),
    '/module/attendance/correction' => AttendanceCorrectionPage(
      title: screen.title,
      icon: screen.icon,
    ),
    '/module/attendance/flex-hour' => FlexHourPage(
      title: screen.title,
      icon: screen.icon,
    ),
    '/module/attendance/wfh' => WorkFromHomePage(
      title: screen.title,
      icon: screen.icon,
    ),
    '/module/leave' => LeavePage(title: screen.title, icon: screen.icon),
    '/module/leave/whereabout' => WhereaboutPage(
      title: screen.title,
      icon: screen.icon,
    ),
    '/module/leave/calendar' => CalendarPage(
      title: screen.title,
      icon: screen.icon,
    ),
    '/module/overtime' => OvertimePage(title: screen.title, icon: screen.icon),
    '/module/payroll' => PayrollPage(title: screen.title, icon: screen.icon),
    '/module/businesstrip' => BusinessTripPage(
      title: screen.title,
      icon: screen.icon,
    ),
    '/module/loan' => LoanPage(title: screen.title, icon: screen.icon),
    '/module/loan/change' => LoanChangePage(
      title: screen.title,
      icon: screen.icon,
    ),
    '/module/letter' => LetterPage(title: screen.title, icon: screen.icon),
    '/module/benefit' => BenefitPage(title: screen.title, icon: screen.icon),
    '/module/benefit/enrollment' => BenefitEnrollmentPage(
      title: screen.title,
      icon: screen.icon,
    ),
    '/module/cashadvance' => CAPage(title: screen.title, icon: screen.icon),
    '/module/cashadvance/settlement' => CASettlementPage(
      title: screen.title,
      icon: screen.icon,
    ),
    '/module/task' => TaskPage(title: screen.title, icon: screen.icon),
    _ => null,
  };
  if (page == null) return null;
  Widget buildPage(BuildContext context) => LegacyTheme(child: page);
  return MaterialPageRoute<void>(
    settings: settings,
    builder: guard == null ? buildPage : (_) => guard(buildPage),
  );
}
