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
    await tapAndSettle(tester, find.text('Booking details').first);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('PetCare Central'), findsOneWidget);
    expect(find.text('Abay Ave 10'), findsOneWidget);
    await tapAndSettle(tester, find.text('Request transport'));
    expect(find.text('Abay Ave 10'), findsOneWidget);
    await tapAndSettle(tester, find.byType(DropdownButtonFormField<int>));
    await tapAndSettle(tester, find.textContaining('Toyota Camry').last);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Телефон владельца'),
      '77012345678',
    );

    final submit = find.text('Send request');
    await tapAndSettle(tester, submit);
    expect(find.text('Enter your address.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your address'),
      '15 Abay Ave',
    );
    await tapAndSettle(tester, submit);

    expect(find.text('Transport requests'), findsOneWidget);
    expect(find.text('Requested'), findsOneWidget);
    expect(find.text('Pickup: 15 Abay Ave'), findsOneWidget);
    expect(find.text('Clinic: Abay Ave 10'), findsOneWidget);
    expect(find.text('Return: 15 Abay Ave'), findsOneWidget);

    await openTab(tester, 'Bookings');
    expect(find.text('Request transport'), findsNothing);
    expect(find.text('View transport'), findsOneWidget);
  });
}
