// Abstract class for HTTP response to decouple from Dio's Response
abstract class HttpResponse {
  final int? statusCode;
  final dynamic data;

  HttpResponse({this.statusCode, this.data});
}

// Abstract interface for HTTP client
abstract class HttpClient {
  Future<HttpResponse> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  });

  Future<HttpResponse> post(
    String url, {
    dynamic data,
    Map<String, dynamic>? headers,
  });
}
