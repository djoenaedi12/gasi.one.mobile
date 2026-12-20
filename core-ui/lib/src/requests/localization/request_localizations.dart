import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../../localization/l10n/app_localizations.dart';

final class RequestLocalizations {
  const RequestLocalizations(this.locale);
  final Locale locale;

  static final _catalogs = {
    for (final locale in AppLocalizations.supportedLocales)
      locale: lookupAppLocalizations(locale),
  };

  AppLocalizations get _strings =>
      _catalogs[locale] ??
      _catalogs[Locale(locale.languageCode)] ??
      _catalogs[const Locale('en')]!;

  String get submissions => _strings.requestSubmissions;
  String get approvals => _strings.requestApprovals;
  String get employee => _strings.requestEmployee;
  String get assignment => _strings.requestAssignment;
  String get assignee => _strings.requestAssignee;
  String get statusFilter => _strings.requestStatusFilter;
  String get period => _strings.requestPeriod;
  String get allTime => _strings.requestAllTime;
  String get thisMonth => _strings.requestThisMonth;
  String get last30Days => _strings.requestLast30Days;
  String get thisYear => _strings.requestThisYear;
  String get customRange => _strings.requestCustomRange;
  String get newestFirst => _strings.requestNewestFirst;
  String get oldestFirst => _strings.requestOldestFirst;
  String get pullBack => _strings.requestPullBack;
  String get revoke => _strings.requestRevoke;
  String get requestRevocationTitle => _strings.requestRevocationTitle;
  String get requestRevocationMessage => _strings.requestRevocationMessage;
  String get sendRevocationRequest => _strings.requestSendRevocationRequest;
  String get revocationRequestSent => _strings.requestRevocationRequestSent;
  String get sendBack => _strings.requestSendBack;
  String get actionDialogBack => _strings.requestBack;
  String get actionDialogKeepIt => _strings.requestActionDialogKeepIt;
  String get cancelRequestConfirmationMessage =>
      _strings.requestCancelRequestConfirmationMessage;
  String get rejectRequestTitle => _strings.requestRejectRequestTitle;
  String get rejectRequestMessage => _strings.requestRejectRequestMessage;
  String get rejectRequestHint => _strings.requestRejectionReason;
  String get sendBackRequestTitle => _strings.requestSendBackRequestTitle;
  String get sendBackRequestMessage => _strings.requestSendBackRequestMessage;
  String get sendBackRequestHint => _strings.requestSendBackRequestHint;
  String get pullBackRequestTitle => _strings.requestPullBackRequestTitle;
  String get pullBackRequestMessage => _strings.requestPullBackRequestMessage;
  String get revokeApprovalTitle => _strings.requestRevokeApprovalTitle;
  String get revokeApprovalMessage => _strings.requestRevokeApprovalMessage;
  String get revokeApprovalHint => _strings.requestRevokeApprovalHint;
  String get confirmRevoke => _strings.requestConfirmRevoke;
  String get requestDetails => _strings.requestDetails;
  String get actionSucceeded => _strings.requestActionSucceeded;
  String get noSendBackTarget => _strings.requestNoSendBackTarget;
  String get loadFormFailed => _strings.requestLoadFormFailed;
  String get loadCustomFieldsFailed => _strings.requestLoadCustomFieldsFailed;
  String get attachments => _strings.requestAttachments;
  String get requestedFor => _strings.requestForEmployee;
  String get self => _strings.requestSelf;
  String get chooseAssignee => _strings.requestChooseAssignee;
  String get reasonAndAttachment => _strings.requestReasonAndAttachment;
  String get reason => _strings.requestReason;
  String get reasonHint => _strings.requestReasonHint;
  String get additionalInformation => _strings.requestAdditionalInformation;
  String get approvalFlowAfterSubmit => _strings.requestApprovalFlowAfterSubmit;
  String get requiredField => _strings.requiredValue;

