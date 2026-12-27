import '../../transport/screens/driver_screen.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../home/screens/home_screen.dart';
import '../view_model/auth_view_model.dart';
import 'login_screen.dart';
import 'team_screen.dart';

/// Chooses the root screen from the session state.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthViewModel, AuthStatus>((vm) => vm.status);
    switch (status) {
      case AuthStatus.unknown:
        return const Scaffold(
          key: Key('splash'),
          body: Center(child: CircularProgressIndicator()),
        );
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        final role = context.watch<AuthViewModel>().user?.role;
        if (role == 'driver') return const DriverScreen();
        if (role == 'staff') {
          return const TeamScreen(driver: false);
        }
        return const HomeScreen();
    }
  }
}
