import 'package:epeoplecare/module/benefit/model/benefit_plan_coverage_unit.dart';
import 'package:epeoplecare/provider/enum_provider.dart';

class BenefitEnrollmentPlanOptions {
  int? planId;
  int? selectedOptionId;
  String code;
  String name;
  String? description;
  int sequence;
  BenefitEnrollmentOptionChoice? referenceOption;
  List<BenefitEnrollmentOptionChoice> options = [];

  BenefitEnrollmentPlanOptions(
    this.planId,
    this.selectedOptionId,
    this.code,
    this.name,
    this.description,
    this.sequence,
    this.referenceOption,
    this.options,
  );

  static BenefitEnrollmentPlanOptions? fromJson(dynamic json) {
    if (json == null) return null;

    List<BenefitEnrollmentOptionChoice> options = [];
    if (json['options'] != null) {
      for (var item in json['options']) {
        BenefitEnrollmentOptionChoice? option =
            BenefitEnrollmentOptionChoice.fromJson(item);
        if (option != null) options.add(option);
      }
    }

    return BenefitEnrollmentPlanOptions(
      json['plan_id'],
      json['selected_option_id'],
      json['code'] ?? '',
      json['name'] ?? '',
      json['description'],
      json['sequence'] ?? 0,
      BenefitEnrollmentOptionChoice.fromJson(json['reference_option']),
      options,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "plan_id": planId,
      "selected_option_id": selectedOptionId,
      "code": code,
      "name": name,
      "description": description,
      "sequence": sequence,
      "reference_option": referenceOption,
      "options": options,
    };
  }
}

class BenefitEnrollmentOptionChoice {
  int? optionId;
  int? ruleId;
  String code;
  String name;
  String? description;
  String? currencyCode;
  int sequence;
  bool defaultOption;
  double? amount;
  double? coverage;
  double? credit;
  BenefitPlanCoverageUnit? coverageUnit;

  BenefitEnrollmentOptionChoice(
    this.optionId,
    this.ruleId,
    this.code,
    this.name,
    this.description,
    this.currencyCode,
    this.sequence,
    this.defaultOption,
    this.amount,
    this.coverage,
    this.credit,
    this.coverageUnit,
  );

  static BenefitEnrollmentOptionChoice? fromJson(dynamic json) {
    if (json == null) return null;

    return BenefitEnrollmentOptionChoice(
      json['option_id'],
      json['rule_id'],
      json['code'] ?? '',
      json['name'] ?? '',
      json['description'],
      json['currency_code'],
      json['sequence'] ?? 0,
      json['default_option'] ?? false,
      (json['amount'] as num?)?.toDouble(),
      (json['coverage'] as num?)?.toDouble(),
      (json['credit'] as num?)?.toDouble(),
      EnumProvider.fromString(
        BenefitPlanCoverageUnit.values,
        json['coverage_unit'],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "option_id": optionId,
      "rule_id": ruleId,
      "code": code,
      "name": name,
      "description": description,
      "currency_code": currencyCode,
      "sequence": sequence,
      "default_option": defaultOption,
      "amount": amount,
      "coverage": coverage,
      "credit": credit,
      "coverage_unit": EnumProvider.convertToString(coverageUnit),
    };
  }
}
