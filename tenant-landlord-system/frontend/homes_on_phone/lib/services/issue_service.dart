import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/issue_model.dart';

class IssueService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<List<IssueModel>> getIssues(String token, String propertyId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/properties/$propertyId/issues'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['issues'] as List).map((json) => IssueModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load issues: ${response.body}');
    }
  }

  Future<IssueModel> getIssue(String token, String propertyId, String issueId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/properties/$propertyId/issues/$issueId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return IssueModel.fromJson(data['issue']);
    } else {
      throw Exception('Failed to load issue: ${response.body}');
    }
  }

  Future<IssueModel> createIssue(String token, String propertyId, String unitId, String tenantId, String title, String description, String status, String priority, List<String> images) async {
    final response = await http.post(
      Uri.parse('$baseUrl/properties/$propertyId/issues'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'unitId': unitId,
        'tenantId': tenantId,
        'title': title,
        'description': description,
        'status': status,
        'priority': priority,
        'images': images,
      }),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return IssueModel.fromJson(data['issue']);
    } else {
      throw Exception('Failed to create issue: ${response.body}');
    }
  }

  Future<IssueModel> updateIssue(String token, String propertyId, String issueId, String unitId, String tenantId, String title, String description, String status, String priority, List<String> images) async {
    final response = await http.put(
      Uri.parse('$baseUrl/properties/$propertyId/issues/$issueId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'unitId': unitId,
        'tenantId': tenantId,
        'title': title,
        'description': description,
        'status': status,
        'priority': priority,
        'images': images,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return IssueModel.fromJson(data['issue']);
    } else {
      throw Exception('Failed to update issue: ${response.body}');
    }
  }

  Future<void> deleteIssue(String token, String propertyId, String issueId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/properties/$propertyId/issues/$issueId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete issue: ${response.body}');
    }
  }
}
