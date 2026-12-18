import 'package:gasione_core_api/gasione_core_api.dart';

abstract interface class CompanyRepository {
  bool get hasSelectedCompany;

  Future<Result<void>> selectCompany(String code);
  Future<Result<void>> restoreCompany();
  Future<Result<void>> clearCompany();
}
