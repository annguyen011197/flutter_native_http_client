import 'dart:convert';

enum HttpMethod { get, post, put, delete, patch }

class CachedHttpRequest {
  final String url;
  final Map<String, String>? headers;
  final Map<String, dynamic>? parameters;
  final HttpMethod method;
  final dynamic body;

  CachedHttpRequest({
    required this.url,
    this.headers,
    this.parameters,
    required this.method,
    this.body,
  });

  // Convert CachedHttpRequest to JSON-encodable Map
  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'headers': headers,
      'parameters': parameters,
      'method': method.toString().split('.').last, // Store enum as string
      'body': body,
    };
  }

  // Create CachedHttpRequest from JSON
  factory CachedHttpRequest.fromJson(Map<String, dynamic> json) {
    return CachedHttpRequest(
      url: json['url'] as String,
      headers:
          (json['headers'] as Map<String, dynamic>?)?.cast<String, String>(),
      parameters: json['parameters'] as Map<String, dynamic>?,
      method: HttpMethod.values.firstWhere(
        (e) => e.toString().split('.').last == json['method'],
        orElse: () => HttpMethod.get, // Default to GET if method is invalid
      ),
      body: json['body'],
    );
  }

  // Encode to JSON string
  String toJsonString() => jsonEncode(toJson());

  // Decode from JSON string
  static CachedHttpRequest fromJsonString(String jsonString) {
    return CachedHttpRequest.fromJson(jsonDecode(jsonString));
  }
}
