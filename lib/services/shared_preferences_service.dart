import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  // User session keys
  static const String _userIdKey = 'user_id';
  static const String _userRoleKey = 'user_role';
  static const String _userEmailKey = 'user_email';
  static const String _userNameKey = 'user_name';
  static const String _isLoggedInKey = 'is_logged_in';

  // Wallet keys
  static const String _walletConnectedKey = 'wallet_connected';
  static const String _walletTypeKey = 'wallet_type';
  static const String _walletAddressKey = 'wallet_address';

  static SharedPreferences? _prefs;

  // Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ==================== User Session Methods ====================

  // Save user session data
  static Future<void> saveUserSession({
    required String userId,
    required String role,
    required String email,
    required String name,
  }) async {
    await _prefs?.setString(_userIdKey, userId);
    await _prefs?.setString(_userRoleKey, role);
    await _prefs?.setString(_userEmailKey, email);
    await _prefs?.setString(_userNameKey, name);
    await _prefs?.setBool(_isLoggedInKey, true);
  }

  // Get user ID
  static String? getUserId() {
    return _prefs?.getString(_userIdKey);
  }

  // Get user role
  static String? getUserRole() {
    return _prefs?.getString(_userRoleKey);
  }

  // Get user email
  static String? getUserEmail() {
    return _prefs?.getString(_userEmailKey);
  }

  // Get user name
  static String? getUserName() {
    return _prefs?.getString(_userNameKey);
  }

  // Check if user is logged in
  static bool isLoggedIn() {
    return _prefs?.getBool(_isLoggedInKey) ?? false;
  }

  // Get all user session data
  static Map<String, String?> getUserSessionData() {
    return {
      'userId': getUserId(),
      'role': getUserRole(),
      'email': getUserEmail(),
      'name': getUserName(),
    };
  }

  // Clear user session (logout)
  static Future<void> clearUserSession() async {
    await _prefs?.remove(_userIdKey);
    await _prefs?.remove(_userRoleKey);
    await _prefs?.remove(_userEmailKey);
    await _prefs?.remove(_userNameKey);
    await _prefs?.setBool(_isLoggedInKey, false);
  }

  // ==================== Wallet Methods ====================

  // Save wallet connection data
  static Future<void> saveWalletData({
    required String walletType,
    required String address,
  }) async {
    await _prefs?.setBool(_walletConnectedKey, true);
    await _prefs?.setString(_walletTypeKey, walletType);
    await _prefs?.setString(_walletAddressKey, address);
  }

  // Get wallet connection status
  static bool isWalletConnected() {
    return _prefs?.getBool(_walletConnectedKey) ?? false;
  }

  // Get wallet type
  static String? getWalletType() {
    return _prefs?.getString(_walletTypeKey);
  }

  // Get wallet address
  static String? getWalletAddress() {
    return _prefs?.getString(_walletAddressKey);
  }

  // Save wallet address
  static Future<void> saveWalletAddress(String address) async {
    await _prefs?.setString(_walletAddressKey, address);
  }

  // Get all wallet data
  static Map<String, dynamic> getWalletData() {
    return {
      'connected': isWalletConnected(),
      'walletType': getWalletType(),
      'address': getWalletAddress(),
    };
  }

  // Clear wallet data (disconnect)
  static Future<void> clearWalletData() async {
    await _prefs?.remove(_walletConnectedKey);
    await _prefs?.remove(_walletTypeKey);
    await _prefs?.remove(_walletAddressKey);
  }

  // ==================== Utility Methods ====================

  // Check if a specific key exists
  static bool containsKey(String key) {
    return _prefs?.containsKey(key) ?? false;
  }

  // Clear all preferences
  static Future<void> clearAll() async {
    await _prefs?.clear();
  }

  // Remove specific key
  static Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }

  // Save custom string value
  static Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  // Get custom string value
  static String? getString(String key) {
    return _prefs?.getString(key);
  }

  // Save custom int value
  static Future<void> setInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }

  // Get custom int value
  static int? getInt(String key) {
    return _prefs?.getInt(key);
  }

  // Save custom bool value
  static Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  // Get custom bool value
  static bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  // Save custom double value
  static Future<void> setDouble(String key, double value) async {
    await _prefs?.setDouble(key, value);
  }

  // Get custom double value
  static double? getDouble(String key) {
    return _prefs?.getDouble(key);
  }

  // Save custom string list value
  static Future<void> setStringList(String key, List<String> value) async {
    await _prefs?.setStringList(key, value);
  }

  // Get custom string list value
  static List<String>? getStringList(String key) {
    return _prefs?.getStringList(key);
  }

  // Get all keys
  static Set<String> getAllKeys() {
    return _prefs?.getKeys() ?? {};
  }

  // Reload preferences from disk
  static Future<void> reload() async {
    await _prefs?.reload();
  }
}
