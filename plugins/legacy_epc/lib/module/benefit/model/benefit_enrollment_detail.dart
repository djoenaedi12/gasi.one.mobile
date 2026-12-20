import 'package:epeoplecare/model/base_model.dart';
import 'package:epeoplecare/module/benefit/model/benefit_entitlement_rule.dart';
import 'package:epeoplecare/module/benefit/model/benefit_plan_coverage_unit.dart';
import 'package:epeoplecare/module/benefit/model/benefit_plan_option.dart';
import 'package:epeoplecare/provider/enum_provider.dart';

class BenefitEnrollmentDetail extends BaseModel {
  BenefitPlanOption? option;
  BenefitEntitlementRule? entitlementRule;
  BenefitEntitlementRule? entitlementReferenceRule;
  double? credit;
  double? coverage;
  BenefitPlanCoverageUnit? coverageUnit;
  String? currencyCode;

  BenefitEnrollmentDetail(
    id,
    creator,
    creationTime,
    updater,
    updateTime,
    version,
    customValues,
    medias,
    this.option,
    this.entitlementRule,
    this.entitlementReferenceRule,
    this.credit,
    this.coverage,
    this.coverageUnit,
    this.currencyCode,
  ) : super(
        id,
        creator,
        creationTime,
        updater,
        updateTime,
        version,
        customValues,
        medias,
      );

  static BenefitEnrollmentDetail? fromJson(dynamic json) {
    if (json == null) return null;

    return BenefitEnrollmentDetail(
      json['id'],
      json['creator'],
      json['creation_time'],
      json['updater'],
      json['update_time'],
      json['version'],
      BaseModel.getCustomValue(json),
      BaseModel.getMedia(json),
      BenefitPlanOption.fromJson(json['option']),
      BenefitEntitlementRule.fromJson(json['entitlement_rule']),
      BenefitEntitlementRule.fromJson(json['entitlement_reference_rule']),
      (json['credit'] as num?)?.toDouble(),
      (json['coverage'] as num?)?.toDouble(),
      EnumProvider.fromString(
        BenefitPlanCoverageUnit.values,
        json['coverage_unit'],
      ),
      json['currency_code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "creator": creator,
      "creation_time": creationTime,
      "updater": updater,
      "update_time": updateTime,
      "version": version,
      "custom_values": customValues,
      "medias": medias,
      "option": option,
      "entitlement_rule": entitlementRule,
      "entitlement_reference_rule": entitlementReferenceRule,
      "credit": credit,
      "coverage": coverage,
      "coverage_unit": EnumProvider.convertToString(coverageUnit),
      "currency_code": currencyCode,
    };
  }
}
