import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/building_model.dart';
import '../models/building_unit_model.dart';

class BuildingAdminService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<List<BuildingModel>> getBuildings(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/buildings'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['buildings'] as List<dynamic>)
          .map((json) => BuildingModel.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load buildings: ${response.body}');
    }
  }

  Future<BuildingModel> createBuilding(
    String token,
    String name,
    String location,
    String type,
    String? caretakerPhone,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/buildings'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'name': name,
        'location': location,
        'type': type,
        'caretakerPhone': caretakerPhone,
      }),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return BuildingModel.fromJson(data['building']);
    } else {
      throw Exception('Failed to create building: ${response.body}');
    }
  }

  Future<List<BuildingUnitModel>> getUnits(String token, String buildingId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/building-units/$buildingId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['units'] as List<dynamic>)
          .map((json) => BuildingUnitModel.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load units: ${response.body}');
    }
  }

  Future<BuildingUnitModel> createUnit(
    String token,
    String buildingId,
    String unitNumber,
    double price,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/building-units'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'buildingId': buildingId,
        'unitNumber': unitNumber,
        'price': price,
      }),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return BuildingUnitModel.fromJson(data['unit']);
    } else {
      throw Exception('Failed to create unit: ${response.body}');
    }
  }

  Future<BuildingUnitModel> updateUnitStatus(
    String token,
    String unitId,
    String status,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/building-units/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'unitId': unitId,
        'status': status,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return BuildingUnitModel.fromJson(data['unit']);
    } else {
      throw Exception('Failed to update unit status: ${response.body}');
    }
  }
}
