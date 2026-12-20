// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'time_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TimeAttendanceLocalizationsEn extends TimeAttendanceLocalizations {
  TimeAttendanceLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get attendance => 'Attendance';

  @override
  String get me => 'Me';

  @override
  String get myTeam => 'My Team';

  @override
  String get attendanceTeamMembers => 'Team members';

  @override
  String attendanceMembersCount(int count) {
    return '$count members';
  }

  @override
  String get attendancePresent => 'Present';

  @override
  String get attendanceEarlyOut => 'Early Out';

  @override
  String get attendanceNeedFollowUp => 'Need follow-up';

  @override
  String get attendanceViewAllMembers => 'View all members';

  @override
  String get attendanceSearchEmployee => 'Search employee name';

  @override
  String get attendanceAll => 'All';

  @override
  String get attendanceNoTeamMembers => 'No team members';

  @override
  String get attendanceNoFollowUp => 'No follow-up needed';

  @override
  String get attendanceNoMatchingMembers => 'No matching employees';

  @override
  String get attendanceToday => 'Today';

  @override
  String get attendanceCheckedIn => 'Checked in';

  @override
  String get attendanceNotCheckedIn => 'Not checked in';

  @override
  String get attendanceCheckedOut => 'Checked out';

  @override
  String get attendanceLog => 'Attendance log';

  @override
  String get attendanceRecentLog => 'Recent log';

  @override
  String get attendanceListView => 'List view';

  @override
  String get attendanceCalendarView => 'Calendar view';

  @override
  String get attendanceViewAll => 'View All';

  @override
  String get attendanceRequestCorrection => 'Request correction';

  @override
  String attendanceWorkingDays(String elapsed, String total) {
    return '$elapsed of $total working days';
  }

  @override
  String get attendanceLate => 'Late';

  @override
  String get attendancePresentNoRecord => 'Present / No record';

  @override
  String get attendanceLateEarlyOut => 'Late / Early Out';

  @override
  String get attendanceIncomplete => 'Incomplete';

  @override
  String get attendanceOnTime => 'On time';

  @override
  String get attendanceMissedCheckIn => 'Missed check-in';

  @override
  String get attendanceMissedCheckOut => 'Missed check-out';

  @override
  String get attendanceRecorded => 'Recorded';

  @override
  String get attendanceInProgress => 'In progress';

  @override
  String get attendanceNoRecord => 'No record';

  @override
  String get attendanceSelectPeriod => 'Select period';

  @override
  String get attendancePreviousYear => 'Previous year';

  @override
  String get attendanceNextYear => 'Next year';

  @override
  String get attendancePreviousMonth => 'Previous month';

  @override
  String get attendanceNextMonth => 'Next month';

  @override
  String attendanceInOut(String checkIn, String checkOut) {
    return 'In: $checkIn  Out: $checkOut';
  }

  @override
  String get attendancePublicHoliday => 'Public holiday';

  @override
  String get attendanceCollectiveLeave => 'Collective leave';

  @override
  String get attendanceDayOff => 'Day off';

  @override
  String get attendanceNoShift => 'No shift scheduled';

  @override
  String get attendanceScheduleUnavailable => 'Shift unavailable';

  @override
  String get workFromHome => 'Work From Remote';

  @override
  String get flexHour => 'Flexi Time';

  @override
  String get newFlexHour => 'New Flexi Time';

  @override
  String get editFlexHour => 'Edit Flexi Time';

  @override
  String get searchFlexHourRequests => 'Search flexi time requests';

  @override
  String get workSchedule => 'Work schedule';

  @override
  String get effectivePeriod => 'Effective period';

  @override
  String get attendanceCorrection => 'Attendance Correction';

  @override
  String get newAttendanceCorrection => 'New Attendance Correction';

  @override
  String get editAttendanceCorrection => 'Edit Attendance Correction';

  @override
  String get searchAttendanceCorrectionRequests =>
      'Search attendance corrections';

  @override
  String get attendanceDate => 'Attendance date';

  @override
  String get checkIn => 'Check-in';

  @override
  String get checkOut => 'Check-out';

  @override
  String get correctionType => 'Correction type';

  @override
  String get checkInAndCheckOut => 'Check-in and check-out';

  @override
  String get attendanceDetails => 'Attendance';

  @override
  String get recordedAttendance => 'Recorded attendance';

  @override
  String get recordedAttendanceUnavailable =>
      'Could not load recorded attendance';

  @override
  String get invalidCheckOut => 'Check-out must be after check-in';

  @override
  String get shift => 'Shift';

  @override
  String get chooseShift => 'Choose shift';

  @override
  String get newRequest => 'New request';

  @override
  String get newWorkFromHome => 'New Work From Remote';

  @override
  String get requestNumber => 'Request number';

  @override
  String get employee => 'Employee';

  @override
  String get assignment => 'Request for another employee';

  @override
  String get assignee => 'Assignee';

  @override
  String get dateFrom => 'Date from';

  @override
  String get dateTo => 'Date to';

  @override
  String get duration => 'Duration';

  @override
  String get days => 'days';

  @override
  String get day => 'day';

  @override
  String submittedAt(String date) {
    return 'Submitted $date';
  }

  @override
  String waitingFor(String name) {
    return 'Waiting for $name';
  }

  @override
  String submittedBy(String name) {
    return 'Submitted by $name';
  }

  @override
  String get workingLocation => 'Working location';

  @override
  String get location => 'Location';

  @override
  String get description => 'Description';

  @override
  String get requiredField => 'Required';

  @override
  String get invalidDateRange => 'End date cannot be before start date';

  @override
  String get durationUnavailable => 'Could not calculate duration';

  @override
  String get filterStatus => 'Filter status';

  @override
  String get status => 'Status';

  @override
  String get period => 'Period';

  @override
  String get thisMonth => 'This month';

  @override
  String get thisYear => 'This year';

  @override
  String get customRange => 'Custom range';

  @override
  String get searchRequests => 'Search remote-work requests';

  @override
  String get earliestWorkDate => 'Earliest work date';

  @override
  String get latestWorkDate => 'Latest work date';

  @override
  String get allStatuses => 'All statuses';

  @override
  String get pendingApproval => 'Pending approval';

  @override
  String get applyFilter => 'Apply filter';

  @override
  String get edit => 'Edit';

  @override
  String get editWorkFromHome => 'Edit Work From Remote';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get workflowHistory => 'Workflow history';

  @override
  String get loadHistoryFailed => 'Could not load workflow history';

  @override
  String get attachments => 'Attachments';

  @override
  String get dates => 'Dates';

  @override
  String get dateRange => 'Date range';

  @override
  String get chooseDateRange => 'Tap to choose';

  @override
  String get workLocationSection => 'Where you will work';

  @override
  String get chooseWorkingLocation => 'Choose working location';

  @override
  String get locationDetail => 'Location detail (optional)';

  @override
  String get locationDetailHint => 'Floor or specific address, if needed';
}
