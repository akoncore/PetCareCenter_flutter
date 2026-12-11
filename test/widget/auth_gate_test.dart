import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/features/auth/screens/login_screen.dart';
import 'package:petcare_flutter/features/home/screens/home_screen.dart';

import '../helpers.dart';

void main() {
  testWidgets('AuthGate shows LoginScreen when no token is stored', (tester) async {
    await pumpApp(tester, signedIn: false);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('AuthGate restores a stored session into HomeScreen', (tester) async {
    await pumpApp(tester, signedIn: true);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Hello, Demo!'), findsOneWidget);
  });

  testWidgets('a 401 anywhere returns to LoginScreen, even from a pushed route', (tester) async {
    final env = await pumpApp(tester);
    await openTab(tester, 'Pets');
    await tapAndSettle(tester, find.text('Luna'));
    expect(find.byKey(const Key('pet_details_screen')), findsOneWidget);

    await env.tokens.clear();
    env.deps.sessionEvents.expire(); // what ApiClient does on HTTP 401
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byKey(const Key('pet_details_screen')), findsNothing);
    expect(find.textContaining('session has expired'), findsOneWidget);
  });
}
