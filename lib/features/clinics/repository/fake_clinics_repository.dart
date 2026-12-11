import '../../../core/exceptions/api_exception.dart';
import '../model/clinic.dart';
import '../model/clinic_details.dart';
import '../model/clinic_service.dart';
import 'clinics_repository.dart';

/// Deterministic clinic catalogue for USE_FAKES mode and tests.
class FakeClinicsRepository implements ClinicsRepository {
  FakeClinicsRepository({this.latency = Duration.zero});

  final Duration latency;
  ApiException? failNext;

  /// While set, every call fails (e.g. simulating "no internet").
  ApiException? failure;

  static const _weekdayHours = {
    'mon': [
      ['09:00', '18:00']
    ],
    'tue': [
      ['09:00', '18:00']
    ],
    'wed': [
      ['09:00', '18:00']
    ],
    'thu': [
      ['09:00', '18:00']
    ],
    'fri': [
      ['09:00', '18:00']
    ],
  };

  static const clinics = [
    Clinic(
        id: 1,
        name: 'PetCare Central',
        address: 'Abay Ave 10',
        city: 'Almaty',
        country: 'Kazakhstan',
        phone: '+7 700 000 0001',
        email: 'central@petcare.test',
        description: 'Full-service veterinary clinic with lab and surgery.',
        openingHours: _weekdayHours),
    Clinic(
        id: 2,
        name: 'Happy Paws',
        address: 'Kabanbay Batyr 5',
        city: 'Astana',
        country: 'Kazakhstan',
        phone: '+7 700 000 0002',
        email: 'paws@petcare.test',
        description: 'Grooming and vaccinations.',
        openingHours: _weekdayHours),
    Clinic(
        id: 3,
        name: 'VetPlus 24/7',
        address: 'Tole Bi 77',
        city: 'Almaty',
        country: 'Kazakhstan',
        phone: '+7 700 000 0003',
        email: 'vetplus@petcare.test',
        description: 'Emergency care around the clock.'),
  ];

  static const services = [
    ClinicService(id: 1, clinicId: 1, name: 'Checkup', durationMinutes: 30, price: 5000),
    ClinicService(id: 2, clinicId: 1, name: 'Vaccination', durationMinutes: 30, price: 7000),
    ClinicService(id: 3, clinicId: 1, name: 'Lab visit', durationMinutes: 45, price: 8000),
    ClinicService(id: 4, clinicId: 2, name: 'Grooming', durationMinutes: 60, price: 10000),
    ClinicService(id: 5, clinicId: 2, name: 'Vaccination', durationMinutes: 30, price: 6500),
    ClinicService(id: 6, clinicId: 3, name: 'Emergency visit', durationMinutes: 60, price: 15000),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(latency);
    final error = failNext ?? failure;
    failNext = null;
    if (error != null) throw error;
  }

  @override
  Future<CatalogueResult<List<Clinic>>> fetchClinics() async {
    await _wait();
    return const CatalogueResult(clinics);
  }

  @override
  Future<CatalogueResult<List<ClinicService>>> fetchServices() async {
    await _wait();
    return const CatalogueResult(services);
  }

  @override
  Future<ClinicDetails> fetchClinicDetails(int clinicId) async {
    await _wait();
    final clinic = clinics.firstWhere((c) => c.id == clinicId,
        orElse: () => throw ApiException('Not found.', kind: ApiErrorKind.notFound, statusCode: 404));
    return ClinicDetails(
        clinic: clinic, services: services.where((s) => s.clinicId == clinicId).toList());
  }

  @override
  Future<List<TimeSlot>> fetchSlots({
    required int clinicId,
    required int serviceId,
    required DateTime date,
  }) async {
    await _wait();
    final day =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final slots = <TimeSlot>[];
    for (var i = 0; i < 18; i++) {
      final minutes = 9 * 60 + i * 30;
      final hh = (minutes ~/ 60).toString().padLeft(2, '0');
      final mm = (minutes % 60).toString().padLeft(2, '0');
      slots.add(TimeSlot(startsAt: '${day}T$hh:$mm:00+05:00', available: i % 4 != 1));
    }
    return slots;
  }
}
