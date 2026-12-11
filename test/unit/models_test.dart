import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/core/api/paginated.dart';
import 'package:petcare_flutter/features/bookings/model/booking.dart';
import 'package:petcare_flutter/features/clinics/model/clinic.dart';
import 'package:petcare_flutter/features/clinics/model/clinic_service.dart';
import 'package:petcare_flutter/features/pets/model/pet.dart';

void main() {
  test('Pet.fromJson reads DRF decimals and dates', () {
    final pet = Pet.fromJson({
      'id': '6f1c-uuid',
      'owner': 3,
      'clinic': 1,
      'name': 'Luna',
      'species': 'cat',
      'gender': 'female',
      'size': 'small',
      'date_of_birth': '2021-04-12',
      'weight_kg': '4.50',
      'microchip_number': null,
    });
    expect(pet.weightKg, 4.5);
    expect(pet.dateOfBirth, DateTime(2021, 4, 12));
    expect(pet.clinicId, 1);
    expect(pet.breed, '');
  });

  test('PetDraft.toJson matches the backend contract', () {
    final json = PetDraft(
      name: ' Rex ',
      species: 'dog',
      microchipNumber: '  ',
      weightKg: 12,
      dateOfBirth: DateTime(2020, 1, 5),
    ).toJson();
    expect(json['name'], 'Rex');
    expect(json['microchip_number'], isNull, reason: 'unique field must not be ""');
    expect(json['weight_kg'], '12.00');
    expect(json['date_of_birth'], '2020-01-05');
  });

  test('Booking.fromJson maps appointment fields and status', () {
    final b = Booking.fromJson({
      'id': 7,
      'clinic': 1,
      'owner': 3,
      'pet': 'uuid-1',
      'service': 2,
      'starts_at': '2027-01-15T10:00:00+05:00',
      'ends_at': '2027-01-15T10:30:00+05:00',
      'status': 'booked',
      'payment_status': 'pending_on_site',
      'transport': null,
      'pet_name': 'Luna',
      'service_name': 'Vaccination',
      'clinic_name': 'PetCare Demo',
    });
    expect(b.status, BookingStatus.booked);
    expect(b.canCancel, isTrue);
    expect(b.startsAt.toUtc(), DateTime.utc(2027, 1, 15, 5));
    expect(BookingStatus.parse('weird'), BookingStatus.unknown);
  });

  test('Paginated handles DRF pages and bare lists; Clinic and Service parse', () {
    final page = Paginated.fromJson({
      'count': 3,
      'next': 'http://x/?page=2',
      'previous': null,
      'results': [
        {'id': 1, 'clinic': 1, 'name': 'Checkup', 'duration_minutes': 30, 'price': '5000.00'}
      ],
    }, ClinicService.fromJson);
    expect(page.hasMore, isTrue);
    expect(page.results.single.price, 5000);

    final list = Paginated.fromJson([
      {
        'id': 1,
        'name': 'Demo',
        'address': 'Street 1',
        'city': 'Almaty',
        'opening_hours': {
          'mon': [
            ['09:00', '18:00']
          ]
        }
      }
    ], Clinic.fromJson);
    expect(list.hasMore, isFalse);
    expect(list.results.single.openingHours['mon']!.single, ['09:00', '18:00']);
  });
}
