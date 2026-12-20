import 'package:epeoplecare/model/base_model.dart';
import 'package:epeoplecare/model/employee/employee.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_detail.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_history.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_source.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_status.dart';
import 'package:epeoplecare/module/benefit/model/benefit_period.dart';
import 'package:epeoplecare/provider/enum_provider.dart';

class BenefitEnrollment extends BaseModel {
  BenefitPeriod? period;
  Employee? employee;
  String? enrollmentNo;
  BenefitEnrollmentSource? source;
  String? confirmedAt;
  BenefitEnrollmentStatus? enrollmentStatus;
  List<BenefitEnrollmentDetail> details = [];
  List<BenefitEnrollmentHistory> histories = [];
  String? remark;
  double totalCredit;
  bool editable;
  bool flexCreditGenerated;

  BenefitEnrollment(
    id,
    creator,
    creationTime,
    updater,
    updateTime,
    version,
    customValues,
    medias,
    this.period,
    this.employee,
    this.enrollmentNo,
    this.source,
    this.confirmedAt,
    this.enrollmentStatus,
    this.details,
    this.histories,
    this.remark,
    this.totalCredit,
    this.editable,
    this.flexCreditGenerated,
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

  static BenefitEnrollment? fromJson(dynamic json) {
    if (json == null) return null;

    List<BenefitEnrollmentDetail> details = [];
    if (json['details'] != null) {
      for (var item in json['details']) {
        BenefitEnrollmentDetail? detail = BenefitEnrollmentDetail.fromJson(
          item,
        );
        if (detail != null) details.add(detail);
      }
    }

    List<BenefitEnrollmentHistory> histories = [];
    if (json['histories'] != null) {
      for (var item in json['histories']) {
        BenefitEnrollmentHistory? history = BenefitEnrollmentHistory.fromJson(
          item,
        );
        if (history != null) histories.add(history);
      }
    }

    return BenefitEnrollment(
      json['id'],
      json['creator'],
      json['creation_time'],
      json['updater'],
      json['update_time'],
      json['version'],
      BaseModel.getCustomValue(json),
      BaseModel.getMedia(json),
      BenefitPeriod.fromJson(json['period']),
      Employee.fromJson(json['employee']),
      json['enrollment_no'],
      EnumProvider.fromString(BenefitEnrollmentSource.values, json['source']),
      json['confirmed_at'],
      EnumProvider.fromString(
        BenefitEnrollmentStatus.values,
        json['enrollment_status'],
      ),
      details,
      histories,
      json['remark'],
      (json['total_credit'] as num?)?.toDouble() ?? 0,
      json['editable'] ?? false,
      json['flex_credit_generated'] ?? false,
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
      "period": period,
      "employee": employee,
      "enrollment_no": enrollmentNo,
      "source": EnumProvider.convertToString(source),
      "confirmed_at": confirmedAt,
      "enrollment_status": EnumProvider.convertToString(enrollmentStatus),
      "details": details,
      "histories": histories,
      "remark": remark,
      "total_credit": totalCredit,
      "editable": editable,
      "flex_credit_generated": flexCreditGenerated,
    };
  }
}
