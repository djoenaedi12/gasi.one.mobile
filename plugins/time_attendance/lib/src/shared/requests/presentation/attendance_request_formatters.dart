import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:intl/intl.dart';

import '../../../localization/l10n/time_attendance_localizations.dart';

String formatAttendanceDateRange(
  DateTime from,
  DateTime to,
  TimeAttendanceLocalizations strings,
) {
  final format = DateFormat.yMMMd(strings.localeName).format;
  return DateUtils.isSameDay(from, to)
      ? format(from)
      : '${format(from)} – ${format(to)}';
}

String? formatAttendanceReference(RequestReference? reference) {
  if (reference == null) return null;
  final subtitle = reference.subtitle;
  return subtitle == null || subtitle.isEmpty
      ? reference.label
      : '${reference.label} · $subtitle';
}
