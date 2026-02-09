import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/rent_payment_model.dart';

class RentService {
  final String baseUrl = ApiConfig.baseUrl;

  Future<List<RentPaymentModel>> getRentPayments(String token, String tenancyId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/rent'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final rentPayments = (data['rentPayments'] as List)
          .map((json) => RentPaymentModel.fromJson(json))
          .toList();
      if (tenancyId.isEmpty) {
        return rentPayments;
      }
      return rentPayments.where((payment) => payment.tenancyId == tenancyId).toList();
    } else {
      throw Exception('Failed to load rent payments: ${response.body}');
    }
  }

  Future<RentPaymentModel> getRentPayment(String token, String tenancyId, String paymentId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/rent/$paymentId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return RentPaymentModel.fromJson(data['rentPayment']);
    } else {
      throw Exception('Failed to load rent payment: ${response.body}');
    }
  }

  Future<RentPaymentModel> createRentPayment(String token, String tenancyId, double amount, DateTime dueDate, String status, String? paymentMethod, String? transactionId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/rent'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'tenancyId': tenancyId,
        'amount': amount,
        'dueDate': dueDate.toIso8601String(),
        'status': status,
        'paymentMethod': paymentMethod,
        'transactionId': transactionId,
      }),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return RentPaymentModel.fromJson(data['rentPayment']);
    } else {
      throw Exception('Failed to create rent payment: ${response.body}');
    }
  }

  Future<RentPaymentModel> updateRentPayment(String token, String tenancyId, String paymentId, double amount, DateTime dueDate, DateTime? paidDate, String status, String? paymentMethod, String? transactionId) async {
    final response = await http.put(
      Uri.parse('$baseUrl/rent/$paymentId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'amount': amount,
        'dueDate': dueDate.toIso8601String(),
        'paidDate': paidDate?.toIso8601String(),
        'paymentDate': paidDate?.toIso8601String(),
        'status': status,
        'paymentMethod': paymentMethod,
        'transactionId': transactionId,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return RentPaymentModel.fromJson(data['rentPayment']);
    } else {
      throw Exception('Failed to update rent payment: ${response.body}');
    }
  }

  Future<void> deleteRentPayment(String token, String tenancyId, String paymentId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/rent/$paymentId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete rent payment: ${response.body}');
    }
  }
}
