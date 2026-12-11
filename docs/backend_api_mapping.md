# PetCare backend → Flutter API mapping

Source analysed: [akoncore/PetCareCenter](https://github.com/akoncore/PetCareCenter)
(`settings/urls.py`, `apps/*/urls.py`, `views.py`, `serializers.py`, `apps/core/exceptions.py`,
`apps/core/pagination.py`, `settings/settings.py`). The backend was **not** modified.

Base URL (Android emulator): `http://10.0.2.2:8000/api`
(override with `--dart-define=API_BASE_URL=...`).

## Important differences from the original brief

| Brief assumed | Real backend | What the Flutter app does |
|---|---|---|
| JWT (access + refresh) | DRF **TokenAuthentication** (`rest_framework.authtoken`). `POST /auth/login/` returns one opaque `token`; there is no refresh endpoint. | Stores the token in `flutter_secure_storage` (`access_token` key; `refresh_token` slot stays empty) and sends `Authorization: Token <key>`. On any 401 the token is wiped and the app returns to `LoginScreen`. |
| `bookings` endpoint | Bookings are **`/appointments/`** | `BookingsRepository` talks to `/appointments/`. |
| Services nested under clinic | `/services/` is a flat, paginated list **without a clinic filter** | `ClinicsRepository.servicesForClinic` pages through `/services/` and filters by `service.clinic == clinic.id` on the client. |
| Clinic list paginated / searchable | `/clinics/` has **no pagination and no search** (plain JSON array) | Clinic search is done locally; API-side search + pagination are used for **appointments** (`search`, `status`, `page`). |
| — | `ALLOWED_HOSTS` defaults to `localhost,127.0.0.1,testserver` | Start Django with `DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2` so the emulator host is accepted. |

## Common formats

**Paginated list** (`ApiPagination`, page size 20, `page_size` ≤ 100):

```json
{ "count": 42, "next": "http://…/?page=2", "previous": null, "results": [ … ] }
```

**Error envelope** (`apps.core.exceptions.exception_handler`) — every 4xx:

```json
{ "code": "validation_error", "detail": "Please correct the indicated fields.",
  "fields": { "email": ["Enter a valid email address."] } }
```

Codes: `validation_error` (400), `not_authenticated` (401), `permission_denied` (403),
`not_found` (404), `conflict` / `email_exists` / `slot_conflict` (409), `throttled` (429).
Flutter maps these to `ApiException` (`lib/core/exceptions/api_exception.dart`); `fields`
are shown beside the matching form field.

## Endpoints used by the app

### Auth (`apps/users`)

| Endpoint | Method | Auth | Request body | Response body | Possible errors | Flutter feature |
|---|---|---|---|---|---|---|
| `/auth/register/` | POST | No (throttled) | `{email, first_name, last_name, password}` (password ≥ 8, Django validators) | `201 {id, email, first_name, last_name}` | 400 field errors, 409 `email_exists`, 429 | `RegisterScreen` → `AuthRepository.register` (then auto-login) |
| `/auth/login/` | POST | No (throttled) | `{email, password}` | `200 {token, user: User}` | 400 `"Invalid login credentials."`, 429 | `LoginScreen` → `AuthRepository.login` |
| `/auth/logout/` | POST | Token | — | `204` (deletes server token) | 401 | `ProfileScreen` sign out |
| `/auth/me/` | GET | Token | — | `User` | 401 | Session restore in `AuthGate`, `ProfileScreen` |
| `/auth/me/` | PATCH | Token | `{first_name?, last_name?, preferred_language?, timezone?}` | `User` | 400, 401 | (available, not used in UI) |

`User` = `{id, email, first_name, last_name, avatar, preferred_language, timezone, date_joined, memberships: [{clinic, clinic_name, role}], role}`
where `role ∈ owner | staff | driver | admin`.

### Pets (`apps/pets`)

| Endpoint | Method | Auth | Request body | Response body | Possible errors | Flutter feature |
|---|---|---|---|---|---|---|
| `/pets/?page=N` | GET | Token | — | Paginated `Pet` | 400 bad page, 401 | `PetsScreen` (infinite scroll), `HomeScreen`, `CreateBookingScreen` |
| `/pets/` | POST | Token | `{name, species, breed?, gender?, size?, date_of_birth?, weight_kg?, color?, microchip_number?, allergies?, notes?, clinic?}` | `201 Pet` | 400 (e.g. duplicate `microchip_number`), 401 | `AddPetScreen` |
| `/pets/{uuid}/` | GET | Token | — | `Pet` | 401, 403, 404 | `PetDetailsScreen` |
| `/pets/{uuid}/` | PATCH | Token | any writable subset | `Pet` | 400, 401, 403 | `AddPetScreen` (edit mode) |
| `/pets/{uuid}/` | DELETE | Token | — | `204` | 400 `"This pet has appointments and cannot be deleted."`, 403 | `PetDetailsScreen` delete (confirm dialog) |

`Pet` = `{id (uuid), owner, clinic, name, species, breed, gender (male|female|unknown), size (unknown|small|medium|large), date_of_birth (YYYY-MM-DD|null), weight_kg ("4.50"|null), color, microchip_number, photo, allergies, notes, created_at, updated_at}`

### Clinics & services (`apps/clinics`, `apps/booking`)

| Endpoint | Method | Auth | Request body | Response body | Possible errors | Flutter feature |
|---|---|---|---|---|---|---|
| `/clinics/` | GET | No (public) | — | `[Clinic]` (not paginated) | — | `ClinicsScreen` (cached to file for offline) |
| `/clinics/{id}/` | GET | No | — | `Clinic` | 404 | `ClinicDetailsScreen` |
| `/services/?page=N&page_size=100` | GET | Token | — | Paginated `Service` | 401 | `ClinicDetailsScreen`, `CreateBookingScreen` (cached for offline) |
| `/clinics/{id}/slots/?service=ID&date=YYYY-MM-DD` | GET | No | — | `{date, timezone, slots: [{starts_at, available}]}` | 400, 404 | `CreateBookingScreen` time picker |

`Clinic` = `{id, name, email, phone, address, city, country, description, opening_hours: {mon: [["09:00","18:00"]], …}, timezone, is_active, created_at, updated_at}`
`Service` = `{id, clinic, name, description, duration_minutes, price ("5000.00"), is_active}`

**Composition of two resources:** `ClinicDetailsScreen` merges `GET /clinics/{id}/` with
`GET /services/` (filtered to that clinic) into one `ClinicWithServices` view model.
`HomeScreen` also combines `/pets/` and `/appointments/` for the dashboard.

### Appointments = bookings (`apps/booking`)

| Endpoint | Method | Auth | Request body | Response body | Possible errors | Flutter feature |
|---|---|---|---|---|---|---|
| `/appointments/?page=N&status=booked\|cancelled\|completed&search=<pet name>&ordering=-starts_at` | GET | Token | — | Paginated `Appointment` | 400 bad filter, 401 | `MyBookingsScreen` (API search + status filter + infinite scroll), `HomeScreen` |
| `/appointments/` | POST | Token | `{clinic, pet, service, starts_at (ISO-8601)}` (+ optional `transport`) | `201 Appointment` | 400 (`starts_at`: future slot / opening hours; pet not yours; service not in clinic), 409 `slot_conflict` | `CreateBookingScreen` |
| `/appointments/{id}/cancel/` | POST | Token | — | `Appointment` (status `cancelled`) | 400 `"Appointment is not active."`, 403 | `MyBookingsScreen` cancel (confirm dialog) |
| `/appointments/{id}/` | GET | Token | — | `Appointment` | 404 | (repository) |

`Appointment` = `{id, clinic, owner, pet, service, starts_at, ends_at, status (booked|cancelled|completed), created_at, payment_status, transport: null|{id,status,assigned_driver,pickup_address}, pet_name, service_name, service_duration_minutes, clinic_name}`

## Endpoints present but intentionally not used

`/invitations/`, `/memberships/`, `/clinics/{id}/drivers|dashboard/`, `/transport/…`,
`/payments/…`, `/products/`, `/orders/`, `/prescriptions/`, `/stock/`, `/overview/`,
`/reminders/` — staff/driver/pharmacy features outside the pet-owner mobile scope.

## Running against the real backend

```bash
# backend
DJANGO_DEBUG=1 DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2 python manage.py migrate
DJANGO_DEBUG=1 python manage.py seed_demo          # owner1@petcare.example / DemoOnly-2026!
DJANGO_DEBUG=1 DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2 python manage.py runserver 0.0.0.0:8000

# app
flutter run                                         # real API
flutter run --dart-define=USE_FAKES=true            # no backend needed
```
