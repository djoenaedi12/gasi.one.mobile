import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/business_license.dart';
import '../models/business_context_mapper.dart';

final class InstalledBusinessContextStorage {
  InstalledBusinessContextStorage(this._preferences);

  final SharedPreferences _preferences;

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
          // SharedPreferences updates its in-memory cache before the write.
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
