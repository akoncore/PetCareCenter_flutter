import 'core/api/api_client.dart';
import 'core/api/api_config.dart';
import 'core/api/session_events.dart';
import 'core/storage/catalogue_cache.dart';
import 'core/storage/settings_storage.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/repository/api_auth_repository.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/auth/repository/fake_auth_repository.dart';
import 'features/bookings/repository/api_bookings_repository.dart';
import 'features/bookings/repository/bookings_repository.dart';
import 'features/bookings/repository/fake_bookings_repository.dart';
import 'features/clinics/repository/api_clinics_repository.dart';
import 'features/clinics/repository/clinics_repository.dart';
import 'features/clinics/repository/fake_clinics_repository.dart';
import 'features/pets/repository/api_pets_repository.dart';
import 'features/pets/repository/fake_pets_repository.dart';
import 'features/pets/repository/pets_repository.dart';
import 'features/transport/repository/api_transport_repository.dart';
import 'features/transport/repository/fake_transport_repository.dart';
import 'features/transport/repository/transport_repository.dart';

/// Composition root: decides between real Dio repositories and fakes.
class AppDependencies {
  AppDependencies({
    required this.auth,
    required this.pets,
    required this.clinics,
    required this.bookings,
    required this.transport,
    required this.sessionEvents,
    required this.settings,
    required this.usesFakes,
  });

  final AuthRepository auth;
  final PetsRepository pets;
  final ClinicsRepository clinics;
  final BookingsRepository bookings;
  final TransportRepository transport;
  final SessionEvents sessionEvents;
  final SettingsStorage settings;
  final bool usesFakes;

  /// `--dart-define=USE_FAKES=true` → fakes, otherwise the real backend.
  factory AppDependencies.fromEnvironment() => ApiConfig.useFakes
      ? AppDependencies.fakes(
          tokens: SecureTokenStorage(),
          settings: SharedPrefsSettingsStorage(),
          latency: const Duration(milliseconds: 400),
        )
      : AppDependencies.real();

  factory AppDependencies.real({String baseUrl = ApiConfig.baseUrl}) {
    final tokens = SecureTokenStorage();
    final events = SessionEvents();
    final api = ApiClient(tokenStorage: tokens, sessionEvents: events, baseUrl: baseUrl);
    return AppDependencies(
      auth: ApiAuthRepository(api, tokens),
      pets: ApiPetsRepository(api),
      clinics: ApiClinicsRepository(api, FileCatalogueCache()),
      bookings: ApiBookingsRepository(api),
      transport: ApiTransportRepository(api),
      sessionEvents: events,
      settings: SharedPrefsSettingsStorage(),
      usesFakes: false,
    );
  }

  /// Fully offline and deterministic. Used by USE_FAKES mode and tests.
  factory AppDependencies.fakes({
    TokenStorage? tokens,
    SettingsStorage? settings,
    Duration latency = Duration.zero,
    FakeAuthRepository? auth,
    FakePetsRepository? pets,
    FakeClinicsRepository? clinics,
    FakeBookingsRepository? bookings,
  }) {
    final petsRepo = pets ?? FakePetsRepository(latency: latency);
    final bookingsRepo = (bookings ?? FakeBookingsRepository(latency: latency))
      ..petNameOf = petsRepo.nameOf;
    return AppDependencies(
      auth: auth ?? FakeAuthRepository(tokens ?? InMemoryTokenStorage(), latency: latency),
      pets: petsRepo,
      clinics: clinics ?? FakeClinicsRepository(latency: latency),
      bookings: bookingsRepo,
      transport: FakeTransportRepository(bookingsRepo, latency: latency),
      sessionEvents: SessionEvents(),
      settings: settings ?? InMemorySettingsStorage(),
      usesFakes: true,
    );
  }
}
