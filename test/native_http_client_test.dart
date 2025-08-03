import 'package:flutter_test/flutter_test.dart';
import 'package:native_http_client/native_http_client.dart';
import 'package:native_http_client/native_http_client_platform_interface.dart';
import 'package:native_http_client/native_http_client_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockNativeHttpClientPlatform
    with MockPlatformInterfaceMixin
    implements NativeHttpClientPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final NativeHttpClientPlatform initialPlatform = NativeHttpClientPlatform.instance;

  test('$MethodChannelNativeHttpClient is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelNativeHttpClient>());
  });

  test('getPlatformVersion', () async {
    NativeHttpClient nativeHttpClientPlugin = NativeHttpClient();
    MockNativeHttpClientPlatform fakePlatform = MockNativeHttpClientPlatform();
    NativeHttpClientPlatform.instance = fakePlatform;

    expect(await nativeHttpClientPlugin.getPlatformVersion(), '42');
  });
}
