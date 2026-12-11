import 'dart:async';

import '../../../core/api/paginated.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/state/paged_list_view_model.dart';
import '../model/booking.dart';
import '../repository/bookings_repository.dart';

class BookingsViewModel extends PagedListViewModel<Booking> {
  BookingsViewModel(this._repository, {this.searchDebounce = const Duration(milliseconds: 400)});

  final BookingsRepository _repository;
  final Duration searchDebounce;

  BookingStatus? statusFilter;
  String search = '';
  final Set<int> cancellingIds = {};
  Timer? _debounce;

  @override
  Future<Paginated<Booking>> fetchPage(int page) =>
      _repository.fetchBookings(page: page, status: statusFilter, search: search);

  void setStatusFilter(BookingStatus? value) {
    if (value == statusFilter) return;
    statusFilter = value;
    load();
  }

  /// API-side search (`?search=` filters by pet name on the backend).
  void setSearch(String value) {
    search = value;
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, load);
  }

  /// Returns null on success, otherwise the error to show.
  Future<ApiException?> cancel(int id) async {
    if (cancellingIds.contains(id)) return null;
    cancellingIds.add(id);
    notifyListeners();
    try {
      final updated = await _repository.cancelBooking(id);
      replaceWhere((b) => b.id == id, (_) => updated);
      return null;
    } on ApiException catch (e) {
      return e;
    } finally {
      cancellingIds.remove(id);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
