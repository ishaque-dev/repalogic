import 'dart:async';

import 'package:core_ui/core_ui.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:repalogic/di/di.dart';

class LeadsScope extends StatelessWidget {
  const LeadsScope({required this._child, super.key});

  final Widget _child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<StateStreamableSource<Object?>>>[
        BlocProvider<LeadsBloc>(
          create: (BuildContext context) =>
              serviceLocator<LeadsBloc>()..add(const LeadsStarted()),
        ),
        BlocProvider<LeadSyncCubit>(
          // sync pending changes on start
          lazy: false,
          create: (BuildContext context) {
            final LeadSyncCubit cubit = serviceLocator<LeadSyncCubit>();
            unawaited(cubit.sync());
            return cubit;
          },
        ),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (BuildContext context, AuthState state) {
          if (state is AuthLogoutFailure) {
            context.showCustomSnackBar(
              state.message,
              type: SnackBarType.error,
              backgroundColor: AppColors.card,
            );
          }
        },
        child: _child,
      ),
    );
  }
}
