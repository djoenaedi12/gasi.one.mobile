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
  Future<BusinessUser> findUser(String username) async {
    try {
      return BusinessContextMapper.user(await _remote.findUser(username));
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

  Future<String?> _findOptionalParameter(String name) async {
    try {
      return await findParameter(name);
    } on ApiException catch (error) {
      if (error.type == ApiExceptionType.cancelled || error.statusCode == 401) {
        rethrow;
      }
      if (kDebugMode) {
        debugPrint('[business_context] parameter=$name using_default');
      }
      return null;
    }
  }

  @override
  Future<bool> isManager() => _remote.isManager();

  @override
  Future<BusinessContext> buildContext(
    BusinessUser user, {
    required void Function() ensureCurrent,
  }) async {
    final values = await Future.wait<Object?>([
      loadLicense(ensureCurrent: ensureCurrent),
      _findOptionalParameter('TIMEZONE'),
      _findOptionalParameter('SHOW_DISABLED_MENU'),
      _findOptionalParameter('SWITCH_ACCOUNT'),
      isManager(),
    ]);
    return BusinessContext(
      user: user,
      license: values[0] as BusinessLicense?,
      serverTimezone: values[1] as String? ?? '+07:00',
      showDisabledMenu: values[2] == null || values[2] != '0',
      switchAccountEnabled: values[3] == '1',
      isManager: values[4] as bool,
    );
  }
}
