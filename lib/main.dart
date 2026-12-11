import 'package:flutter/material.dart';

import 'app.dart';
import 'app_dependencies.dart';
import 'core/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = AppDependencies.fromEnvironment();
  final theme = ThemeController(dependencies.settings);
  await theme.load();
  runApp(PetCareApp(dependencies: dependencies, themeController: theme));
}
