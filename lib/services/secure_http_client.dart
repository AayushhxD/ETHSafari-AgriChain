import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import '../services/security_service.dart';
import '../services/session_manager.dart';

class SecureHttpClient {
  static const String baseUrl =
      'https://your-api-domain.com/api'; // Use HTTPS in production
  static const int _timeoutSeconds = 30;

  static final HttpClient _httpClient = _createSecureHttpClient();
  static final IOClient _ioClient = IOClient(_httpClient);

  // Create HTTP client with security configurations
  static HttpClient _createSecureHttpClient() {
    final client = HttpClient();
    client.badCertificateCallback = (
      X509Certificate cert,
      String host,
      int port,
    ) {
      // In production, implement proper certificate validation
      // For development only - accept all certificates
      return host == 'localhost' || host.contains('your-api-domain.com');
    };
    client.connectionTimeout = const Duration(seconds: _timeoutSeconds);
    return client;
  }

  // Get secure headers with authentication
  static Future<Map<String, String>> _getSecureHeaders() async {
    final token = await SecurityService.getAuthToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': token != null ? 'Bearer $token' : '',
      'X-Requested-With': 'XMLHttpRequest', // CSRF protection
      'X-Client-Version': '1.0.0',
      'X-Platform': Platform.operatingSystem,
    };
  }

  // Generic GET request with security
  static Future<Map<String, dynamic>> get(String endpoint) async {
    if (!SecurityService.shouldAllowRequest()) {
      throw Exception('Rate limit exceeded. Please try again later.');
    }

    final headers = await _getSecureHeaders();
    final url = '$baseUrl$endpoint';

    try {
      final response = await _ioClient
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: _timeoutSeconds));

      return await _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Generic POST request with security
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    if (!SecurityService.shouldAllowRequest()) {
      throw Exception('Rate limit exceeded. Please try again later.');
    }

    final headers = await _getSecureHeaders();
    final url = '$baseUrl$endpoint';

    try {
      final response = await _ioClient
          .post(Uri.parse(url), headers: headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: _timeoutSeconds));

      return await _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Generic PUT request with security
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    if (!SecurityService.shouldAllowRequest()) {
      throw Exception('Rate limit exceeded. Please try again later.');
    }

    final headers = await _getSecureHeaders();
    final url = '$baseUrl$endpoint';

    try {
      final response = await _ioClient
          .put(Uri.parse(url), headers: headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: _timeoutSeconds));

      return await _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Generic DELETE request with security
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    if (!SecurityService.shouldAllowRequest()) {
      throw Exception('Rate limit exceeded. Please try again later.');
    }

    final headers = await _getSecureHeaders();
    final url = '$baseUrl$endpoint';

    try {
      final response = await _ioClient
          .delete(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: _timeoutSeconds));

      return await _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Handle HTTP response with security checks
  static Future<Map<String, dynamic>> _handleResponse(
    http.Response response,
  ) async {
    final statusCode = response.statusCode;
    final responseBody = response.body;

    // Log security events
    if (statusCode >= 400) {
      print('Security Event: HTTP $statusCode - ${response.request?.url}');
    }

    switch (statusCode) {
      case 200:
      case 201:
        try {
          return jsonDecode(responseBody);
        } catch (e) {
          throw Exception('Invalid response format');
        }

      case 401:
        // Token expired or invalid
        await SessionManager().logout();
        throw Exception('Authentication required. Please login again.');

      case 403:
        throw Exception('Access denied. Insufficient permissions.');

      case 429:
        throw Exception('Too many requests. Please try again later.');

      case 500:
      case 502:
      case 503:
      case 504:
        throw Exception('Server error. Please try again later.');

      default:
        if (statusCode >= 400) {
          try {
            final errorData = jsonDecode(responseBody);
            throw Exception(errorData['message'] ?? 'Request failed');
          } catch (e) {
            throw Exception('Request failed with status $statusCode');
          }
        }
        return {};
    }
  }

  // Handle errors with security logging
  static Exception _handleError(dynamic error) {
    print('Secure HTTP Error: $error');

    if (error is SocketException) {
      return Exception(
        'Network connection error. Please check your internet connection.',
      );
    } else if (error is HttpException) {
      return Exception('HTTP error: ${error.message}');
    } else if (error is FormatException) {
      return Exception('Invalid response format from server.');
    } else if (error is TimeoutException) {
      return Exception('Request timed out. Please try again.');
    } else {
      return Exception('An unexpected error occurred. Please try again.');
    }
  }

  // Upload file securely
  static Future<Map<String, dynamic>> uploadFile(
    String endpoint,
    String filePath,
    String fieldName,
  ) async {
    if (!SecurityService.shouldAllowRequest()) {
      throw Exception('Rate limit exceeded. Please try again later.');
    }

    final headers = await _getSecureHeaders();
    // Remove content-type for multipart
    headers.remove('Content-Type');

    final url = '$baseUrl$endpoint';

    try {
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(headers);
      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return await _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Health check
  static Future<bool> healthCheck() async {
    try {
      final response = await _ioClient
          .get(
            Uri.parse('$baseUrl/health'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
