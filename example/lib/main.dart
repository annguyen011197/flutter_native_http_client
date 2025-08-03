import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:native_http_client_example/http_client/app_native_http_client.dart';
import 'package:native_http_client_example/http_client/http_client.dart'
    as http_client;

import 'package:native_http_client_example/http_test_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

GetIt getIt = GetIt.instance;

void main() {
  getIt.registerFactory<http_client.HttpClient>(() => AppNativeHttpClient());
  // getIt.registerSingleton<http_client.HttpClient>(DioHttpClient());
  getIt.registerSingletonAsync<SharedPreferences>(
    () async => await SharedPreferences.getInstance(),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Native HTTP Client Example',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SafeInitializer(child: HttpTestScreen()),
    );
  }
}

class SafeInitializer extends StatelessWidget {
  final Widget child;

  const SafeInitializer({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: getIt.allReady(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return child;
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}
