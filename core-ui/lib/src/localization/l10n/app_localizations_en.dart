// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'GASI:One';

  @override
  String get loading => 'Loading';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get preparingApp => 'Getting things ready…';

  @override
  String get appPreparationFailed =>
      'Unable to prepare the application. Please try again.';

  @override
  String get signOut => 'Sign out';

  @override
  String get requiredField => 'This field is required.';

  @override
  String createResource(String resource) {
    return 'Create $resource';
  }

  @override
  String editResource(String resource) {
    return 'Edit $resource';
  }

  @override
  String selectResource(String resource) {
    return 'Select $resource';
  }

  @override
  String noResources(String resource) {
    return 'No $resource';
  }

  @override
  String get noDataAvailable => 'No data is available yet.';

  @override
  String get noOptionsAvailable => 'No options are available.';

  @override
  String deleteResourceQuestion(String resource) {
    return 'Delete $resource?';
  }

  @override
  String deleteRecordQuestion(String label) {
    return 'Delete $label?';
  }

  @override
  String validationRequired(String field) {
    return '$field is required.';
  }

  @override
  String validationMinLength(String field, int minLength) {
    return '$field must be at least $minLength characters.';
  }

  @override
  String validationMaxLength(String field, int maxLength) {
    return '$field must be at most $maxLength characters.';
  }

  @override
  String validationWholeNumber(String field) {
    return '$field must be a valid whole number.';
  }

  @override
  String validationNumber(String field) {
    return '$field must be a valid number.';
  }

  @override
  String validationIsoDate(String field) {
    return '$field must be a valid ISO date.';
  }

  @override
  String get home => 'Home';

  @override
  String get mainMenuDescription => 'Choose a menu to manage application data.';

  @override
  String helloUser(String name) {
    return 'Hello, $name';
  }

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get search => 'Search';

  @override
  String get code => 'Code';

  @override
  String get name => 'Name';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get operationSuccessful => 'Operation successful';

  @override
  String get operationFailed => 'Operation failed.';

  @override
  String get networkError =>
      'Unable to connect. Check your internet connection.';

  @override
  String get timeoutError => 'The request timed out. Please try again.';

  @override
  String get unauthorizedError =>
      'Your session is no longer valid. Please sign in again.';

  @override
  String get forbiddenError =>
      'You do not have permission to perform this action.';

  @override
  String get notFoundError => 'The requested data was not found.';

  @override
  String get validationError => 'Some submitted data is not valid.';

  @override
  String get conflictError => 'The request conflicts with the current data.';

  @override
  String get rateLimitError => 'Too many requests. Please wait and try again.';

  @override
  String get serverError =>
      'The server encountered a problem. Please try again.';

  @override
  String get invalidResponseError => 'The server returned an invalid response.';

  @override
  String get requestCancelled => 'The request was cancelled.';

  @override
  String get unknownError => 'Something went wrong. Please try again.';

  @override
  String get switchTheme => 'Switch theme';

  @override
  String get switchLanguage => 'Switch language';

  @override
  String get english => 'English';

  @override
  String get indonesian => 'Indonesian';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String routeNotFound(String routeName) {
    return 'Route $routeName was not found.';
  }

  @override
  String get loadMore => 'Load more';

  @override
  String get unsafeDeviceTitle => 'Device Does Not Meet Security Standard';

  @override
  String get unsafeDeviceMessage =>
      'GASI:One requires a physical device without root or jailbreak, with developer mode disabled, and the app installed in internal storage.\n\nUse another device if it is rooted, jailbroken, or an emulator. Disable developer mode, or reinstall in internal storage if needed.\n\nContact your administrator if you need help.';

  @override
  String get invalidApplicationTitle => 'Invalid Application';

  @override
  String get invalidApplicationMessage =>
      'This copy of GASI:One was not installed from Google Play or the App Store. To protect your data, it can\'t be used.';

  @override
  String get invalidApplicationDeleteInstruction => 'Delete this app';

  @override
  String get invalidApplicationReinstallInstruction =>
      'Reinstall from Google Play or App Store';

  @override
  String get getOfficialApplication => 'Get official app';

  @override
  String get updateRequiredTitle => 'Update Required';

  @override
  String get updateRequiredMessage =>
      'A new version of GASI:One is available. Update the app to keep using it.';

  @override
  String get yourApplicationVersion => 'Your version';

  @override
  String get minimumApplicationVersion => 'Minimum supported version';

  @override
  String get updateApplicationNow => 'Update now';

  @override
  String get exitApplication => 'Exit';

  @override
  String get unsafeDeviceIntroduction =>
      'For your data’s safety, GASI:One only runs on devices that meet these requirements:';

  @override
  String get deviceIntegrityRequirement =>
      'Not rooted, jailbroken, or an emulator';

  @override
  String get developerModeRequirement => 'Developer mode turned off';

  @override
  String get internalStorageRequirement => 'Installed in internal storage';

  @override
  String get deviceRemediationTitle => 'Please:';

  @override
  String get deviceIntegrityRemediation =>
      'Use another device if rooted, jailbroken, or an emulator';

  @override
  String get developerModeRemediation => 'Turn off developer mode if it is on';

  @override
  String get internalStorageRemediation =>
      'Reinstall in internal storage if installed on SD card';

  @override
  String get deviceAdministratorHelp => 'Or contact Administrator if needed.';

  @override
  String get deviceRequirementMet => 'Requirement met';

  @override
  String get deviceRequirementNotMet => 'Requirement not met';

  @override
  String get deviceRequirementUnavailable => 'Check result unavailable';

  @override
  String appCopyright(int year) {
    return '© $year GASI:One';
  }

  @override
  String get chooseFile => 'Choose file';

  @override
  String get addAttachment => 'Add attachment';

  @override
  String get removeAttachment => 'Remove attachment';

  @override
  String get attachment => 'Attachment';

  @override
  String get attachmentRequirements => 'Attachment requirements';

  @override
  String get attachmentDocumentType => 'Document type';

  @override
  String get noAttachments => 'No attachments';

  @override
  String get attachmentZoomIn => 'Zoom in';

  @override
  String get attachmentZoomOut => 'Zoom out';

  @override
  String get rotateAttachment => 'Rotate image';

  @override
  String get shareAttachment => 'Share attachment';

  @override
  String get shareFile => 'Share';

  @override
  String get downloadFile => 'Download';

  @override
  String get attachmentPreviewFailed => 'Could not preview the image.';

  @override
  String get attachmentShareFailed => 'Could not share the attachment.';

  @override
  String get attachmentSource => 'Choose attachment source';

  @override
  String get attachmentCamera => 'Camera';

  @override
  String get attachmentPhotoLibrary => 'Photo library';

  @override
  String get attachmentFiles => 'Files';

  @override
  String get attachmentSourceFailed =>
      'Could not open or read from this attachment source.';

  @override
  String get attachmentUploadFailed => 'Could not upload the attachment.';

  @override
  String get downloadAttachment => 'Download attachment';

  @override
  String get attachmentDownloadFailed => 'Could not download the attachment';

  @override
  String get invalidValue => 'Invalid value';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get clear => 'Clear';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get apply => 'Apply';

  @override
  String get requiredValue => 'Required';

  @override
  String missingRequiredAttachments(String documents) {
    return 'Required attachments: $documents';
  }

  @override
  String viewAttachment(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View ($count)',
      one: 'View',
      zero: 'View',
    );
    return '$_temp0';
  }

  @override
  String applySelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply ($count)',
      zero: 'Apply',
    );
    return '$_temp0';
  }
}
