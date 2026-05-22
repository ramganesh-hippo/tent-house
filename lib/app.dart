// lib/app.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/services/notification_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/models/user_model.dart';
import 'views/auth/splash_view.dart';
import 'views/auth/login_view.dart';
import 'views/auth/register_view.dart';
import 'views/owner/owner_dashboard_view.dart';
import 'views/user/user_dashboard_view.dart';

class TentHouseApp extends StatefulWidget {
  const TentHouseApp({super.key});

  @override
  State<TentHouseApp> createState() => _TentHouseAppState();
}

class _TentHouseAppState extends State<TentHouseApp> {
  String _currentScreen = 'splash';
  UserModel? _currentUser;
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  final _authRepo = AuthRepository();

  void _navigateTo(String screen) {
    setState(() => _currentScreen = screen);
  }

  Future<void> _handleLoginSuccess(String role) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final user = await _authRepo.getUserById(uid);
    // Save FCM token so this device receives push notifications
    await NotificationService().saveToken(uid);
    setState(() {
      _currentUser = user;
      _currentScreen = role == AppConstants.roleOwner ? 'owner' : 'user';
    });
  }

  Future<void> _handleLogout() async {
    _scaffoldMessengerKey.currentState?.clearSnackBars();
    // Remove FCM token so logged-out device stops receiving notifications
    if (_currentUser != null) {
      await NotificationService().clearToken(_currentUser!.uid);
    }
    await _authRepo.logout();
    setState(() {
      _currentUser = null;
      _currentScreen = 'login';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TentHouse Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      home: _buildCurrentScreen(),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_currentScreen) {
      case 'splash':
        return SplashView(
          onAuthenticated: _handleLoginSuccess,
          onUnauthenticated: () => _navigateTo('login'),
        );

      case 'login':
        return LoginView(
          onLoginSuccess: _handleLoginSuccess,
          onRegisterTap: () => _navigateTo('register'),
        );

      case 'register':
        return RegisterView(
          onRegisterSuccess: _handleLoginSuccess,
          onLoginTap: () => _navigateTo('login'),
        );

      case 'owner':
        if (_currentUser == null) return _buildLoading();
        return OwnerDashboardView(
          owner: _currentUser!,
          onLogout: _handleLogout,
        );

      case 'user':
        if (_currentUser == null) return _buildLoading();
        return UserDashboardView(
          user: _currentUser!,
          onLogout: _handleLogout,
        );

      default:
        return LoginView(
          onLoginSuccess: _handleLoginSuccess,
          onRegisterTap: () => _navigateTo('register'),
        );
    }
  }

  Widget _buildLoading() {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
