import 'package:flutter/material.dart';
import '../services/property_service.dart';
import '../models/property_model.dart';

class PropertyProvider with ChangeNotifier {
  List<PropertyModel> _properties = [];
  bool _isLoading = false;

  List<PropertyModel> get properties => _properties;
  bool get isLoading => _isLoading;

  final PropertyService _propertyService = PropertyService();

  Future<void> fetchProperties(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      _properties = await _propertyService.getProperties(token);
    } catch (e) {
      // Handle error, e.g., set an error message
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<PropertyModel> getProperty(String token, String propertyId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final property = await _propertyService.getProperty(token, propertyId);
      return property;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<PropertyModel> createProperty(String token, String name, String address, int totalUnits) async {
    _isLoading = true;
    notifyListeners();

    try {
      final property = await _propertyService.createProperty(token, name, address, totalUnits);
      _properties.add(property);
      return property;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<PropertyModel> updateProperty(String token, String propertyId, String name, String address, int totalUnits) async {
    _isLoading = true;
    notifyListeners();

    try {
      final property = await _propertyService.updateProperty(token, propertyId, name, address, totalUnits);
      final index = _properties.indexWhere((p) => p.id == propertyId);
      if (index != -1) {
        _properties[index] = property;
      }
      return property;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteProperty(String token, String propertyId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _propertyService.deleteProperty(token, propertyId);
      _properties.removeWhere((p) => p.id == propertyId);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }
}
