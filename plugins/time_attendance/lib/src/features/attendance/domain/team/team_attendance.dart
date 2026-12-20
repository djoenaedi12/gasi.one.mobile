import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../shared/attendance/domain/attendance_record.dart';
import '../attendance_calendar.dart';

enum TeamFollowUpType { late, earlyOut, notCheckedIn, incomplete }

final class TeamAttendanceMember {
  const TeamAttendanceMember({
    required this.employee,
    required this.entry,
    this.scheduleUnavailable = false,
  });

  final EmployeeIdentity employee;
  final AttendanceLogEntry entry;
  final bool scheduleUnavailable;

  AttendanceRecord get record => entry.record;
  bool get present => record.checkIn != null || record.checkOut != null;
  bool get noRecord =>
      !scheduleUnavailable &&
      !entry.isNonWorkingDay &&
      record.shift?.scheduledCheckIn != null &&
      !present;

  Set<TeamFollowUpType> followUps(DateTime now) {
    if (scheduleUnavailable || entry.isNonWorkingDay) return const {};
    final shift = record.shift;
    final ended = shift?.scheduledCheckOut?.isAfter(now) == false;
    return {
      if (record.late == true) TeamFollowUpType.late,
      if (shift?.isEarlyOut(record.checkOut) == true) TeamFollowUpType.earlyOut,
      if (noRecord && shift?.isLate(now) == true) TeamFollowUpType.notCheckedIn,
      if (present &&
          (record.checkIn == null || (record.checkOut == null && ended)))
        TeamFollowUpType.incomplete,
    };
  }
}

final class TeamAttendanceSnapshot {
  TeamAttendanceSnapshot({
    required this.now,
    required List<TeamAttendanceMember> members,
  }) : members = List.unmodifiable(members);

  final DateTime now;
  final List<TeamAttendanceMember> members;

  DateTime get date => DateTime(now.year, now.month, now.day);

  int get present => members
      .where((member) => member.present && !member.entry.isNonWorkingDay)
      .length;
  int get lateOrEarlyOut => members.where((member) {
    final statuses = member.followUps(now);
    return statuses.contains(TeamFollowUpType.late) ||
        statuses.contains(TeamFollowUpType.earlyOut);
  }).length;
  int get incomplete => members
      .where(
        (member) => member.followUps(now).contains(TeamFollowUpType.incomplete),
      )
      .length;
  int get noRecord => members.where((member) => member.noRecord).length;
  int get unavailableSchedules =>
      members.where((member) => member.scheduleUnavailable).length;

  List<TeamAttendanceMember> get followUpMembers {
    final result = members
        .where((member) => member.followUps(now).isNotEmpty)
        .toList();
    result.sort((a, b) {
      final priority = _priority(a).compareTo(_priority(b));
      return priority == 0
          ? a.employee.name.toLowerCase().compareTo(
              b.employee.name.toLowerCase(),
            )
          : priority;
    });
    return result;
  }

  int _priority(TeamAttendanceMember member) {
    final statuses = member.followUps(now);
    if (statuses.contains(TeamFollowUpType.notCheckedIn)) return 0;
    if (statuses.contains(TeamFollowUpType.incomplete)) return 1;
    return 2;
  }
}

abstract interface class TeamAttendanceRepository {
  Future<Result<TeamAttendanceSnapshot>> loadToday({
    required ActiveBusinessContext active,
    required DateTime now,
    required bool Function() isCancelled,
  });
}
