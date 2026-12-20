import 'package:flutter/foundation.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../domain/entities/business_context.dart';
import '../../domain/entities/business_license.dart';
import '../../domain/entities/business_user.dart';
import '../../domain/repositories/business_context_repository.dart';
import '../datasources/business_context_remote_data_source.dart';
import '../models/business_context_mapper.dart';
import '../storage/installed_business_context_storage.dart';

final class BusinessContextRepositoryImpl implements BusinessContextRepository {
  BusinessContextRepositoryImpl(this._remote, this._storage);

  final BusinessContextRemoteDataSource _remote;
  final InstalledBusinessContextStorage _storage;

  @override
  Future<BusinessUser> currentUser({required String expectedUsername}) async {
    try {
      final user = BusinessContextMapper.user(await _remote.currentUser());
      if (user.username != expectedUsername) {
        throw const ApiException(
          ApiExceptionType.invalidResponse,
          message: 'Current user does not match the active session.',
        );
      }
      return user;
    } on FormatException {
      throw const ApiException(ApiExceptionType.invalidResponse);
    }
  }

  @override
  Future<BusinessLicense?> loadLicense({
    required void Function() ensureCurrent,
  }) async {
    final installed = _storage.readLicense();
    if (installed != null) {
      if (kDebugMode) debugPrint('[license] storage=hit');
      return installed;
    }

    if (kDebugMode) debugPrint('[license] storage=miss GET /api/v1/license');
    final Map<String, dynamic>? remote;
    try {
      remote = await _remote.license();
    } on ApiException catch (error) {
      if (kDebugMode) {
        final status = error.statusCode;
        final cause = error.transportError?.cause;
        debugPrint(
          '[license] response=failed type=${error.type.name}'
          '${status == null ? '' : ' http=$status'}'
          '${cause == null ? '' : ' cause=$cause'}',
        );
      }
      rethrow;
    }
    if (remote == null) {
      if (kDebugMode) debugPrint('[license] response=empty');
      return null;
    }
    final BusinessLicense license;
    try {
      license = BusinessContextMapper.license(remote);
    } on FormatException {
      if (kDebugMode) debugPrint('[license] response=invalid');
      throw const ApiException(ApiExceptionType.invalidResponse);
    }

    try {
      await _storage.saveLicense(license, ensureCurrent: ensureCurrent);
      if (kDebugMode) {
        debugPrint('[license] response=loaded persistence=storage');
      }
    } catch (error) {
      ensureCurrent();
      if (kDebugMode) {
        debugPrint(
          '[license] response=loaded persistence=failed cause=${error.runtimeType}',
        );
      }
    }
    return license;
  }

  @override
  Future<String?> findParameter(String name) => _remote.parameter(name);

  Future<String> _companyParameter(
    CompanyIdentity company,
    String name, {
    required String defaultValue,
    required bool refresh,
    required void Function() ensureCurrent,
  }) async {
    final cached = _storage.readCompanyParameter(company, name);
    if (!refresh && cached != null) return cached;

    final String value;
    try {
      final remote = await findParameter(name);
      value = remote != null && remote.trim().isNotEmpty
          ? remote
          : defaultValue;
    } on ApiException catch (error) {
      if (error.type == ApiExceptionType.cancelled) rethrow;
      ensureCurrent();
      if (kDebugMode) {
        debugPrint(
          '[business_context] parameter=$name using_${cached == null ? 'default' : 'cache'}',
        );
      }
      return cached ?? defaultValue;
    }

    try {
      await _storage.saveCompanyParameter(
        company,
        name,
        value,
        ensureCurrent: ensureCurrent,
      );
    } catch (_) {
      ensureCurrent();
      if (kDebugMode) {
        debugPrint('[business_context] parameter=$name persistence=failed');
      }
    }
    return value;
  }

  @override
  Future<bool> isManager() => _remote.isManager();

  Future<bool> _loadManagerStatus(void Function() ensureCurrent) async {
    try {
      return await isManager();
    } on ApiException catch (error) {
      if (error.type == ApiExceptionType.cancelled) rethrow;
      ensureCurrent();
      if (kDebugMode) debugPrint('[business_context] isManager using_default');
      return false;
    }
  }

  @override
  Future<BusinessContext> buildContext(
    BusinessUser user, {
    required CompanyIdentity company,
    required bool refreshCompanyParameters,
    required void Function() ensureCurrent,
  }) async {
    final values = await Future.wait<Object?>([
      loadLicense(ensureCurrent: ensureCurrent),
      _companyParameter(
        company,
        'TIMEZONE',
        defaultValue: '+07:00',
        refresh: refreshCompanyParameters,
        ensureCurrent: ensureCurrent,
      ),
      _companyParameter(
        company,
        'SHOW_DISABLED_MENU',
        defaultValue: '1',
        refresh: refreshCompanyParameters,
        ensureCurrent: ensureCurrent,
      ),
      _companyParameter(
        company,
        'SWITCH_ACCOUNT',
        defaultValue: '0',
        refresh: refreshCompanyParameters,
        ensureCurrent: ensureCurrent,
      ),
      _loadManagerStatus(ensureCurrent),
    ]);
    return BusinessContext(
      user: user,
      license: values[0] as BusinessLicense?,
      serverTimezone: values[1] as String,
      showDisabledMenu: values[2] != '0',
      switchAccountEnabled: values[3] == '1',
      isManager: values[4] as bool,
    );
  }
}
