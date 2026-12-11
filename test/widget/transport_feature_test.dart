import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  testWidgets('owner requests transport and sees the request status', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTab(tester, 'Transport');
    expect(find.text('No transport requests yet'), findsOneWidget);
    await tapAndSettle(tester, find.text('Open bookings'));
    await tapAndSettle(tester, find.text('Request transport'));

    final submit = find.text('Send request');
    await tapAndSettle(tester, submit);
    expect(find.text('Enter a pickup address.'), findsOneWidget);
    expect(find.text('Enter a contact phone.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Pickup address'),
      '15 Abay Ave',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contact phone'),
      '+77001234567',
    );
    await tapAndSettle(tester, submit);

    expect(find.text('Transport requests'), findsOneWidget);
    expect(find.text('Requested'), findsOneWidget);
    expect(find.text('Pickup: 15 Abay Ave'), findsOneWidget);
    expect(find.text('Return: 15 Abay Ave'), findsOneWidget);

    await openTab(tester, 'Bookings');
    expect(find.text('Request transport'), findsNothing);
    expect(find.text('View transport'), findsOneWidget);
  });
}
