import 'request_contracts.dart';
import 'workflow_request.dart';

typedef WorkflowApprovalStage = ({
  WorkflowApprovalNode? node,
  WorkflowHistoryEntry? activity,
  bool waiting,
});

/// Executed workflow activities in chronological order, including repeat events.
List<WorkflowHistoryEntry> workflowActualHistory(
  List<WorkflowHistoryEntry> details,
) =>
    details
        .where((detail) => detail.executedAt != null && detail.status != null)
        .toList()
      ..sort(_compareActivity);

List<WorkflowApprovalStage> workflowApprovalStages(
  WorkflowRequest request,
  List<WorkflowApprovalNode> route,
) {
  final activities = workflowActualHistory(request.workflowDetails);
  final latestSubmission = activities
      .where((detail) => detail.status == WorkflowStatus.submitted)
      .lastOrNull;
  final latestByNode = {
    for (final activity in activities) ?activity.nodeId: activity,
  };
  final applicantActivity = _applicantActivity(
    latestByNode[latestSubmission?.nodeId],
    latestSubmission,
  );

  if (route.isEmpty) {
    final recorded = [
      ?applicantActivity,
      for (final activity in latestByNode.values)
        if (activity.status != WorkflowStatus.submitted &&
            activity.nodeId != latestSubmission?.nodeId)
          activity,
    ]..sort(_compareActivity);
    return [
      for (final activity in recorded)
        (node: null, activity: activity, waiting: false),
    ];
  }

  final stages = <WorkflowApprovalStage>[];
  final seenNodes = <int>{};
  final inApproval = request.isPendingApproval && !request.sentBackToApplicant;
  final canHaveUpcoming = switch (request.metadata.status) {
    WorkflowStatus.approved ||
    WorkflowStatus.rejected ||
    WorkflowStatus.cancelled ||
    WorkflowStatus.revoked => false,
    _ => true,
  };
  final hasWaitingNode = route.any(
    (node) => _statusOf(node) == _Status.waiting,
  );
  var addedApplicant = false;
  var addedWaiting = false;

  for (final node in route) {
    if (!seenNodes.add(node.id) || _isBoundary(node)) continue;
    if (node.id == latestSubmission?.nodeId || _isApplicant(node)) {
      final activity = _applicantActivity(
        latestByNode[node.id],
        applicantActivity,
      );
      if (!addedApplicant && activity != null) {
        stages.add((node: node, activity: activity, waiting: false));
      }
      addedApplicant = true;
      continue;
    }

    final status = _statusOf(node);
    final activity = latestByNode[node.id];
    // A pending route node may have activity from an earlier approval cycle.
    final canUseActivity =
        activity != null &&
        (!request.isPendingApproval ||
            (status != _Status.waiting &&
                status != _Status.pending &&
                (latestSubmission == null ||
                    _compareActivity(activity, latestSubmission) >= 0)));
    if (canUseActivity) {
      stages.add((node: node, activity: activity, waiting: false));
    } else if (canHaveUpcoming && status != _Status.done) {
      final waiting =
          inApproval &&
          (status == _Status.waiting || (!hasWaitingNode && !addedWaiting));
      stages.add((node: node, activity: null, waiting: waiting));
      addedWaiting |= waiting;
    }
  }

  if (!addedApplicant && applicantActivity != null) {
    stages.insert(0, (node: null, activity: applicantActivity, waiting: false));
  }
  return stages;
}

WorkflowHistoryEntry? _applicantActivity(
  WorkflowHistoryEntry? latest,
  WorkflowHistoryEntry? submission,
) => switch (latest?.status) {
  WorkflowStatus.cancelled || WorkflowStatus.rejected || WorkflowStatus.revoked
      when submission == null || _compareActivity(latest!, submission) >= 0 =>
    latest,
  _ => submission,
};

int _compareActivity(WorkflowHistoryEntry first, WorkflowHistoryEntry second) {
  final timeOrder = first.executedAt!.compareTo(second.executedAt!);
  return timeOrder == 0 ? first.id.compareTo(second.id) : timeOrder;
}

enum _Status { waiting, pending, done, unspecified }

_Status _statusOf(WorkflowApprovalNode node) =>
    switch (_normalize(node.status)) {
      'WAITING' ||
      'WAITINGAPPROVAL' ||
      'PENDINGAPPROVAL' ||
      'APPROVALPROCESS' ||
      'INPROGRESS' ||
      'ACTIVE' => _Status.waiting,
      'PENDING' || 'UPCOMING' || 'NOTSTARTED' => _Status.pending,
      'DONE' ||
      'COMPLETE' ||
      'COMPLETED' ||
      'PASSED' ||
      'EXECUTED' ||
      'SUBMITTED' ||
      'APPROVED' => _Status.done,
      _ => _Status.unspecified,
    };

bool _isBoundary(WorkflowApprovalNode node) =>
    const {'START', 'END'}.contains(_normalize(node.name)) ||
    const {'START', 'END'}.contains(_normalize(node.ownerType));

bool _isApplicant(WorkflowApprovalNode node) =>
    _normalize(node.name) == 'APPLICANT' ||
    _normalize(node.ownerType) == 'APPLICANT';

String _normalize(String? value) =>
    (value ?? '').toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
