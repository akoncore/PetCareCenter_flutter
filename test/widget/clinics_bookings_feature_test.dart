import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/core/exceptions/api_exception.dart';
import 'package:petcare_flutter/features/bookings/repository/fake_bookings_repository.dart';

import '../helpers.dart';

void main() {
  testWidgets('clinics list with search and details composed with services', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Clinics');
    expect(find.text('PetCare Central'), findsOneWidget);
    expect(find.text('Happy Paws'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('clinic_search')), 'astana');
    await tester.pumpAndSettle();
    expect(find.text('Happy Paws'), findsOneWidget);
    expect(find.text('PetCare Central'), findsNothing);

    await tester.enterText(find.byKey(const Key('clinic_search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('No clinics match'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('clinic_search')), '');
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('PetCare Central'));
    expect(find.byKey(const Key('clinic_details_screen')), findsOneWidget);
    expect(find.text('Checkup'), findsOneWidget);
    expect(find.text('Vaccination'), findsOneWidget);
    expect(find.text('Grooming'), findsNothing, reason: 'service of another clinic');
  });

  testWidgets('create booking from a clinic, then see it in My bookings', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Clinics');
    await tapAndSettle(tester, find.text('PetCare Central'));
    await tapAndSettle(tester, find.byKey(const Key('book_service_1')));
    expect(find.byKey(const Key('create_booking_screen')), findsOneWidget);

    final submit = find.byKey(const Key('submit_booking'));
    expect(tester.widget<FilledButton>(find.descendant(of: submit, matching: find.byType(FilledButton))).onPressed,
        isNull, reason: 'disabled until a slot is chosen');
    expect(find.text('Choose a time slot'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('slot_09:00')));
    await tapAndSettle(tester, submit);
    expect(find.byKey(const Key('create_booking_screen')), findsNothing);
    expect(find.textContaining('Booked Checkup'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await openTab(tester, 'Bookings');
    expect(find.byKey(const Key('booking_100')), findsOneWidget);
  });

  testWidgets('cancel booking needs confirmation and updates the status', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Bookings');
    final card = find.byKey(const Key('booking_1'));
    expect(find.descendant(of: card, matching: find.text('Booked')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('cancel_booking_1')));
    await tapAndSettle(tester, find.byKey(const Key('confirm_cancel')));
    expect(find.descendant(of: card, matching: find.text('Booked')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('cancel_booking_1')));
    await tapAndSettle(tester, find.byKey(const Key('confirm_ok')));
    expect(find.descendant(of: card, matching: find.text('Cancelled')), findsOneWidget);
    expect(find.byKey(const Key('cancel_booking_1')), findsNothing);
  });

  testWidgets('bookings: API search, status filter, and empty state', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Bookings');
    await tester.enterText(find.byKey(const Key('booking_search')), 'rex');
    await tester.pump(const Duration(milliseconds: 500)); // debounce
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('booking_1')), findsNothing);
    expect(find.byKey(const Key('booking_2')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('filter_booked')));
    expect(find.text('No bookings match your filters'), findsOneWidget);
  });

  testWidgets('no bookings at all shows empty state with Find a clinic', (tester) async {
    await pumpApp(tester, env: TestEnv(bookings: FakeBookingsRepository(seed: [])));
    await openTab(tester, 'Bookings');
    expect(find.text('No bookings yet'), findsOneWidget);
    await tapAndSettle(tester, find.text('Find a clinic'));
    expect(find.byKey(const Key('clinic_search')), findsOneWidget);
  });

  testWidgets('clinics error state retries', (tester) async {
    final env = TestEnv();
    env.clinics.failure = ApiException.network();
    await pumpApp(tester, env: env);
    await openTab(tester, 'Clinics');
    expect(find.text('You are offline'), findsOneWidget);
    env.clinics.failure = null;
    await tapAndSettle(tester, find.byKey(const Key('retry_button')));
    expect(find.text('PetCare Central'), findsOneWidget);
  });
}
