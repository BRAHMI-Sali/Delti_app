# Delti — Smart Queue MVP

Delti is a Flutter MVP that lets people take a digital queue ticket for public
services (post office, health center, library, ...) instead of waiting in line.
The same app also contains a provider mode for staff who manage the queue.

This project is the merged final MVP: the full Flutter/Android/iOS project from
the team plus the custom navigation, splash/logo, authentication and service
image work.

## Features

### Client
- Animated splash screen with the Delti logo.
- Sign up / log in as **User** or **Provider** (mock auth, any valid input works).
- Home with search, category filters and the **Our Services** list.
  - Service cards use the custom images `mainpost.png`, `hospital.png` and
    `library.png` (with an icon fallback if an image cannot load).
- Service details: live queue stats, best time to visit chart, take/cancel a
  ticket.
- My Tickets: list of today's tickets, ticket status filters, QR scanner.
- Ticket details / tracker with queue position and reminders.
- Alerts screen with reminder settings.
- Profile, account settings, history, privacy & terms.
- Custom bottom navigation (Home, My Tickets, Alerts, Profile) with the
  decorative app background.

### Provider
- Provider dashboard with queue overview.
- My Queue management (next / no-show / walk-ins).
- Visitors list and service settings.
- Provider account settings and privacy & terms.

## Project structure

```
lib/
  main.dart                     App entry point
  routes.dart                   Named routes for the whole app
  core/
    data/dummy_data.dart        In-memory demo data (services, tickets, users)
    theme/                      Colors and text styles
    utils/service_assets.dart   Maps a service to its image asset
    widgets/                    Shared widgets (scaffold, header, bottom nav, auth)
    screens/                    Shared screens (privacy & terms, delete dialog)
  features/
    authentification/screens/   Splash, sign up, verification
    client/screens/             Client home, login, tickets, scan, profile, ...
    client/logic/               Client queue/ticket logic
    provider/screens/           Provider dashboard and queue screens
assets/images/                  delti_logo, mainpost, hospital, library
android/ ios/ web/ ...          Native Flutter platform projects
```

## Run the app

```bash
flutter pub get
flutter run
```

If more than one device is connected, pick one:

```bash
flutter devices
flutter run -d <device-id>
```

Build an Android APK:

```bash
flutter build apk --release
```

The APK is produced at `build/app/outputs/flutter-apk/app-release.apk`
(debug builds use `app-debug.apk`).

## Demo flow

1. Launch the app: splash screen → login.
2. Choose **User** or **Provider** and continue (mock authentication, no backend).
   You can also use **Continue as Guest** to jump straight into the client app.
3. Client: open a service in **Our Services**, take a ticket, then check
   **My Tickets** and the ticket tracker.
4. Provider: open the queue dashboard and manage the queue.

## Notes / limitations

- This is a front-end MVP: all data comes from `lib/core/data/dummy_data.dart`
  and state is in memory. The `TODO` comments mark the future REST endpoints.
- Authentication is mocked; any well-formed phone/email/password is accepted.
- The QR scanner uses `mobile_scanner`. Camera permission is declared for
  Android; on iOS the camera usage description is set in `Info.plist`.
- Formatted text uses `google_fonts`, which caches fonts after first load; an
  internet connection is needed the first time fonts are downloaded.
