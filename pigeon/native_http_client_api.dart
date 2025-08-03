// lib/native_http_client_api.dart

// Run `flutter pub run pigeon` to generate the necessary code after saving this file
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/native_http_client_api.dart',
    kotlinOut: 'android/src/main/kotlin/com/kst/native_http_client_api.kt',
  ),
)
@HostApi()
abstract class NativeHttpClientApi {
  HttpResponse makeRequest(HttpRequest request);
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
