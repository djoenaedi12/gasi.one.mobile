import 'package:gasione_core_api/gasione_core_api.dart';

String attendanceStatusFilterKey(RequestMode mode) =>
    mode == RequestMode.submission ? 'statusFilter' : 'approvalStatusFilter';

Map<String, Object?> attendancePendingFilters(RequestMode mode) => {
  attendanceStatusFilterKey(mode): const ['PENDING'],
};

bool attendanceShowsApprovalHistory(RequestQuery query) {
  final statuses =
      query.filters[attendanceStatusFilterKey(RequestMode.approval)];
  if (query.mode != RequestMode.approval || statuses is! List) return false;
  final selected = statuses.whereType<String>();
  return selected.isNotEmpty && !selected.contains('PENDING');
}
