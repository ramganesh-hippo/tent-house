// lib/core/base/base_view_model.dart

import 'package:stacked/stacked.dart' as stacked;
import 'package:flutter/material.dart';

abstract class BaseViewModel extends stacked.BaseViewModel {
  // Error State
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Success State
  String? _successMessage;
  String? get successMessage => _successMessage;

  @override
  void setError(dynamic message) {
    _errorMessage = message?.toString();
    notifyListeners();
  }

  void setSuccess(String? message) {
    _successMessage = message;
    notifyListeners();
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void showSnackbar(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
