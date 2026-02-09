import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

class UserProvider with ChangeNotifier {
  final UserService _userService = UserService();

  List<UserModel> _users = [];
  bool _isLoading = false;

  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;

  Future<void> fetchUsers(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      _users = await _userService.getUsers(token);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserModel> updateUserRole(String token, String userId, String role) async {
    final index = _users.indexWhere((u) => u.id == userId);
    UserModel? previous;

    if (index != -1) {
      previous = _users[index];
      _users[index] = UserModel(
        id: previous.id,
        email: previous.email,
        role: role,
        name: previous.name,
        phone: previous.phone,
        createdAt: previous.createdAt,
        updatedAt: previous.updatedAt,
      );
      notifyListeners();
    }

    try {
      final updated = await _userService.updateUserRole(token, userId, role);
      if (index != -1) {
        _users[index] = updated;
        notifyListeners();
      }
      return updated;
    } catch (e) {
      if (index != -1 && previous != null) {
        _users[index] = previous;
        notifyListeners();
      }
      rethrow;
    }
  }
}
