import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:controle_cpa/services/firebase/auth_service.dart';
import 'package:controle_cpa/services/firebase/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestore = FirestoreService();

  User? _currentUser;
  String? _userRole;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  String? get userRole => _userRole;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _userRole == 'admin';
  bool get isOperator => _userRole == 'operator';

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    _authService.authStateChanges.listen((user) async {
      _currentUser = user;
      if (user != null) {
        await _loadUserRole(user.uid);
      } else {
        _userRole = null;
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserRole(String uid) async {
    try {
      _userRole = await _authService.getUserRole(uid);
    } catch (e) {
      _error = 'Failed to load user role';
      print('Error loading user role: $e');
    }
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final cred = await _authService.signInWithGoogle();
      if (cred == null) {
        _error = 'Google sign-in cancelled';
      }
    } catch (e) {
      _error = 'Failed to sign in with Google: ${e.toString()}';
      print('Google sign-in error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign in with email
  Future<void> signInWithEmail(String email, String password) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.signInWithEmail(email, password);
    } catch (e) {
      _error = 'Failed to sign in: ${e.toString()}';
      print('Email sign-in error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Register with email
  Future<void> registerWithEmail(
    String email,
    String password,
    String name,
    String contact,
  ) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final cred = await _authService.registerWithEmail(email, password, name);
      if (cred != null) {
        await _authService.createOperatorProfile(
          uid: cred.user!.uid,
          name: name,
          email: email,
          contact: contact,
        );
      }
    } catch (e) {
      _error = 'Failed to register: ${e.toString()}';
      print('Registration error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.signOut();
      _currentUser = null;
      _userRole = null;
    } catch (e) {
      _error = 'Failed to sign out: ${e.toString()}';
      print('Sign-out error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
