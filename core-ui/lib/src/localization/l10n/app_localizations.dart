import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'GASI:One'**
  String get appName;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @preparingApp.
  ///
  /// In en, this message translates to:
  /// **'Getting things ready…'**
  String get preparingApp;

  /// No description provided for @appPreparationFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to prepare the application. Please try again.'**
  String get appPreparationFailed;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get requiredField;

  /// No description provided for @createResource.
  ///
  /// In en, this message translates to:
  /// **'Create {resource}'**
  String createResource(String resource);

  /// No description provided for @editResource.
  ///
  /// In en, this message translates to:
  /// **'Edit {resource}'**
  String editResource(String resource);

  /// No description provided for @selectResource.
  ///
  /// In en, this message translates to:
  /// **'Select {resource}'**
  String selectResource(String resource);

  /// No description provided for @noResources.
  ///
  /// In en, this message translates to:
  /// **'No {resource}'**
  String noResources(String resource);

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data is available yet.'**
  String get noDataAvailable;

  /// No description provided for @noOptionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No options are available.'**
  String get noOptionsAvailable;

  /// No description provided for @deleteResourceQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {resource}?'**
  String deleteResourceQuestion(String resource);

  /// No description provided for @deleteRecordQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {label}?'**
  String deleteRecordQuestion(String label);

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'{field} is required.'**
  String validationRequired(String field);

  /// No description provided for @validationMinLength.
  ///
  /// In en, this message translates to:
  /// **'{field} must be at least {minLength} characters.'**
  String validationMinLength(String field, int minLength);

  /// No description provided for @validationMaxLength.
  ///
  /// In en, this message translates to:
  /// **'{field} must be at most {maxLength} characters.'**
  String validationMaxLength(String field, int maxLength);

  /// No description provided for @validationWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'{field} must be a valid whole number.'**
  String validationWholeNumber(String field);

  /// No description provided for @validationNumber.
  ///
  /// In en, this message translates to:
  /// **'{field} must be a valid number.'**
  String validationNumber(String field);

  /// No description provided for @validationIsoDate.
  ///
  /// In en, this message translates to:
  /// **'{field} must be a valid ISO date.'**
  String validationIsoDate(String field);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @mainMenuDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a menu to manage application data.'**
  String get mainMenuDescription;

  /// No description provided for @helloUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloUser(String name);

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @operationSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Operation successful'**
  String get operationSuccessful;

  /// No description provided for @operationFailed.
  ///
  /// In en, this message translates to:
  /// **'Operation failed.'**
  String get operationFailed;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Check your internet connection.'**
  String get networkError;

  /// No description provided for @timeoutError.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get timeoutError;

  /// No description provided for @unauthorizedError.
  ///
  /// In en, this message translates to:
  /// **'Your session is no longer valid. Please sign in again.'**
  String get unauthorizedError;

  /// No description provided for @forbiddenError.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get forbiddenError;

  /// No description provided for @notFoundError.
  ///
  /// In en, this message translates to:
  /// **'The requested data was not found.'**
  String get notFoundError;

  /// No description provided for @validationError.
  ///
  /// In en, this message translates to:
  /// **'Some submitted data is not valid.'**
  String get validationError;

  /// No description provided for @conflictError.
  ///
  /// In en, this message translates to:
  /// **'The request conflicts with the current data.'**
  String get conflictError;

  /// No description provided for @rateLimitError.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait and try again.'**
  String get rateLimitError;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'The server encountered a problem. Please try again.'**
  String get serverError;

  /// No description provided for @invalidResponseError.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid response.'**
  String get invalidResponseError;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get requestCancelled;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get unknownError;

  /// No description provided for @switchTheme.
  ///
  /// In en, this message translates to:
  /// **'Switch theme'**
  String get switchTheme;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get switchLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @indonesian.
  ///
  /// In en, this message translates to:
  /// **'Indonesian'**
  String get indonesian;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @routeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Route {routeName} was not found.'**
  String routeNotFound(String routeName);

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @unsafeDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Does Not Meet Security Standard'**
  String get unsafeDeviceTitle;

  /// No description provided for @unsafeDeviceMessage.
  ///
  /// In en, this message translates to:
  /// **'GASI:One requires a physical device without root or jailbreak, with developer mode disabled, and the app installed in internal storage.\n\nUse another device if it is rooted, jailbroken, or an emulator. Disable developer mode, or reinstall in internal storage if needed.\n\nContact your administrator if you need help.'**
  String get unsafeDeviceMessage;

  /// No description provided for @invalidApplicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Application'**
  String get invalidApplicationTitle;

  /// No description provided for @invalidApplicationMessage.
  ///
  /// In en, this message translates to:
  /// **'This copy of GASI:One was not installed from Google Play or the App Store. To protect your data, it can\'t be used.'**
  String get invalidApplicationMessage;

  /// No description provided for @invalidApplicationDeleteInstruction.
  ///
  /// In en, this message translates to:
  /// **'Delete this app'**
  String get invalidApplicationDeleteInstruction;

  /// No description provided for @invalidApplicationReinstallInstruction.
  ///
  /// In en, this message translates to:
  /// **'Reinstall from Google Play or App Store'**
  String get invalidApplicationReinstallInstruction;

  /// No description provided for @getOfficialApplication.
  ///
  /// In en, this message translates to:
  /// **'Get official app'**
  String get getOfficialApplication;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'A new version of GASI:One is available. Update the app to keep using it.'**
  String get updateRequiredMessage;

  /// No description provided for @yourApplicationVersion.
  ///
  /// In en, this message translates to:
  /// **'Your version'**
  String get yourApplicationVersion;

  /// No description provided for @minimumApplicationVersion.
  ///
  /// In en, this message translates to:
  /// **'Minimum supported version'**
  String get minimumApplicationVersion;

  /// No description provided for @updateApplicationNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateApplicationNow;

  /// No description provided for @exitApplication.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitApplication;

  /// No description provided for @unsafeDeviceIntroduction.
  ///
  /// In en, this message translates to:
  /// **'For your data’s safety, GASI:One only runs on devices that meet these requirements:'**
  String get unsafeDeviceIntroduction;

  /// No description provided for @deviceIntegrityRequirement.
  ///
  /// In en, this message translates to:
  /// **'Not rooted, jailbroken, or an emulator'**
  String get deviceIntegrityRequirement;

  /// No description provided for @developerModeRequirement.
  ///
  /// In en, this message translates to:
  /// **'Developer mode turned off'**
  String get developerModeRequirement;

  /// No description provided for @internalStorageRequirement.
  ///
  /// In en, this message translates to:
  /// **'Installed in internal storage'**
  String get internalStorageRequirement;

  /// No description provided for @deviceRemediationTitle.
  ///
  /// In en, this message translates to:
  /// **'Please:'**
  String get deviceRemediationTitle;

  /// No description provided for @deviceIntegrityRemediation.
  ///
  /// In en, this message translates to:
  /// **'Use another device if rooted, jailbroken, or an emulator'**
  String get deviceIntegrityRemediation;

  /// No description provided for @developerModeRemediation.
  ///
  /// In en, this message translates to:
  /// **'Turn off developer mode if it is on'**
  String get developerModeRemediation;

  /// No description provided for @internalStorageRemediation.
  ///
  /// In en, this message translates to:
  /// **'Reinstall in internal storage if installed on SD card'**
  String get internalStorageRemediation;

  /// No description provided for @deviceAdministratorHelp.
  ///
  /// In en, this message translates to:
  /// **'Or contact Administrator if needed.'**
  String get deviceAdministratorHelp;

  /// No description provided for @deviceRequirementMet.
  ///
  /// In en, this message translates to:
  /// **'Requirement met'**
  String get deviceRequirementMet;

  /// No description provided for @deviceRequirementNotMet.
  ///
  /// In en, this message translates to:
  /// **'Requirement not met'**
  String get deviceRequirementNotMet;

  /// No description provided for @deviceRequirementUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Check result unavailable'**
  String get deviceRequirementUnavailable;

  /// No description provided for @appCopyright.
  ///
  /// In en, this message translates to:
  /// **'© {year} GASI:One'**
  String appCopyright(int year);

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @addAttachment.
  ///
  /// In en, this message translates to:
  /// **'Add attachment'**
  String get addAttachment;

  /// No description provided for @removeAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get removeAttachment;

  /// No description provided for @attachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get attachment;

  /// No description provided for @attachmentRequirements.
  ///
  /// In en, this message translates to:
  /// **'Attachment requirements'**
  String get attachmentRequirements;

  /// No description provided for @attachmentDocumentType.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get attachmentDocumentType;

  /// No description provided for @noAttachments.
  ///
  /// In en, this message translates to:
  /// **'No attachments'**
  String get noAttachments;

  /// No description provided for @attachmentZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get attachmentZoomIn;

  /// No description provided for @attachmentZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get attachmentZoomOut;

  /// No description provided for @rotateAttachment.
  ///
  /// In en, this message translates to:
  /// **'Rotate image'**
  String get rotateAttachment;

  /// No description provided for @shareAttachment.
  ///
  /// In en, this message translates to:
  /// **'Share attachment'**
  String get shareAttachment;

  /// No description provided for @shareFile.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareFile;

  /// No description provided for @downloadFile.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadFile;

  /// No description provided for @attachmentPreviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not preview the image.'**
  String get attachmentPreviewFailed;

  /// No description provided for @attachmentShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the attachment.'**
  String get attachmentShareFailed;

  /// No description provided for @attachmentSource.
  ///
  /// In en, this message translates to:
  /// **'Choose attachment source'**
  String get attachmentSource;

  /// No description provided for @attachmentCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get attachmentCamera;

  /// No description provided for @attachmentPhotoLibrary.
  ///
  /// In en, this message translates to:
  /// **'Photo library'**
  String get attachmentPhotoLibrary;

  /// No description provided for @attachmentFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get attachmentFiles;

  /// No description provided for @attachmentSourceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open or read from this attachment source.'**
  String get attachmentSourceFailed;

  /// No description provided for @attachmentUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the attachment.'**
  String get attachmentUploadFailed;

  /// No description provided for @downloadAttachment.
  ///
  /// In en, this message translates to:
  /// **'Download attachment'**
  String get downloadAttachment;

  /// No description provided for @attachmentDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download the attachment'**
  String get attachmentDownloadFailed;

  /// No description provided for @invalidValue.
  ///
  /// In en, this message translates to:
  /// **'Invalid value'**
  String get invalidValue;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @requiredValue.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredValue;

  /// No description provided for @missingRequiredAttachments.
  ///
  /// In en, this message translates to:
  /// **'Required attachments: {documents}'**
  String missingRequiredAttachments(String documents);

  /// No description provided for @viewAttachment.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{View} =1{View} other{View ({count})}}'**
  String viewAttachment(int count);

  /// No description provided for @applySelection.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Apply} other{Apply ({count})}}'**
  String applySelection(int count);

  /// No description provided for @requestSubmissions.
  ///
  /// In en, this message translates to:
  /// **'Submissions'**
  String get requestSubmissions;

  /// No description provided for @requestApprovals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get requestApprovals;

  /// No description provided for @requestEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get requestEmployee;

  /// No description provided for @requestAssignment.
  ///
  /// In en, this message translates to:
  /// **'Request for another employee'**
  String get requestAssignment;

  /// No description provided for @requestAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get requestAssignee;

  /// No description provided for @requestStatusFilter.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get requestStatusFilter;

  /// No description provided for @requestPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get requestPeriod;

  /// No description provided for @requestAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get requestAllTime;

  /// No description provided for @requestThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get requestThisMonth;

  /// No description provided for @requestLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get requestLast30Days;

  /// No description provided for @requestThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get requestThisYear;

  /// No description provided for @requestCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get requestCustomRange;

  /// No description provided for @requestNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get requestNewestFirst;

  /// No description provided for @requestOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get requestOldestFirst;

  /// No description provided for @requestPullBack.
  ///
  /// In en, this message translates to:
  /// **'Pull back'**
  String get requestPullBack;

  /// No description provided for @requestRevoke.
  ///
  /// In en, this message translates to:
  /// **'Request revocation'**
  String get requestRevoke;

  /// No description provided for @requestRevocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Request revocation?'**
  String get requestRevocationTitle;

  /// No description provided for @requestRevocationMessage.
  ///
  /// In en, this message translates to:
  /// **'Send a request to revoke this approved request.'**
  String get requestRevocationMessage;

  /// No description provided for @requestSendRevocationRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get requestSendRevocationRequest;

  /// No description provided for @requestRevocationRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Your revocation request has been sent.'**
  String get requestRevocationRequestSent;

  /// No description provided for @requestSendBack.
  ///
  /// In en, this message translates to:
  /// **'Send back'**
  String get requestSendBack;

  /// No description provided for @requestBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get requestBack;

  /// No description provided for @requestActionDialogKeepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get requestActionDialogKeepIt;

  /// No description provided for @requestCancelRequestConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'This ends the request and can’t be undone. You’ll need to submit a new one.'**
  String get requestCancelRequestConfirmationMessage;

  /// No description provided for @requestRejectRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this request?'**
  String get requestRejectRequestTitle;

  /// No description provided for @requestRejectRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'Tell the applicant why. This is recorded on the request and can be read by HR.'**
  String get requestRejectRequestMessage;

  /// No description provided for @requestRejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection'**
  String get requestRejectionReason;

  /// No description provided for @requestSendBackRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Send back for revision?'**
  String get requestSendBackRequestTitle;

  /// No description provided for @requestSendBackRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'The request goes back to the applicant to fix and resubmit. It leaves your queue until then.'**
  String get requestSendBackRequestMessage;

  /// No description provided for @requestSendBackRequestHint.
  ///
  /// In en, this message translates to:
  /// **'What needs to change?'**
  String get requestSendBackRequestHint;

  /// No description provided for @requestPullBackRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Pull this request back?'**
  String get requestPullBackRequestTitle;

  /// No description provided for @requestPullBackRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'It comes back to you so you can edit and submit again. Approvers stop seeing it.'**
  String get requestPullBackRequestMessage;

  /// No description provided for @requestRevokeApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke this approval?'**
  String get requestRevokeApprovalTitle;

  /// No description provided for @requestRevokeApprovalMessage.
  ///
  /// In en, this message translates to:
  /// **'Your approval is withdrawn and the request is closed as Cancelled. The applicant is told why, and the reason stays on the request for HR.'**
  String get requestRevokeApprovalMessage;

  /// No description provided for @requestRevokeApprovalHint.
  ///
  /// In en, this message translates to:
  /// **'Why is it being revoked?'**
  String get requestRevokeApprovalHint;

  /// No description provided for @requestConfirmRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get requestConfirmRevoke;

  /// No description provided for @requestDetails.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get requestDetails;

  /// No description provided for @requestActionSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Request updated successfully'**
  String get requestActionSucceeded;

  /// No description provided for @requestNoSendBackTarget.
  ///
  /// In en, this message translates to:
  /// **'This request cannot be sent back to the applicant.'**
  String get requestNoSendBackTarget;

  /// No description provided for @requestLoadFormFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the request form'**
  String get requestLoadFormFailed;

  /// No description provided for @requestLoadCustomFieldsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load custom field labels'**
  String get requestLoadCustomFieldsFailed;

  /// No description provided for @requestAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get requestAttachments;

  /// No description provided for @requestForEmployee.
  ///
  /// In en, this message translates to:
  /// **'Requested for'**
  String get requestForEmployee;

  /// No description provided for @requestSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get requestSelf;

  /// No description provided for @requestChooseAssignee.
  ///
  /// In en, this message translates to:
  /// **'Choose employee'**
  String get requestChooseAssignee;

  /// No description provided for @requestReasonAndAttachment.
  ///
  /// In en, this message translates to:
  /// **'Reason and attachment'**
  String get requestReasonAndAttachment;

  /// No description provided for @requestReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get requestReason;

  /// No description provided for @requestReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Add a reason for this request'**
  String get requestReasonHint;

  /// No description provided for @requestAdditionalInformation.
  ///
  /// In en, this message translates to:
  /// **'Additional information'**
  String get requestAdditionalInformation;

  /// No description provided for @requestApprovalFlowAfterSubmit.
  ///
  /// In en, this message translates to:
  /// **'The approval flow will appear after you submit.'**
  String get requestApprovalFlowAfterSubmit;

  /// No description provided for @requestSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get requestSaveDraft;

  /// No description provided for @requestSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get requestSubmit;

  /// No description provided for @requestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your request was submitted.'**
  String get requestSubmitted;

  /// No description provided for @requestDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Your draft was saved.'**
  String get requestDraftSaved;

  /// No description provided for @requestDiscardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get requestDiscardChanges;

  /// No description provided for @requestDiscardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost if you discard them.'**
  String get requestDiscardChangesMessage;

  /// No description provided for @requestKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get requestKeepEditing;

  /// No description provided for @requestDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get requestDiscard;

  /// No description provided for @requestSubmission.
  ///
  /// In en, this message translates to:
  /// **'My Submission'**
  String get requestSubmission;

  /// No description provided for @requestApproval.
  ///
  /// In en, this message translates to:
  /// **'My Approval'**
  String get requestApproval;

  /// No description provided for @requestLabel.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestLabel;

  /// No description provided for @requestViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get requestViewDetails;

  /// No description provided for @requestCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get requestCancelRequest;

  /// No description provided for @requestCancelRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get requestCancelRequestTitle;

  /// No description provided for @requestCancelRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'The request will be marked as cancelled.'**
  String get requestCancelRequestMessage;

  /// No description provided for @requestKeepRequest.
  ///
  /// In en, this message translates to:
  /// **'Keep request'**
  String get requestKeepRequest;

  /// No description provided for @requestApprovalFlow.
  ///
  /// In en, this message translates to:
  /// **'Approval flow'**
  String get requestApprovalFlow;

  /// No description provided for @requestApprovalHistory.
  ///
  /// In en, this message translates to:
  /// **'Approval history'**
  String get requestApprovalHistory;

  /// No description provided for @requestNoApprovalHistory.
  ///
  /// In en, this message translates to:
  /// **'No approval history'**
  String get requestNoApprovalHistory;

  /// No description provided for @requestWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get requestWaiting;

  /// No description provided for @requestUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get requestUpcoming;

  /// No description provided for @requestApprovers.
  ///
  /// In en, this message translates to:
  /// **'Approvers'**
  String get requestApprovers;

  /// No description provided for @requestViewApprovers.
  ///
  /// In en, this message translates to:
  /// **'View approvers'**
  String get requestViewApprovers;

  /// No description provided for @requestNoApprovers.
  ///
  /// In en, this message translates to:
  /// **'No approvers'**
  String get requestNoApprovers;

  /// No description provided for @requestNoApprovalStages.
  ///
  /// In en, this message translates to:
  /// **'No approval stages'**
  String get requestNoApprovalStages;

  /// No description provided for @requestApprovalFlowUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load the approval flow.'**
  String get requestApprovalFlowUnavailable;

  /// No description provided for @requestEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get requestEmpty;

  /// No description provided for @requestEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Requests you create will appear here.'**
  String get requestEmptyMessage;

  /// No description provided for @requestNoMatchingFilters.
  ///
  /// In en, this message translates to:
  /// **'No matching requests'**
  String get requestNoMatchingFilters;

  /// No description provided for @requestNoMatchingFiltersMessage.
  ///
  /// In en, this message translates to:
  /// **'Try changing your search or active filters.'**
  String get requestNoMatchingFiltersMessage;

  /// No description provided for @requestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load data'**
  String get requestFailed;

  /// No description provided for @requestDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get requestDone;

  /// No description provided for @requestApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get requestApprove;

  /// No description provided for @requestReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get requestReject;

  /// No description provided for @requestRejectAll.
  ///
  /// In en, this message translates to:
  /// **'Reject all'**
  String get requestRejectAll;

  /// No description provided for @requestRemark.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get requestRemark;

  /// No description provided for @requestBulkRejectMessage.
  ///
  /// In en, this message translates to:
  /// **'One reason will be recorded on every request you selected.'**
  String get requestBulkRejectMessage;

  /// No description provided for @requestSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get requestSelectAll;

  /// No description provided for @requestFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get requestFilter;

  /// No description provided for @requestSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get requestSort;

  /// No description provided for @requestMoreFilters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get requestMoreFilters;

  /// No description provided for @requestReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get requestReset;

  /// No description provided for @requestLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get requestLoadMore;

  /// No description provided for @requestDateFrom.
  ///
  /// In en, this message translates to:
  /// **'Date from'**
  String get requestDateFrom;

  /// No description provided for @requestDateTo.
  ///
  /// In en, this message translates to:
  /// **'Date to'**
  String get requestDateTo;

  /// No description provided for @requestBulkPartialFailure.
  ///
  /// In en, this message translates to:
  /// **'Some requests could not be processed'**
  String get requestBulkPartialFailure;

  /// No description provided for @requestInProgress.
  ///
  /// In en, this message translates to:
  /// **'Your {requestName} request is now in progress.'**
  String requestInProgress(String requestName);

  /// No description provided for @requestApproveSelection.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Approve} other{Approve ({count})}}'**
  String requestApproveSelection(int count);

  /// No description provided for @requestRejectSelection.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Reject} other{Reject ({count})}}'**
  String requestRejectSelection(int count);

  /// No description provided for @requestSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String requestSelectedCount(int count);

  /// No description provided for @requestCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 request} other{{count} requests}}'**
  String requestCount(int count);

  /// No description provided for @requestBulkRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject {count, plural, =1{1 request} other{{count} requests}}?'**
  String requestBulkRejectTitle(int count);

  /// No description provided for @requestLoadedCount.
  ///
  /// In en, this message translates to:
  /// **'{loaded} of {total, plural, =1{1 request} other{{total} requests}}'**
  String requestLoadedCount(int loaded, int total);

  /// No description provided for @requestBulkResult.
  ///
  /// In en, this message translates to:
  /// **'{success} succeeded, {failed} failed'**
  String requestBulkResult(int success, int failed);

  /// No description provided for @requestDraftSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get requestDraftSavedTitle;

  /// No description provided for @requestRevocationRequestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Revocation requested'**
  String get requestRevocationRequestedTitle;

  /// No description provided for @requestStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get requestStatusPending;

  /// No description provided for @requestStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get requestStatusDraft;

  /// No description provided for @requestStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get requestStatusSubmitted;

  /// No description provided for @requestStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get requestStatusApproved;

  /// No description provided for @requestStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get requestStatusRejected;

  /// No description provided for @requestStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get requestStatusRevoked;

  /// No description provided for @requestStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get requestStatusCancelled;

  /// No description provided for @requestStatusInApproval.
  ///
  /// In en, this message translates to:
  /// **'In approval'**
  String get requestStatusInApproval;

  /// No description provided for @requestStatusSentBack.
  ///
  /// In en, this message translates to:
  /// **'Sent back'**
  String get requestStatusSentBack;

  /// No description provided for @requestStatusPulledBack.
  ///
  /// In en, this message translates to:
  /// **'Pulled back'**
  String get requestStatusPulledBack;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
