import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'time_attendance_localizations_en.dart';
import 'time_attendance_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of TimeAttendanceLocalizations
/// returned by `TimeAttendanceLocalizations.of(context)`.
///
/// Applications need to include `TimeAttendanceLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/time_attendance_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: TimeAttendanceLocalizations.localizationsDelegates,
///   supportedLocales: TimeAttendanceLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the TimeAttendanceLocalizations.supportedLocales
/// property.
abstract class TimeAttendanceLocalizations {
  TimeAttendanceLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static TimeAttendanceLocalizations of(BuildContext context) {
    return Localizations.of<TimeAttendanceLocalizations>(
      context,
      TimeAttendanceLocalizations,
    )!;
  }

  static const LocalizationsDelegate<TimeAttendanceLocalizations> delegate =
      _TimeAttendanceLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get me;

  /// No description provided for @myTeam.
  ///
  /// In en, this message translates to:
  /// **'My Team'**
  String get myTeam;

  /// No description provided for @attendanceTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'Team members'**
  String get attendanceTeamMembers;

  /// No description provided for @attendanceMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String attendanceMembersCount(int count);

  /// No description provided for @attendancePresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get attendancePresent;

  /// No description provided for @attendanceEarlyOut.
  ///
  /// In en, this message translates to:
  /// **'Early Out'**
  String get attendanceEarlyOut;

  /// No description provided for @attendanceNeedFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Need follow-up'**
  String get attendanceNeedFollowUp;

  /// No description provided for @attendanceViewAllMembers.
  ///
  /// In en, this message translates to:
  /// **'View all members'**
  String get attendanceViewAllMembers;

  /// No description provided for @attendanceSearchEmployee.
  ///
  /// In en, this message translates to:
  /// **'Search employee name'**
  String get attendanceSearchEmployee;

  /// No description provided for @attendanceAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get attendanceAll;

  /// No description provided for @attendanceNoTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'No team members'**
  String get attendanceNoTeamMembers;

  /// No description provided for @attendanceNoFollowUp.
  ///
  /// In en, this message translates to:
  /// **'No follow-up needed'**
  String get attendanceNoFollowUp;

  /// No description provided for @attendanceNoMatchingMembers.
  ///
  /// In en, this message translates to:
  /// **'No matching employees'**
  String get attendanceNoMatchingMembers;

  /// No description provided for @attendanceToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get attendanceToday;

  /// No description provided for @attendanceCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get attendanceCheckedIn;

  /// No description provided for @attendanceNotCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Not checked in'**
  String get attendanceNotCheckedIn;

  /// No description provided for @attendanceCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'Checked out'**
  String get attendanceCheckedOut;

  /// No description provided for @attendanceLog.
  ///
  /// In en, this message translates to:
  /// **'Attendance log'**
  String get attendanceLog;

  /// No description provided for @attendanceRecentLog.
  ///
  /// In en, this message translates to:
  /// **'Recent log'**
  String get attendanceRecentLog;

  /// No description provided for @attendanceListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get attendanceListView;

  /// No description provided for @attendanceCalendarView.
  ///
  /// In en, this message translates to:
  /// **'Calendar view'**
  String get attendanceCalendarView;

  /// No description provided for @attendanceViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get attendanceViewAll;

  /// No description provided for @attendanceRequestCorrection.
  ///
  /// In en, this message translates to:
  /// **'Request correction'**
  String get attendanceRequestCorrection;

  /// No description provided for @attendanceWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'{elapsed} of {total} working days'**
  String attendanceWorkingDays(String elapsed, String total);

  /// No description provided for @attendanceLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get attendanceLate;

  /// No description provided for @attendancePresentNoRecord.
  ///
  /// In en, this message translates to:
  /// **'Present / No record'**
  String get attendancePresentNoRecord;

  /// No description provided for @attendanceLateEarlyOut.
  ///
  /// In en, this message translates to:
  /// **'Late / Early Out'**
  String get attendanceLateEarlyOut;

  /// No description provided for @attendanceIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get attendanceIncomplete;

  /// No description provided for @attendanceOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get attendanceOnTime;

  /// No description provided for @attendanceMissedCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Missed check-in'**
  String get attendanceMissedCheckIn;

  /// No description provided for @attendanceMissedCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Missed check-out'**
  String get attendanceMissedCheckOut;

