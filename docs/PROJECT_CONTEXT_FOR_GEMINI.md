# Delti – Complete Project Context

This document describes the Delti project (Flutter app + Python backend + Supabase database) so an AI assistant can understand the current situation, architecture, features and known issues without reading every file.

---

## 1. What Delti is

Delti is a queue-management platform for public services (post offices, banks, health centers, bureaus…):

- **Clients** discover services/branches, book a ticket (digital or by scanning a paper-ticket QR), follow their position in the queue, and receive alerts.
- **Providers** (branch managers) manage their branch queue: call next visitor, skip, add walk-in visitors, open/close the queue, configure counters and opening hours, and display a branch QR code.
- The app has an English / French / Arabic UI (RTL for Arabic) and uses Firebase Cloud Messaging for push notifications plus local notifications.

---

## 2. Tech stack

### Flutter app (`lib/`)
- Dart SDK `^3.13.7`, Flutter
- State management: `flutter_bloc` (Cubits) + `equatable`
- Local storage: `sqflite`, `path`, `shared_preferences`
- Networking: `dio`
- QR: `mobile_scanner` (scanning), `qr_flutter` (generating the provider branch QR)
- Phone/share: `url_launcher`, `share_plus`
- Notifications: `firebase_core`, `firebase_messaging`, `flutter_local_notifications`
- Localization: `flutter_localizations`, `intl` (ARB-based `flutter gen-l10n`)

### Backend (`delti_backend/`)
- Python Flask + Flask-Cors, deployed on **Render**: `https://delti-backend.onrender.com`
- Database: **Supabase** (PostgreSQL) through the `supabase` Python client
- Auth: `PyJWT` (HS256), password hashing with `werkzeug.security`
- Email OTP delivery: Brevo HTTPS API → Resend HTTPS API → SMTP fallback (Gmail SMTP is blocked from Render)
- `python-dotenv` for local `.env`, `gunicorn` for production

### Database
- Supabase (hosted Postgres, shared with teammates)
- On-device SQLite database `delti_app.db` (shared by all Flutter features)

---

## 3. Repository layout

Top level:
- `lib/` – Flutter source
- `delti_backend/` – Flask backend (`app.py`, `requirements.txt`, `.env` (never committed), `migrations/001_create_pending_verifications.sql`)
- `android/`, `ios/`, `web/`, `windows/`, `linux/`, `macos/` – platform folders
- `test/` – Flutter tests
- `pubspec.yaml`, `l10n.yaml`, `firebase.json`

Flutter `lib/` tree:

```
lib/
  main.dart                  # DI, Firebase/FCM init, localization, routes
  routes.dart                # AppRoutes constants + route table
  firebase_options.dart      # Firebase config (generated)
  core/
    config/ (api_config.dart, app_config.dart)
    constants/ (app_constants.dart, schema_keys.dart)
    database/ (local_store.dart, session_storage.dart, sqlite_local_store.dart)
    network/ (api_gateway.dart, dio_api_gateway.dart)
    router/ (app_router.dart)
    screens/ (delete_account_dialog.dart, privacy_terms_screen.dart)
    services/ (external_services.dart, fcm_service.dart)
    theme/ (app_colors.dart, app_text_style.dart)
    utils/ (service_assets.dart)
    widgets/ (app_botnav, app_confirm_dialog, app_header, app_scaffold,
              app_service_card, auth_widgets, provider_botnav)
  features/
    auth/
      data/models/user_model.dart
      data/repositories/auth_repository.dart
      logic/ (auth_cubit.dart, auth_state.dart)
      presentation/screens/ (login_screen, signup_screen, splash_screen, verification_screen)
    client/
      data/models/ (app_notification, service_model, ticket_model)
      data/repositories/ (notification_repository, service_repository, ticket_repository)
      logic/ (notification_cubit, service_cubit, service_state, ticket_cubit, ticket_state)
      presentation/logic/client_logic.dart
      presentation/screens/ (account_settings, alert, client_profile, history,
                             home, my_tickets, scan_ticket, service, ticket)
      presentation/widgets/client_widgets.dart
    provider/
      data/datasources/provider_local_data_source.dart
      data/models/ (pending_operation, provider_account, provider_exception,
                    provider_sync_report, provider_visitor)
      data/repositories/ (provider_repository.dart, queue_repository.dart)
      logic/ (auth_cubit.dart, provider_cubit.dart, provider_state.dart, queue_state.dart)
      presentation/screens/ (my_queue, provider_account_settings, provider_main,
                             provider_service, provider_visitors)
      presentation/widgets/ (provider_header, provider_modals, provider_widgets,
                             service_branch_card, visitor_tile)
  l10n/
    app_en.arb / app_fr.arb / app_ar.arb      # translation sources
    app_localizations.dart                    # generated base class
    app_localizations_en/fr/ar.dart           # generated per-locale implementations
    l10n.dart                                 # extension `context.l10n`
    local_cubit.dart                          # LocaleCubit (persists chosen language)
```

