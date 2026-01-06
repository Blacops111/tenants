import 'package:flutter/material.dart';
import '../services/tenancy_service.dart';
import '../models/tenancy_model.dart';

class TenancyProvider with ChangeNotifier {
  List<TenancyModel> _tenancies = [];
  bool _isLoading = false;

  List<TenancyModel> get tenancies => _tenancies;
  bool get isLoading => _isLoading;

  final TenancyService _tenancyService = TenancyService();

  Future<void> fetchTenancies(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      _tenancies = await _tenancyService.getTenancies(token);
    } catch (e) {
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<TenancyModel> getTenancy(String token, String tenancyId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final tenancy = await _tenancyService.getTenancy(token, tenancyId);
      _isLoading = false;
      notifyListeners();
      return tenancy;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<TenancyModel> createTenancy(String token, String unitId, String tenantId, DateTime startDate, DateTime? endDate, double rentAmount, String status) async {
    _isLoading = true;
    notifyListeners();

    try {
      final tenancy = await _tenancyService.createTenancy(token, unitId, tenantId, startDate, endDate, rentAmount, status);
      _tenancies.add(tenancy);
      _isLoading = false;
      notifyListeners();
      return tenancy;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<TenancyModel> updateTenancy(String token, String tenancyId, String unitId, String tenantId, DateTime startDate, DateTime? endDate, double rentAmount, String status) async {
    _isLoading = true;
    notifyListeners();

    try {
      final tenancy = await _tenancyService.updateTenancy(token, tenancyId, unitId, tenantId, startDate, endDate, rentAmount, status);
      final index = _tenancies.indexWhere((t) => t.id == tenancyId);
      if (index != -1) {
        _tenancies[index] = tenancy;
      }
      _isLoading = false;
      notifyListeners();
      return tenancy;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTenancy(String token, String tenancyId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _tenancyService.deleteTenancy(token, tenancyId);
      _tenancies.removeWhere((t) => t.id == tenancyId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}
