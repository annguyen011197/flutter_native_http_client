import 'package:dio/dio.dart';
import 'package:native_http_client_example/http_client/http_client.dart';

class DioHttpClient extends HttpClient {
  final Dio _dio =
      Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              print('Request: ${options.method} ${options.path}');
              // Add any request interceptors here
              return handler.next(options);
            },
            onResponse: (response, handler) {
              print(
                'Response: ${response.statusCode} ${response.statusMessage}',
              );
              // Add any response interceptors here
              return handler.next(response);
            },
            onError: (DioException e, handler) {
              print('Error: ${e.message}');
              // Handle errors here
              return handler.next(e);
            },
          ),
        );
  @override
  Future<HttpResponse> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) {
    return _dio
        .get(
          url,
          queryParameters: queryParameters,
          options: Options(headers: headers),
        )
        .then((response) {
          return DioHttpResponse(
            statusCode: response.statusCode,
            data: response.data,
          );
        })
        .catchError((error) {
          // Handle DioException or other errors
          print('Get request error: $error');
          throw error; // Re-throw the error for further handling
        });
  }

  @override
  Future<HttpResponse> post(String url, {data, Map<String, dynamic>? headers}) {
    return _dio
        .post(url, data: data, options: Options(headers: headers))
        .then((response) {
          return DioHttpResponse(
            statusCode: response.statusCode,
            data: response.data,
          );
        })
        .catchError((error) {
          // Handle DioException or other errors
          print('Post request error: $error');
          throw error; // Re-throw the error for further handling
        });
  }
}

class DioHttpResponse extends HttpResponse {
  DioHttpResponse({super.statusCode, super.data});
}
