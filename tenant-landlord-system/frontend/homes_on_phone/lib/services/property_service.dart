import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/property_model.dart';

class PropertyService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<List<PropertyModel>> getProperties(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/properties'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['properties'] as List).map((json) => PropertyModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load properties: ${response.body}');
    }
  }

  Future<PropertyModel> getProperty(String token, String propertyId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/properties/$propertyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return PropertyModel.fromJson(data['property']);
    } else {
      throw Exception('Failed to load property: ${response.body}');
    }
  }

  Future<PropertyModel> createProperty(String token, String name, String address, int totalUnits) async {
    final response = await http.post(
      Uri.parse('$baseUrl/properties'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'name': name,
        'address': address,
        'totalUnits': totalUnits,
      }),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return PropertyModel.fromJson(data['property']);
    } else {
      throw Exception('Failed to create property: ${response.body}');
    }
  }

  Future<PropertyModel> updateProperty(String token, String propertyId, String name, String address, int totalUnits) async {
    final response = await http.put(
      Uri.parse('$baseUrl/properties/$propertyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'name': name,
        'address': address,
        'totalUnits': totalUnits,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return PropertyModel.fromJson(data['property']);
    } else {
      throw Exception('Failed to update property: ${response.body}');
    }
  }

  Future<void> deleteProperty(String token, String propertyId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/properties/$propertyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete property: ${response.body}');
    }
  }
}
