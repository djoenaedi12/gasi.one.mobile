import 'package:gasione_core_api/gasione_core_api.dart';

abstract final class WorkFromHomeLocationFilter {
  static const selectionKey = 'workingLocationFilterSelection';

  static List<RequestReference> read(RequestQuery query) {
    final selection = query.filters[selectionKey];
    return selection is List<RequestReference> ? selection : const [];
  }
}
