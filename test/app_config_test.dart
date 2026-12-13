import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upasona/core/config/app_config.dart';

void main() {
  AppConfig r(String api, {String flavor = 'dev', bool web = false, TargetPlatform p = TargetPlatform.android}) =>
      AppConfig.resolve(apiFromEnv: api, flavorFromEnv: flavor, isWeb: web, platform: p);

  test('defaults per platform', () {
    expect(r('').apiBaseUrl, 'http://10.0.2.2:3000');
    expect(r('', web: true).apiBaseUrl, 'http://localhost:3000');
    expect(r('', p: TargetPlatform.iOS).apiBaseUrl, 'http://localhost:3000');
  });

  test('explicit url wins and loses its trailing slash', () {
    expect(r(' https://api.upasona.app/ ').apiBaseUrl, 'https://api.upasona.app');
  });

  test('flavor parsing', () {
    expect(r('', flavor: 'prod').isProd, isTrue);
    expect(r('', flavor: 'nope').flavor, Flavor.dev);
  });
}
