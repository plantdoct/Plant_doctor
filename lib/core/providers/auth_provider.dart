import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();

  AppUser? _user;
  bool _isLoading = true;

  AppUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    _user = await _storageService.getUser();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    final firebaseUser = await _authService.signInWithGoogle();
    if (firebaseUser != null) {
      _user = AppUser.fromFirebaseAuth(firebaseUser);
      await _storageService.saveUser(_user!);
      _setLoading(false);
      return true;
    }
    _setLoading(false);
    return false;
  }

  Future<void> signOut() async {
    _setLoading(true);
    await _authService.signOut();
    await _storageService.deleteUser();
    _user = null;
    _setLoading(false);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
