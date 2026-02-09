import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AuthProvider with ChangeNotifier {
  User? _firebaseUser;
  Map<String, dynamic>? _sqlUser;
  bool _isLoading = false;
  String? _token;

  User? get firebaseUser => _firebaseUser;
  Map<String, dynamic>? get sqlUser => _sqlUser;
  bool get isLoading => _isLoading;
  String? get token => _token;
  String? get role => _sqlUser?['role'];
  String? get userId => _sqlUser?['id']?.toString();
  bool get isAuthenticated => _firebaseUser != null && _sqlUser != null;

  // Backward compatibility
  User? get user => _firebaseUser;

  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final String baseUrl = ApiConfig.baseUrl;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    // Listen to Firebase auth state changes for persistence across refresh
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      _firebaseUser = user;
      if (user != null) {
        // Load token and sqlUser from SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        _token = prefs.getString('auth_token');
        final sqlUserJson = prefs.getString('sql_user');
        if (sqlUserJson != null) {
          _sqlUser = json.decode(sqlUserJson);
        }
      } else {
        _token = null;
        _sqlUser = null;
      }
      _isLoading = false;
      notifyListeners();
    });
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

      // Retrieve firebaseUid
      final firebaseUid = userCredential.user!.uid;

      // Get Firebase ID token for future requests
      final idToken = await userCredential.user!.getIdToken();

      // Call backend endpoint: GET /auth/me?firebaseUid=<UID>
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me?firebaseUid=$firebaseUid'),
        headers: {'Authorization': 'Bearer $idToken'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _firebaseUser = userCredential.user;
        _token = idToken;
        _sqlUser = responseData['user'];

        // Save token and sqlUser locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);
        await prefs.setString('sql_user', json.encode(_sqlUser));

        notifyListeners();
      } else {
        throw Exception('Backend authentication failed: ${response.body}');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signUp(String email, String password, String name, {String? phone}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Create user with Firebase
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Extract firebaseUid
      final firebaseUid = userCredential.user!.uid;

      // Update display name
      await userCredential.user!.updateDisplayName(name);

      // Send POST request to /auth/register
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'firebaseUid': firebaseUid,
          'email': email,
          'name': name,
          'phone': phone,
          'role': 'Tenant',
        }),
      );

      if (response.statusCode == 201) {
        final responseData = json.decode(response.body);
        _firebaseUser = userCredential.user;
        _sqlUser = responseData['user'];

        // Get Firebase ID token for future requests
        final idToken = await userCredential.user!.getIdToken();
        _token = idToken;

        // Save token and sqlUser locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);
        await prefs.setString('sql_user', json.encode(_sqlUser));

        notifyListeners();
      } else {
        throw Exception('Backend registration failed: ${response.body}');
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
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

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

      // Retrieve firebaseUid
      final firebaseUid = userCredential.user!.uid;

      // Call backend endpoint: GET /auth/me?firebaseUid=<UID>
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me?firebaseUid=$firebaseUid'),
        headers: {'Authorization': 'Bearer $idToken'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _firebaseUser = userCredential.user;
        _token = idToken;
        _sqlUser = responseData['user'];

        // Save token and sqlUser locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);
        await prefs.setString('sql_user', json.encode(_sqlUser));

        notifyListeners();
      } else {
        throw Exception('Backend authentication failed: ${response.body}');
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
    await prefs.remove('sql_user');

    _firebaseUser = null;
    _token = null;
    _sqlUser = null;
    notifyListeners();
  }
}
