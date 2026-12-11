import '../model/clinic.dart';
import '../model/clinic_details.dart';
import '../model/clinic_service.dart';

abstract class ClinicsRepository {
  /// Public clinic catalogue. Falls back to the offline cache without network.
  Future<CatalogueResult<List<Clinic>>> fetchClinics();

  /// Active services of every clinic. Falls back to the offline cache.
  Future<CatalogueResult<List<ClinicService>>> fetchServices();

  /// Clinic + its services (two resources composed).
  Future<ClinicDetails> fetchClinicDetails(int clinicId);

  Future<List<TimeSlot>> fetchSlots({
    required int clinicId,
    required int serviceId,
    required DateTime date,
  });
}
