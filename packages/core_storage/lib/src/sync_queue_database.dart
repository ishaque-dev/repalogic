import 'package:sqflite/sqflite.dart';

import 'leads_queries.dart';
import 'sync_queue_queries.dart';

abstract final class SyncQueueDatabase {
  static Future<void> createTable(DatabaseExecutor database) async {
    await database.execute(SyncQueueQueries.createTable);
  }

  static Future<void> clear(Database database) async {
    await database.transaction((Transaction transaction) async {
      await transaction.delete(SyncQueueQueries.tableName);
      await transaction.delete(LeadsQueries.tableName);
    });
  }
}
