import 'dart:convert';
import 'dart:io';
import 'package:hiali/helpers/helpers.dart';
import 'package:http/http.dart' as http; 

class ApiHelper {
  static const String baseUrl = 'https://hiali.getseesail.com/api';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };



  // Add token to endpoint
// Add token to endpoint
static String _withToken(String endpoint) {
  final token = CacheHelper.getToken();
  if (token != null) {
    String separator = endpoint.contains('?') ? '&' : '?';
    return '$endpoint${separator}token=$token';
  }
  return endpoint;
}

  // GET
  static Future<ApiResponse> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl${_withToken(endpoint)}'),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: 'Network error occurred', data: null);
    }
  }

  static Future<ApiResponse> postMultipart(String endpoint, Map<String, dynamic> data) async {
  try {
    final token = CacheHelper.getToken();
    if (token == null) {
      return ApiResponse(
        success: false,
        message: 'No authentication token found',
        data: {},
      );
    }

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );

    // Add headers
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    // Add text fields
    data.forEach((key, value) {
      if (value is! File) {
        request.fields[key] = value.toString();
      }
    });

    // Add files
    for (var entry in data.entries) {
      if (entry.value is File) {
        var file = entry.value as File;
        request.files.add(
          await http.MultipartFile.fromPath(
            entry.key,
            file.path,
          ),
        );
      }
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    final responseData = json.decode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ApiResponse(
        success: responseData['success'] ?? true,
        message: responseData['message'] ?? 'Success',
        data: responseData,
      );
    } else {
      return ApiResponse(
        success: false,
        message: responseData['message'] ?? 'Something went wrong',
        data: responseData,
      );
    }
  } catch (e) {
    print('API Error: $e');
    return ApiResponse(
      success: false,
      message: 'Network error. Please check your connection.',
      data: {},
    );
  }
}

  // POST
  static Future<ApiResponse> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl${_withToken(endpoint)}'),
        headers: _headers,
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: 'Network error occurred', data: null);
    }
  }

  // POST without auth
  static Future<ApiResponse> postNoAuth(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: _headers,
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: 'Network error occurred', data: null);
    }
  }

  // POST with file upload
  static Future<ApiResponse> postWithFile(
    String endpoint,
    Map<String, String> fields,
    Map<String, String> files,
  ) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl${_withToken(endpoint)}'),
      );

      request.headers.addAll({'Accept': 'application/json'});
      request.fields.addAll(fields);

      for (String key in files.keys) {
        request.files.add(await http.MultipartFile.fromPath(key, files[key]!));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: 'Network error occurred', data: null);
    }
  }

  // PUT
  static Future<ApiResponse> put(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl${_withToken(endpoint)}'),
        headers: _headers,
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: 'Network error occurred', data: null);
    }
  }

  // DELETE
  static Future<ApiResponse> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl${_withToken(endpoint)}'),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: 'Network error occurred', data: null);
    }
  }

  static ApiResponse _handleResponse(http.Response response) {
    try {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse(
          success: responseData['success'] ?? true,
          message: responseData['message'] ?? 'Success',
          data: responseData,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse(
          success: false,
          message: responseData['message'] ?? 'Something went wrong',
          data: responseData,
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to parse response',
        data: null,
        statusCode: response.statusCode,
      );
    }
  }
}

class ApiResponse {
  final bool success;
  final String message;
  final dynamic data;
  final int? statusCode;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.statusCode,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json,
    );
  }
}
