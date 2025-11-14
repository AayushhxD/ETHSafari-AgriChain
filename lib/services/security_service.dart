import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class SecurityService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  // Keys for secure storage
  static const String _encryptionKey = 'encryption_key';
  static const String _authTokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userDataKey = 'user_data';
  static const String _biometricEnabledKey = 'biometric_enabled';

  // Initialize security service
  static Future<void> initialize() async {
    // Generate and store encryption key if not exists
    String? existingKey = await _secureStorage.read(key: _encryptionKey);
    if (existingKey == null) {
      final key = encrypt.Key.fromSecureRandom(32);
      await _secureStorage.write(
        key: _encryptionKey,
        value: base64.encode(key.bytes),
      );
    }
  }

  // Password hashing using SHA-256 with salt
  static String hashPassword(String password, String salt) {
    final saltedPassword = password + salt;
    final bytes = utf8.encode(saltedPassword);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // Generate salt for password hashing
  static String generateSalt() {
    final random = encrypt.Key.fromSecureRandom(16);
    return base64.encode(random.bytes);
  }

  // Encrypt sensitive data
  static Future<String> encryptData(String data) async {
    final keyString = await _secureStorage.read(key: _encryptionKey);
    if (keyString == null) throw Exception('Encryption key not found');

    final key = encrypt.Key(base64.decode(keyString));
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encrypted = encrypter.encrypt(data, iv: iv);
    return '${base64.encode(iv.bytes)}:${encrypted.base64}';
  }

  // Decrypt sensitive data
  static Future<String> decryptData(String encryptedData) async {
    final keyString = await _secureStorage.read(key: _encryptionKey);
    if (keyString == null) throw Exception('Encryption key not found');

    final parts = encryptedData.split(':');
    if (parts.length != 2) throw Exception('Invalid encrypted data format');

    final iv = encrypt.IV(base64.decode(parts[0]));
    final encrypted = encrypt.Encrypted(base64.decode(parts[1]));

    final key = encrypt.Key(base64.decode(keyString));
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    return encrypter.decrypt(encrypted, iv: iv);
  }

  // Securely store auth token
  static Future<void> saveAuthToken(String token) async {
    final encryptedToken = await encryptData(token);
    await _secureStorage.write(key: _authTokenKey, value: encryptedToken);
  }

  // Securely retrieve auth token
  static Future<String?> getAuthToken() async {
    final encryptedToken = await _secureStorage.read(key: _authTokenKey);
    if (encryptedToken == null) return null;
    return decryptData(encryptedToken);
  }

  // Securely store refresh token
  static Future<void> saveRefreshToken(String token) async {
    final encryptedToken = await encryptData(token);
    await _secureStorage.write(key: _refreshTokenKey, value: encryptedToken);
  }

  // Securely retrieve refresh token
  static Future<String?> getRefreshToken() async {
    final encryptedToken = await _secureStorage.read(key: _refreshTokenKey);
    if (encryptedToken == null) return null;
    return decryptData(encryptedToken);
  }

  // Securely store user data
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final jsonData = jsonEncode(userData);
    final encryptedData = await encryptData(jsonData);
    await _secureStorage.write(key: _userDataKey, value: encryptedData);
  }

  // Securely retrieve user data
  static Future<Map<String, dynamic>?> getUserData() async {
    final encryptedData = await _secureStorage.read(key: _userDataKey);
    if (encryptedData == null) return null;

    final jsonData = await decryptData(encryptedData);
    return jsonDecode(jsonData);
  }

  // Clear all secure data (logout)
  static Future<void> clearAllSecureData() async {
    await _secureStorage.deleteAll();
  }

  // Biometric authentication settings
  static Future<void> setBiometricEnabled(bool enabled) async {
    await _secureStorage.write(
      key: _biometricEnabledKey,
      value: enabled.toString(),
    );
  }

  static Future<bool> isBiometricEnabled() async {
    final value = await _secureStorage.read(key: _biometricEnabledKey);
    return value == 'true';
  }

  // Input validation
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  static bool isValidPassword(String password) {
    // At least 8 characters, 1 uppercase, 1 lowercase, 1 number, 1 special character
    final passwordRegex = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$',
    );
    return passwordRegex.hasMatch(password);
  }

  static bool isValidPhoneNumber(String phone) {
    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{10,}$');
    return phoneRegex.hasMatch(phone);
  }

  // Sanitize input to prevent XSS
  static String sanitizeInput(String input) {
    return input.replaceAll(RegExp(r'[<>]'), '');
  }

  // Rate limiting helper
  static DateTime? _lastRequestTime;
  static int _requestCount = 0;

  static bool shouldAllowRequest() {
    final now = DateTime.now();
    if (_lastRequestTime == null ||
        now.difference(_lastRequestTime!).inMinutes >= 1) {
      _lastRequestTime = now;
      _requestCount = 1;
      return true;
    }

    if (_requestCount >= 5) {
      // Max 5 requests per minute
      return false;
    }

    _requestCount++;
    return true;
  }
}