---

## 4. Flutter architecture

- **Feature-first with layers**: each feature has `data` (models, repositories, data sources), `logic` (Cubit + State), `presentation` (screens/widgets).
- **State management**: `flutter_bloc` Cubits. Main cubits: `AuthCubit`, `ServiceCubit`, `TicketCubit`, `ProviderCubit`, `NotificationCubit`, `LocaleCubit`.
- **Dependency injection**: manual construction in `main.dart`, provided via `RepositoryProvider` / `MultiBlocProvider` above `MaterialApp`.
- **Networking**: `ApiGateway` interface (`lib/core/network/api_gateway.dart`) implemented by `DioApiGateway` (`lib/core/network/dio_api_gateway.dart`). Dio base URL from `ApiConfig.baseUrl`; bearer token injected by an interceptor from `SessionStorage`; 30 s connect/send/receive timeouts; backend `message` preserved in errors.
- **API base URL** (`lib/core/config/api_config.dart`):
  - `--dart-define=API_BASE_URL=https://delti-backend.onrender.com` in production.
  - Fallbacks only when not provided: Android emulator `http://10.0.2.2:8080`, desktop/web `http://127.0.0.1:8080`, optional LAN IP `172.30.104.165:8080`.
- **Session**: `SessionStorage` (shared_preferences) saves token + user map; `AuthCubit.checkSession()` restores on splash.
- **Local DB**: `LocalStore` interface + `SqliteLocalStore` (singleton-ish, injected) using `delti_app.db`.

### Auth flow (Flutter)
- `SignUpScreen` → `AuthCubit.register()` → `AuthRepository.register()` → `POST /auth/register`.
- On success the cubit emits `AuthOtpRequired(email, pendingUser, message, cooldownSeconds)` and the app navigates to `VerificationScreen` (route `'Verify'`, arguments include email, isProvider, cooldownSeconds, message).
- `VerificationScreen` → `AuthCubit.verifyOtp()` → `POST /auth/verify-otp`. On `Authenticated`, navigates to `ProviderHome` or `ClientHome` depending on the returned role.
- Resend: `AuthCubit.resendOtp()` → `POST /auth/resend-otp`; success emits `AuthOtpResent`, failure `AuthError`. The screen disables resend during cooldown/in-flight and only shows success when it actually succeeded.
- `AuthState` classes: `AuthInitial`, `AuthLoading`, `Authenticated`, `AuthOtpRequired`, `AuthOtpResent`, `Unauthenticated`, `AuthError`.

---

## 5. Local SQLite database (`delti_app.db`, schema version 5)

Defined in `lib/core/database/sqlite_local_store.dart`:

| Table | Purpose |
|---|---|
| `services_cache` | Cached services/branches from backend |
| `tickets` | Client tickets (active/history, scanned paper tickets, queue position fields) |
| `provider_visitors` | Provider-side visitor queue rows |
| `pending_operations` | Offline provider operations waiting to sync |
| `notifications` | Locally stored alerts shown in the Alerts screen (added in v5) |

`onUpgrade` adds missing tables/columns without deleting user data. Tickets moved from a separate `delti_tickets.db` to this shared DB.

---

## 6. Backend (`delti_backend/app.py`)

Flask app with CORS, Supabase client, JWT helpers:
- `create_jwt_token(user_id, role)`: HS256, claims `sub`, `role`, `exp` (7 days).
- `get_auth_user()`: validates `Authorization: Bearer <token>`.
- `serialize_user(row)`: `{id, fullName, email, phone, role, serviceId}`.
- `serialize_service(row)`: maps snake_case DB columns to camelCase JSON (id, name, organization, category, wilaya, address, opensAt, closesAt, nowServing, waitingCount, estWaitMinutes, isQueueActive…).
- `serialize_ticket(row, ...)`: ticket JSON used by the app.

