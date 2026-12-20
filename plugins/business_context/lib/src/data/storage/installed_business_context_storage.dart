import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../domain/entities/business_license.dart';
import '../models/business_context_mapper.dart';

final class InstalledBusinessContextStorage {
  InstalledBusinessContextStorage(this._preferences);

  final SecurePreferences _preferences;

  String? readCompanyParameter(CompanyIdentity company, String name) {
    final value = _preferences.get(_companyParameterKey(company, name));
    return value is String && value.trim().isNotEmpty ? value : null;
  }

  Future<void> saveCompanyParameter(
    CompanyIdentity company,
    String name,
    String value, {
    required void Function() ensureCurrent,
  }) async {
    ensureCurrent();
    if (!await _preferences.setString(
      _companyParameterKey(company, name),
      value,
    )) {
      throw StateError('Could not persist company parameter.');
    }
  }

  String _companyParameterKey(CompanyIdentity company, String name) {
    final code = Uri.encodeComponent(company.code);
    final url = Uri.encodeComponent(
      company.baseUrl.replaceAll(RegExp(r'/+$'), ''),
    );
    return 'business_context.parameter:$code:$url:$name';
  }

  /// COMPAT[INSTALLED-DATA]: retain the license keys used by installed EPC
  /// versions and account switching until an explicit data migration exists.
  BusinessLicense? readLicense() {
    if (!_preferences.containsKey('license')) return null;
    return BusinessContextMapper.license({
      'license': _preferences.getString('license') ?? '',
      'expiry_date': _preferences.getString('expiry_date') ?? '',
      'modules': (_preferences.getString('modules') ?? '')
          .split(';')
          .where((item) => item.isNotEmpty)
          .toList(growable: false),
      'company_code': _preferences.getString('company_code') ?? '',
      'host_name': _preferences.getString('host_name') ?? '',
    });
  }

  Future<void> saveLicense(
    BusinessLicense license, {
    required void Function() ensureCurrent,
  }) async {
    final values = {
      'expiry_date': license.expiryDate,
      'modules': license.modules.map((module) => '$module;').join(),
      'company_code': license.companyCode,
      'host_name': license.hostName,
      // Readers treat the license key as the marker for a complete cache.
      'license': license.value,
    };
    for (final entry in values.entries) {
      ensureCurrent();
      try {
        if (!await _preferences.setString(entry.key, entry.value)) {
          throw StateError('Could not persist the business license.');
        }
      } catch (_) {
        if (entry.key == 'license') {
          // A failed license commit must leave the cache incomplete.
          ensureCurrent();
          await _preferences.remove('license');
        }
        rethrow;
      }
    }
  }

  Future<void> savePushToken(String token) async {
    if (!await _preferences.setString('fcmToken', token)) {
      throw StateError('Could not persist the push token.');
    }
  }
}
