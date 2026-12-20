import 'package:core_ui/core_ui.dart';
import 'package:flutter/foundation.dart';

enum AppEnvironment { dev, prod }

class AppConfig {
  const AppConfig({
    required this._appTitle,
    required this._environment,
    required this._apiBaseUrl,
  });

  factory AppConfig.fromFlavor(String? flavor) {
    if (flavor == AppEnvironment.prod.name) {
      return const AppConfig(
        appTitle: AppStrings.appName,
        environment: AppEnvironment.prod,
        apiBaseUrl: 'https://api.tyrios.test',
      );
    }
    return AppConfig(
      appTitle: AppStrings.appNameDev,
      environment: AppEnvironment.dev,
      apiBaseUrl: _devApiOverride.isNotEmpty ? _devApiOverride : _mockApiUrl,
    );
  }

  static const String _devApiOverride = String.fromEnvironment('API_BASE_URL');

  // 10.0.2.2 is localhost on the android emulator
  static String get _mockApiUrl =>
      defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8080'
      : 'http://127.0.0.1:8080';

  final String _appTitle;
  final AppEnvironment _environment;
  final String _apiBaseUrl;

  String get appTitle => _appTitle;
  AppEnvironment get environment => _environment;
  String get apiBaseUrl => _apiBaseUrl;

  bool get isDev => _environment == AppEnvironment.dev;
  bool get isProd => _environment == AppEnvironment.prod;
}
