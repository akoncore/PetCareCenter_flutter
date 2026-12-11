import '../../../core/api/paginated.dart';
import '../model/booking.dart';

abstract class BookingsRepository {
  /// API-side pagination, status filter and search (by pet name).
  Future<Paginated<Booking>> fetchBookings({
    int page = 1,
    BookingStatus? status,
    String? search,
  });

  Future<Booking> createBooking(BookingDraft draft);

  Future<Booking> cancelBooking(int id);
}
