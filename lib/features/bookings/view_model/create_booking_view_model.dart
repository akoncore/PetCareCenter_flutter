import '../../../core/exceptions/api_exception.dart';
import '../../../core/state/safe_change_notifier.dart';
import '../../../core/state/view_status.dart';
import '../../clinics/model/clinic_details.dart';
import '../../clinics/repository/clinics_repository.dart';
import '../../pets/model/pet.dart';
import '../../pets/repository/pets_repository.dart';
import '../model/booking.dart';
import '../repository/bookings_repository.dart';

/// Composes clinic + services + the user's pets + slots into one booking form.
class CreateBookingViewModel extends SafeChangeNotifier {
  CreateBookingViewModel({
    required this._clinics,
    required this._pets,
    required this._bookings,
    required this.clinicId,
    int? serviceId,
    DateTime Function()? clock,
  }) : selectedServiceId = serviceId,
       _clock = clock ?? DateTime.now;

  final ClinicsRepository _clinics;
  final PetsRepository _pets;
  final BookingsRepository _bookings;
  final DateTime Function() _clock;
  final int clinicId;

  ViewStatus status = ViewStatus.initial;
  ApiException? error;
  ClinicDetails? details;
  List<Pet> pets = [];

  String? selectedPetId;
  int? selectedServiceId;
  late DateTime date = _tomorrow();

  ViewStatus slotsStatus = ViewStatus.initial;
  ApiException? slotsError;
  List<TimeSlot> slots = [];
  TimeSlot? selectedSlot;

  bool isSubmitting = false;
  ApiException? submitError;

  DateTime _tomorrow() {
    final now = _clock();
    return DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
  }

  DateTime get firstDate {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  bool get canSubmit =>
      !isSubmitting &&
      selectedPetId != null &&
      selectedServiceId != null &&
      selectedSlot != null;

  Future<void> load() async {
    status = ViewStatus.loading;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _clinics.fetchClinicDetails(clinicId),
        _loadAllPets(),
      ]);
      details = results[0] as ClinicDetails;
      pets = results[1] as List<Pet>;
      if (selectedServiceId != null &&
          !details!.services.any((s) => s.id == selectedServiceId)) {
        selectedServiceId = null;
      }
      selectedServiceId ??= details!.services.isEmpty
          ? null
          : details!.services.first.id;
      selectedPetId ??= pets.isEmpty ? null : pets.first.id;
      status = ViewStatus.success;
    } on ApiException catch (e) {
      error = e;
      status = ViewStatus.error;
    }
    notifyListeners();
    if (status == ViewStatus.success) await loadSlots();
  }

  Future<List<Pet>> _loadAllPets() async {
    final all = <Pet>[];
    var page = 1;
    while (true) {
      final result = await _pets.fetchPets(page: page);
      all.addAll(result.results);
      if (!result.hasMore || page >= 10) return all;
      page++;
    }
  }

  void selectPet(String? id) {
    selectedPetId = id;
    notifyListeners();
  }

  void selectService(int? id) {
    if (id == selectedServiceId) return;
    selectedServiceId = id;
    loadSlots();
  }

  void selectDate(DateTime value) {
    date = DateTime(value.year, value.month, value.day);
    loadSlots();
  }

  void selectSlot(TimeSlot slot) {
    if (!slot.available) return;
    selectedSlot = slot;
    notifyListeners();
  }

  Future<void> loadSlots() async {
    final serviceId = selectedServiceId;
    selectedSlot = null;
    if (serviceId == null) {
      slots = [];
      slotsStatus = ViewStatus.empty;
      notifyListeners();
      return;
    }
    slotsStatus = ViewStatus.loading;
    slotsError = null;
    notifyListeners();
    try {
      final requestedDate = date;
      final result = await _clinics.fetchSlots(
        clinicId: clinicId,
        serviceId: serviceId,
        date: requestedDate,
      );
      if (requestedDate != date || serviceId != selectedServiceId) return;
      slots = result;
      slotsStatus = result.any((s) => s.available)
          ? ViewStatus.success
          : ViewStatus.empty;
    } on ApiException catch (e) {
      slotsError = e;
      slotsStatus = ViewStatus.error;
    }
    notifyListeners();
  }

  Future<Booking?> submit({Map<String, dynamic>? transport}) async {
    if (!canSubmit) return null;
    isSubmitting = true;
    submitError = null;
    notifyListeners();
    try {
      return await _bookings.createBooking(
        BookingDraft(
          transport: transport,
          clinicId: clinicId,
          petId: selectedPetId!,
          serviceId: selectedServiceId!,
          startsAt: selectedSlot!.startsAt,
        ),
      );
    } on ApiException catch (e) {
      submitError = e;
      if (e.kind == ApiErrorKind.conflict) {
        loadSlots(); // slot taken meanwhile: refresh
      }
      return null;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }
}
