import 'package:epeoplecare/model/base_model.dart';

class BenefitEnrollmentHistory extends BaseModel {
  String actionAt;
  String actionBy;
  String snapshot;
  String? remark;

  BenefitEnrollmentHistory(
    id,
    creator,
    creationTime,
    updater,
    updateTime,
    version,
    customValues,
    medias,
    this.actionAt,
    this.actionBy,
    this.snapshot,
    this.remark,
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

  static BenefitEnrollmentHistory? fromJson(dynamic json) {
    if (json == null) return null;

    return BenefitEnrollmentHistory(
      json['id'],
      json['creator'],
      json['creation_time'],
      json['updater'],
      json['update_time'],
      json['version'],
      BaseModel.getCustomValue(json),
      BaseModel.getMedia(json),
      json['action_at'] ?? '',
      json['action_by'] ?? '',
      json['snapshot'] ?? '',
      json['remark'],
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
      "action_at": actionAt,
      "action_by": actionBy,
      "snapshot": snapshot,
      "remark": remark,
    };
  }
}
