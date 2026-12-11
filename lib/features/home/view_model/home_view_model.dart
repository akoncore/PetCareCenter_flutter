import '../../../core/api/paginated.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/state/safe_change_notifier.dart';
import '../../../core/state/view_status.dart';
import '../../bookings/model/booking.dart';
import '../../bookings/repository/bookings_repository.dart';
import '../../pets/model/pet.dart';
import '../../pets/repository/pets_repository.dart';

/// Dashboard: composes /pets/ and /appointments/.
class HomeViewModel extends SafeChangeNotifier {
  HomeViewModel(this._pets, this._bookings);

  final PetsRepository _pets;
  final BookingsRepository _bookings;

  ViewStatus status = ViewStatus.initial;
  ApiException? error;
  int petsCount = 0;
  List<Pet> pets = [];
  int upcomingCount = 0;
  List<Booking> upcoming = [];

  Future<void> load() async {
    status = ViewStatus.loading;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _pets.fetchPets(),
        _bookings.fetchBookings(status: BookingStatus.booked),
      ]);
      final petsPage = results[0] as Paginated<Pet>;
      final bookingsPage = results[1] as Paginated<Booking>;
      pets = petsPage.results;
      petsCount = petsPage.count;
      // Soonest first.
      upcoming = (List.of(bookingsPage.results)..sort((a, b) => a.startsAt.compareTo(b.startsAt)))
          .take(3)
          .toList();
      upcomingCount = bookingsPage.count;
      status = ViewStatus.success;
    } on ApiException catch (e) {
      error = e;
      status = ViewStatus.error;
    }
    notifyListeners();
  }
}
