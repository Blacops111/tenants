import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _token;
  String? _role;
  String? _userId;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get token => _token;
  String? get role => _role;
  String? get userId => _userId;

  final String baseUrl = ApiConfig.baseUrl;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    // Check if user is already logged in
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    _role = prefs.getString('user_role');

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
          await prefs.remove('user_role');
          _token = null;
          _role = null;
          _userId = null;
        }
      } catch (e) {
        developer.log('Token verification failed: $e', level: 900);
        await prefs.remove('auth_token');
        await prefs.remove('user_role');
        _token = null;
        _role = null;
        _userId = null;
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
        final responseData = json.decode(response.body);
        _user = userCredential.user;
        _token = idToken;
        _role = responseData['user']['role'];
        _userId = responseData['user']['id'];

        // Save token and role locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);
        await prefs.setString('user_role', _role!);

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

      // Send token to backend for registration
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'token': idToken, 'email': email, 'role': 'Tenant'}),
      );

      if (response.statusCode == 201) {
        final responseData = json.decode(response.body);
        _user = userCredential.user;
        _token = idToken;
        _role = responseData['user']['role'];
        _userId = responseData['user']['id'];

        // Save token and role locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);
        await prefs.setString('user_role', _role!);

        notifyListeners();
      } else {
        throw Exception('Backend registration failed');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return; // User canceled the sign-in
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in with Firebase
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

      // Get Firebase ID token
      final idToken = await userCredential.user!.getIdToken();

      // Send token to backend for verification and user creation
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'token': idToken}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _user = userCredential.user;
        _token = idToken;
        _role = responseData['user']['role'];
        _userId = responseData['user']['id'];

        // Save token and role locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);
        await prefs.setString('user_role', _role!);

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

  Future<void> resetPassword(String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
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
    await GoogleSignIn().signOut();

    // Clear local data
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_role');

    _user = null;
    _token = null;
    _role = null;
    _userId = null;
    notifyListeners();
  }
}
