import 'dart:convert';

import 'package:gasione_core_starter/gasione_core_starter.dart';

/// Transport/storage mapping stays inside auth, not in the page or core CRUD.
final class CompanyData {
  CompanyData._(this.values);

  factory CompanyData.fromJson(Map<String, dynamic> json) {
    final values = <String, Object>{};
    for (final key in ['id', 'version']) {
      final value = json[key];
      if (value != null && value is! int) _invalid();
      values[key] = value as int? ?? 0;
    }
    for (final key in [
      'creator',
      'creation_time',
      'updater',
      'update_time',
      'code',
      'name',
      'url',
      'image',
      'client_id',
      'client_secret',
    ]) {
      final value = json[key];
      if (value != null && value is! String) _invalid();
      values[key] = value as String? ?? '';
    }
    for (final key in ['url', 'client_id', 'client_secret']) {
      values[key] = decodeValue(values[key]! as String);
    }
    for (final key in ['code', 'name', 'url', 'client_id', 'client_secret']) {
      if ((values[key]! as String).trim().isEmpty) _invalid();
    }
    final uri = Uri.tryParse(values['url']! as String);
    if (uri == null ||
        !['https', 'http'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      _invalid();
    }
    values['url'] = uri.toString().replaceAll(RegExp(r'/+$'), '');
    return CompanyData._(Map.unmodifiable(values));
  }

  final Map<String, Object> values;
  String get code => values['code']! as String;
  String get baseUrl => values['url']! as String;
  String get name => values['name']! as String;
  String get clientId => values['client_id']! as String;
  String get clientSecret => values['client_secret']! as String;

  // COMPAT[INSTALLED-DATA]: directory values may use reversed base64. Preserve
  // already-decoded values; remove only when supported server payloads allow it.
  static String decodeValue(String value) {
    try {
      return utf8.decode(base64.decode(value.split('').reversed.join()));
    } on FormatException {
      return value;
    }
  }

  static Never _invalid() =>
      throw const ApiException(ApiExceptionType.invalidResponse);
}
