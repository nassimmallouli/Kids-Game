import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../utils/shared_preferences_helper.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _userId;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get userId => _userId;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _authService.authStateChanges.listen((User? user) {
      _isLoggedIn = user != null;
      _userId = user?.uid;
      notifyListeners();
    });
  }

  Future<void> loadAuthState() async {
    _isLoading = true;
    notifyListeners();

    final user = _authService.currentUser;
    _isLoggedIn = user != null;
    _userId = user?.uid;

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login({
    required String childName,
    required int childAge,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _authService.signInAnonymously(
      childName: childName,
      childAge: childAge,
    );

    if (response.success) {
      _isLoggedIn = true;
      _userId = response.userId;

      await SharedPreferencesHelper.saveLoginState(
        isLoggedIn: true,
        userId: response.userId,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    }

    _errorMessage = response.message;
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.signOut();
    await SharedPreferencesHelper.clearAll();

    _isLoggedIn = false;
    _userId = null;
    _errorMessage = null;

    _isLoading = false;
    notifyListeners();
  }
}
