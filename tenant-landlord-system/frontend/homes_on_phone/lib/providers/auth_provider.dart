import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _token;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get token => _token;

  final String baseUrl = 'http://localhost:5000/api/v1'; // Update with your backend URL

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    // Check if user is already logged in
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');

    if (_token != null) {
      // Verify token with backend
      try {
        final response = await http.get(
          Uri.parse('$baseUrl/auth/verify'),
          headers: {'Authorization': 'Bearer $_token'},
        );

        if (response.statusCode == 200) {
          // Set user data from response
          _user = FirebaseAuth.instance.currentUser;
        } else {
          // Token invalid, clear it
          await prefs.remove('auth_token');
          _token = null;
        }
      } catch (e) {
        developer.log('Token verification failed: $e', level: 900);
        await prefs.remove('auth_token');
        _token = null;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Sign in with Firebase
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Get Firebase ID token
      final idToken = await userCredential.user!.getIdToken();

      // Send token to backend for verification and user creation
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'token': idToken}),
      );

      if (response.statusCode == 200) {
        _user = userCredential.user;
        _token = idToken;

        // Save token locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);

        notifyListeners();
      } else {
        throw Exception('Backend authentication failed');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signUp(String email, String password, String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Create user with Firebase
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await userCredential.user!.updateDisplayName(name);

      // Get Firebase ID token
      final idToken = await userCredential.user!.getIdToken();

      // Send token to backend
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'token': idToken}),
      );

      if (response.statusCode == 200) {
        _user = userCredential.user;
        _token = idToken;

        // Save token locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);

        notifyListeners();
      } else {
        throw Exception('Backend authentication failed');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();

    // Clear local data
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');

    _user = null;
    _token = null;
    notifyListeners();
  }
}
