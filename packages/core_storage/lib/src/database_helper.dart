import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'db_strings.dart';
import 'leads_database.dart';
import 'sync_queue_database.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDb();

  Future<Database> _openDb() async {
    final String path = join(await getDatabasesPath(), DbStrings.databaseName);
    return openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) => _createTables(db),
    );
  }

  Future<void> _createTables(DatabaseExecutor db) async {
    await LeadsDatabase.createTable(db);
    await SyncQueueDatabase.createTable(db);
  }
}
