class TenancyModel {
  final String id;
  final String unitId;
  final String tenantId;
  final String propertyId;
  final DateTime startDate;
  final DateTime? endDate;
  final double rentAmount;
  final String status; // 'Active' or 'Inactive'
  final DateTime createdAt;
  final DateTime updatedAt;

  TenancyModel({
    required this.id,
    required this.unitId,
    required this.tenantId,
    required this.propertyId,
    required this.startDate,
    this.endDate,
    required this.rentAmount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TenancyModel.fromJson(Map<String, dynamic> json) {
    return TenancyModel(
      id: json['_id'] ?? json['id'],
      unitId: json['unitId'],
      tenantId: json['tenantId'],
      propertyId: json['propertyId'],
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      rentAmount: json['rentAmount'].toDouble(),
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'unitId': unitId,
      'tenantId': tenantId,
      'propertyId': propertyId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'rentAmount': rentAmount,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
