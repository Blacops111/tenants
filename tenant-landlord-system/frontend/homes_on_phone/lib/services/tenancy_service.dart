import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/tenancy_model.dart';

class TenancyService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<List<TenancyModel>> getTenancies(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tenancies'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['tenancies'] as List).map((json) => TenancyModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load tenancies: ${response.body}');
    }
  }

  Future<TenancyModel> getTenancy(String token, String tenancyId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tenancies/$tenancyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return TenancyModel.fromJson(data['tenancy']);
    } else {
      throw Exception('Failed to load tenancy: ${response.body}');
    }
  }

  Future<TenancyModel> createTenancy(String token, String unitId, String tenantId, DateTime startDate, DateTime? endDate, double rentAmount, String status) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tenancies'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'unitId': unitId,
        'tenantId': tenantId,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'rentAmount': rentAmount,
        'status': status,
      }),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return TenancyModel.fromJson(data['tenancy']);
    } else {
      throw Exception('Failed to create tenancy: ${response.body}');
    }
  }

  Future<TenancyModel> updateTenancy(String token, String tenancyId, String unitId, String tenantId, DateTime startDate, DateTime? endDate, double rentAmount, String status) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tenancies/$tenancyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'unitId': unitId,
        'tenantId': tenantId,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'rentAmount': rentAmount,
        'status': status,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return TenancyModel.fromJson(data['tenancy']);
    } else {
      throw Exception('Failed to update tenancy: ${response.body}');
    }
  }

  Future<void> deleteTenancy(String token, String tenancyId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tenancies/$tenancyId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete tenancy: ${response.body}');
    }
  }
}
