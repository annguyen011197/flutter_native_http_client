import 'package:native_http_client/native_http_client.dart'
    as native_http_client;
import 'package:native_http_client_example/http_client/http_client.dart';

class NativeHttpResponse extends HttpResponse {
  NativeHttpResponse({super.statusCode, super.data});
}

class AppNativeHttpClient implements HttpClient {
  final native_http_client.NativeHttpClient _nativeHttpClient =
      native_http_client.NativeHttpClient("");

  @override
  Future<HttpResponse> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) {
    final finalUrl =
        Uri.parse(url).replace(queryParameters: queryParameters).toString();
    return _nativeHttpClient
        .get(
          finalUrl,
          headers: headers?.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
        )
        .then((r) {
          return NativeHttpResponse(statusCode: r.statusCode, data: r.body);
        })
        .catchError((error) {
          print('Get request error: $error');
          throw error; // Re-throw the error for further handling
        });
  }

  @override
  Future<HttpResponse> post(String url, {data, Map<String, dynamic>? headers}) {
    return _nativeHttpClient
        .post(
          url,
          headers: headers?.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
          body: data,
        )
        .then((r) {
          return NativeHttpResponse(statusCode: r.statusCode, data: r.body);
        })
        .catchError((error) {
          print('Post request error: $error');
          throw error; // Re-throw the error for further handling
        });
  }
}
