import 'package:core_ui/core_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/login_request_entity.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: AppDefaults.paddingAll20,
            child: BlocConsumer<AuthBloc, AuthState>(
              listenWhen: (AuthState previous, AuthState current) =>
                  current is AuthFailure,
              listener: (BuildContext context, AuthState state) {
                if (state is AuthFailure) {
                  context.showCustomSnackBar(
                    state.message,
                    type: SnackBarType.error,
                    backgroundColor: AppColors.card,
                  );
                }
              },
              builder: (BuildContext context, AuthState state) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextWidget.display(text: AppStrings.appName, size: 26),
                  AppDefaults.kSizedBoxHeight10,
                  TextWidget.body(
                    text: state is SessionUnauthenticated
                        ? state.message ?? AppStrings.signInSubtitle
                        : AppStrings.signInSubtitle,
                    color: AppColors.textMuted,
                  ),
                  AppDefaults.kSizedBoxHeight30,
                  LoginForm(
                    isLoading: state is AuthLoading,
                    onSubmit: (LoginRequestEntity request) => context
                        .read<AuthBloc>()
                        .add(LoginRequested(request: request)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
