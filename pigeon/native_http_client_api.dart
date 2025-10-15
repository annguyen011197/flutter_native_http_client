// lib/native_http_client_api.dart

// Run `flutter pub run pigeon` to generate the necessary code after saving this file
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/native_http_client_api.dart',
    kotlinOut: 'android/src/main/kotlin/com/kst/native_http_client_api.kt',
    swiftOut: 'ios/Classes/native_http_client_api.swift',
  ),
)
@HostApi()
abstract class NativeHttpClientApi {
  @async
  HttpResponse makeRequest(HttpRequest request);
  void setup(
    String baseUrl, {
    int? connectTimeout,
    int? receiveTimeout,
    int? sendTimeout,
    Map<String, String>? defaultHeaders,
  });
}

@FlutterApi()
abstract class NativeHttpClientFlutterApi {}

class HttpRequest {
  late String url;
  late String method;
  late Map<String, String> headers;
  String? body;
}

class HttpResponse {
  int? statusCode;
  Uint8List? body;
  Map<String, String>? headers;
}
