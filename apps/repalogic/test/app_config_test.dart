import 'package:flutter_test/flutter_test.dart';
import 'package:repalogic/config/app_config.dart';

void main() {
  test('each flavour has its own name and API', () {
    final AppConfig dev = AppConfig.fromFlavor('dev');
    final AppConfig prod = AppConfig.fromFlavor('prod');

    expect(dev.isDev, isTrue);
    expect(prod.isProd, isTrue);
    expect(dev.appTitle, isNot(prod.appTitle));
    expect(dev.apiBaseUrl, isNot(prod.apiBaseUrl));
  });

  test('a build without a flavour never uses production', () {
    expect(AppConfig.fromFlavor(null).isDev, isTrue);
  });
}