  /// No description provided for @attendanceRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get attendanceRecorded;

  /// No description provided for @attendanceInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get attendanceInProgress;

  /// No description provided for @attendanceNoRecord.
  ///
  /// In en, this message translates to:
  /// **'No record'**
  String get attendanceNoRecord;

  /// No description provided for @attendanceSelectPeriod.
  ///
  /// In en, this message translates to:
  /// **'Select period'**
  String get attendanceSelectPeriod;

  /// No description provided for @attendancePreviousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get attendancePreviousYear;

  /// No description provided for @attendanceNextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get attendanceNextYear;

  /// No description provided for @attendancePreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get attendancePreviousMonth;

  /// No description provided for @attendanceNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get attendanceNextMonth;

  /// No description provided for @attendanceInOut.
  ///
  /// In en, this message translates to:
  /// **'In: {checkIn}  Out: {checkOut}'**
  String attendanceInOut(String checkIn, String checkOut);

  /// No description provided for @attendancePublicHoliday.
  ///
  /// In en, this message translates to:
  /// **'Public holiday'**
  String get attendancePublicHoliday;

  /// No description provided for @attendanceCollectiveLeave.
  ///
  /// In en, this message translates to:
  /// **'Collective leave'**
  String get attendanceCollectiveLeave;

  /// No description provided for @attendanceDayOff.
  ///
  /// In en, this message translates to:
  /// **'Day off'**
  String get attendanceDayOff;

  /// No description provided for @attendanceNoShift.
  ///
  /// In en, this message translates to:
  /// **'No shift scheduled'**
  String get attendanceNoShift;

  /// No description provided for @attendanceScheduleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Shift unavailable'**
  String get attendanceScheduleUnavailable;

  /// No description provided for @workFromHome.
  ///
  /// In en, this message translates to:
  /// **'Work From Remote'**
  String get workFromHome;

  /// No description provided for @flexHour.
  ///
  /// In en, this message translates to:
  /// **'Flexi Time'**
  String get flexHour;

  /// No description provided for @newFlexHour.
  ///
  /// In en, this message translates to:
  /// **'New Flexi Time'**
  String get newFlexHour;

  /// No description provided for @editFlexHour.
  ///
  /// In en, this message translates to:
  /// **'Edit Flexi Time'**
  String get editFlexHour;

  /// No description provided for @searchFlexHourRequests.
  ///
  /// In en, this message translates to:
  /// **'Search flexi time requests'**
  String get searchFlexHourRequests;

  /// No description provided for @workSchedule.
  ///
  /// In en, this message translates to:
  /// **'Work schedule'**
  String get workSchedule;

  /// No description provided for @effectivePeriod.
  ///
  /// In en, this message translates to:
  /// **'Effective period'**
  String get effectivePeriod;

  /// No description provided for @attendanceCorrection.
  ///
  /// In en, this message translates to:
  /// **'Attendance Correction'**
  String get attendanceCorrection;

  /// No description provided for @newAttendanceCorrection.
  ///
  /// In en, this message translates to:
  /// **'New Attendance Correction'**
  String get newAttendanceCorrection;

  /// No description provided for @editAttendanceCorrection.
  ///
  /// In en, this message translates to:
  /// **'Edit Attendance Correction'**
  String get editAttendanceCorrection;

  /// No description provided for @searchAttendanceCorrectionRequests.
  ///
  /// In en, this message translates to:
  /// **'Search attendance corrections'**
  String get searchAttendanceCorrectionRequests;

  /// No description provided for @attendanceDate.
  ///
  /// In en, this message translates to:
  /// **'Attendance date'**
  String get attendanceDate;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get checkIn;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check-out'**
  String get checkOut;

  /// No description provided for @correctionType.
  ///
  /// In en, this message translates to:
  /// **'Correction type'**
  String get correctionType;

  /// No description provided for @checkInAndCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Check-in and check-out'**
  String get checkInAndCheckOut;

  /// No description provided for @attendanceDetails.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceDetails;

  /// No description provided for @recordedAttendance.
  ///
  /// In en, this message translates to:
  /// **'Recorded attendance'**
  String get recordedAttendance;

  /// No description provided for @recordedAttendanceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load recorded attendance'**
  String get recordedAttendanceUnavailable;

