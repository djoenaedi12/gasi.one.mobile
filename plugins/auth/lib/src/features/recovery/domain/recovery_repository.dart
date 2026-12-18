import 'package:gasione_core_api/gasione_core_api.dart';

import 'reset_link_context.dart';

abstract interface class RecoveryRepository {
  Future<Result<ResetLinkContext>> validateResetLink(String token);
  Future<Result<void>> resetPassword(
    String token,
    String password,
    String confirmation,
  );
}
