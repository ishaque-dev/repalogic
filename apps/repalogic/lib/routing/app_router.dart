import 'dart:async';

import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repalogic/di/di.dart';
import 'package:repalogic/pages/leads_scope.dart';
import 'package:repalogic/pages/splash_page.dart';
import 'package:repalogic/routing/route_strings.dart';

abstract final class AppRouter {
  static GoRouter buildRouter({
    required AuthBloc authBloc,
    required Listenable refreshListenable,
  }) {
    return GoRouter(
      initialLocation: RouteStrings.splash,
      refreshListenable: refreshListenable,
      redirect: (BuildContext context, GoRouterState state) =>
          redirectFor(authBloc.state, state.matchedLocation),
      routes: <RouteBase>[
        GoRoute(
          path: RouteStrings.splash,
          builder: (BuildContext context, GoRouterState state) =>
              const SplashPage(),
        ),
        GoRoute(
          path: RouteStrings.login,
          builder: (BuildContext context, GoRouterState state) =>
              const LoginPage(),
        ),
        ShellRoute(
          builder: (BuildContext context, GoRouterState state, Widget child) =>
              LeadsScope(child: child),
          routes: <RouteBase>[
            GoRoute(
              path: RouteStrings.leads,
              builder: (BuildContext context, GoRouterState state) =>
                  _buildLeadsPage(context),
              routes: <RouteBase>[
                // must be above :id
                GoRoute(
                  path: RouteStrings.newLead,
                  builder: (BuildContext context, GoRouterState state) =>
                      _buildLeadForm(),
                ),
                GoRoute(
                  path: RouteStrings.lead,
                  builder: (BuildContext context, GoRouterState state) =>
                      _buildLeadForm(
                        leadId: state.pathParameters[RouteStrings.leadId],
                      ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static Widget _buildLeadsPage(BuildContext context) {
    final AuthBloc authBloc = context.read<AuthBloc>();
    final AuthState authState = authBloc.state;
    if (authState is! SessionAuthenticated) return const SizedBox.shrink();
    return LeadsPage(
      user: authState.user,
      onNewLead: () => context.go(RouteStrings.newLeadPath),
      onOpenLead: (String id) => context.go(RouteStrings.leadPath(id)),
      onSignOut: () => authBloc.add(const AuthLogoutRequested()),
    );
  }

  static Widget _buildLeadForm({String? leadId}) => BlocProvider<LeadFormCubit>(
    create: (BuildContext context) {
      final LeadFormCubit cubit = serviceLocator<LeadFormCubit>();
      unawaited(cubit.load(leadId: leadId));
      return cubit;
    },
    child: Builder(
      builder: (BuildContext context) => LeadFormPage(
        isNew: leadId == null,
        onSaved: () => context.go(RouteStrings.leads),
      ),
    ),
  );

  static String? redirectFor(AuthState authState, String location) {
    final String? destination = switch (authState) {
      AuthInitial() || SessionLoading() => RouteStrings.splash,
      SessionUnauthenticated() ||
      AuthLoading() ||
      AuthFailure() => RouteStrings.login,
      SessionAuthenticated() =>
        location == RouteStrings.splash || location == RouteStrings.login
            ? RouteStrings.leads
            : null,
      AuthLogoutFailure() => null,
    };
    return destination == location ? null : destination;
  }
}
