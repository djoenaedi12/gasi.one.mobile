import 'package:gasione_core_api/gasione_core_api.dart';

abstract final class AttendanceEmployeeFilter {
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
