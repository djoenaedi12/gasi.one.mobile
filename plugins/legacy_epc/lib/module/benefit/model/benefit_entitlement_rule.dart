class BenefitEntitlementRule {
  int? id;

  BenefitEntitlementRule(this.id);

  static BenefitEntitlementRule? fromJson(dynamic json) {
    if (json == null) return null;
    return BenefitEntitlementRule(json['id']);
  }

  Map<String, dynamic> toJson() {
    return {"id": id};
  }
}
