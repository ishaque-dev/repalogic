import 'dart:async';

import 'package:core/core.dart';
import 'package:core_storage/core_storage.dart';
import 'package:sqflite/sqflite.dart';

import '../data_sources/i_leads_local_ds.dart';
import '../models/lead_model.dart';
import '../models/pending_change_model.dart';

class LeadsLocalDsImpl implements ILeadsLocalDs {
  final DatabaseHelper _databaseHelper;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  LeadsLocalDsImpl({required this._databaseHelper});

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<LeadModel>> getLeads({
    required String userId,
    required String search,
    required int limit,
  }) => _read((Database database) async {
    final List<Map<String, Object?>> rows = await database.rawQuery(
      LeadsQueries.searchLeads,
      <Object?>[userId, LeadsQueries.namePattern(search), limit],
    );
    return rows.map(LeadModel.fromDatabaseMap).toList(growable: false);
  });

  @override
  Future<LeadModel?> getLead({required String userId, required String id}) =>
      _read((Database database) => _findLead(database, userId, id));

  @override
  Future<Map<String, int>> getVersions({required String userId}) =>
      _read((Database database) => _findVersions(database, userId));

  @override
  Future<void> cacheLeads({
    required String userId,
    required List<LeadModel> leads,
    required Map<String, int> knownVersions,
  }) => _write((Transaction transaction) async {
    final Map<String, int> versions = await _findVersions(transaction, userId);
    final List<Map<String, Object?>> queue = await transaction.query(
      SyncQueueQueries.tableName,
      columns: <String>['leadId'],
      where: SyncQueueQueries.userWhere,
      whereArgs: <Object?>[userId],
    );
    final Set<Object?> pendingIds = <Object?>{
      for (final Map<String, Object?> row in queue) row['leadId'],
    };
    for (final LeadModel lead in leads) {
      final bool changedSince = versions[lead.id] != knownVersions[lead.id];
      if (changedSince || pendingIds.contains(lead.id)) continue;
      await _putLead(transaction, userId, lead);
    }
  });

  @override
  Future<void> saveChange({
    required String userId,
    required LeadModel lead,
    required bool isNew,
  }) async {
    await _write((Transaction transaction) async {
      final List<Map<String, Object?>> waiting = await transaction.query(
        SyncQueueQueries.tableName,
        where: SyncQueueQueries.leadWhere,
        whereArgs: <Object?>[userId, lead.id],
      );
      final Object operation = waiting.isNotEmpty
          ? waiting.first['operation']!
          : isNew
          ? SyncQueueQueries.createOperation
          : SyncQueueQueries.updateOperation;

      await _putLead(transaction, userId, lead);
      await transaction.insert(SyncQueueQueries.tableName, <String, Object?>{
        'userId': userId,
        'leadId': lead.id,
        'operation': operation,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
    _changes.add(null);
  }

  @override
  Future<PendingChangeModel?> getNextChange({required String userId}) =>
      _read((Database database) async {
        final List<Map<String, Object?>> rows = await database.query(
          SyncQueueQueries.tableName,
          where: SyncQueueQueries.userWhere,
          whereArgs: <Object?>[userId],
          orderBy: SyncQueueQueries.oldestFirst,
          limit: 1,
        );
        if (rows.isEmpty) return null;
        final Map<String, Object?> row = rows.first;
        final LeadModel? lead = await _findLead(
          database,
          userId,
          row['leadId']! as String,
        );
        if (lead == null) throw StateError('A queued lead is missing.');
        return PendingChangeModel(
          queueId: row['id']! as int,
          isCreate: row['operation'] == SyncQueueQueries.createOperation,
          lead: lead,
        );
      });

  @override
  Future<int> countChanges({required String userId}) =>
      _read((Database database) async {
        final List<Map<String, Object?>> rows = await database.query(
          SyncQueueQueries.tableName,
          columns: <String>['COUNT(*) AS total'],
          where: SyncQueueQueries.userWhere,
          whereArgs: <Object?>[userId],
        );
        return rows.first['total']! as int;
      });

  @override
  Future<void> completeChange({
    required String userId,
    required PendingChangeModel change,
    required LeadModel serverLead,
  }) async {
    await _write((Transaction transaction) async {
      if (await _removeFromQueue(transaction, change)) {
        await _putLead(transaction, userId, serverLead);
        return;
      }
      // lead was edited again while sending
      await transaction.update(
        SyncQueueQueries.tableName,
        <String, Object?>{'operation': SyncQueueQueries.updateOperation},
        where: SyncQueueQueries.leadWhere,
        whereArgs: <Object?>[userId, serverLead.id],
      );
      await transaction.update(
        LeadsQueries.tableName,
        <String, Object?>{'version': serverLead.version},
        where: LeadsQueries.leadWhere,
        whereArgs: <Object?>[userId, serverLead.id],
      );
    });
    _changes.add(null);
  }

  @override
  Future<void> discardChange({
    required String userId,
    required PendingChangeModel change,
    LeadModel? serverLead,
  }) async {
    await _write((Transaction transaction) async {
      if (!await _removeFromQueue(transaction, change)) return;
      if (serverLead != null) {
        await _putLead(transaction, userId, serverLead);
        return;
      }
      await transaction.delete(
        LeadsQueries.tableName,
        where: LeadsQueries.leadWhere,
        whereArgs: <Object?>[userId, change.lead.id],
      );
    });
    _changes.add(null);
  }

  Future<bool> _removeFromQueue(
    DatabaseExecutor database,
    PendingChangeModel change,
  ) async {
    final int removed = await database.delete(
      SyncQueueQueries.tableName,
      where: SyncQueueQueries.idWhere,
      whereArgs: <Object?>[change.queueId],
    );
    return removed > 0;
  }

  Future<LeadModel?> _findLead(
    DatabaseExecutor database,
    String userId,
    String id,
  ) async {
    final List<Map<String, Object?>> rows = await database.rawQuery(
      LeadsQueries.selectLead,
      <Object?>[userId, id],
    );
    return rows.isEmpty ? null : LeadModel.fromDatabaseMap(rows.first);
  }

  Future<Map<String, int>> _findVersions(
    DatabaseExecutor database,
    String userId,
  ) async {
    final List<Map<String, Object?>> rows = await database.query(
      LeadsQueries.tableName,
      columns: <String>['id', 'version'],
      where: LeadsQueries.userWhere,
      whereArgs: <Object?>[userId],
    );
    return <String, int>{
      for (final Map<String, Object?> row in rows)
        row['id']! as String: row['version']! as int,
    };
  }

  Future<void> _putLead(
    DatabaseExecutor database,
    String userId,
    LeadModel lead,
  ) async {
    await database.insert(
      LeadsQueries.tableName,
      lead.toDatabaseMap(userId: userId),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<T> _read<T>(Future<T> Function(Database database) action) async {
    try {
      return await action(await _databaseHelper.database);
    } catch (error) {
      throw CacheReadFailure(cause: error);
    }
  }

  Future<void> _write(
    Future<void> Function(Transaction transaction) action,
  ) async {
    try {
      final Database database = await _databaseHelper.database;
      await database.transaction(action);
    } catch (error) {
      throw CacheWriteFailure(cause: error);
    }
  }
}
