import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_controller.dart';
import '../../../shared/formatters.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../../shared/widgets/responsive.dart';
import '../../auth/view_model/auth_view_model.dart';
import 'about_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthViewModel>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Sign out?',
      message: 'Your saved session will be removed from this device.',
      confirmLabel: 'Sign out',
    );
    if (confirmed) await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final theme = context.watch<ThemeController>();
    final user = auth.user;
    return Scaffold(
      key: const Key('profile_screen'),
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ResponsiveCenter(
            maxWidth: 640,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (user != null)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(user.initials)),
                    title: Text(user.fullName),
                    subtitle: Text('${user.email}\nRole: ${capitalize(user.role)}'),
                    isThreeLine: true,
                  ),
                ),
              const SizedBox(height: 16),
              Card(
                child: Column(children: [
                  SwitchListTile(
                    key: const Key('theme_system'),
                    title: const Text('Use system theme'),
                    value: theme.mode == ThemeMode.system,
                    onChanged: (v) => theme.setMode(v
                        ? ThemeMode.system
                        : (Theme.of(context).brightness == Brightness.dark
                            ? ThemeMode.dark
                            : ThemeMode.light)),
                  ),
                  SwitchListTile(
                    key: const Key('theme_dark'),
                    title: const Text('Dark mode'),
                    value: theme.mode == ThemeMode.dark ||
                        (theme.mode == ThemeMode.system &&
                            Theme.of(context).brightness == Brightness.dark),
                    onChanged: theme.mode == ThemeMode.system
                        ? null
                        : (v) => theme.setMode(v ? ThemeMode.dark : ThemeMode.light),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  key: const Key('open_about'),
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About PetCare'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context)
                      .push<void>(MaterialPageRoute(builder: (_) => const AboutScreen())),
                ),
              ),
              const SizedBox(height: 24),
              LoadingButton(
                key: const Key('sign_out'),
                label: 'Sign out',
                icon: Icons.logout,
                isLoading: auth.isSubmitting,
                onPressed: () => _signOut(context),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
