import 'dart:async';

import 'package:core_ui/core_ui.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repalogic/config/app_config.dart';
import 'package:repalogic/di/di.dart';
import 'package:repalogic/routing/app_router.dart';
import 'package:repalogic/routing/go_router_refresh_stream.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies(AppConfig.fromFlavor(appFlavor));
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthBloc _authBloc;
  late final GoRouterRefreshStream _authRefresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = serviceLocator<AuthBloc>();
    _authRefresh = GoRouterRefreshStream(stream: _authBloc.stream);
    _router = AppRouter.buildRouter(
      authBloc: _authBloc,
      refreshListenable: _authRefresh,
    );
    _authBloc.add(const SessionCheckRequested());
  }

  @override
  void dispose() {
    _router.dispose();
    _authRefresh.dispose();
    unawaited(_authBloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>.value(
      value: _authBloc,
      child: MaterialApp.router(
        title: serviceLocator<AppConfig>().appTitle,
        theme: AppTheme.dark,
        routerConfig: _router,
      ),
    );
  }
}
