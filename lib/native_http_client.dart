// lib/native_http_client.dart

import 'dart:async';
import 'dart:typed_data';
// Generated Pigeon interface
import 'native_http_client_api.dart';

// Response class to hold HTTP response data
class NativeHttpResponse {
  final int statusCode;
  final Uint8List? body;
  final Map<String, String> headers;

  NativeHttpResponse({
    required this.statusCode,
    required this.body,
    required this.headers,
  });
}

class NativeHttpClient {
  // Singleton instance
  static final NativeHttpClient _instance = NativeHttpClient._internal();
  factory NativeHttpClient() => _instance;
  NativeHttpClient._internal();

  // Initialize the Pigeon API
  final NativeHttpClientApi _api = NativeHttpClientApi();

  // GET request
  Future<NativeHttpResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    try {
      final request = HttpRequest(
        url: url,
        method: 'GET',
        headers: headers ?? {},
      );

      final response = await _api.makeRequest(request);

      return NativeHttpResponse(
        statusCode: response.statusCode ?? 0,
        body: response.body,
        headers: response.headers ?? {},
      );
    } catch (e) {
      throw Exception('GET request failed: $e');
    }
  }

  // POST request
  Future<HttpResponse> post(
    String url, {
    Map<String, String>? headers,
    String? body,
  }) async {
    try {
      final request = HttpRequest(
        url: url,
        method: 'POST',
        headers: headers ?? {},
        body: body,
      );

      final response = await _api.makeRequest(request);

      return HttpResponse(
        statusCode: response.statusCode ?? 0,
        body: response.body,
        headers: response.headers ?? {},
      );
    } catch (e) {
      throw Exception('POST request failed: $e');
    }
  }
}
