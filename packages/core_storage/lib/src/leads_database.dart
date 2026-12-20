import 'package:sqflite/sqflite.dart';

import 'leads_queries.dart';

abstract final class LeadsDatabase {
  static Future<void> createTable(DatabaseExecutor database) async {
    await database.execute(LeadsQueries.createTable);
  }

  static Future<void> clearSynced(DatabaseExecutor database) async {
    await database.delete(
      LeadsQueries.tableName,
      where: LeadsQueries.syncedWhere,
    );
  }
}
