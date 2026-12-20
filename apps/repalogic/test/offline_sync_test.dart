import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';
import 'package:core_storage/core_storage.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_api/mock_api.dart';
import 'package:repalogic/config/app_config.dart';
import 'package:repalogic/di/di.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeNetworkInfo implements INetworkInfo {
  final StreamController<bool> _changes = StreamController<bool>.broadcast();
  bool _isOnline = true;

  @override
  Future<bool> get isOnline async => _isOnline;

  @override
  Stream<bool> get onStatusChanged => _changes.stream;

  void setOnline({required bool isOnline}) {
    _isOnline = isOnline;
    _changes.add(isOnline);
  }
}

void main() {
  late LeadStore store;
  late HttpServer server;
  late Directory directory;
  late _FakeNetworkInfo networkInfo;

  setUp(() async {
    store = LeadStore();
    server = await shelf_io.serve(
      MockApi(
        tokens: TokenService(accessLifetime: const Duration(seconds: 1)),
        leads: store,
      ).handler,
      InternetAddress.loopbackIPv4,
      0,
    );

    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    directory = Directory.systemTemp.createTempSync('app_test');
    await databaseFactory.setDatabasesPath(directory.path);

    await initDependencies(
      AppConfig(
        appTitle: 'Test',
        environment: AppEnvironment.dev,
        apiBaseUrl: 'http://127.0.0.1:${server.port}',
      ),
    );
    networkInfo = _FakeNetworkInfo();
    await serviceLocator.unregister<INetworkInfo>();
    serviceLocator.registerSingleton<INetworkInfo>(networkInfo);
  });

  tearDown(() async {
    await serviceLocator.reset();
    await server.close(force: true);
    directory.deleteSync(recursive: true);
  });

  test('a lead made offline reaches the server when the network returns, '
      'and signing out clears the phone', () async {
    final AuthBloc authBloc = serviceLocator<AuthBloc>()
      ..add(
        const LoginRequested(
          request: LoginRequestEntity(
            email: 'rep1@tyrios.test',
            password: mockPassword,
          ),
        ),
      );
    await authBloc.stream.firstWhere(
      (AuthState state) => state is SessionAuthenticated,
    );

    final LeadsBloc leadsBloc = serviceLocator<LeadsBloc>();
    final LeadSyncCubit syncCubit = serviceLocator<LeadSyncCubit>();
    leadsBloc.add(const LeadsStarted());
    await leadsBloc.stream.firstWhere(
      (LeadsState state) => !state.isLoading && state.leads.isNotEmpty,
    );

    networkInfo.setOnline(isOnline: false);
    final LeadEntity lead = (await serviceLocator<SaveLeadUseCase>()(
      parameters: const LeadRequestEntity(
        name: 'Offline Lead',
        company: 'No Signal Stores',
        phone: '98765 43210',
        status: LeadStatus.newLead,
      ),
    )).getOrElse((Failure failure) => throw failure);
    if (syncCubit.state.pendingCount != 1) {
      await syncCubit.stream.firstWhere(
        (LeadSyncState state) => state.pendingCount == 1,
      );
    }
    expect(store.find(lead.id), isNull);

    await Future<void>.delayed(const Duration(seconds: 2));
    networkInfo.setOnline(isOnline: true);
    await syncCubit.stream.firstWhere(
      (LeadSyncState state) => state.pendingCount == 0 && !state.isSyncing,
    );
    expect(store.find(lead.id)?.name, 'Offline Lead');
    expect(store.search(query: 'Offline Lead'), hasLength(1));

    await leadsBloc.close();
    await syncCubit.close();
    authBloc.add(const AuthLogoutRequested());
    await authBloc.stream.firstWhere(
      (AuthState state) => state is SessionUnauthenticated,
    );
    final Database database = await serviceLocator<DatabaseHelper>().database;
    expect(await database.query(LeadsQueries.tableName), isEmpty);
    await database.close();
    await authBloc.close();
  });
}
