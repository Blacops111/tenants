class BuildingUnitModel {
  final String id;
  final String buildingId;
  final String unitNumber;
  final double price;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  BuildingUnitModel({
    required this.id,
    required this.buildingId,
    required this.unitNumber,
    required this.price,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BuildingUnitModel.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.parse(rawPrice.toString());
    return BuildingUnitModel(
      id: json['_id'] ?? json['id'].toString(),
      buildingId: json['buildingId'].toString(),
      unitNumber: json['unitNumber'],
      price: parsedPrice,
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'buildingId': buildingId,
      'unitNumber': unitNumber,
      'price': price,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
