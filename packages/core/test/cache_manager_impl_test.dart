import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  late List<String> cleared;
  late CacheManagerImpl cacheManager;

  setUp(() {
    cleared = <String>[];
    cacheManager = CacheManagerImpl(
      dataCaches: <String, CacheClearer>{
        'broken': () async => throw StateError('broken'),
        'leads': () async => cleared.add('leads'),
      },
      deviceRecords: <String, CacheClearer>{
        'sync queue': () async => cleared.add('sync queue'),
      },
    );
  });

  test('signing in keeps unsent changes', () async {
    await cacheManager.clearForSignIn();
    expect(cleared, <String>['leads']);
  });

  test('signing out clears everything, even if one cache fails', () async {
    await cacheManager.clearAll();
    expect(cleared, unorderedEquals(<String>['leads', 'sync queue']));
  });
}
