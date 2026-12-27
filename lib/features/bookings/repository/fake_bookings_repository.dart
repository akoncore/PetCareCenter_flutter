import '../../../core/api/paginated.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../clinics/repository/fake_clinics_repository.dart';
import '../model/booking.dart';
import 'bookings_repository.dart';

/// Deterministic appointments; dates are fixed so tests never depend on "now".
class FakeBookingsRepository implements BookingsRepository {
  FakeBookingsRepository({
    List<Booking>? seed,
    this.latency = Duration.zero,
    this.pageSize = 20,
  }) : _bookings = List.of(seed ?? defaultSeed());

  static List<Booking> defaultSeed() => [
    Booking(
      id: 1,
      clinicId: 1,
      petId: 'pet-1',
      serviceId: 2,
      startsAt: DateTime(2027, 1, 15, 10, 0),
      status: BookingStatus.booked,
      petName: 'Luna',
      serviceName: 'Vaccination',
      clinicName: 'PetCare Central',
      clinicAddress: FakeClinicsRepository.clinics[0].address,
    ),
    Booking(
      id: 2,
      clinicId: 2,
      petId: 'pet-2',
      serviceId: 4,
      startsAt: DateTime(2026, 11, 2, 14, 30),
      status: BookingStatus.completed,
      petName: 'Rex',
      serviceName: 'Grooming',
      clinicName: 'Happy Paws',
      clinicAddress: FakeClinicsRepository.clinics[1].address,
    ),
    Booking(
      id: 3,
      clinicId: 1,
      petId: 'pet-2',
      serviceId: 1,
      startsAt: DateTime(2026, 10, 20, 9, 0),
      status: BookingStatus.cancelled,
      petName: 'Rex',
      serviceName: 'Checkup',
      clinicName: 'PetCare Central',
      clinicAddress: FakeClinicsRepository.clinics[0].address,
    ),
  ];

  final List<Booking> _bookings;
  final Duration latency;
  final int pageSize;
  Future<void> Function(int, Map<String, dynamic>)? requestTrip;
  int _nextId = 100;
  ApiException? failNext;

  /// While set, every call fails (e.g. simulating "no internet").
  ApiException? failure;

  /// Resolves pet names for new bookings (the real backend does this server-side).
  String Function(String petId) petNameOf = (id) => id;

  Booking? bookingById(int id) {
    for (final booking in _bookings) {
      if (booking.id == id) return booking;
    }
    return null;
  }

  void markTransportRequested(Booking booking) {
    final index = _bookings.indexWhere((item) => item.id == booking.id);
    _bookings[index] = booking.copyWith(hasTransport: true);
  }

  Future<void> _wait() async {
    await Future<void>.delayed(latency);
    final error = failNext ?? failure;
    failNext = null;
    if (error != null) throw error;
  }

  @override
  Future<Paginated<Booking>> fetchBookings({
    int page = 1,
    BookingStatus? status,
    String? search,
  }) async {
    await _wait();
    final q = search?.trim().toLowerCase() ?? '';
    final filtered =
        _bookings
            .where((b) => status == null || b.status == status)
            .where((b) => q.isEmpty || b.petName.toLowerCase().contains(q))
            .toList()
          ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
    final start = (page - 1) * pageSize;
    final items = filtered.skip(start).take(pageSize).toList();
    return Paginated(
      count: filtered.length,
      results: items,
      next: start + pageSize < filtered.length ? 'page=${page + 1}' : null,
      page: page,
    );
  }

  @override
  Future<Booking> createBooking(BookingDraft draft) async {
    await _wait();
    final start = DateTime.parse(draft.startsAt).toLocal();
    if (_bookings.any(
      (b) =>
          b.clinicId == draft.clinicId &&
          b.status == BookingStatus.booked &&
          b.startsAt == start,
    )) {
      throw ApiException(
        'This slot is unavailable. Please choose another time.',
        kind: ApiErrorKind.conflict,
        statusCode: 409,
        code: 'slot_conflict',
      );
    }
    final clinic = FakeClinicsRepository.clinics.firstWhere(
      (c) => c.id == draft.clinicId,
    );
    final service = FakeClinicsRepository.services.firstWhere(
      (s) => s.id == draft.serviceId,
    );
    final booking = Booking(
      id: _nextId++,
      clinicId: draft.clinicId,
      petId: draft.petId,
      serviceId: draft.serviceId,
      startsAt: start,
      endsAt: start.add(Duration(minutes: service.durationMinutes)),
      status: BookingStatus.booked,
      petName: petNameOf(draft.petId),
      serviceName: service.name,
      clinicName: clinic.name,
      clinicAddress: clinic.address,
    );
    _bookings.add(booking);
    if (draft.transport != null && requestTrip != null) {
      await requestTrip!(booking.id, draft.transport!);
      return bookingById(booking.id)!;
    }
    return booking;
  }

  @override
  Future<Booking> cancelBooking(int id) async {
    await _wait();
    final index = _bookings.indexWhere((b) => b.id == id);
    if (index < 0) {
      throw ApiException(
        'Not found.',
        kind: ApiErrorKind.notFound,
        statusCode: 404,
      );
    }
    if (_bookings[index].status != BookingStatus.booked) {
      throw ApiException(
        'Appointment is not active.',
        kind: ApiErrorKind.validation,
        statusCode: 400,
      );
    }
    final cancelled = _bookings[index].copyWith(
      status: BookingStatus.cancelled,
    );
    _bookings[index] = cancelled;
    return cancelled;
  }
}