### Supabase tables used by the backend
- `users` – id, full_name, email, phone, password_hash, role, service_id (when column exists)
- `services` – branch data (name, organization, category, wilaya, address, opens_at, closes_at, now_serving, waiting_count, est_wait_minutes, is_queue_active, provider link column…)
- `tickets` – client tickets
- `pending_verifications` – persistent OTP store: `email` (PK), `code_hash`, `expires_at`, `user_data` (jsonb), `attempts`, `last_sent_at`, `created_at`, `updated_at`

### HTTP endpoints

| Method | Path | Purpose |
|---|---|---|
| GET | `/` | Health check (`{"status":"ok","service":"Delti API"}`) |
| POST | `/auth/register` | Validate signup, send OTP, persist pending registration |
| POST | `/auth/resend-otp` | Send a new OTP (60 s cooldown, resets attempts) |
| POST | `/auth/verify-otp` | Check OTP (5-min expiry, max 5 attempts), create user (+provider service), return JWT |
| GET | `/auth/me` | Current user from bearer token |
| PATCH | `/auth/profile` | Update current user's profile |
| POST | `/auth/login` | Email + password login, returns JWT + user |
| POST | `/auth/change-password` | Change password (requires bearer token) |
| GET | `/services` | Public services list |
| PATCH | `/services/<id>/queue` | Queue update (compat) |
| POST | `/tickets/book` | Book a ticket |
| GET | `/tickets/my` | My tickets |
| POST | `/tickets/<id>/cancel` | Cancel ticket |
| GET/PATCH | `/providers/me` | Provider account read/update |
| GET | `/services/<id>/queue` | Provider queue snapshot |
| PATCH | `/services/<id>/queue` | Provider queue update (compat, registered a second time – first registration wins) |
| PATCH | `/services/<id>/queue/settings` | Queue settings (counters, walk-ins, open, hours) |
| POST | `/services/<id>/tickets/walk-in` | Add walk-in visitor ticket |
| POST | `/services/<id>/queue/call-next` | Call next visitor |
| POST | `/services/<id>/queue/skip-next` | Skip next visitor |
| POST | `/services/<id>/tickets/<ticket_id>/skip` | Skip a specific visitor |

### Registration / OTP behavior (important)

- Validates: full name, email format, password ≥ 6 chars, role in {client, provider}; providers must send a `service` payload (name required; organization/category/wilaya/address/opening hours/counters sanitized into canonical fields).
- If a verified user already exists for the email → `409` "An account with this email already exists. Please log in."
- If an unverified pending registration exists → allowed to request a new code, but only after the 60 s cooldown (`429` + `retryAfterSeconds`).
- Generates a 6-digit code, stores only `sha256(email:code:JWT_SECRET)` in `pending_verifications`, expiry 5 minutes.
- Stores the pending user data as JSON (including `password_hash`, **not** the plaintext password; role; sanitized service).
- Sends the email **before** saving the pending row; if email sending fails → `502` (never a fake 200), logs the real error server-side.
- `verify-otp`: expired → `400`; ≥5 wrong attempts → `429`; wrong code → `400` with `remainingAttempts`; correct code → creates the `users` row, creates/links the provider `services` row, deletes the pending row, returns `{token, user}` (201). Duplicate insert races → `409`.
- OTPs are invalidated by each new register/resend (new hash overwrites the old).

### Email sending (`send_otp_email`)

Priority:
1. **Brevo** if `BREVO_API_KEY` is set (`BREVO_SENDER_EMAIL`, optional `BREVO_SENDER_NAME`) → `https://api.brevo.com/v3/smtp/email`
2. **Resend** if `RESEND_API_KEY` is set (`RESEND_FROM`) → `https://api.resend.com/emails`
3. **SMTP** fallback (`SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS`; port 465 = SSL, 587 = STARTTLS)

On Render, outbound SMTP is blocked (`[Errno 101] Network is unreachable`), so an HTTPS email API is required. Resend's `onboarding@resend.dev` sender only delivers to the Resend account owner's email unless a domain is verified. `delti-app.com` is intended as the verified sending domain.

