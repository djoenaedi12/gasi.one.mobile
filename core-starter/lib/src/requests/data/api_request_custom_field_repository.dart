import 'package:gasione_core_api/gasione_core_api.dart';

import 'request_api.dart';

final class ApiRequestCustomFieldRepository implements CustomFieldRepository {
  ApiRequestCustomFieldRepository(this.api);
  final RequestApi api;
  @override
  Future<Result<List<CustomFieldDefinition>>> fields(
    String entityType,
  ) => requestResult(() async {
    // Fetch bounded pages rather than relying on the legacy unbounded size=-1.
    final fields = <CustomFieldDefinition>[];
    var page = 0;
    while (true) {
      final result = requestPage(
        await api.get(
          '/api/v1/customfield',
          query: {
            'type': entityType,
            'sort': 'position,ASC',
            'page': page,
            'size': 100,
          },
        ),
        (row) => CustomFieldDefinition(
          id: requestInt(row, 'id'),
          name: requestString(row, 'name'),
          type: requestString(row, 'custom_field_type'),
          required: row['required'] == true,
          editable: row['editable'] == true,
          defaultValue: row['default_value'] as String?,
          minLength: row['min_length'] as int?,
          maxLength: row['max_length'] as int?,
          options: [
            for (final option in requestObjects(
              row['custom_field_enumerations'] ?? [],
            ))
              CustomFieldOption(
                requestInt(option, 'enumeration').toString(),
                requestString(option, 'name'),
              ),
            if (row['possible_values'] is String)
              for (final value
                  in (row['possible_values'] as String)
                      .split(RegExp(r'\r?\n'))
                      .where((s) => s.isNotEmpty))
                CustomFieldOption(value, value),
          ],
        ),
      );
      fields.addAll(result.content);
      if (!result.hasNext) return fields;
      if (result.content.isEmpty || result.page != page) {
        throw const FormatException('Invalid field pagination.');
      }
      page++;
    }
  });
}
