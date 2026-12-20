import 'package:core/core.dart';
import 'package:core_storage/core_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues(<String, String>{}));

  test('saved tokens survive a new instance until they are cleared', () async {
    const FlutterSecureStorage storage = FlutterSecureStorage();
    await TokenRepoImpl(secureStorage: storage).saveTokens(
      const AuthTokensEntity(accessToken: 'abc', refreshToken: 'xyz'),
    );

    final TokenRepoImpl repo = TokenRepoImpl(secureStorage: storage);
    final AuthTokensEntity? tokens = await repo.getTokens();
    expect(tokens?.accessToken, 'abc');
    expect(tokens?.refreshToken, 'xyz');

    await repo.clearTokens();
    expect(await repo.getTokens(), isNull);
    expect(await TokenRepoImpl(secureStorage: storage).getTokens(), isNull);
  });
}
