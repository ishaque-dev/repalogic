import 'sync_queue_queries.dart';

abstract final class LeadsQueries {
  static const String tableName = 'leads';

  static const String leadWhere = 'userId = ? AND id = ?';
  static const String userWhere = 'userId = ?';

  static const String syncedWhere =
      '''
    NOT EXISTS (
      SELECT 1 FROM ${SyncQueueQueries.tableName} AS queue
      WHERE queue.userId = $tableName.userId AND queue.leadId = $tableName.id
    )
  ''';

  static const String _selectLeads =
      '''
    SELECT lead.*, queue.id IS NOT NULL AS isPending
    FROM $tableName AS lead
    LEFT JOIN ${SyncQueueQueries.tableName} AS queue
      ON queue.userId = lead.userId AND queue.leadId = lead.id
  ''';

  static const String selectLead =
      '$_selectLeads WHERE lead.userId = ? AND lead.id = ?';

  static const String searchLeads =
      '''
    $_selectLeads
    WHERE lead.userId = ? AND lead.name LIKE ? ESCAPE '!'
    ORDER BY lead.updatedAt DESC, lead.id
    LIMIT ?
  ''';

  static String namePattern(String search) {
    final String escaped = search.trim().replaceAllMapped(
      RegExp('[!%_]'),
      (Match match) => '!${match[0]}',
    );
    return '%$escaped%';
  }

  static const String createTable =
      '''
    CREATE TABLE IF NOT EXISTS $tableName (
      userId TEXT NOT NULL,
      id TEXT NOT NULL,
      name TEXT NOT NULL,
      company TEXT NOT NULL,
      phone TEXT NOT NULL,
      status TEXT NOT NULL,
      assignedTo TEXT NOT NULL,
      version INTEGER NOT NULL,
      updatedAt INTEGER NOT NULL,
      PRIMARY KEY (userId, id)
    )
  ''';
}