### Backend environment variables
- Required: `SUPABASE_URL`, `SUPABASE_KEY`, `JWT_SECRET`
- Email (one of): `BREVO_API_KEY` + `BREVO_SENDER_EMAIL` (+ `BREVO_SENDER_NAME`), or `RESEND_API_KEY` + `RESEND_FROM`, or SMTP vars
- Render startup: `PORT` (provided by Render), `FLASK_DEBUG` off by default
- Local dev uses `delti_backend/.env` (gitignored; currently only Supabase/JWT/SMTP values).

---

## 7. Client features

- **Home** (`home_screen.dart`): service list/search/categories from `ServiceCubit`; QR icon opens the ticket scanner; bell opens Alerts.
- **Service details** (`service_screen.dart`): branch info and booking.
- **My tickets** (`my_tickets_screen.dart`) and **Ticket** (`ticket_screen.dart`): active tickets, position, estimated wait, cancel.
- **History** (`history_screen.dart`): past tickets.
- **Scan ticket** (`scan_ticket_screen.dart`): `MobileScanner` camera; `TicketCubit.parseScannedQr()` → `ScannedTicket.parse()` in `ticket_repository.dart` expects the paper-ticket format `serviceId|organization|serviceName|ticketNumber`; booked into the local DB via `bookScannedTicket`.
- **Alerts** (`alert_screen.dart`): notifications from the local `notifications` table (FCM foreground messages are stored there by `FcmService`).
- **Profile / account settings**: edit profile, change password, delete account, language selection.

---

## 8. Provider features

- **ProviderMainScreen**: bottom navigation between My Queue, Visitors, My Service, Settings.
- **MyQueueScreen**: branch card, queue status, call next/skip, walk-in modal, QR enrollment modal (header icon and a button).
- **ProviderServiceScreen**: branch statistics, queue controls (counters, walk-ins, open/paused, closing time), account card.
- **ProviderVisitorsScreen**: waiting/history visitor tabs.
- **ProviderAccountSettingsScreen**: edit branch + manager info, change password, language, logout, delete account.
- `ProviderCubit` + `ProviderRepository` load the provider account, linked service and visitors; offline changes go to `pending_operations` and sync when possible; `ProviderLocalDataSource` bridges provider visitors with the shared `tickets` table (same-device).
- **Branch QR** (`provider_modals.dart`, `showQrEnrollmentModal`): `qr_flutter` `QrImageView` (size 110) with payload:
  `delti://branch?serviceId=<encoded>&name=<encoded>&org=<encoded>`
  A "Simulate Customer Scan" button still adds a local QR visitor for testing. The client app does not yet parse this branch payload (its scanner currently accepts ticket QRs only).

---

## 9. Notifications (FCM)

- `main.dart` initializes Firebase and `FcmService` (`lib/core/services/fcm_service.dart`), requests permission, gets the token, listens to foreground messages, background handler and notification taps (taps navigate to the Alerts route).
- Foreground notifications are saved through `NotificationRepository` into the SQLite `notifications` table and shown by `NotificationCubit` in the Alerts screen; `flutter_local_notifications` shows them natively.
- Firebase config files: `android/app/google-services.json`, `lib/firebase_options.dart`, `firebase.json`, `web/firebase-messaging-sw.js`.
- Known device issue: token retrieval fails with `FIS_AUTH_ERROR` / "Firebase Installations Service is unavailable" (non-blocking; app runs).
- The backend does not send FCM pushes yet; no server-side FCM is implemented.

---

## 10. Localization

- Config `l10n.yaml`: `arb-dir: lib/l10n`, template `app_en.arb`, output class `AppLocalizations`, `nullable-getter: false`.
- Locales: `en` (template), `fr`, `ar` (RTL). 169 keys covering provider UI, errors, dialogs, sync, QR, etc.
- Generated files `app_localizations*.dart` are committed and must be regenerated with `flutter gen-l10n` after ARB edits (a Flutter build also regenerates them).
- `LocaleCubit` (`local_cubit.dart`) stores the selected language in shared_preferences and is used by `MaterialApp.locale`.
- ARB files are saved ASCII-safe JSON because Windows editors had corrupted accents/Arabic (mojibake like `A�`, `Ã©`, `Ø...`); French/Arabic strings were repaired and must stay valid UTF-8.
- UI is used with `context.l10n` extension (`l10n.dart`).

