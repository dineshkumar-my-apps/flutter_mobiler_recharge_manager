class RechargeModel {
  int? id;
  int mobileId;
  double amount;
  String planName;
  int validityDays;
  DateTime rechargeDate;
  DateTime expiryDate;

  RechargeModel({
    this.id,
    required this.mobileId,
    required this.amount,
    required this.planName,
    required this.validityDays,
    required this.rechargeDate,
    required this.expiryDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mobile_id': mobileId,
      'amount': amount,
      'plan_name': planName,
      'validity_days': validityDays,
      'recharge_date': rechargeDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
    };
  }

  factory RechargeModel.fromMap(Map<String, dynamic> map) {
    return RechargeModel(
      id: map['id'],
      mobileId: map['mobile_id'],
      amount: map['amount'],
      planName: map['plan_name'],
      validityDays: map['validity_days'],
      rechargeDate: DateTime.parse(map['recharge_date']),
      expiryDate: DateTime.parse(map['expiry_date']),
    );
  }
}
