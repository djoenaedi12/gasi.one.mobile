import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../domain/repositories/company_repository.dart';
import '../datasources/company_local_data_source.dart';
import '../datasources/company_remote_data_source.dart';

class CompanyRepositoryImpl implements CompanyRepository {
  CompanyRepositoryImpl(this._remote, this._local);

  final CompanyRemoteDataSource _remote;
  final CompanyLocalDataSource _local;
  bool _disposed = false;

  @override
  bool get hasSelectedCompany => _local.readCompany() != null;

  void _ensureActive() {
    if (_disposed) throw const ApiException(ApiExceptionType.cancelled);
  }

  Future<Result<void>> _guard(Future<void> Function() operation) => guardResult(
    operation,
    reportError: (error, stack) => reportUnexpectedError(
      StateError('Company operation failed (${error.runtimeType}).'),
      stack,
    ),
  );

  @override
  Future<Result<void>> selectCompany(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      return const FailureResult(
        ValidationFailure(code: 'COMPANY_CODE_REQUIRED'),
      );
    }
    return _guard(() async {
      _ensureActive();
      final company = await _remote.lookup(normalized);
      _ensureActive();
      final appearance = await _optional(() => _remote.appearance(company));
      final logoName = appearance?['app_logo'];
      final logo = logoName is String && logoName.isNotEmpty
          ? await _optional(() => _remote.logo(company))
          : null;
      _ensureActive();
      await _local.saveSelection(
        company,
        appearance,
        logo,
        ensureActive: _ensureActive,
      );
    });
  }

  Future<T?> _optional<T>(Future<T> Function() load) async {
    try {
      final value = await load();
      _ensureActive();
      return value;
    } on ApiException catch (error) {
      return switch (error.type) {
        ApiExceptionType.network ||
        ApiExceptionType.timeout ||
        ApiExceptionType.badResponse => null,
        ApiExceptionType.cancelled ||
        ApiExceptionType.invalidResponse ||
        ApiExceptionType.unknown => throw error,
      };
    }
  }

  @override
  Future<Result<void>> restoreCompany() => _guard(() async {
    _ensureActive();
    final stored = _local.readCompany();
    if (stored == null) return;
    // COMPAT[INSTALLED-DATA]: preserve URL repair for existing installations.
    final company = stored.baseUrl.contains('ewf-client')
        ? await _remote.lookup(stored.code)
        : stored;
    _ensureActive();
    await _local.repairCompany(company, ensureActive: _ensureActive);
  });

  @override
  Future<Result<void>> clearCompany() => _guard(() async {
    _ensureActive();
    await _local.clearCompany(ensureActive: _ensureActive);
  });

  void dispose() => _disposed = true;
}
