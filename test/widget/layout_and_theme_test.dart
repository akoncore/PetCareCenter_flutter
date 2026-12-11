import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('phone width uses NavigationBar, >= 600px uses NavigationRail', (tester) async {
    await pumpApp(tester, size: const Size(400, 860));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    await pumpApp(tester, size: const Size(1000, 800));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await openTab(tester, 'Pets');
    // Two-column list on wide screens: Luna and Rex cards share one row.
    final luna = tester.getTopLeft(find.byKey(const Key('pet_pet-1')));
    final rex = tester.getTopLeft(find.byKey(const Key('pet_pet-2')));
    expect(luna.dy, rex.dy);
    expect(rex.dx, greaterThan(luna.dx));
  });

  testWidgets('large system font (2.0x) renders every main screen without overflow',
      (tester) async {
    await pumpApp(tester, textScale: 2.0);
    for (final tab in ['Pets', 'Clinics', 'Bookings', 'Transport', 'Profile', 'Home']) {
      await openTab(tester, tab);
      expect(tester.takeException(), isNull, reason: '$tab overflowed');
    }
    await openTab(tester, 'Clinics');
    await tapAndSettle(tester, find.text('PetCare Central'));
    final book = find.byKey(const Key('book_service_1'));
    await tester.dragUntilVisible(book, find.byType(ListView).last, const Offset(0, -200));
    await tapAndSettle(tester, book);
    expect(find.byKey(const Key('create_booking_screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark mode toggle switches the theme and is persisted', (tester) async {
    final env = await pumpApp(tester);
    await openTab(tester, 'Profile');
    await tapAndSettle(tester, find.byKey(const Key('theme_system')));
    await tapAndSettle(tester, find.byKey(const Key('theme_dark')));
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(await env.settings.readThemeMode(), 'dark');

    await tapAndSettle(tester, find.byKey(const Key('open_about')));
    expect(find.byKey(const Key('about_screen')), findsOneWidget);
  });
}
