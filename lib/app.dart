import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/screens/auth_gate.dart';
import 'features/auth/view_model/auth_view_model.dart';

class PetCareApp extends StatefulWidget {
  const PetCareApp({super.key, required this.dependencies, this.themeController});

  final AppDependencies dependencies;
  final ThemeController? themeController;

  @override
  State<PetCareApp> createState() => _PetCareAppState();
}

class _PetCareAppState extends State<PetCareApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AuthViewModel _auth;
  late final ThemeController _theme;
  AuthStatus _lastStatus = AuthStatus.unknown;

  @override
  void initState() {
    super.initState();
    final deps = widget.dependencies;
    _theme = widget.themeController ?? (ThemeController(deps.settings)..load());
    _auth = AuthViewModel(deps.auth, deps.sessionEvents)..addListener(_onAuthChanged);
    _auth.restoreSession();
  }

  /// Login, logout and forced 401 sign-out all return to the root route,
  /// where AuthGate shows the right screen.
  void _onAuthChanged() {
    if (_auth.status == _lastStatus) return;
    _lastStatus = _auth.status;
    _navigatorKey.currentState?.popUntil((route) => route.isFirst);
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _auth.dispose();
    if (widget.themeController == null) _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;
    return MultiProvider(
      providers: [
        Provider.value(value: deps),
        Provider.value(value: deps.auth),
        Provider.value(value: deps.pets),
        Provider.value(value: deps.clinics),
        Provider.value(value: deps.bookings),
        Provider.value(value: deps.transport),
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: _theme),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) => MaterialApp(
          title: 'PetCare',
          debugShowCheckedModeBanner: false,
          navigatorKey: _navigatorKey,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: theme.mode,
          home: const AuthGate(),
        ),
      ),
    );
  }
}
