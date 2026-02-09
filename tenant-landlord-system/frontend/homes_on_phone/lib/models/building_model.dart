class BuildingModel {
  final String id;
  final String name;
  final String location;
  final String type;
  final String? caretakerPhone;
  final DateTime createdAt;
  final DateTime updatedAt;

  BuildingModel({
    required this.id,
    required this.name,
    required this.location,
    required this.type,
    this.caretakerPhone,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BuildingModel.fromJson(Map<String, dynamic> json) {
    return BuildingModel(
      id: json['_id'] ?? json['id'].toString(),
      name: json['name'],
      location: json['location'],
      type: json['type'],
      caretakerPhone: json['caretakerPhone'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'type': type,
      'caretakerPhone': caretakerPhone,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
