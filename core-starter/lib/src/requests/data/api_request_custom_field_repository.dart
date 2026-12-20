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
        requestCustomField,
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
