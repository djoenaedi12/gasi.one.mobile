import 'package:epeoplecare/model/base_model.dart';
import 'package:epeoplecare/module/benefit/model/benefit_plan_coverage_unit.dart';
import 'package:epeoplecare/provider/enum_provider.dart';

class BenefitPlan extends BaseModel {
  String code;
  String name;
  String? description;
  int sequence;
  BenefitPlanCoverageUnit? coverageUnit;

  BenefitPlan(
    id,
    creator,
    creationTime,
    updater,
    updateTime,
    version,
    customValues,
    medias,
    this.code,
    this.name,
    this.description,
    this.sequence,
    this.coverageUnit,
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

  static BenefitPlan? fromJson(dynamic json) {
    if (json == null) return null;

    return BenefitPlan(
      json['id'],
      json['creator'],
      json['creation_time'],
      json['updater'],
      json['update_time'],
      json['version'],
      BaseModel.getCustomValue(json),
      BaseModel.getMedia(json),
      json['code'] ?? '',
      json['name'] ?? '',
      json['description'],
      json['sequence'] ?? 0,
      EnumProvider.fromString(
        BenefitPlanCoverageUnit.values,
        json['coverage_unit'],
      ),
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
      "code": code,
      "name": name,
      "description": description,
      "sequence": sequence,
      "coverage_unit": EnumProvider.convertToString(coverageUnit),
    };
  }
}
