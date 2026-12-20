import 'dart:collection';
import 'dart:convert';

import 'package:epeoplecare/module/benefit/model/benefit_enrollment.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_plan_options.dart';
import 'package:epeoplecare/repository/base_repository.dart';

class BenefitEnrollmentRepository extends BaseRepository<BenefitEnrollment> {
  BenefitEnrollmentRepository(
    String url,
    String accessToken,
    String refreshToken,
    String language,
  ) : super(url, accessToken, refreshToken, language) {
    setUrl("/api/v1/benefit/enrollments");
  }

  Future<List<BenefitEnrollmentPlanOptions>> getEnrollmentOptions(
    int periodId,
    int employeeId,
  ) async {
    List<BenefitEnrollmentPlanOptions> result = [];
    Map<String, dynamic> parameters = HashMap();
    parameters['periodId'] = periodId;
    parameters['employeeId'] = employeeId;

    var response = await getApiProvider().get(
      url:
          "${getBaseUrl()}${getUrl()}/options${buildParameter(parameters, true)}",
      headers: generateHeader(),
    );

    if (response.statusCode == 200) {
      var json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        for (var item in json['data']) {
          BenefitEnrollmentPlanOptions? option =
              BenefitEnrollmentPlanOptions.fromJson(item);
          if (option != null) result.add(option);
        }
      }
    }

    return result;
  }

  @override
  BenefitEnrollment? fromJson(Map<String, dynamic>? json) {
    return BenefitEnrollment.fromJson(json);
  }

  @override
  Map<String, dynamic> toJson(BenefitEnrollment entity) {
    return entity.toJson();
  }
}
