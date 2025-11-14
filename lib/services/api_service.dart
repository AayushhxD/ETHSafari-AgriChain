import 'dart:convert';
import 'dart:io';
import 'package:http/io_client.dart';
import '../services/security_service.dart';

class ApiService {
  static const String baseUrl =
      'https://your-api-domain.com/api'; // Use HTTPS in production
  static const int _timeoutSeconds = 30;

  // Create HTTP client with security configurations
  static HttpClient _createSecureHttpClient() {
    final client = HttpClient();
    client.badCertificateCallback = (
      X509Certificate cert,
      String host,
      int port,
    ) {
      // In production, implement proper certificate validation
      // For now, accept all certificates (NOT RECOMMENDED FOR PRODUCTION)
      return true;
    };
    return client;
  }

  static final HttpClient _httpClient = _createSecureHttpClient();
  static final IOClient _ioClient = IOClient(_httpClient);

  // Get authorization headers
  static Future<Map<String, String>> _getHeaders() async {
    final token = await SecurityService.getAuthToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      'X-Requested-With': 'XMLHttpRequest', // CSRF protection
    };
  }

  // Rate limiting check
  static bool _checkRateLimit() {
    return SecurityService.shouldAllowRequest();
  }

  static Future<void> signup(
    String name,
    String email,
    String password,
    String userType,
  ) async {
    if (!_checkRateLimit()) {
      throw Exception('Too many requests. Please try again later.');
    }

    // Validate inputs
    if (!SecurityService.isValidEmail(email)) {
      throw Exception('Invalid email format');
    }
    if (!SecurityService.isValidPassword(password)) {
      throw Exception(
        'Password must be at least 8 characters with uppercase, lowercase, number and special character',
      );
    }

    // Sanitize inputs
    final sanitizedName = SecurityService.sanitizeInput(name);
    final sanitizedEmail = SecurityService.sanitizeInput(email);

    final headers = await _getHeaders();
    final response = await _ioClient
        .post(
          Uri.parse('$baseUrl/auth/signup'),
          headers: headers,
          body: jsonEncode({
            'name': sanitizedName,
            'email': sanitizedEmail,
            'password': password, // Password will be hashed on server
            'role': userType,
          }),
        )
        .timeout(const Duration(seconds: _timeoutSeconds));

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data.containsKey('token')) {
        await SecurityService.saveAuthToken(data['token']);
      }
      if (data.containsKey('refreshToken')) {
        await SecurityService.saveRefreshToken(data['refreshToken']);
      }
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Signup failed');
    }
  }

  static Future<void> login(String email, String password) async {
    if (!_checkRateLimit()) {
      throw Exception('Too many requests. Please try again later.');
    }

    // Validate inputs
    if (!SecurityService.isValidEmail(email)) {
      throw Exception('Invalid email format');
    }

    // Sanitize inputs
    final sanitizedEmail = SecurityService.sanitizeInput(email);

    final headers = await _getHeaders();
    final response = await _ioClient
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: headers,
          body: jsonEncode({'email': sanitizedEmail, 'password': password}),
        )
        .timeout(const Duration(seconds: _timeoutSeconds));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data.containsKey('token')) {
        await SecurityService.saveAuthToken(data['token']);
      }
      if (data.containsKey('refreshToken')) {
        await SecurityService.saveRefreshToken(data['refreshToken']);
      }
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Login failed');
    }
  }

  static Future<List<dynamic>> getCrops() async {
    if (!_checkRateLimit()) {
      throw Exception('Too many requests. Please try again later.');
    }

    final headers = await _getHeaders();
    final response = await _ioClient
        .get(Uri.parse('$baseUrl/crop'), headers: headers)
        .timeout(const Duration(seconds: _timeoutSeconds));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      // Token expired, try to refresh
      await _refreshToken();
      return getCrops(); // Retry with new token
    } else {
      throw Exception('Failed to load crops');
    }
  }

  static Future<Map<String, dynamic>> predictAI(
    String cropType,
    String region,
  ) async {
    if (!_checkRateLimit()) {
      throw Exception('Too many requests. Please try again later.');
    }

    // Sanitize inputs
    final sanitizedCropType = SecurityService.sanitizeInput(cropType);
    final sanitizedRegion = SecurityService.sanitizeInput(region);

    final headers = await _getHeaders();
    final response = await _ioClient
        .post(
          Uri.parse('$baseUrl/ai/predict'),
          headers: headers,
          body: jsonEncode({
            'cropType': sanitizedCropType,
            'region': sanitizedRegion,
          }),
        )
        .timeout(const Duration(seconds: _timeoutSeconds));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      await _refreshToken();
      return predictAI(cropType, region); // Retry with new token
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Prediction failed');
    }
  }

  static Future<Map<String, dynamic>> getProfile() async {
    if (!_checkRateLimit()) {
      throw Exception('Too many requests. Please try again later.');
    }

    final headers = await _getHeaders();
    final response = await _ioClient
        .get(Uri.parse('$baseUrl/auth/profile'), headers: headers)
        .timeout(const Duration(seconds: _timeoutSeconds));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      await _refreshToken();
      return getProfile(); // Retry with new token
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to get profile');
    }
  }

  // Token refresh functionality
  static Future<void> _refreshToken() async {
    try {
      final refreshToken = await SecurityService.getRefreshToken();
      if (refreshToken == null) {
        throw Exception('No refresh token available');
      }

      final response = await _ioClient
          .post(
            Uri.parse('$baseUrl/auth/refresh'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.containsKey('token')) {
          await SecurityService.saveAuthToken(data['token']);
        }
        if (data.containsKey('refreshToken')) {
          await SecurityService.saveRefreshToken(data['refreshToken']);
        }
      } else {
        // Refresh failed, clear tokens
        await SecurityService.clearAllSecureData();
        throw Exception('Session expired. Please login again.');
      }
    } catch (e) {
      await SecurityService.clearAllSecureData();
      throw Exception('Session expired. Please login again.');
    }
  }

  // Logout - clear all secure data
  static Future<void> logout() async {
    try {
      final headers = await _getHeaders();
      await _ioClient
          .post(Uri.parse('$baseUrl/auth/logout'), headers: headers)
          .timeout(const Duration(seconds: _timeoutSeconds));
    } catch (e) {
      // Even if logout request fails, clear local data
      print('Logout request failed, but clearing local data');
    } finally {
      await SecurityService.clearAllSecureData();
    }
  }

  // Legacy methods for backward compatibility (deprecated)
  @deprecated
  static Future<String?> getToken() async {
    return SecurityService.getAuthToken();
  }
}
