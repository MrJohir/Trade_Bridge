import 'dart:async';
import 'dart:convert';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;

class NetworkCaller {
  final int timeoutDuration = 10;

  Future<ResponseData> getRequest(
    String url, {
    String? token,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParams,
  }) async {
    Uri uri = Uri.parse(url);
    if (queryParams != null) {
      uri = uri.replace(
        queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())),
      );
    }

    // Log the final URI being requested
    AppLoggerHelper.warning('NetworkCaller GET Request URI: $uri');

    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      final response = await get(
        uri,
        headers: requestHeaders,
      ).timeout(Duration(seconds: timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> postRequest(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      final response = await post(
        Uri.parse(url),
        headers: requestHeaders,
        body: jsonEncode(body ?? {}),
      ).timeout(Duration(seconds: timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> putRequest(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      if (headers != null) ...headers,
    };

    try {
      final response = await put(
        Uri.parse(url),
        headers: requestHeaders,
        body: jsonEncode(body ?? {}),
      ).timeout(Duration(seconds: timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> patchRequest(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      final response = await patch(
        Uri.parse(url),
        headers: requestHeaders,
        body: jsonEncode(body ?? {}),
      ).timeout(Duration(seconds: timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> deleteRequest(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      final response = await delete(
        Uri.parse(url),
        headers: requestHeaders,
        body: body != null ? jsonEncode(body) : null,
      ).timeout(Duration(seconds: timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> multipartRequest(
    String url, {
    Map<String, dynamic>? fields,
    Map<String, String>? headers,
    List<http.MultipartFile>? files,
    String? token,
    String method = 'POST',
  }) async {
    Uri uri = Uri.parse(url);
    Map<String, String> requestHeaders = {
      'Content-Type': 'multipart/form-data',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      var request = http.MultipartRequest(method.toUpperCase(), uri);
      request.headers.addAll(requestHeaders);

      // Handle fields (including nested objects)
      if (fields != null) {
        // Convert nested objects to JSON strings
        final Map<String, String> flattenedFields = {};
        fields.forEach((key, value) {
          if (value is Map || value is List) {
            flattenedFields[key] = jsonEncode(value);
          } else {
            flattenedFields[key] = value.toString();
          }
        });
        request.fields.addAll(flattenedFields);
      }

      // Handle files
      if (files != null) request.files.addAll(files);

      final streamedResponse = await request.send().timeout(
        Duration(seconds: timeoutDuration),
      );
      final response = await Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  ResponseData _handleResponse(Response response) {
    AppLoggerHelper.debug('Status: ${response.statusCode}');
    AppLoggerHelper.debug('Headers: ${response.request!.headers}');
    AppLoggerHelper.debug('URL: ${response.request!.url}');
    AppLoggerHelper.debug('Body: ${response.body}');
    dynamic decoded;
    bool isJsonDecoded = false;

    try {
      decoded = jsonDecode(response.body);
      isJsonDecoded = true;
    } catch (jsonError) {
      AppLoggerHelper.error('JSON decode error: $jsonError');
      decoded = response.body;
      isJsonDecoded = false;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // For successful responses (2xx status codes)
      bool success = true;
      String errorMessage = '';

      if (isJsonDecoded && decoded is Map) {
        // Check for explicit success field (if it exists)
        // If success field exists and is false, mark as failure
        if (decoded.containsKey('success') && decoded['success'] == false) {
          success = false;
          errorMessage = decoded['message']?.toString() ?? 'Unknown error occurred';
        }
      }

      return ResponseData(
        isSuccess: success,
        statusCode: response.statusCode,
        responseData: decoded,
        errorMessage: errorMessage,
      );
    } else if (response.statusCode == 400) {
      String errorMessage = 'Bad request';
      if (isJsonDecoded && decoded is Map) {
        errorMessage = _extractErrorMessages(decoded['errorSources']);
      }
      return ResponseData(
        isSuccess: false,
        statusCode: response.statusCode,
        responseData: decoded,
        errorMessage: errorMessage,
      );
    } else if (response.statusCode == 401) {
      return ResponseData(
        isSuccess: false,
        statusCode: 401,
        responseData: decoded,
        errorMessage: 'Unauthorized request',
      );
    } else if (response.statusCode == 403) {
      return ResponseData(
        isSuccess: false,
        statusCode: 403,
        responseData: decoded,
        errorMessage: 'Forbidden request',
      );
    } else if (response.statusCode == 500) {
      String errorMessage = 'Server error occurred';
      if (isJsonDecoded && decoded is Map) {
        errorMessage =
            decoded['message']?.toString() ?? 'Server error occurred';
      }
      return ResponseData(
        isSuccess: false,
        statusCode: 500,
        responseData: decoded,
        errorMessage: errorMessage,
      );
    } else {
      String errorMessage = 'Unknown error occurred';
      if (isJsonDecoded && decoded is Map) {
        errorMessage =
            decoded['message']?.toString() ?? 'Unknown error occurred';
      }
      return ResponseData(
        isSuccess: false,
        statusCode: response.statusCode,
        responseData: decoded,
        errorMessage: errorMessage,
      );
    }
  }

  String _extractErrorMessages(dynamic errorSources) {
    if (errorSources is List) {
      return errorSources
          .map(
            (e) => e is Map
                ? (e['message']?.toString() ?? 'Unknown error')
                : 'Unknown error',
          )
          .join(', ');
    }
    return 'Validation error';
  }

  ResponseData _handleError(dynamic error) {
    AppLoggerHelper.error('Request error', error);
    if (error is TimeoutException) {
      return ResponseData(
        isSuccess: false,
        statusCode: 408,
        responseData: '',
        errorMessage: 'Request timeout',
      );
    }
    return ResponseData(
      isSuccess: false,
      statusCode: 500,
      responseData: '',
      errorMessage: error.toString(),
    );
  }
}
