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

  @override
  String get requestSubmissions => 'Submissions';

  @override
  String get requestApprovals => 'Approvals';

  @override
  String get requestEmployee => 'Employee';

  @override
  String get requestAssignment => 'Request for another employee';

  @override
  String get requestAssignee => 'Assignee';

  @override
  String get requestStatusFilter => 'Status';

  @override
  String get requestPeriod => 'Period';

  @override
  String get requestAllTime => 'All time';

  @override
  String get requestThisMonth => 'This month';

  @override
  String get requestLast30Days => 'Last 30 days';

  @override
  String get requestThisYear => 'This year';

  @override
  String get requestCustomRange => 'Custom range';

  @override
  String get requestNewestFirst => 'Newest first';

  @override
  String get requestOldestFirst => 'Oldest first';

  @override
  String get requestPullBack => 'Pull back';

  @override
  String get requestRevoke => 'Request revocation';

  @override
  String get requestRevocationTitle => 'Request revocation?';

  @override
  String get requestRevocationMessage =>
      'Send a request to revoke this approved request.';

  @override
  String get requestSendRevocationRequest => 'Send request';

  @override
  String get requestRevocationRequestSent =>
      'Your revocation request has been sent.';

  @override
  String get requestSendBack => 'Send back';

  @override
  String get requestBack => 'Back';

  @override
  String get requestActionDialogKeepIt => 'Keep it';

  @override
  String get requestCancelRequestConfirmationMessage =>
      'This ends the request and can’t be undone. You’ll need to submit a new one.';

  @override
  String get requestRejectRequestTitle => 'Reject this request?';

  @override
  String get requestRejectRequestMessage =>
      'Tell the applicant why. This is recorded on the request and can be read by HR.';

  @override
  String get requestRejectionReason => 'Reason for rejection';

  @override
  String get requestSendBackRequestTitle => 'Send back for revision?';

  @override
  String get requestSendBackRequestMessage =>
      'The request goes back to the applicant to fix and resubmit. It leaves your queue until then.';

  @override
  String get requestSendBackRequestHint => 'What needs to change?';

  @override
  String get requestPullBackRequestTitle => 'Pull this request back?';

  @override
  String get requestPullBackRequestMessage =>
      'It comes back to you so you can edit and submit again. Approvers stop seeing it.';

  @override
  String get requestRevokeApprovalTitle => 'Revoke this approval?';

  @override
  String get requestRevokeApprovalMessage =>
      'Your approval is withdrawn and the request is closed as Cancelled. The applicant is told why, and the reason stays on the request for HR.';

  @override
  String get requestRevokeApprovalHint => 'Why is it being revoked?';

  @override
  String get requestConfirmRevoke => 'Revoke';

  @override
  String get requestDetails => 'Request details';

  @override
  String get requestActionSucceeded => 'Request updated successfully';

  @override
  String get requestNoSendBackTarget =>
      'This request cannot be sent back to the applicant.';

  @override
  String get requestLoadFormFailed => 'Could not prepare the request form';

  @override
  String get requestLoadCustomFieldsFailed =>
      'Could not load custom field labels';

  @override
  String get requestAttachments => 'Attachments';

  @override
  String get requestForEmployee => 'Requested for';

  @override
  String get requestSelf => 'Self';

  @override
  String get requestChooseAssignee => 'Choose employee';

  @override
  String get requestReasonAndAttachment => 'Reason and attachment';

  @override
  String get requestReason => 'Reason';

  @override
  String get requestReasonHint => 'Add a reason for this request';

  @override
  String get requestAdditionalInformation => 'Additional information';

  @override
  String get requestApprovalFlowAfterSubmit =>
      'The approval flow will appear after you submit.';

  @override
  String get requestSaveDraft => 'Save draft';

  @override
  String get requestSubmit => 'Submit';

  @override
  String get requestSubmitted => 'Your request was submitted.';

  @override
  String get requestDraftSaved => 'Your draft was saved.';

  @override
  String get requestDiscardChanges => 'Discard changes?';

  @override
  String get requestDiscardChangesMessage =>
      'Your unsaved changes will be lost if you discard them.';

  @override
  String get requestKeepEditing => 'Keep editing';

  @override
  String get requestDiscard => 'Discard';

  @override
  String get requestSubmission => 'My Submission';

  @override
  String get requestApproval => 'My Approval';

  @override
  String get requestLabel => 'Request';

  @override
  String get requestViewDetails => 'View details';

  @override
  String get requestCancelRequest => 'Cancel request';

  @override
  String get requestCancelRequestTitle => 'Cancel this request?';

  @override
  String get requestCancelRequestMessage =>
      'The request will be marked as cancelled.';

  @override
  String get requestKeepRequest => 'Keep request';

  @override
  String get requestApprovalFlow => 'Approval flow';

  @override
  String get requestApprovalHistory => 'Approval history';

  @override
  String get requestNoApprovalHistory => 'No approval history';

  @override
  String get requestWaiting => 'Waiting';

  @override
  String get requestUpcoming => 'Pending';

  @override
  String get requestApprovers => 'Approvers';

  @override
  String get requestViewApprovers => 'View approvers';

  @override
  String get requestNoApprovers => 'No approvers';

  @override
  String get requestNoApprovalStages => 'No approval stages';

  @override
  String get requestApprovalFlowUnavailable =>
      'Could not load the approval flow.';

  @override
  String get requestEmpty => 'No requests yet';

  @override
  String get requestEmptyMessage => 'Requests you create will appear here.';

  @override
  String get requestNoMatchingFilters => 'No matching requests';

  @override
  String get requestNoMatchingFiltersMessage =>
      'Try changing your search or active filters.';

  @override
  String get requestFailed => 'Could not load data';

  @override
  String get requestDone => 'Done';

  @override
  String get requestApprove => 'Approve';

  @override
  String get requestReject => 'Reject';

  @override
  String get requestRejectAll => 'Reject all';

  @override
  String get requestRemark => 'Remark';

  @override
  String get requestBulkRejectMessage =>
      'One reason will be recorded on every request you selected.';

  @override
  String get requestSelectAll => 'Select all';

  @override
  String get requestFilter => 'Filter';

  @override
  String get requestSort => 'Sort';

  @override
  String get requestMoreFilters => 'More filters';

  @override
  String get requestReset => 'Reset';

  @override
  String get requestLoadMore => 'Load more';

  @override
  String get requestDateFrom => 'Date from';

  @override
  String get requestDateTo => 'Date to';

  @override
  String get requestBulkPartialFailure =>
      'Some requests could not be processed';

  @override
  String requestInProgress(String requestName) {
    return 'Your $requestName request is now in progress.';
  }

  @override
  String requestApproveSelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Approve ($count)',
      zero: 'Approve',
    );
    return '$_temp0';
  }

  @override
  String requestRejectSelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reject ($count)',
      zero: 'Reject',
    );
    return '$_temp0';
  }

  @override
  String requestSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String requestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests',
      one: '1 request',
    );
    return '$_temp0';
  }

  @override
  String requestBulkRejectTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests',
      one: '1 request',
    );
    return 'Reject $_temp0?';
  }

  @override
  String requestLoadedCount(int loaded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total requests',
      one: '1 request',
    );
    return '$loaded of $_temp0';
  }

  @override
  String requestBulkResult(int success, int failed) {
    return '$success succeeded, $failed failed';
  }

  @override
  String get requestDraftSavedTitle => 'Draft saved';

  @override
  String get requestRevocationRequestedTitle => 'Revocation requested';

  @override
  String get requestStatusPending => 'Pending';

  @override
  String get requestStatusDraft => 'Draft';

  @override
  String get requestStatusSubmitted => 'Submitted';

  @override
  String get requestStatusApproved => 'Approved';

  @override
  String get requestStatusRejected => 'Rejected';

  @override
  String get requestStatusRevoked => 'Revoked';

  @override
  String get requestStatusCancelled => 'Cancelled';

  @override
  String get requestStatusInApproval => 'In approval';

  @override
  String get requestStatusSentBack => 'Sent back';

  @override
  String get requestStatusPulledBack => 'Pulled back';
}
