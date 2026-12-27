import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/form_error_banner.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/widgets/responsive.dart';
import '../model/auth_validators.dart';
import '../view_model/auth_view_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  String _role = 'owner';
  bool _verify = false;
  final _code = TextEditingController();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_code, _firstName, _lastName, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<AuthViewModel>();
    vm.clearError();
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    // On success AuthGate switches to the role-specific screen and this route is popped.
    await vm.register(
      email: _email.text,
      password: _password.text,
      firstName: _firstName.text,
      lastName: _lastName.text,
      role: _role,
      code: _verify ? _code.text.trim() : null,
    );
    if (mounted && vm.error?.code == 'code_required') {
      setState(() => _verify = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final error = vm.error;
    final known = {'email', 'password', 'first_name', 'last_name'};
    final showBanner = error != null && !error.fieldErrors.keys.any(known.contains);
    String? server(String field) => error?.fieldError(field);

    return Scaffold(
      key: const Key('register_screen'),
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ResponsiveCenter(
            maxWidth: 480,
            child: Form(
              key: _formKey,
              // Server-side field errors disappear as soon as the user edits.
              onChanged: () => context.read<AuthViewModel>().clearError(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showBanner) ...[
                    FormErrorBanner(
                      message: server('team_role') ?? server('code') ?? error.message,
                    ),
                    const SizedBox(height: 16),
                  ],
                  DropdownButtonFormField<String>(
                    initialValue: _role,
                    decoration: const InputDecoration(labelText: 'Account type'),
                    items: const [
                      DropdownMenuItem(value: 'owner', child: Text('Pet owner')),
                      DropdownMenuItem(value: 'staff', child: Text('Clinic staff')),
                      DropdownMenuItem(value: 'driver', child: Text('Driver')),
                    ],
                    onChanged: vm.isSubmitting ? null : (role) => setState(() => _role = role!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('register_first_name'),
                    controller: _firstName,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'First name'),
                    validator: (v) => AuthValidators.name(v, label: 'First name'),
                    forceErrorText: server('first_name'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('register_last_name'),
                    controller: _lastName,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Last name'),
                    validator: (v) => AuthValidators.name(v, max: 150, label: 'Last name'),
                    forceErrorText: server('last_name'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('register_email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: AuthValidators.email,
                    forceErrorText: server('email'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('register_password'),
                    controller: _password,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      helperText: 'At least 8 characters, not only digits',
                    ),
                    validator: AuthValidators.newPassword,
                    forceErrorText: server('password'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('register_confirm'),
                    controller: _confirm,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(labelText: 'Confirm password'),
                    validator: (v) => v != _password.text ? 'Passwords do not match' : null,
                  ),
                  const SizedBox(height: 24),
                  if (_verify) ...[
                    TextFormField(
                      controller: _code,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Email verification code'),
                      validator: (v) =>
                          RegExp(r'^[0-9]{6}$').hasMatch(v ?? '') ? null : 'Enter six digits',
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _verify = false;
                        _code.clear();
                      }),
                      child: const Text('Change email or request another code'),
                    ),
                  ],
                  LoadingButton(
                    key: const Key('register_submit'),
                    label: 'Create account',
                    isLoading: vm.isSubmitting,
                    onPressed: _submit,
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
