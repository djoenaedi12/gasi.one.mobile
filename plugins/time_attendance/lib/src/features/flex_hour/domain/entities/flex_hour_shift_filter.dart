import 'package:gasione_core_api/gasione_core_api.dart';

abstract final class FlexHourShiftFilter {
  static const selectionKey = 'shiftFilterSelection';

  static List<RequestReference> read(RequestQuery query) {
    final selection = query.filters[selectionKey];
    return selection is List<RequestReference> ? selection : const [];
  }
}
