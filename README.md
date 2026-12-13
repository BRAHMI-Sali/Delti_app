# Delti App

A mobile application for smart queue management.

## Requirements

- Flutter SDK
- Python 3.10+
- A Supabase project
- An email provider account (Brevo, Resend, or SMTP)

## Flutter app

Install dependencies:

```powershell
flutter pub get
```

Run on a connected phone:

```powershell
flutter run --dart-define=API_BASE_URL=https://delti-backend.onrender.com
```

Build a release APK:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://delti-backend.onrender.com
```

The APK is written to:

```text
build/app/outputs/flutter-apk/app-release.apk
```

For a local backend, replace the URL with your computer's LAN address, for
example `http://192.168.1.10:8080`. The phone and computer must be on the same
Wi-Fi network.

## Backend setup

```powershell
cd delti_backend
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

On macOS/Linux, activate the virtual environment with:

```bash
source .venv/bin/activate
```

Then open `delti_backend/.env` and fill in:

- `SUPABASE_URL` and `SUPABASE_KEY`
- `JWT_SECRET`
- One email provider: `BREVO_*`, `RESEND_*`, or `SMTP_*`

The backend requires the `pending_verifications` table used for OTP storage.
Run `delti_backend/migrations/001_create_pending_verifications.sql` in the
Supabase SQL editor if it does not exist yet.

Start the backend:

```powershell
python app.py
```

It listens on `http://0.0.0.0:8080` by default.

### Render

Set the same variables in the Render dashboard. Do not upload `.env`.
Render injects them as environment variables at runtime.

## Secrets

`delti_backend/.env` is ignored by Git and must never be committed. Ask the
project owner for the real values through a private channel, or create your own
Supabase project and email-provider key for local development.
