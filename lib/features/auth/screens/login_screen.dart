import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app_dependencies.dart';
import '../../../shared/widgets/form_error_banner.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/widgets/responsive.dart';
import '../model/auth_validators.dart';
import '../repository/fake_auth_repository.dart';
import '../view_model/auth_view_model.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<AuthViewModel>();
    vm.clearError();
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await vm.login(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final usesFakes = context.read<AppDependencies>().usesFakes;
    final error = vm.error;
    final hasFieldErrors = error != null && error.fieldErrors.isNotEmpty;
    return Scaffold(
      key: const Key('login_screen'),
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ResponsiveCenter(
            maxWidth: 480,
            child: Form(
              key: _formKey,
              // Server-side field errors disappear as soon as the user edits.
              onChanged: () => context.read<AuthViewModel>().clearError(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Icon(Icons.pets, size: 72, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 8),
                Text('PetCare',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 24),
                if (vm.notice != null) ...[
                  FormErrorBanner(message: vm.notice!),
                  const SizedBox(height: 16),
                ],
                if (error != null && !hasFieldErrors) ...[
                  FormErrorBanner(message: error.message),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  key: const Key('login_email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                      labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                  validator: AuthValidators.email,
                  forceErrorText: error?.fieldError('email'),
                  enabled: !vm.isSubmitting,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('login_password'),
                  controller: _password,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: AuthValidators.loginPassword,
                  forceErrorText: error?.fieldError('password'),
                  enabled: !vm.isSubmitting,
                ),
                const SizedBox(height: 24),
                LoadingButton(
                  key: const Key('login_submit'),
                  label: 'Sign in',
                  isLoading: vm.isSubmitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
                TextButton(
                  key: const Key('go_register'),
                  onPressed: vm.isSubmitting
                      ? null
                      : () {
                          vm.clearError();
                          Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => const RegisterScreen()));
                        },
                  child: const Text("Don't have an account? Register"),
                ),
                if (usesFakes) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Demo mode (USE_FAKES)\n${FakeAuthRepository.demoEmail}\nstaff@petcare.test\ndriver@petcare.test\nPassword '
                    '${FakeAuthRepository.demoPassword}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
