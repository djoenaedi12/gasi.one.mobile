import 'package:gasione_core_api/gasione_core_api.dart';

import 'attendance_correction_type.dart';

abstract final class AttendanceCorrectionTypeFilter {
  static const selectionKey = 'correctionTypeFilter';

  static Set<String> read(RequestQuery query) {
    final selection = query.filters[selectionKey];
    if (selection is! List) return const {};
    final valid = AttendanceCorrectionType.values
        .map((type) => type.wireValue)
        .toSet();
    return {
      for (final value in selection.whereType<String>())
        if (valid.contains(value)) value,
    };
  }
}
