import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/app.dart';
import 'package:petcare_flutter/app_dependencies.dart';
import 'package:petcare_flutter/core/storage/settings_storage.dart';
import 'package:petcare_flutter/core/storage/token_storage.dart';
import 'package:petcare_flutter/core/theme/theme_controller.dart';
import 'package:petcare_flutter/features/auth/repository/fake_auth_repository.dart';
import 'package:petcare_flutter/features/bookings/repository/fake_bookings_repository.dart';
import 'package:petcare_flutter/features/clinics/repository/fake_clinics_repository.dart';
import 'package:petcare_flutter/features/pets/repository/fake_pets_repository.dart';

/// Everything a widget test needs, all deterministic and in memory.
class TestEnv {
  TestEnv({
    bool signedIn = true,
    FakePetsRepository? pets,
    FakeClinicsRepository? clinics,
    FakeBookingsRepository? bookings,
  })  : tokens = InMemoryTokenStorage(accessToken: signedIn ? 'fake-token-1' : null),
        pets = pets ?? FakePetsRepository(),
        clinics = clinics ?? FakeClinicsRepository(),
        bookings = bookings ?? FakeBookingsRepository() {
    auth = FakeAuthRepository(tokens);
    deps = AppDependencies.fakes(
      tokens: tokens,
      auth: auth,
      pets: this.pets,
      clinics: this.clinics,
      bookings: this.bookings,
      settings: settings,
    );
    theme = ThemeController(settings);
  }

  final InMemoryTokenStorage tokens;
  final settings = InMemorySettingsStorage();
  late final FakeAuthRepository auth;
  final FakePetsRepository pets;
  final FakeClinicsRepository clinics;
  final FakeBookingsRepository bookings;
  late final AppDependencies deps;
  late final ThemeController theme;
}

/// Pumps the whole app at a phone size (or [size]) and waits for it to settle.
Future<TestEnv> pumpApp(
  WidgetTester tester, {
  TestEnv? env,
  bool signedIn = true,
  Size size = const Size(400, 860),
  double textScale = 1.0,
}) async {
  final e = env ?? TestEnv(signedIn: signedIn);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(PetCareApp(dependencies: e.deps, themeController: e.theme));
  await tester.pumpAndSettle();
  return e;
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(
      of: find.byType(NavigationBar).hitTestable().evaluate().isNotEmpty
          ? find.byType(NavigationBar)
          : find.byType(NavigationRail),
      matching: find.text(label)));
  await tester.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
