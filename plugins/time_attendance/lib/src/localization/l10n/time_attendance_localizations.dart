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

  /// No description provided for @submissions.
  ///
  /// In en, this message translates to:
  /// **'Submissions'**
  String get submissions;

  /// No description provided for @approvals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get approvals;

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

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get allTime;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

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

  /// No description provided for @newestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get newestFirst;

  /// No description provided for @oldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get oldestFirst;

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

  /// No description provided for @pullBack.
  ///
  /// In en, this message translates to:
  /// **'Pull back'**
  String get pullBack;

  /// No description provided for @revoke.
  ///
  /// In en, this message translates to:
  /// **'Request revocation'**
  String get revoke;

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

  /// No description provided for @sendBack.
  ///
  /// In en, this message translates to:
  /// **'Send back'**
  String get sendBack;

  /// No description provided for @actionDialogBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionDialogBack;

  /// No description provided for @actionDialogKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get actionDialogKeepIt;

  /// No description provided for @cancelRequestConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'This ends the request and can’t be undone. You’ll need to submit a new one.'**
  String get cancelRequestConfirmationMessage;

  /// No description provided for @rejectRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this request?'**
  String get rejectRequestTitle;

  /// No description provided for @rejectRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'Tell the applicant why. This is recorded on the request and can be read by HR.'**
  String get rejectRequestMessage;

  /// No description provided for @rejectRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection'**
  String get rejectRequestHint;

  /// No description provided for @sendBackRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Send back for revision?'**
  String get sendBackRequestTitle;

  /// No description provided for @sendBackRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'The request goes back to the applicant to fix and resubmit. It leaves your queue until then.'**
  String get sendBackRequestMessage;

  /// No description provided for @sendBackRequestHint.
  ///
  /// In en, this message translates to:
  /// **'What needs to change?'**
  String get sendBackRequestHint;

  /// No description provided for @pullBackRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Pull this request back?'**
  String get pullBackRequestTitle;

  /// No description provided for @pullBackRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'It comes back to you so you can edit and submit again. Approvers stop seeing it.'**
  String get pullBackRequestMessage;

  /// No description provided for @revokeApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke this approval?'**
  String get revokeApprovalTitle;

  /// No description provided for @revokeApprovalMessage.
  ///
  /// In en, this message translates to:
  /// **'Your approval is withdrawn and the request is closed as Cancelled. The applicant is told why, and the reason stays on the request for HR.'**
  String get revokeApprovalMessage;

  /// No description provided for @revokeApprovalHint.
  ///
  /// In en, this message translates to:
  /// **'Why is it being revoked?'**
  String get revokeApprovalHint;

  /// No description provided for @confirmRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get confirmRevoke;

  /// No description provided for @workflowHistory.
  ///
  /// In en, this message translates to:
  /// **'Workflow history'**
  String get workflowHistory;

  /// No description provided for @requestDetails.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get requestDetails;

  /// No description provided for @actionSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Request updated successfully'**
  String get actionSucceeded;

  /// No description provided for @noSendBackTarget.
  ///
  /// In en, this message translates to:
  /// **'This request cannot be sent back to the applicant.'**
  String get noSendBackTarget;

  /// No description provided for @loadFormFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the request form'**
  String get loadFormFailed;

  /// No description provided for @loadHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load workflow history'**
  String get loadHistoryFailed;

  /// No description provided for @loadCustomFieldsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load custom field labels'**
  String get loadCustomFieldsFailed;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @requestedFor.
  ///
  /// In en, this message translates to:
  /// **'Requested for'**
  String get requestedFor;

  /// No description provided for @self.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get self;

  /// No description provided for @chooseAssignee.
  ///
  /// In en, this message translates to:
  /// **'Choose employee'**
  String get chooseAssignee;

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

  /// No description provided for @reasonAndAttachment.
  ///
  /// In en, this message translates to:
  /// **'Reason and attachment'**
  String get reasonAndAttachment;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @reasonHint.
  ///
  /// In en, this message translates to:
  /// **'Add a reason for this request'**
  String get reasonHint;

  /// No description provided for @additionalInformation.
  ///
  /// In en, this message translates to:
  /// **'Additional information'**
  String get additionalInformation;

  /// No description provided for @approvalFlowAfterSubmit.
  ///
  /// In en, this message translates to:
  /// **'The approval flow will appear after you submit.'**
  String get approvalFlowAfterSubmit;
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
