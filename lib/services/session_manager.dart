import 'dart:async';
import 'package:flutter/material.dart';
import '../services/security_service.dart';
import '../services/shared_preferences_service.dart';
import '../services/biometric_service.dart';

enum AuthState { unauthenticated, authenticating, authenticated }

class SessionManager extends ChangeNotifier {
  static final SessionManager _instance = SessionManager._internal();
  factory SessionManager() => _instance;
  SessionManager._internal();

  AuthState _authState = AuthState.unauthenticated;
  Timer? _sessionTimer;
  Timer? _inactivityTimer;
  DateTime? _lastActivity;
  bool _isBiometricEnabled = false;

  // Session configuration
  static const Duration _sessionTimeout = Duration(minutes: 30);
  static const Duration _inactivityTimeout = Duration(minutes: 5);

  AuthState get authState => _authState;
  bool get isAuthenticated => _authState == AuthState.authenticated;
  bool get isBiometricEnabled => _isBiometricEnabled;

  // Initialize session manager
  Future<void> initialize() async {
    _isBiometricEnabled = await BiometricService.isBiometricEnabled();
    await _checkExistingSession();
    _startInactivityTimer();
  }

  // Check for existing valid session
  Future<void> _checkExistingSession() async {
    try {
      final token = await SecurityService.getAuthToken();
      final userData = await SecurityService.getUserData();

      if (token != null && userData != null) {
        // Validate token expiry (this would need server validation in production)
        _authState = AuthState.authenticated;
        _startSessionTimer();
        notifyListeners();
      }
    } catch (e) {
      print('Error checking existing session: $e');
      await logout();
    }
  }

  // Login user
  Future<bool> login(
    String email,
    String password, {
    bool rememberMe = false,
  }) async {
    _authState = AuthState.authenticating;
    notifyListeners();

    try {
      // Here you would call your authentication service
      // For now, we'll simulate successful login
      await Future.delayed(const Duration(seconds: 2)); // Simulate network call

      // Store session data securely
      final sessionData = {
        'email': email,
        'loginTime': DateTime.now().toIso8601String(),
        'rememberMe': rememberMe,
      };

      await SecurityService.saveUserData(sessionData);
      _authState = AuthState.authenticated;
      _startSessionTimer();
      _updateActivity();
      notifyListeners();
      return true;
    } catch (e) {
      _authState = AuthState.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  // Biometric login
  Future<bool> biometricLogin() async {
    if (!await BiometricService.isBiometricAvailable()) {
      return false;
    }

    final authenticated = await BiometricService.authenticateForLogin();
    if (authenticated) {
      _authState = AuthState.authenticated;
      _startSessionTimer();
      _updateActivity();
      notifyListeners();
      return true;
    }
    return false;
  }

  // Logout user
  Future<void> logout() async {
    _authState = AuthState.unauthenticated;
    _sessionTimer?.cancel();
    _inactivityTimer?.cancel();
    await SecurityService.clearAllSecureData();
    await SharedPreferencesService.clearWalletData();
    notifyListeners();
  }

  // Update user activity
  void updateActivity() {
    _updateActivity();
  }

  void _updateActivity() {
    _lastActivity = DateTime.now();
    _resetInactivityTimer();
  }

  // Start session timer
  void _startSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer(_sessionTimeout, () {
      print('Session expired');
      logout();
    });
  }

  // Start inactivity timer
  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_lastActivity != null) {
        final inactiveDuration = DateTime.now().difference(_lastActivity!);
        if (inactiveDuration > _inactivityTimeout) {
          print('User inactive for too long');
          logout();
        }
      }
    });
  }

  // Reset inactivity timer
  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _startInactivityTimer();
  }

  // Check if session is still valid
  Future<bool> validateSession() async {
    try {
      final token = await SecurityService.getAuthToken();
      return token != null && _authState == AuthState.authenticated;
    } catch (e) {
      return false;
    }
  }

  // Refresh session
  Future<bool> refreshSession() async {
    try {
      // Here you would call your token refresh endpoint
      // For now, we'll extend the session
      _startSessionTimer();
      _updateActivity();
      return true;
    } catch (e) {
      await logout();
      return false;
    }
  }

  // Enable biometric authentication
  Future<bool> enableBiometric() async {
    final enabled = await BiometricService.enableBiometricAuth();
    _isBiometricEnabled = enabled;
    notifyListeners();
    return enabled;
  }

  // Disable biometric authentication
  Future<void> disableBiometric() async {
    await BiometricService.disableBiometricAuth();
    _isBiometricEnabled = false;
    notifyListeners();
  }

  // Get session info
  Map<String, dynamic> getSessionInfo() {
    return {
      'isAuthenticated': isAuthenticated,
      'biometricEnabled': _isBiometricEnabled,
      'lastActivity': _lastActivity?.toIso8601String(),
      'sessionExpires':
          _sessionTimer?.isActive == true
              ? DateTime.now().add(_sessionTimeout).toIso8601String()
              : null,
    };
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _inactivityTimer?.cancel();
    super.dispose();
  }
}
