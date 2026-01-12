import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/unit_model.dart';

class UnitService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<List<UnitModel>> getUnits(String token, String propertyId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/properties/$propertyId/units'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['units'] as List).map((json) => UnitModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load units: ${response.body}');
    }
  }

  Future<UnitModel> getUnit(String token, String propertyId, String unitId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/properties/$propertyId/units/$unitId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return UnitModel.fromJson(data['unit']);
    } else {
      throw Exception('Failed to load unit: ${response.body}');
    }
  }

  Future<UnitModel> createUnit(String token, String propertyId, String unitNumber, String status) async {
    final response = await http.post(
      Uri.parse('$baseUrl/properties/$propertyId/units'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'unitNumber': unitNumber,
        'status': status,
      }),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return UnitModel.fromJson(data['unit']);
    } else {
      throw Exception('Failed to create unit: ${response.body}');
    }
  }

  Future<UnitModel> updateUnit(String token, String propertyId, String unitId, String unitNumber, String status) async {
    final response = await http.put(
      Uri.parse('$baseUrl/properties/$propertyId/units/$unitId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'unitNumber': unitNumber,
        'status': status,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return UnitModel.fromJson(data['unit']);
    } else {
      throw Exception('Failed to update unit: ${response.body}');
    }
  }

  Future<void> deleteUnit(String token, String propertyId, String unitId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/properties/$propertyId/units/$unitId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete unit: ${response.body}');
    }
  }
}
