import 'package:flutter/material.dart';
import '../services/unit_service.dart';
import '../models/unit_model.dart';

class UnitProvider with ChangeNotifier {
  List<UnitModel> _units = [];
  bool _isLoading = false;

  List<UnitModel> get units => _units;
  bool get isLoading => _isLoading;

  final UnitService _unitService = UnitService();

  Future<void> fetchUnits(String token, String propertyId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _units = await _unitService.getUnits(token, propertyId);
    } catch (e) {
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<UnitModel> getUnit(String token, String propertyId, String unitId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final unit = await _unitService.getUnit(token, propertyId, unitId);
      _isLoading = false;
      notifyListeners();
      return unit;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<UnitModel> createUnit(String token, String propertyId, String unitNumber, String status) async {
    _isLoading = true;
    notifyListeners();

    try {
      final unit = await _unitService.createUnit(token, propertyId, unitNumber, status);
      _units.add(unit);
      _isLoading = false;
      notifyListeners();
      return unit;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<UnitModel> updateUnit(String token, String propertyId, String unitId, String unitNumber, String status) async {
    _isLoading = true;
    notifyListeners();

    try {
      final unit = await _unitService.updateUnit(token, propertyId, unitId, unitNumber, status);
      final index = _units.indexWhere((u) => u.id == unitId);
      if (index != -1) {
        _units[index] = unit;
      }
      _isLoading = false;
      notifyListeners();
      return unit;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteUnit(String token, String propertyId, String unitId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _unitService.deleteUnit(token, propertyId, unitId);
      _units.removeWhere((u) => u.id == unitId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
}