---

## 11. How to build/run

Flutter on a physical Android phone:
```powershell
flutter pub get
flutter run -d <deviceId> --dart-define=API_BASE_URL=https://delti-backend.onrender.com
```
Without `API_BASE_URL`, the app falls back to localhost/LAN (fails on a real phone).

Backend locally:
```powershell
cd delti_backend
pip install -r requirements.txt
python app.py
```

Backend on Render: service `delti-backend`, repo branch `soundous_sprint1`, start via gunicorn (see repo config); env vars set in Render dashboard; manual deploy after pushing.

Supabase migration (once): run `delti_backend/migrations/001_create_pending_verifications.sql` in the Supabase SQL editor.

---

## 12. Current state (as of the latest work)

Done:
- Client and provider signup/OTP logic implemented and secured (hashed OTPs, 5-min expiry, 60s cooldown, 5 attempts, persistent store in Supabase).
- Provider QR modal now generates a real QR.
- French/Arabic localization repaired (ARBs + generated Dart).
- `flutter test` passes 31/31; `flutter analyze` shows no errors (only deprecation infos).
- Local OTP flow test with a stubbed email sender passed: register 200, cooldown 429, wrong OTP 400, resend invalidates old OTP.
- Backend reachable at `https://delti-backend.onrender.com/` → `{"status":"ok","service":"Delti API"}`.

Known issues / open items:
- **OTP email on Render**: last error shown in the app was `resend 403`. Resend rejects the request (most likely `RESEND_FROM` still uses `onboarding@resend.dev` and/or `delti-app.com` is not verified). Gmail SMTP login works from a PC but Render blocks SMTP. Brevo is the fallback that needs no domain.
- **FCM token** fails on the test phone (`FIS_AUTH_ERROR`); push notifications are non-blocking.
- Client↔provider synchronization across devices depends on the hosted backend; the local bridge only mirrors data on the same device.
- `PATCH /services/<id>/queue` is declared twice in `app.py`; the second handler is shadowed.
- Full end-to-end signup with a real inbox has not yet been proven on the deployed backend.

---

## 13. Testing

- `flutter test`: 31 tests, all passing (client service/ticket cubits and repositories, provider logout navigation, provider account tests).
- `python -m py_compile delti_backend/app.py`: OK.
- Local backend flow test (stubbed email): register → cooldown → wrong OTP → resend → old OTP rejected → cleanup: all passed.

---

## 14. Short code excerpts for orientation

API base URL (`lib/core/config/api_config.dart`):
```dart
static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
static String get baseUrl {
  final configured = apiBaseUrl.trim();
  if (configured.isNotEmpty) {
    return configured.endsWith('/') ? configured.substring(0, configured.length - 1) : configured;
  }
  if (Platform.isAndroid) return 'http://10.0.2.2:$port';
  return 'http://127.0.0.1:$port';
}
```

Auth cubit register (emits OTP-required state):
```dart
final response = await _authRepository.register(/* ... */);
final pendingUser = UserModel(id: '', fullName: fullName.trim(), email: email.trim(),
    phone: phone.trim(), role: role, service: providerService, ...);
_pendingUser = pendingUser;
emit(AuthOtpRequired(email: email.trim(), pendingUser: pendingUser,
    message: (response['message'] ?? 'Verification code sent to your email.').toString(),
    cooldownSeconds: (response['cooldownSeconds'] as num?)?.toInt() ?? 60));
```

Backend OTP hash:
```python
def _hash_otp(email: str, code: str) -> str:
    raw = f"{email}:{code}:{JWT_SECRET}".encode("utf-8")
    return hashlib.sha256(raw).hexdigest()
```

Branch QR payload (provider modal):
```dart
final qrData =
    'delti://branch?serviceId=${Uri.encodeComponent(serviceId)}'
    '&name=${Uri.encodeComponent(serviceName)}'
    '&org=${Uri.encodeComponent(organization)}';
```

Paper-ticket QR format parsed by the client scanner:
```
serviceId|organization|serviceName|ticketNumber
```
