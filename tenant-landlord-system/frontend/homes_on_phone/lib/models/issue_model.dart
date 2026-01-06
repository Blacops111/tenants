class IssueModel {
  final String id;
  final String propertyId;
  final String unitId;
  final String tenantId;
  final String title;
  final String description;
  final String status; // 'Open', 'In Progress', 'Resolved', 'Closed'
  final String priority; // 'Low', 'Medium', 'High', 'Urgent'
  final List<String> images; // URLs to uploaded images
  final DateTime createdAt;
  final DateTime updatedAt;

  IssueModel({
    required this.id,
    required this.propertyId,
    required this.unitId,
    required this.tenantId,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.images,
    required this.createdAt,
    required this.updatedAt,
  });

  factory IssueModel.fromJson(Map<String, dynamic> json) {
    return IssueModel(
      id: json['_id'] ?? json['id'],
      propertyId: json['propertyId'],
      unitId: json['unitId'],
      tenantId: json['tenantId'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      priority: json['priority'],
      images: List<String>.from(json['images'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'propertyId': propertyId,
      'unitId': unitId,
      'tenantId': tenantId,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'images': images,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
