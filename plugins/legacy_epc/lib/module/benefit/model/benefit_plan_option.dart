import 'package:epeoplecare/model/base_model.dart';
import 'package:epeoplecare/module/benefit/model/benefit_plan.dart';

class BenefitPlanOption extends BaseModel {
  BenefitPlan? plan;
  String code;
  String name;
  String? description;
  int sequence;
  bool defaultOption;
  bool referenceOption;

  BenefitPlanOption(
    id,
    creator,
    creationTime,
    updater,
    updateTime,
    version,
    customValues,
    medias,
    this.plan,
    this.code,
    this.name,
    this.description,
    this.sequence,
    this.defaultOption,
    this.referenceOption,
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

  static BenefitPlanOption? fromJson(dynamic json) {
    if (json == null) return null;

    return BenefitPlanOption(
      json['id'],
      json['creator'],
      json['creation_time'],
      json['updater'],
      json['update_time'],
      json['version'],
      BaseModel.getCustomValue(json),
      BaseModel.getMedia(json),
      BenefitPlan.fromJson(json['plan']),
      json['code'] ?? '',
      json['name'] ?? '',
      json['description'],
      json['sequence'] ?? 0,
      json['default_option'] ?? false,
      json['reference_option'] ?? false,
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
      "plan": plan,
      "code": code,
      "name": name,
      "description": description,
      "sequence": sequence,
      "default_option": defaultOption,
      "reference_option": referenceOption,
    };
  }
}
