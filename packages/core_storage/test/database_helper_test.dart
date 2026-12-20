import 'package:core_storage/core_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const Map<String, Object?> _lead = <String, Object?>{
  'userId': 'rep1',
  'id': 'lead-1',
  'name': 'Ananya Rao',
  'company': 'Rao Provision Stores',
  'phone': '+919000000001',
  'status': 'new',
  'assignedTo': 'rep1',
  'version': 1,
  'updatedAt': 1,
};

const Map<String, Object?> _change = <String, Object?>{
  'userId': 'rep1',
  'leadId': 'lead-1',
  'operation': 'create',
};

void main() {
  late String path;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = '${await getDatabasesPath()}/${DbStrings.databaseName}';
    await databaseFactory.deleteDatabase(path);
  });

  tearDownAll(() async {
    await (await DatabaseHelper().database).close();
    await databaseFactory.deleteDatabase(path);
  });

  setUp(() async {
    await SyncQueueDatabase.clear(await DatabaseHelper().database);
  });

  test('overlapping callers share one database', () async {
    final List<Database> opened = await Future.wait(<Future<Database>>[
      DatabaseHelper().database,
      DatabaseHelper().database,
    ]);
    expect(opened.first, same(opened.last));
  });

  test('leads and queued changes are saved to disk', () async {
    final Database db = await DatabaseHelper().database;
    await db.insert(LeadsQueries.tableName, _lead);
    await db.insert(SyncQueueQueries.tableName, _change);

    final Database reopened = await openDatabase(path, singleInstance: false);
    addTearDown(reopened.close);
    expect(await reopened.query(LeadsQueries.tableName), hasLength(1));
    expect(await reopened.query(SyncQueueQueries.tableName), hasLength(1));
  });

  test('clearing synced leads keeps the ones with unsent changes', () async {
    final Database db = await DatabaseHelper().database;
    await db.insert(LeadsQueries.tableName, _lead);
    await db.insert(LeadsQueries.tableName, <String, Object?>{
      ..._lead,
      'id': 'lead-2',
    });
    await db.insert(SyncQueueQueries.tableName, _change);

    await LeadsDatabase.clearSynced(db);

    final List<Map<String, Object?>> left = await db.query(
      LeadsQueries.tableName,
    );
    expect(left.single['id'], 'lead-1');
  });

  test('a search treats % and _ as plain characters', () {
    expect(LeadsQueries.namePattern(' 50%_a! '), '%50!%!_a!!%');
  });
}
