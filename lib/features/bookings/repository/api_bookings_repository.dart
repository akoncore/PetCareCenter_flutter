import '../../../core/api/api_client.dart';
import '../../../core/api/paginated.dart';
import '../model/booking.dart';
import 'bookings_repository.dart';

class ApiBookingsRepository implements BookingsRepository {
  ApiBookingsRepository(this._api);

  final ApiClient _api;

  @override
  Future<Paginated<Booking>> fetchBookings({
    int page = 1,
    BookingStatus? status,
    String? search,
  }) async {
    final query = <String, dynamic>{'page': page, 'ordering': '-starts_at'};
    if (status != null && status != BookingStatus.unknown) query['status'] = status.name;
    if (search != null && search.trim().isNotEmpty) query['search'] = search.trim();
    final json = await _api.get('/appointments/', query: query);
    return Paginated.fromJson(json, Booking.fromJson, page: page);
  }

  @override
  Future<Booking> createBooking(BookingDraft draft) async => Booking.fromJson(
      await _api.post('/appointments/', data: draft.toJson()) as Map<String, dynamic>);

  @override
  Future<Booking> cancelBooking(int id) async =>
      Booking.fromJson(await _api.post('/appointments/$id/cancel/') as Map<String, dynamic>);
}
