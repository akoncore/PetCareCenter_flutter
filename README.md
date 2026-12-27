# PetCare — Flutter client

Mobile app for pet owners, clinic staff and drivers on top of the existing Django REST backend
[akoncore/PetCareCenter](https://github.com/akoncore/PetCareCenter). Owners can register,
sign in, manage their pets, browse clinics and services, book appointments and cancel them.

Choose the account type during registration. Sign-in uses the role returned by the API.
Clinic staff can view appointments and transport requests. Drivers can view their trips.
Use the updated backend with `OPEN_TEAM_REGISTRATION=1` for self-registration.
In fake mode, sign in with `staff@petcare.test` or `driver@petcare.test` and `password123`.

> **Auth note:** the backend uses DRF **TokenAuthentication** (`Authorization: Token <key>`), not JWT,
> and has no refresh endpoint. The app stores that token in `flutter_secure_storage` and treats any 401
> as "session expired".

## Run

```bash
flutter pub get

# Without a backend (deterministic fake repositories, works offline)
flutter run --dart-define=USE_FAKES=true      # login: demo@petcare.test / password123

# Against the real backend (Android emulator → host machine is 10.0.2.2)
flutter run
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api   # physical device
```

Backend side (in the PetCareCenter repo):

```bash
export DJANGO_DEBUG=1 DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2
python manage.py migrate
python manage.py seed_demo            # owner1@petcare.example / DemoOnly-2026!
python manage.py runserver 0.0.0.0:8000
```

## Tests

```bash
flutter test        # 37 tests: unit + widget, all on fake/in-memory dependencies
flutter analyze
```

## Architecture

```
lib/
  core/
    api/          ApiClient (Dio + auth interceptor + 401 handling), Paginated, config, SessionEvents
    exceptions/   ApiException (maps the backend {code, detail, fields} envelope)
    storage/      TokenStorage (secure), CatalogueCache (JSON files), SettingsStorage (SharedPreferences)
    state/        ViewStatus, PagedListViewModel, SafeChangeNotifier
    theme/        Light/dark Material 3 themes, ThemeController
  features/
    auth/         model · repository (Api/Fake) · view_model · screens (AuthGate, Login, Register)
    pets/         model · repository (Api/Fake) · view_model · screens (Pets, PetDetails, AddPet/Edit)
    clinics/      model · repository (Api/Fake) · view_model · screens (Clinics, ClinicDetails)
    bookings/     model · repository (Api/Fake) · view_model · screens (CreateBooking, MyBookings)
    home/         HomeScreen shell + dashboard (pets + appointments)
    profile/      ProfileScreen, AboutScreen
  shared/widgets/ state views (loading/empty/error+Retry), confirm dialog, loading button, adaptive list…
  app.dart, app_dependencies.dart (real vs fake wiring), main.dart
```

* Widgets never call HTTP: screen → ChangeNotifier view model → repository interface → `ApiClient`.
* `AppDependencies.fromEnvironment()` picks `Fake*Repository` when `USE_FAKES=true`, Dio repositories otherwise.

## Requirement checklist

| Requirement | Where |
|---|---|
| 3+ features | Auth, Pets, Clinics & Bookings (+ dashboard/profile) |
| 7+ reachable screens | Login, Register, Home, Pets, PetDetails, AddPet (add/edit), Clinics, ClinicDetails, CreateBooking, MyBookings, Profile, About |
| Real API + token auth + secure storage | `core/api/api_client.dart`, `core/storage/token_storage.dart` |
| 401 → clear token → LoginScreen | `ApiClient._onError` → `SessionEvents` → `AuthViewModel` → `PetCareApp` pops to root |
| Session restore after restart | `AuthRepository.restoreSession` via `/auth/me/` (offline: last cached profile) |
| Pagination / API-side search | `/pets/`, `/appointments/` pages (infinite scroll); `/appointments/?search=&status=` |
| Composition of two resources | ClinicDetails = `/clinics/{id}/` + `/services/`; Home = `/pets/` + `/appointments/`; CreateBooking = clinic + services + pets + slots |
| Adaptive layout at 600px | `LayoutBuilder` in HomeScreen (rail vs bottom bar), `AdaptiveListView`, details screens |
| Dark mode | Profile → theme switches, persisted in SharedPreferences |
| Large fonts | No fixed heights; test renders all tabs at 2.0× text scale |
| Loading / success / empty / error + Retry | `StatusSwitcher`, `ErrorView`, `EmptyView` on every list |
| Validation beside fields | Client validators + backend `fields` errors via `forceErrorText` |
| Confirmation before destructive actions | delete pet, cancel booking, sign out |
| Buttons disabled during requests | `LoadingButton`, per-booking cancel spinner |
| Offline mode | Clinic/service catalogue cached to files (`FileCatalogueCache`) with offline banner; whole app in `USE_FAKES` |
| 15+ tests, widget test per feature, auth gate test | `test/unit/*`, `test/widget/*` (37 tests) |
