import 'package:flutter/material.dart';
import '../services/rent_service.dart';
import '../models/rent_payment_model.dart';

class RentProvider with ChangeNotifier {
  List<RentPaymentModel> _rentPayments = [];
  bool _isLoading = false;

  List<RentPaymentModel> get rentPayments => _rentPayments;
  bool get isLoading => _isLoading;

  final RentService _rentService = RentService();

  Future<void> fetchRentPayments(String token, String tenancyId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _rentPayments = await _rentService.getRentPayments(token, tenancyId);
    } catch (e) {
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<RentPaymentModel> getRentPayment(String token, String tenancyId, String paymentId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final rentPayment = await _rentService.getRentPayment(token, tenancyId, paymentId);
      _isLoading = false;
      notifyListeners();
      return rentPayment;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<RentPaymentModel> createRentPayment(String token, String tenancyId, double amount, DateTime dueDate, String status, String? paymentMethod, String? transactionId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final rentPayment = await _rentService.createRentPayment(token, tenancyId, amount, dueDate, status, paymentMethod, transactionId);
      _rentPayments.add(rentPayment);
      _isLoading = false;
      notifyListeners();
      return rentPayment;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<RentPaymentModel> updateRentPayment(String token, String tenancyId, String paymentId, double amount, DateTime dueDate, DateTime? paidDate, String status, String? paymentMethod, String? transactionId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final rentPayment = await _rentService.updateRentPayment(token, tenancyId, paymentId, amount, dueDate, paidDate, status, paymentMethod, transactionId);
      final index = _rentPayments.indexWhere((r) => r.id == paymentId);
      if (index != -1) {
        _rentPayments[index] = rentPayment;
      }
      _isLoading = false;
      notifyListeners();
      return rentPayment;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteRentPayment(String token, String tenancyId, String paymentId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _rentService.deleteRentPayment(token, tenancyId, paymentId);
      _rentPayments.removeWhere((r) => r.id == paymentId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}
