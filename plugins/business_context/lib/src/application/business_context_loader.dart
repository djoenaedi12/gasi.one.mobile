import 'package:gasione_core_api/gasione_core_api.dart';

import '../domain/entities/business_context.dart';
import '../domain/repositories/business_context_repository.dart';
import '../domain/services/device_policy_service.dart';

final class BusinessContextLoader {
  BusinessContextLoader(this._repository, this._devicePolicy);

  final BusinessContextRepository _repository;
  final DevicePolicyService _devicePolicy;

  Future<BusinessContext> load({
    required String username,
    required bool validateDevice,
    required CompanyIdentity company,
    required bool refreshCompanyParameters,
    required void Function() ensureCurrent,
  }) async {
    final user = await _repository.currentUser(expectedUsername: username);
    ensureCurrent();
    await _devicePolicy.validateAndBind(user, enforcePolicy: validateDevice);
    ensureCurrent();
    return _repository.buildContext(
      user,
      company: company,
      refreshCompanyParameters: refreshCompanyParameters,
      ensureCurrent: ensureCurrent,
    );
  }
}
