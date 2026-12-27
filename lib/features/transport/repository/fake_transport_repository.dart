import '../../../core/api/paginated.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../bookings/model/booking.dart';
import '../../bookings/repository/fake_bookings_repository.dart';
import '../model/transport_request.dart';
import 'transport_repository.dart';

class FakeTransportRepository implements TransportRepository {
  FakeTransportRepository(this._bookings, {required this.latency}) {
    _bookings.requestTrip = (id, details) => createRequest(
      TransportDraft(
        appointmentId: id,
        pickupAddress: details['pickup_address'] as String,
        details: details,
      ),
    );
  }

  final FakeBookingsRepository _bookings;
  final Duration latency;
  final _requests = <TransportDraft>[];

  @override
  Future<Paginated<TransportRequest>> fetchRequests(int page) async {
    await Future<void>.delayed(latency);
    final results = <TransportRequest>[];
    for (final (index, draft) in _requests.indexed.toList().reversed) {
      final booking = _bookings.bookingById(draft.appointmentId);
      final cancelled = booking?.status == BookingStatus.cancelled;
      results.add(
        TransportRequest(
          id: index + 1,
          appointmentId: draft.appointmentId,
          pickupAddress: draft.pickupAddress,
          returnAddress:
              draft.details['return_address'] as String? ?? draft.pickupAddress,
          contactPhone: draft.details['contact_phone'] as String? ?? '',
          handlingNotes: draft.details['handling_notes'] as String? ?? '',
          clinicAddress: booking?.clinicAddress ?? '',
          status: cancelled ? 'rejected' : 'requested',
          rejectionReason: cancelled ? 'Appointment cancelled.' : '',
          petName: booking?.petName ?? '',
          startsAt: booking?.startsAt,
        ),
      );
    }
    return Paginated(count: results.length, results: results, page: page);
  }

  @override
  Future<void> createRequest(TransportDraft draft) async {
    await Future<void>.delayed(latency);
    final booking = _bookings.bookingById(draft.appointmentId);
    if (booking == null ||
        booking.status != BookingStatus.booked ||
        booking.hasTransport) {
      throw ApiException(
        'Transport is unavailable for this appointment.',
        kind: ApiErrorKind.validation,
      );
    }
    _bookings.markTransportRequested(booking);
    _requests.add(draft);
  }

  @override
  Future<List<Map<String, dynamic>>> drivers(int clinic) async => [
    {
      'id': 1,
      'first_name': 'Alex',
      'last_name': 'Test',
      'vehicle_model': 'Toyota Camry',
      'vehicle_color': 'White',
    },
  ];
  Map<String, dynamic> _profile = {};
  @override
  Future<Map<String, dynamic>> profile() async => _profile;
  @override
  Future<void> saveProfile(Map<String, dynamic> data) async {
    _profile = data;
  }

  @override
  Future<void> advance(int id, String status, {String? reason}) async {
    throw ApiException('Use a connected driver account.');
  }
}
