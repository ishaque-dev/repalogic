abstract final class SyncQueueQueries {
  static const String tableName = 'sync_queue';

  static const String createOperation = 'create';
  static const String updateOperation = 'update';

  static const String idWhere = 'id = ?';
  static const String userWhere = 'userId = ?';
  static const String leadWhere = 'userId = ? AND leadId = ?';
  static const String oldestFirst = 'id';

  // one entry per lead
  static const String createTable =
      '''
    CREATE TABLE IF NOT EXISTS $tableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      userId TEXT NOT NULL,
      leadId TEXT NOT NULL,
      operation TEXT NOT NULL,
      UNIQUE (userId, leadId)
    )
  ''';
}
