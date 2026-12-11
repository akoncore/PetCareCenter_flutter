import '../../../core/api/paginated.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../bookings/model/booking.dart';
import '../../bookings/repository/fake_bookings_repository.dart';
import '../model/transport_request.dart';
import 'transport_repository.dart';

class FakeTransportRepository implements TransportRepository {
  FakeTransportRepository(this._bookings, {required this.latency});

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
          returnAddress: draft.returnAddress.isEmpty
              ? draft.pickupAddress
              : draft.returnAddress,
          contactPhone: draft.contactPhone,
          handlingNotes: draft.handlingNotes,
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
}
