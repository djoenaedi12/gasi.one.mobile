import 'package:epeoplecare/model/base_model.dart';
import 'package:epeoplecare/module/benefit/model/benefit_period_enrollment_status.dart';
import 'package:epeoplecare/module/benefit/model/benefit_period_status.dart';
import 'package:epeoplecare/provider/enum_provider.dart';

class BenefitPeriod extends BaseModel {
  String name;
  String startDate;
  String endDate;
  String enrollmentStartDate;
  String enrollmentEndDate;
  BenefitPeriodStatus? status;
  BenefitPeriodEnrollmentStatus? enrollmentStatus;
  String? cancelReason;
  String? cancelledAt;
  String? cancelledBy;
  bool flexCreditGenerated;
  int enrollmentCount;

  BenefitPeriod(
    id,
    creator,
    creationTime,
    updater,
    updateTime,
    version,
    customValues,
    medias,
    this.name,
    this.startDate,
    this.endDate,
    this.enrollmentStartDate,
    this.enrollmentEndDate,
    this.status,
    this.enrollmentStatus,
    this.cancelReason,
    this.cancelledAt,
    this.cancelledBy,
    this.flexCreditGenerated,
    this.enrollmentCount,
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

  static BenefitPeriod? fromJson(dynamic json) {
    if (json == null) return null;

    return BenefitPeriod(
      json['id'],
      json['creator'],
      json['creation_time'],
      json['updater'],
      json['update_time'],
      json['version'],
      BaseModel.getCustomValue(json),
      BaseModel.getMedia(json),
      json['name'] ?? '',
      json['start_date'] ?? '',
      json['end_date'] ?? '',
      json['enrollment_start_date'] ?? '',
      json['enrollment_end_date'] ?? '',
      EnumProvider.fromString(BenefitPeriodStatus.values, json['status']),
      EnumProvider.fromString(
        BenefitPeriodEnrollmentStatus.values,
        json['enrollment_status'],
      ),
      json['cancel_reason'],
      json['cancelled_at'],
      json['cancelled_by'],
      json['flex_credit_generated'] ?? false,
      json['enrollment_count'] ?? 0,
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
      "name": name,
      "start_date": startDate,
      "end_date": endDate,
      "enrollment_start_date": enrollmentStartDate,
      "enrollment_end_date": enrollmentEndDate,
      "status": EnumProvider.convertToString(status),
      "enrollment_status": EnumProvider.convertToString(enrollmentStatus),
      "cancel_reason": cancelReason,
      "cancelled_at": cancelledAt,
      "cancelled_by": cancelledBy,
      "flex_credit_generated": flexCreditGenerated,
      "enrollment_count": enrollmentCount,
    };
  }
}
