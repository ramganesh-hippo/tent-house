// lib/viewmodels/auth_view_model.dart

import 'package:stacked/stacked.dart';
import 'package:flutter/material.dart';
import '../data/repositories/auth_repository.dart';
import '../data/models/user_model.dart';
import '../core/constants/app_constants.dart';

class AuthViewModel extends BaseViewModel {
  final AuthRepository _authRepository = AuthRepository();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  bool _isPasswordVisible = false;
  bool get isPasswordVisible => _isPasswordVisible;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Form Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final cityController = TextEditingController();

  String _selectedRole = AppConstants.roleUser;
  String get selectedRole => _selectedRole;

  void setRole(String role) {
    _selectedRole = role;
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login(BuildContext context) async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      _errorMessage = 'Please fill in all fields';
      notifyListeners();
      return false;
    }

    setBusy(true);
    _errorMessage = null;

    try {
      _currentUser = await _authRepository.loginUser(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      setBusy(false);
      return _currentUser != null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      setBusy(false);
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(BuildContext context) async {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        phoneController.text.isEmpty ||
        passwordController.text.isEmpty ||
        cityController.text.isEmpty) {
      _errorMessage = 'Please fill in all fields';
      notifyListeners();
      return false;
    }

    if (passwordController.text.length < 6) {
      _errorMessage = 'Password must be at least 6 characters';
      notifyListeners();
      return false;
    }

    setBusy(true);
    _errorMessage = null;

    try {
      _currentUser = await _authRepository.registerUser(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        password: passwordController.text.trim(),
        role: _selectedRole,
        city: cityController.text.trim(),
      );
      setBusy(false);
      return _currentUser != null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      setBusy(false);
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _currentUser = null;
    notifyListeners();
  }

  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _authRepository.currentUser;
    if (firebaseUser == null) return null;
    _currentUser = await _authRepository.getUserById(firebaseUser.uid);
    notifyListeners();
    return _currentUser;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    cityController.dispose();
    super.dispose();
  }
}
