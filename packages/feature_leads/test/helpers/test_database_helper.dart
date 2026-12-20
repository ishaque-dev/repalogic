import 'dart:io';

import 'package:core_storage/core_storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class TestDatabaseHelper implements DatabaseHelper {
  final Directory _directory;
  Future<Database>? _opened;

  TestDatabaseHelper()
    : _directory = Directory.systemTemp.createTempSync('leads_test');

  @override
  Future<Database> get database => _opened ??= databaseFactoryFfi.openDatabase(
    '${_directory.path}/test.db',
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (Database db, int version) async {
        await LeadsDatabase.createTable(db);
        await SyncQueueDatabase.createTable(db);
      },
    ),
  );

  Future<void> restart() async {
    await (await database).close();
    _opened = null;
  }

  Future<void> delete() async {
    await restart();
    _directory.deleteSync(recursive: true);
  }
}
