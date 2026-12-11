import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/core/exceptions/api_exception.dart';
import 'package:petcare_flutter/features/pets/repository/fake_pets_repository.dart';

import '../helpers.dart';

void main() {
  testWidgets('pets list loads, add pet validates and creates', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Pets');
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Rex'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('add_pet_fab')));
    await tester.enterText(find.byKey(const Key('pet_weight')), 'heavy');
    await tapAndSettle(tester, find.byKey(const Key('save_pet')));
    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Species is required (e.g. dog, cat)'), findsOneWidget);
    expect(find.text('Enter a number, e.g. 4.5'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('pet_name')), 'Bobik');
    await tester.enterText(find.byKey(const Key('pet_species')), 'dog');
    await tester.enterText(find.byKey(const Key('pet_weight')), '7.5');
    await tapAndSettle(tester, find.byKey(const Key('save_pet')));

    expect(find.byKey(const Key('add_pet_screen')), findsNothing);
    expect(find.text('Bobik'), findsOneWidget);
  });

  testWidgets('server field error is shown beside the field', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Pets');
    await tapAndSettle(tester, find.byKey(const Key('add_pet_fab')));
    await tester.enterText(find.byKey(const Key('pet_name')), 'Clone');
    await tester.enterText(find.byKey(const Key('pet_species')), 'cat');
    await tester.enterText(find.byKey(const Key('pet_microchip')), 'KZ-1001'); // Luna's chip
    await tapAndSettle(tester, find.byKey(const Key('save_pet')));
    expect(find.text('Pet with this microchip number already exists.'), findsOneWidget);
  });

  testWidgets('delete asks for confirmation; cancel keeps, confirm deletes', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Pets');
    await tapAndSettle(tester, find.text('Rex'));
    expect(find.textContaining('Labrador'), findsWidgets);

    await tapAndSettle(tester, find.byKey(const Key('delete_pet')));
    expect(find.text('Delete Rex?'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('confirm_cancel')));
    expect(find.byKey(const Key('pet_details_screen')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('delete_pet')));
    await tapAndSettle(tester, find.byKey(const Key('confirm_ok')));
    expect(find.byKey(const Key('pet_details_screen')), findsNothing);
    expect(find.text('Rex'), findsNothing);
    expect(find.text('Luna'), findsOneWidget);
  });

  testWidgets('error state offers Retry that recovers', (tester) async {
    final env = TestEnv();
    env.pets.failure = ApiException.network();
    await pumpApp(tester, env: env);
    await openTab(tester, 'Pets');
    expect(find.text('You are offline'), findsOneWidget);

    env.pets.failure = null;
    await tapAndSettle(tester, find.byKey(const Key('retry_button')));
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('You are offline'), findsNothing);
  });

  testWidgets('empty pets list shows empty state with an action', (tester) async {
    await pumpApp(tester, env: TestEnv(pets: FakePetsRepository(seed: [])));
    await openTab(tester, 'Pets');
    expect(find.text('No pets yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add pet'), findsOneWidget);
  });
}
