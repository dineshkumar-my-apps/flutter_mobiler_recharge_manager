class MobileNumberModel {
  int? id;
  String name;
  String number;
  String operator;
  bool isFamily;
  String relationship;

  MobileNumberModel({
    this.id,
    required this.name,
    required this.number,
    required this.operator,
    required this.isFamily,
    required this.relationship,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'number': number,
      'operator': operator,
      'is_family': isFamily ? 1 : 0,
      'relationship': relationship,
    };
  }

  factory MobileNumberModel.fromMap(Map<String, dynamic> map) {
    return MobileNumberModel(
      id: map['id'],
      name: map['name'],
      number: map['number'],
      operator: map['operator'],
      isFamily: map['is_family'] == 1,
      relationship: map['relationship'],
    );
  }
}
