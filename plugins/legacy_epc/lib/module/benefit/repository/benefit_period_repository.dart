import 'package:epeoplecare/module/benefit/model/benefit_period.dart';
import 'package:epeoplecare/repository/base_repository.dart';

class BenefitPeriodRepository extends BaseRepository<BenefitPeriod> {
  BenefitPeriodRepository(
    String url,
    String accessToken,
    String refreshToken,
    String language,
  ) : super(url, accessToken, refreshToken, language) {
    setUrl("/api/v1/benefit/periods");
  }

  @override
  BenefitPeriod? fromJson(Map<String, dynamic>? json) {
    return BenefitPeriod.fromJson(json);
  }

  @override
  Map<String, dynamic> toJson(BenefitPeriod entity) {
    return entity.toJson();
  }
}
