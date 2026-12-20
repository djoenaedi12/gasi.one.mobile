import 'package:gasione_core_api/gasione_core_api.dart';

import '../entities/business_context.dart';
import '../entities/business_license.dart';
import '../entities/business_user.dart';

abstract interface class BusinessContextRepository {
  Future<BusinessUser> currentUser({required String expectedUsername});

  Future<BusinessLicense?> loadLicense({
    required void Function() ensureCurrent,
  });

  Future<String?> findParameter(String name);

  Future<bool> isManager();

  Future<BusinessContext> buildContext(
    BusinessUser user, {
    required CompanyIdentity company,
    required bool refreshCompanyParameters,
    required void Function() ensureCurrent,
  });
}
