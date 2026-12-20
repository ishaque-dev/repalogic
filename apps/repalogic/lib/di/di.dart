import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core/core.dart';
import 'package:core_network/core_network.dart';
import 'package:core_storage/core_storage.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:repalogic/config/app_config.dart';

final GetIt serviceLocator = GetIt.instance;

Future<void> initDependencies(AppConfig config) async {
  serviceLocator.registerSingleton<AppConfig>(config);
  _initStorage();
  _initNetwork(config);
  _initAuthDependencies();
  _initLeadsDependencies();
  await serviceLocator.allReady();
}

void _initStorage() {
  serviceLocator
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(),
    )
    ..registerLazySingleton<ITokenRepository>(
      () => TokenRepoImpl(secureStorage: serviceLocator()),
    )
    ..registerLazySingleton<DatabaseHelper>(DatabaseHelper.new)
    ..registerLazySingleton<ICacheManager>(
      () => CacheManagerImpl(
        dataCaches: <String, CacheClearer>{
          'leads': () async => LeadsDatabase.clearSynced(
            await serviceLocator<DatabaseHelper>().database,
          ),
        },
        deviceRecords: <String, CacheClearer>{
          'sync queue': () async => SyncQueueDatabase.clear(
            await serviceLocator<DatabaseHelper>().database,
          ),
        },
      ),
    );
}

void _initNetwork(AppConfig config) {
  serviceLocator
    ..registerLazySingleton<SessionExpiryNotifier>(SessionExpiryNotifier.new)
    ..registerLazySingleton<ISessionUserProvider>(
      () => SessionUserProviderImpl(
        tokenRepository: serviceLocator<ITokenRepository>(),
      ),
    )
    ..registerLazySingleton<INetworkInfo>(
      () => NetworkInfoImpl(connectivity: Connectivity()),
    )
    ..registerLazySingleton<DioService>(
      () => DioService(
        baseUrl: config.apiBaseUrl,
        tokenRepository: serviceLocator(),
        sessionExpiryNotifier: serviceLocator(),
      ),
    );
}

void _initAuthDependencies() {
  serviceLocator
    ..registerLazySingleton<IAuthRemoteDs>(
      () => AuthRemoteDsImpl(dioService: serviceLocator<DioService>()),
    )
    ..registerLazySingleton<IAuthRepository>(
      () => AuthRepoImpl(
        remoteDs: serviceLocator<IAuthRemoteDs>(),
        tokenRepository: serviceLocator<ITokenRepository>(),
      ),
    )
    ..registerLazySingleton<LoginUseCase>(
      () => LoginUseCase(authRepository: serviceLocator<IAuthRepository>()),
    )
    ..registerLazySingleton<FetchSessionUseCase>(
      () => FetchSessionUseCase(
        authRepository: serviceLocator<IAuthRepository>(),
      ),
    )
    ..registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(authRepository: serviceLocator<IAuthRepository>()),
    )
    ..registerFactory<AuthBloc>(
      () => AuthBloc(
        loginUseCase: serviceLocator<LoginUseCase>(),
        fetchSessionUseCase: serviceLocator<FetchSessionUseCase>(),
        logoutUseCase: serviceLocator<LogoutUseCase>(),
        cacheManager: serviceLocator<ICacheManager>(),
        sessionExpiryNotifier: serviceLocator<SessionExpiryNotifier>(),
      ),
    );
}

void _initLeadsDependencies() {
  serviceLocator
    ..registerLazySingleton<ILeadsRemoteDs>(
      () => LeadsRemoteDsImpl(dioService: serviceLocator<DioService>()),
    )
    ..registerLazySingleton<ILeadsLocalDs>(
      () => LeadsLocalDsImpl(databaseHelper: serviceLocator<DatabaseHelper>()),
    )
    ..registerLazySingleton<ILeadsRepository>(
      () => LeadsRepoImpl(
        remoteDs: serviceLocator<ILeadsRemoteDs>(),
        localDs: serviceLocator<ILeadsLocalDs>(),
        networkInfo: serviceLocator<INetworkInfo>(),
        sessionUserProvider: serviceLocator<ISessionUserProvider>(),
      ),
    )
    ..registerLazySingleton<ILeadSyncRepository>(
      () => LeadSyncRepoImpl(
        remoteDs: serviceLocator<ILeadsRemoteDs>(),
        localDs: serviceLocator<ILeadsLocalDs>(),
        sessionUserProvider: serviceLocator<ISessionUserProvider>(),
      ),
    )
    ..registerLazySingleton<GetSavedLeadsUseCase>(
      () =>
          GetSavedLeadsUseCase(repository: serviceLocator<ILeadsRepository>()),
    )
    ..registerLazySingleton<FetchLeadsUseCase>(
      () => FetchLeadsUseCase(repository: serviceLocator<ILeadsRepository>()),
    )
    ..registerLazySingleton<GetLeadUseCase>(
      () => GetLeadUseCase(repository: serviceLocator<ILeadsRepository>()),
    )
    ..registerLazySingleton<SaveLeadUseCase>(
      () => SaveLeadUseCase(repository: serviceLocator<ILeadsRepository>()),
    )
    ..registerLazySingleton<WatchLeadChangesUseCase>(
      () => WatchLeadChangesUseCase(
        repository: serviceLocator<ILeadsRepository>(),
      ),
    )
    ..registerLazySingleton<SyncLeadsUseCase>(
      () => SyncLeadsUseCase(repository: serviceLocator<ILeadSyncRepository>()),
    )
    ..registerLazySingleton<CountPendingChangesUseCase>(
      () => CountPendingChangesUseCase(
        repository: serviceLocator<ILeadSyncRepository>(),
      ),
    )
    ..registerFactory<LeadsBloc>(
      () => LeadsBloc(
        getSavedLeadsUseCase: serviceLocator<GetSavedLeadsUseCase>(),
        fetchLeadsUseCase: serviceLocator<FetchLeadsUseCase>(),
        watchLeadChangesUseCase: serviceLocator<WatchLeadChangesUseCase>(),
        networkInfo: serviceLocator<INetworkInfo>(),
      ),
    )
    ..registerFactory<LeadSyncCubit>(
      () => LeadSyncCubit(
        syncLeadsUseCase: serviceLocator<SyncLeadsUseCase>(),
        countPendingChangesUseCase:
            serviceLocator<CountPendingChangesUseCase>(),
        watchLeadChangesUseCase: serviceLocator<WatchLeadChangesUseCase>(),
        networkInfo: serviceLocator<INetworkInfo>(),
      ),
    )
    ..registerFactory<LeadFormCubit>(
      () => LeadFormCubit(
        getLeadUseCase: serviceLocator<GetLeadUseCase>(),
        saveLeadUseCase: serviceLocator<SaveLeadUseCase>(),
        sessionUserProvider: serviceLocator<ISessionUserProvider>(),
      ),
    );
}
