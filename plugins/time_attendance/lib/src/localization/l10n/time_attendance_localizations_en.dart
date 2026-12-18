// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'time_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TimeAttendanceLocalizationsEn extends TimeAttendanceLocalizations {
  TimeAttendanceLocalizationsEn([String locale = 'en']) : super(locale);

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
  String get submissions => 'Submissions';

  @override
  String get approvals => 'Approvals';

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
  String get allTime => 'All time';

  @override
  String get thisMonth => 'This month';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get thisYear => 'This year';

  @override
  String get customRange => 'Custom range';

  @override
  String get searchRequests => 'Search remote-work requests';

  @override
  String get newestFirst => 'Newest first';

  @override
  String get oldestFirst => 'Oldest first';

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
  String get pullBack => 'Pull back';

  @override
  String get revoke => 'Request revocation';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get sendBack => 'Send back';

  @override
  String get actionDialogBack => 'Back';

  @override
  String get actionDialogKeepIt => 'Keep it';

  @override
  String get cancelRequestConfirmationMessage =>
      'This ends the request and can’t be undone. You’ll need to submit a new one.';

  @override
  String get rejectRequestTitle => 'Reject this request?';

  @override
  String get rejectRequestMessage =>
      'Tell the applicant why. This is recorded on the request and can be read by HR.';

  @override
  String get rejectRequestHint => 'Reason for rejection';

  @override
  String get sendBackRequestTitle => 'Send back for revision?';

  @override
  String get sendBackRequestMessage =>
      'The request goes back to the applicant to fix and resubmit. It leaves your queue until then.';

  @override
  String get sendBackRequestHint => 'What needs to change?';

  @override
  String get pullBackRequestTitle => 'Pull this request back?';

  @override
  String get pullBackRequestMessage =>
      'It comes back to you so you can edit and submit again. Approvers stop seeing it.';

  @override
  String get revokeApprovalTitle => 'Revoke this approval?';

  @override
  String get revokeApprovalMessage =>
      'Your approval is withdrawn and the request is closed as Cancelled. The applicant is told why, and the reason stays on the request for HR.';

  @override
  String get revokeApprovalHint => 'Why is it being revoked?';

  @override
  String get confirmRevoke => 'Revoke';

  @override
  String get workflowHistory => 'Workflow history';

  @override
  String get requestDetails => 'Request details';

  @override
  String get actionSucceeded => 'Request updated successfully';

  @override
  String get noSendBackTarget =>
      'This request cannot be sent back to the applicant.';

  @override
  String get loadFormFailed => 'Could not prepare the request form';

  @override
  String get loadHistoryFailed => 'Could not load workflow history';

  @override
  String get loadCustomFieldsFailed => 'Could not load custom field labels';

  @override
  String get attachments => 'Attachments';

  @override
  String get requestedFor => 'Requested for';

  @override
  String get self => 'Self';

  @override
  String get chooseAssignee => 'Choose employee';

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

  @override
  String get reasonAndAttachment => 'Reason and attachment';

  @override
  String get reason => 'Reason';

  @override
  String get reasonHint => 'Add a reason for this request';

  @override
  String get additionalInformation => 'Additional information';

  @override
  String get approvalFlowAfterSubmit =>
      'The approval flow will appear after you submit.';
}
