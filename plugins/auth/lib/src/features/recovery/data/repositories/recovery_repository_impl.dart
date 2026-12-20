import 'package:gasione_core_starter/gasione_core_starter.dart';

import '../../../company/data/models/company_data.dart';
import '../../domain/recovery_repository.dart';
import '../../domain/reset_link_context.dart';

final class RecoveryRepositoryImpl implements RecoveryRepository {
  RecoveryRepositoryImpl(this.api, this.company);
  final ApiClient api;
  final CompanyData Function() company;

  @override
  Future<Result<ResetLinkContext>> validateResetLink(String token) =>
      guardResult(() async {
        final selected = company();
        final response = await api.getJson(
          '${selected.baseUrl}/password/reset/${Uri.encodeComponent(token)}',
          authenticated: false,
        );
        _ensureCompany(selected);
        final data = response['data'];
        if (response['success'] != true ||
            data is! Map ||
            data['username'] is! String) {
          throw const ApiException(
            ApiExceptionType.badResponse,
            statusCode: 400,
            code: 'RESET_LINK_INVALID',
          );
        }
        return ResetLinkContext(username: data['username'] as String);
      });

  @override
  Future<Result<void>> resetPassword(
    String token,
    String password,
    String confirmation,
  ) => guardResult(() async {
    if (password.isEmpty || password != confirmation) {
      throw const ApiException(
        ApiExceptionType.badResponse,
        statusCode: 400,
        code: 'PASSWORD_CONFIRMATION',
      );
    }
    final selected = company();
    final response = await api.postJson(
      '${selected.baseUrl}/password/reset/${Uri.encodeComponent(token)}',
      authenticated: false,
      data: {'password': password, 'confirm_password': confirmation},
    );
    _ensureCompany(selected);
    if (response['success'] != true) {
      throw const ApiException(
        ApiExceptionType.badResponse,
        statusCode: 400,
        code: 'RESET_PASSWORD_REJECTED',
      );
    }
  });

  void _ensureCompany(CompanyData selected) {
    final current = company();
    if (current.code != selected.code || current.baseUrl != selected.baseUrl) {
      throw const ApiException(ApiExceptionType.cancelled);
    }
  }
}
