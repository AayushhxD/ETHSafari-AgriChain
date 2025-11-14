import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'security_service.dart';

class BiometricService {
  static final LocalAuthentication _localAuth = LocalAuthentication();

  // Check if biometric authentication is available
  static Future<bool> isBiometricAvailable() async {
    try {
      final canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final canAuthenticate = await _localAuth.isDeviceSupported();
      return canAuthenticateWithBiometrics && canAuthenticate;
    } on PlatformException catch (e) {
      print('Error checking biometric availability: $e');
      return false;
    }
  }

  // Get available biometric types
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      print('Error getting available biometrics: $e');
      return [];
    }
  }

  // Authenticate with biometrics
  static Future<bool> authenticate({
    String reason = 'Please authenticate to access your account',
    bool useErrorDialogs = true,
    bool stickyAuth = true,
  }) async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          useErrorDialogs: useErrorDialogs,
          stickyAuth: stickyAuth,
        ),
      );
      return authenticated;
    } on PlatformException catch (e) {
      print('Error during biometric authentication: $e');
      return false;
    }
  }

  // Enable biometric authentication for the user
  static Future<bool> enableBiometricAuth() async {
    if (!await isBiometricAvailable()) {
      return false;
    }

    final authenticated = await authenticate(
      reason: 'Enable biometric authentication for secure access',
    );

    if (authenticated) {
      await SecurityService.setBiometricEnabled(true);
      return true;
    }

    return false;
  }

  // Disable biometric authentication
  static Future<void> disableBiometricAuth() async {
    await SecurityService.setBiometricEnabled(false);
  }

  // Check if biometric auth is enabled
  static Future<bool> isBiometricEnabled() async {
    return await SecurityService.isBiometricEnabled();
  }

  // Authenticate user with biometrics (for login)
  static Future<bool> authenticateForLogin() async {
    if (!await isBiometricEnabled()) {
      return false;
    }

    return await authenticate(reason: 'Use your fingerprint or face to login');
  }

  // Get biometric type description
  static String getBiometricTypeDescription(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Fingerprint';
      case BiometricType.iris:
        return 'Iris';
      case BiometricType.strong:
        return 'Strong biometric';
      case BiometricType.weak:
        return 'Weak biometric';
      default:
        return 'Biometric';
    }
  }
}
