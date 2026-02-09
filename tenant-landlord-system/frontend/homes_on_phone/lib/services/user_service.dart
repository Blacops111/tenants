import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user_model.dart';

class UserService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<Map<String, dynamic>> getUser(String token, String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/user/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get user: ${response.body}');
    }
  }

  Future<List<UserModel>> getUsers(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/users'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final users = (decoded['users'] as List<dynamic>? ?? [])
          .map((u) => UserModel.fromJson(u as Map<String, dynamic>))
          .toList();
      return users;
    } else {
      throw Exception('Failed to get users: ${response.body}');
    }
  }

  Future<UserModel> updateUserRole(String token, String userId, String role) async {
    final response = await http.put(
      Uri.parse('$baseUrl/auth/role'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'userId': userId,
        'role': role,
      }),
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final user = decoded['user'] as Map<String, dynamic>;
      return UserModel.fromJson(user);
    } else {
      throw Exception('Failed to update role: ${response.body}');
    }
  }
}
