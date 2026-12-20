import 'package:core_ui/core_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/login_request_entity.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({
    required this._isLoading,
    required this._onSubmit,
    super.key,
  });

  final bool _isLoading;
  final ValueChanged<LoginRequestEntity> _onSubmit;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget._isLoading || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    widget._onSubmit(
      LoginRequestEntity(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          children: <Widget>[
            IndustrialTextField(
              controller: _emailController,
              label: AppStrings.email,
              hintText: AppStrings.emailHint,
              enabled: !widget._isLoading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.username],
              validator: emailValidator,
            ),
            IndustrialTextField(
              controller: _passwordController,
              label: AppStrings.password,
              hintText: AppStrings.passwordHint,
              enabled: !widget._isLoading,
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.password],
              onSubmitted: _submit,
              validator: passwordValidator,
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget._isLoading ? null : _submit,
                child: widget._isLoading
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(AppStrings.signIn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