  String get saveDraft => _strings.requestSaveDraft;
  String get submit => _strings.requestSubmit;
  String get requestSubmitted => _strings.requestSubmitted;
  String requestInProgress(String requestName) =>
      _strings.requestInProgress(requestName);
  String get draftSaved => _strings.requestDraftSaved;
  String actionSucceededTitle(WorkflowAction action) => switch (action) {
    WorkflowAction.draft => _strings.requestDraftSavedTitle,
    WorkflowAction.submit => status(WorkflowStatus.submitted.wireValue),
    WorkflowAction.approve => status(WorkflowStatus.approved.wireValue),
    WorkflowAction.reject => status(WorkflowStatus.rejected.wireValue),
    WorkflowAction.sendBack => status(WorkflowStatus.sentBack.wireValue),
    WorkflowAction.pullBack => status(WorkflowStatus.pulledBack.wireValue),
    WorkflowAction.revoke => _strings.requestRevocationRequestedTitle,
    WorkflowAction.revokeApproval => status(WorkflowStatus.revoked.wireValue),
  };
  String get discardChanges => _strings.requestDiscardChanges;
  String get discardChangesMessage => _strings.requestDiscardChangesMessage;
  String get keepEditing => _strings.requestKeepEditing;
  String get discard => _strings.requestDiscard;
  String get submission => _strings.requestSubmission;
  String get approval => _strings.requestApproval;
  String get request => _strings.requestLabel;
  String get viewDetails => _strings.requestViewDetails;
  String get cancelRequest => _strings.requestCancelRequest;
  String get cancelRequestTitle => _strings.requestCancelRequestTitle;
  String get cancelRequestMessage => _strings.requestCancelRequestMessage;
  String get keepRequest => _strings.requestKeepRequest;
  String get approvalFlow => _strings.requestApprovalFlow;
  String get approvalHistory => _strings.requestApprovalHistory;
  String get noApprovalHistory => _strings.requestNoApprovalHistory;
  String get waiting => _strings.requestWaiting;
  String get upcoming => _strings.requestUpcoming;
  String get approvers => _strings.requestApprovers;
  String get viewApprovers => _strings.requestViewApprovers;
  String get noApprovers => _strings.requestNoApprovers;
  String get noApprovalStages => _strings.requestNoApprovalStages;
  String get approvalFlowUnavailable => _strings.requestApprovalFlowUnavailable;
  String get search => _strings.search;
  String get retry => _strings.retry;
  String get empty => _strings.requestEmpty;
  String get emptyMessage => _strings.requestEmptyMessage;
  String get noMatchingFilters => _strings.requestNoMatchingFilters;
  String get noMatchingFiltersMessage =>
      _strings.requestNoMatchingFiltersMessage;
  String get failed => _strings.requestFailed;
  String get done => _strings.requestDone;
  String get approve => _strings.requestApprove;
  String approveSelection(int count) => _strings.requestApproveSelection(count);
  String get reject => _strings.requestReject;
  String rejectSelection(int count) => _strings.requestRejectSelection(count);
  String get rejectAll => _strings.requestRejectAll;
  String get rejectionReason => _strings.requestRejectionReason;
  String get remark => _strings.requestRemark;
  String bulkRejectTitle(int count) => _strings.requestBulkRejectTitle(count);
  String get bulkRejectMessage => _strings.requestBulkRejectMessage;
  String get selectAll => _strings.requestSelectAll;
  String get filter => _strings.requestFilter;
  String get sort => _strings.requestSort;
  String get moreFilters => _strings.requestMoreFilters;
  String get reset => _strings.requestReset;
  String get loadMore => _strings.requestLoadMore;
  String get back => _strings.requestBack;
  String get cancel => _strings.cancel;
  String get dateFrom => _strings.requestDateFrom;
  String get dateTo => _strings.requestDateTo;
  String selected(int count) => _strings.requestSelectedCount(count);
  String requests(int count) => _strings.requestCount(count);
  String loadedRequests(int loaded, int total) =>
      _strings.requestLoadedCount(loaded, total);
  String bulkResult(int success, int failed) =>
      _strings.requestBulkResult(success, failed);
  String get bulkPartialFailure => _strings.requestBulkPartialFailure;
  String status(String wireValue) => switch (wireValue) {
    'PENDING' => _strings.requestStatusPending,
    'DRAFTED' => _strings.requestStatusDraft,
    'SUBMITTED' => _strings.requestStatusSubmitted,
    'APPROVED' => _strings.requestStatusApproved,
    'REJECTED' => _strings.requestStatusRejected,
    'REVOKED' => _strings.requestStatusRevoked,
    'CANCELLED' => _strings.requestStatusCancelled,
    'APPROVAL_PROCESS' => _strings.requestStatusInApproval,
    'SENDBACKED' => _strings.requestStatusSentBack,
    'PULLBACKED' => _strings.requestStatusPulledBack,
    _ => wireValue,
  };
  static RequestLocalizations of(BuildContext context) =>
      Localizations.of<RequestLocalizations>(context, RequestLocalizations) ??
      RequestLocalizations(Localizations.localeOf(context));
  static const delegate = _RequestDelegate();
}

final class _RequestDelegate
    extends LocalizationsDelegate<RequestLocalizations> {
  const _RequestDelegate();
  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);
  @override
  Future<RequestLocalizations> load(Locale locale) =>
      SynchronousFuture(RequestLocalizations(locale));
  @override
  bool shouldReload(_RequestDelegate old) => false;
}
