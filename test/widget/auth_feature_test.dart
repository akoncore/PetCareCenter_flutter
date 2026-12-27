import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/features/auth/repository/fake_auth_repository.dart';
import 'package:petcare_flutter/features/auth/screens/login_screen.dart';
import 'package:petcare_flutter/features/home/screens/home_screen.dart';

import '../helpers.dart';

void main() {
  for (final role in ['Clinic staff', 'Driver']) {
    testWidgets('register as $role and open team workspace', (tester) async {
      await pumpApp(tester, signedIn: false);
      await tapAndSettle(tester, find.byKey(const Key('go_register')));
      await tapAndSettle(tester, find.text('Pet owner'));
      await tapAndSettle(tester, find.text(role).last);
      await tester.enterText(
        find.byKey(const Key('register_first_name')),
        'Aru',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name')),
        'Sadyk',
      );
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'aru@petcare.test',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'goodpass1',
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm')),
        'goodpass1',
      );
      await tapAndSettle(tester, find.byKey(const Key('register_submit')));
      if (role == 'Driver') {
        expect(find.text('Кабинет водителя'), findsOneWidget);
        expect(find.text('Новые заявки'), findsOneWidget);
        expect(find.text('Активные поездки'), findsOneWidget);
        expect(find.text('История'), findsOneWidget);
        await tapAndSettle(tester, find.text('Автомобиль'));
        expect(find.text('Принимать новые заявки'), findsOneWidget);
        await tapAndSettle(tester, find.text('Сохранить'));
        expect(find.text('Заполните поле'), findsWidgets);
        await tester.pumpWidget(const SizedBox.shrink());
      } else {
        expect(find.text(role), findsOneWidget);
        expect(find.text('Transport'), findsOneWidget);
      }
      expect(
        find.text('Appointments'),
        role == 'Driver' ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('login validates fields and shows server errors', (tester) async {
    await pumpApp(tester, signedIn: false);
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      FakeAuthRepository.demoEmail,
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'wrong-password',
    );
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Invalid login credentials.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
    'successful login stores the token and opens HomeScreen; sign out returns',
    (tester) async {
      final env = await pumpApp(tester, signedIn: false);
      await tester.enterText(
        find.byKey(const Key('login_email')),
        FakeAuthRepository.demoEmail,
      );
      await tester.enterText(
        find.byKey(const Key('login_password')),
        FakeAuthRepository.demoPassword,
      );
      await tester.tap(find.byKey(const Key('login_submit')));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(await env.tokens.readAccessToken(), isNotNull);

      await openTab(tester, 'Profile');
      await tapAndSettle(tester, find.byKey(const Key('sign_out')));
      await tapAndSettle(tester, find.byKey(const Key('confirm_ok')));
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(await env.tokens.readAccessToken(), isNull);
    },
  );

  testWidgets('register validates, then creates the account and signs in', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: false);
    await tapAndSettle(tester, find.byKey(const Key('go_register')));
    await tapAndSettle(tester, find.byKey(const Key('register_submit')));
    expect(find.text('First name is required'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('register_first_name')), 'Aru');
    await tester.enterText(
      find.byKey(const Key('register_last_name')),
      'Sadyk',
    );
    await tester.enterText(
      find.byKey(const Key('register_email')),
      'aru@petcare.test',
    );
    await tester.enterText(
      find.byKey(const Key('register_password')),
      'goodpass1',
    );
    await tester.enterText(
      find.byKey(const Key('register_confirm')),
      'different1',
    );
    await tapAndSettle(tester, find.byKey(const Key('register_submit')));
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('register_confirm')),
      'goodpass1',
    );
    await tapAndSettle(tester, find.byKey(const Key('register_submit')));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Hello, Aru!'), findsOneWidget);
  });
}
