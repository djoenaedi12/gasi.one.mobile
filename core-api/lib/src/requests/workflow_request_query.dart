import 'reference_contracts.dart';
import 'request_contracts.dart';

String requestStatusFilterKey(RequestMode mode) =>
    mode == RequestMode.submission ? 'statusFilter' : 'approvalStatusFilter';

Map<String, Object?> requestPendingFilters(RequestMode mode) => {
  requestStatusFilterKey(mode): const ['PENDING'],
};

bool requestShowsApprovalHistory(RequestQuery query) {
  final statuses = query.filters[requestStatusFilterKey(RequestMode.approval)];
  if (query.mode != RequestMode.approval || statuses is! List) return false;
  final selected = statuses.whereType<String>();
  return selected.isNotEmpty && !selected.contains('PENDING');
}

abstract final class RequestEmployeeFilter {
  static const selectionKey = 'employeeFilterSelection';
  static const _previousIdKey = 'employeeFilterId';
  static const _previousLabelKey = 'employeeFilterLabel';
  static const keys = {selectionKey, _previousIdKey, _previousLabelKey};

  static List<RequestReference> read(RequestQuery query) {
    final filters = query.filters;
    final selection = filters[selectionKey];
    if (query.mode == RequestMode.approval &&
        selection is List<RequestReference>) {
      return selection;
    }

    final id = filters[_previousIdKey];
    if (id is! num) return const [];
    return [
      RequestReference(
        id: id.toInt(),
        label: filters[_previousLabelKey] as String? ?? '',
      ),
    ];
  }
}
