import 'package:flutter_test/flutter_test.dart';
import 'package:petcare_flutter/core/api/session_events.dart';
import 'package:petcare_flutter/core/exceptions/api_exception.dart';
import 'package:petcare_flutter/core/state/view_status.dart';
import 'package:petcare_flutter/core/storage/token_storage.dart';
import 'package:petcare_flutter/features/auth/repository/fake_auth_repository.dart';
import 'package:petcare_flutter/features/auth/view_model/auth_view_model.dart';
import 'package:petcare_flutter/features/bookings/model/booking.dart';
import 'package:petcare_flutter/features/bookings/repository/fake_bookings_repository.dart';
import 'package:petcare_flutter/features/bookings/view_model/bookings_view_model.dart';
import 'package:petcare_flutter/features/pets/repository/fake_pets_repository.dart';
import 'package:petcare_flutter/features/pets/view_model/pets_view_model.dart';

void main() {
  test('pets view model paginates with loadMore', () async {
    final vm = PetsViewModel(FakePetsRepository(pageSize: 1));
    await vm.load();
    expect(vm.items.map((p) => p.name), ['Luna']);
    expect(vm.hasMore, isTrue);
    await vm.loadMore();
    expect(vm.items.map((p) => p.name), ['Luna', 'Rex']);
    expect(vm.hasMore, isFalse);
  });

  test('pets view model reports empty and error states', () async {
    final repo = FakePetsRepository(seed: []);
    final vm = PetsViewModel(repo);
    await vm.load();
    expect(vm.status, ViewStatus.empty);
    repo.failNext = ApiException.network();
    await vm.load();
    expect(vm.status, ViewStatus.error);
    expect(vm.error!.isNetwork, isTrue);
  });

  test('bookings view model filters by status and cancels', () async {
    final vm = BookingsViewModel(FakeBookingsRepository());
    await vm.load();
    expect(vm.items, hasLength(3));
    vm.setStatusFilter(BookingStatus.booked);
    await Future<void>.delayed(Duration.zero);
    expect(vm.items.single.id, 1);
    expect(await vm.cancel(1), isNull);
    expect(vm.items.single.status, BookingStatus.cancelled);
    expect((await vm.cancel(1))?.message, 'Appointment is not active.');
  });

  test('auth view model: login, restore and forced expiry', () async {
    final tokens = InMemoryTokenStorage();
    final events = SessionEvents();
    final vm = AuthViewModel(FakeAuthRepository(tokens), events);
    expect(await vm.login(FakeAuthRepository.demoEmail, 'wrong'), isFalse);
    expect(vm.error!.message, 'Invalid login credentials.');
    expect(await vm.login(FakeAuthRepository.demoEmail, FakeAuthRepository.demoPassword), isTrue);
    expect(await tokens.readAccessToken(), isNotNull);

    final restored = AuthViewModel(FakeAuthRepository(tokens), events);
    await restored.restoreSession();
    expect(restored.status, AuthStatus.authenticated);

    events.expire();
    await Future<void>.delayed(Duration.zero);
    expect(vm.status, AuthStatus.unauthenticated);
    expect(vm.notice, isNotNull);
  });
}
