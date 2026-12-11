import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/features/auth/model/auth_validators.dart';
import 'package:petcare_flutter/features/pets/model/pet_validators.dart';

void main() {
  test('auth validators', () {
    expect(AuthValidators.email(''), isNotNull);
    expect(AuthValidators.email('not-an-email'), isNotNull);
    expect(AuthValidators.email('a@b.kz'), isNull);
    expect(AuthValidators.newPassword('short'), isNotNull);
    expect(AuthValidators.newPassword('12345678'), 'Password cannot be entirely numeric');
    expect(AuthValidators.newPassword('goodpass1'), isNull);
  });

  test('pet validators', () {
    expect(PetValidators.name('  '), isNotNull);
    expect(PetValidators.name('Luna'), isNull);
    expect(PetValidators.weight('abc'), isNotNull);
    expect(PetValidators.weight('-1'), isNotNull);
    expect(PetValidators.weight('4,5'), isNull);
    expect(PetValidators.weight(''), isNull);
    expect(PetValidators.microchip('AB 12'), isNotNull);
    expect(PetValidators.birthDate(DateTime(2030), now: DateTime(2026)), isNotNull);
  });
}