  /// No description provided for @invalidCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Check-out must be after check-in'**
  String get invalidCheckOut;

  /// No description provided for @shift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get shift;

  /// No description provided for @chooseShift.
  ///
  /// In en, this message translates to:
  /// **'Choose shift'**
  String get chooseShift;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get newRequest;

  /// No description provided for @newWorkFromHome.
  ///
  /// In en, this message translates to:
  /// **'New Work From Remote'**
  String get newWorkFromHome;

  /// No description provided for @requestNumber.
  ///
  /// In en, this message translates to:
  /// **'Request number'**
  String get requestNumber;

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @assignment.
  ///
  /// In en, this message translates to:
  /// **'Request for another employee'**
  String get assignment;

  /// No description provided for @assignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get assignee;

  /// No description provided for @dateFrom.
  ///
  /// In en, this message translates to:
  /// **'Date from'**
  String get dateFrom;

  /// No description provided for @dateTo.
  ///
  /// In en, this message translates to:
  /// **'Date to'**
  String get dateTo;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get day;

  /// No description provided for @submittedAt.
  ///
  /// In en, this message translates to:
  /// **'Submitted {date}'**
  String submittedAt(String date);

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}'**
  String waitingFor(String name);

  /// No description provided for @submittedBy.
  ///
  /// In en, this message translates to:
  /// **'Submitted by {name}'**
  String submittedBy(String name);

  /// No description provided for @workingLocation.
  ///
  /// In en, this message translates to:
  /// **'Working location'**
  String get workingLocation;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @invalidDateRange.
  ///
  /// In en, this message translates to:
  /// **'End date cannot be before start date'**
  String get invalidDateRange;

  /// No description provided for @durationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate duration'**
  String get durationUnavailable;

  /// No description provided for @filterStatus.
  ///
  /// In en, this message translates to:
  /// **'Filter status'**
  String get filterStatus;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get customRange;

  /// No description provided for @searchRequests.
  ///
  /// In en, this message translates to:
  /// **'Search remote-work requests'**
  String get searchRequests;

  /// No description provided for @earliestWorkDate.
  ///
  /// In en, this message translates to:
  /// **'Earliest work date'**
  String get earliestWorkDate;

  /// No description provided for @latestWorkDate.
  ///
  /// In en, this message translates to:
  /// **'Latest work date'**
  String get latestWorkDate;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allStatuses;

  /// No description provided for @pendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get pendingApproval;

  /// No description provided for @applyFilter.
  ///
  /// In en, this message translates to:
  /// **'Apply filter'**
  String get applyFilter;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editWorkFromHome.
  ///
  /// In en, this message translates to:
  /// **'Edit Work From Remote'**
  String get editWorkFromHome;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @workflowHistory.
  ///
  /// In en, this message translates to:
  /// **'Workflow history'**
  String get workflowHistory;

  /// No description provided for @loadHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load workflow history'**
  String get loadHistoryFailed;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @dates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get dates;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRange;

  /// No description provided for @chooseDateRange.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose'**
  String get chooseDateRange;

  /// No description provided for @workLocationSection.
  ///
  /// In en, this message translates to:
  /// **'Where you will work'**
  String get workLocationSection;

  /// No description provided for @chooseWorkingLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose working location'**
  String get chooseWorkingLocation;

  /// No description provided for @locationDetail.
  ///
  /// In en, this message translates to:
  /// **'Location detail (optional)'**
  String get locationDetail;

  /// No description provided for @locationDetailHint.
  ///
  /// In en, this message translates to:
  /// **'Floor or specific address, if needed'**
  String get locationDetailHint;
}

class _TimeAttendanceLocalizationsDelegate
    extends LocalizationsDelegate<TimeAttendanceLocalizations> {
  const _TimeAttendanceLocalizationsDelegate();

  @override
  Future<TimeAttendanceLocalizations> load(Locale locale) {
    return SynchronousFuture<TimeAttendanceLocalizations>(
      lookupTimeAttendanceLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_TimeAttendanceLocalizationsDelegate old) => false;
}

TimeAttendanceLocalizations lookupTimeAttendanceLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return TimeAttendanceLocalizationsEn();
    case 'id':
      return TimeAttendanceLocalizationsId();
  }

  throw FlutterError(
    'TimeAttendanceLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
