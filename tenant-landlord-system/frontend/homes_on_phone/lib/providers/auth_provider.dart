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
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      _firebaseUser = user;

      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');

      final sqlUserJson = prefs.getString('sql_user');
      _sqlUser = sqlUserJson != null ? json.decode(sqlUserJson) : null;

      notifyListeners();
    });
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      debugPrint('Auth: signIn start');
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
      final meUrl = '$baseUrl/auth/me?firebaseUid=$firebaseUid';
      debugPrint('Auth: /auth/me url=$meUrl');
      final response = await http.get(
        Uri.parse(meUrl),
        headers: {'Authorization': 'Bearer $idToken'},
      );
      debugPrint('Auth: /auth/me status=${response.statusCode}');

      final responseData = json.decode(response.body);
      final existingUser = responseData is Map<String, dynamic>
          ? (responseData['user'] ?? responseData)
          : null;

      if (response.statusCode == 200 && existingUser != null) {
        _firebaseUser = userCredential.user;
        _token = idToken;
        _sqlUser = existingUser as Map<String, dynamic>;

        // Save token and sqlUser locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);
        await prefs.setString('sql_user', json.encode(_sqlUser));

        notifyListeners();

        _isLoading = false;
        notifyListeners();
      } else if (response.statusCode == 404) {
        debugPrint('Auth: SQL user not found, registering...');
        // User exists in Firebase but not in SQL: create on first sign-in
        final fallbackName = userCredential.user?.displayName ??
            email.split('@')[0];
        final registerResponse = await http.post(
          Uri.parse('$baseUrl/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'firebaseUid': firebaseUid,
            'email': email,
            'name': fallbackName,
            'role': 'Tenant',
          }),
        );

        if (registerResponse.statusCode == 201 ||
            registerResponse.statusCode == 200) {
          debugPrint('Auth: SQL user created on sign-in');
          final registerData = json.decode(registerResponse.body);
          final createdUser = registerData is Map<String, dynamic>
              ? (registerData['user'] ?? registerData)
              : null;

          if (createdUser == null) {
            throw Exception('Backend registration returned no user');
          }

          _firebaseUser = userCredential.user;
          _token = idToken;
          _sqlUser = createdUser as Map<String, dynamic>;

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', idToken!);
          await prefs.setString('sql_user', json.encode(_sqlUser));
          notifyListeners();
        } else {
          throw Exception('Backend registration failed: ${registerResponse.body}');
        }
      } else {
        throw Exception('Backend authentication failed: ${response.body}');
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        debugPrint('Auth: signIn firebase error code=${e.code} message=${e.message}');
        _isLoading = false;
        notifyListeners();
        throw Exception('${e.code}: ${e.message}');
      }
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
      debugPrint('Auth: signUp start');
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

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint('Auth: /auth/register success');
        final responseData = json.decode(response.body);
        final createdUser = responseData is Map<String, dynamic>
            ? (responseData['user'] ?? responseData)
            : null;
        if (createdUser == null) {
          throw Exception('Backend registration returned no user');
        }
        _firebaseUser = userCredential.user;
        _sqlUser = createdUser as Map<String, dynamic>;

        // Get Firebase ID token for future requests
        final idToken = await userCredential.user!.getIdToken();
        _token = idToken;

        // Save token and sqlUser locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);
        await prefs.setString('sql_user', json.encode(_sqlUser));

        notifyListeners();

        _isLoading = false;
        notifyListeners();
      } else {
        throw Exception('Backend registration failed: ${response.body}');
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        debugPrint('Auth: signUp firebase error code=${e.code} message=${e.message}');
        _isLoading = false;
        notifyListeners();
        throw Exception('${e.code}: ${e.message}');
      }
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
      debugPrint('Auth: google sign-in start');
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
      final meUrl = '$baseUrl/auth/me?firebaseUid=$firebaseUid';
      debugPrint('Auth: /auth/me (google) url=$meUrl');
      final response = await http.get(
        Uri.parse(meUrl),
        headers: {'Authorization': 'Bearer $idToken'},
      );
      debugPrint('Auth: /auth/me (google) status=${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final existingUser = responseData is Map<String, dynamic>
            ? (responseData['user'] ?? responseData)
            : null;
        if (existingUser == null) {
          throw Exception('Backend authentication returned no user');
        }
        _firebaseUser = userCredential.user;
        _token = idToken;
        _sqlUser = existingUser as Map<String, dynamic>;

        // Save token and sqlUser locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', idToken!);
        await prefs.setString('sql_user', json.encode(_sqlUser));

        notifyListeners();
      } else if (response.statusCode == 404) {
        debugPrint('Auth: SQL user not found (google), registering...');
        // User exists in Firebase but not in SQL: create on first sign-in
        final email = userCredential.user?.email;
        final fallbackName = userCredential.user?.displayName ??
            (email != null ? email.split('@')[0] : 'User');
        final registerResponse = await http.post(
          Uri.parse('$baseUrl/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'firebaseUid': firebaseUid,
            'email': email,
            'name': fallbackName,
            'role': 'Tenant',
          }),
        );

        if (registerResponse.statusCode == 201 ||
            registerResponse.statusCode == 200) {
          debugPrint('Auth: SQL user created on google sign-in');
          final registerData = json.decode(registerResponse.body);
          final createdUser = registerData is Map<String, dynamic>
              ? (registerData['user'] ?? registerData)
              : null;
          if (createdUser == null) {
            throw Exception('Backend registration returned no user');
          }

          _firebaseUser = userCredential.user;
          _token = idToken;
          _sqlUser = createdUser as Map<String, dynamic>;

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', idToken!);
          await prefs.setString('sql_user', json.encode(_sqlUser));

          notifyListeners();
        } else {
          throw Exception('Backend registration failed: ${registerResponse.body}');
        }
      } else {
        throw Exception('Backend authentication failed: ${response.body}');
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        debugPrint('Auth: google firebase error code=${e.code} message=${e.message}');
        _isLoading = false;
        notifyListeners();
        throw Exception('${e.code}: ${e.message}');
      }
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
