import 'dart:developer';

import '../repositories/i_cache_manager.dart';

typedef CacheClearer = Future<void> Function();

class CacheManagerImpl implements ICacheManager {
  CacheManagerImpl({required this._dataCaches, required this._deviceRecords});

  final Map<String, CacheClearer> _dataCaches;

  final Map<String, CacheClearer> _deviceRecords;

  @override
  Future<void> clearForSignIn() => _clear(_dataCaches);

  @override
  Future<void> clearAll() =>
      _clear(<String, CacheClearer>{..._dataCaches, ..._deviceRecords});

  Future<void> _clear(Map<String, CacheClearer> clearers) async {
    await Future.wait(
      clearers.entries.map((MapEntry<String, CacheClearer> entry) async {
        try {
          await entry.value();
        } catch (error) {
          log('Unable to clear ${entry.key}: $error', name: 'cache');
        }
      }),
    );
  }
}
