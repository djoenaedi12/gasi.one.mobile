import 'package:intl/intl.dart';

import '../../../../localization/l10n/time_attendance_localizations.dart';

String formatWorkFromHomeDuration(
  double days,
  TimeAttendanceLocalizations strings,
) {
  final value = NumberFormat.decimalPattern(strings.localeName).format(days);
  return '$value ${days == 1 ? strings.day : strings.days}';
}
