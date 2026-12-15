import os
import random
import smtplib
import json
import uuid
import urllib.request
import urllib.error
import hashlib
from datetime import datetime, timedelta, timezone
from email.message import EmailMessage

import firebase_admin
from firebase_admin import credentials, messaging
import jwt
from dotenv import load_dotenv
from flask import Flask, jsonify, request
from flask_cors import CORS
from supabase import Client, create_client
from werkzeug.security import check_password_hash, generate_password_hash

load_dotenv()

app = Flask(__name__)
CORS(app)

SUPABASE_URL = os.getenv("SUPABASE_URL")
SUPABASE_KEY = os.getenv("SUPABASE_KEY")
JWT_SECRET = os.getenv("JWT_SECRET", "delti-dev-secret-change-in-prod")

if not SUPABASE_URL or not SUPABASE_KEY:
    raise RuntimeError("SUPABASE_URL and SUPABASE_KEY must be set in .env")

supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

# Initialize Firebase Admin SDK (for FCM push notifications)
if not firebase_admin._apps:
    _sa_raw = os.getenv("FIREBASE_SERVICE_ACCOUNT_JSON", "").strip()
    if _sa_raw:
        firebase_admin.initialize_app(credentials.Certificate(json.loads(_sa_raw)))

PENDING_OTPS_FALLBACK: dict[str, dict] = {}
OTP_EXPIRES_MINUTES = 5
OTP_RESEND_COOLDOWN_SECONDS = 60
OTP_MAX_ATTEMPTS = 5
PENDING_VERIFICATIONS_TABLE = "pending_verifications"


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


def _utcnow_iso() -> str:
    return _utcnow().isoformat()


def _normalize_email(value: str | None) -> str:
    return (value or "").strip().lower()


def _hash_otp(email: str, code: str) -> str:
    raw = f"{email}:{code}:{JWT_SECRET}".encode("utf-8")
    return hashlib.sha256(raw).hexdigest()


def _parse_iso_dt(value: str | None) -> datetime | None:
    if not value:
        return None
    try:
        dt = datetime.fromisoformat(value.replace("Z", "+00:00"))
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt.astimezone(timezone.utc)
    except Exception:
        return None


def _safe_json_user_data(value):
    if isinstance(value, dict):
        return value
    if isinstance(value, str):
        try:
            parsed = json.loads(value)
            return parsed if isinstance(parsed, dict) else {}
        except Exception:
            return {}
    return {}


def _pending_row_from_fallback(email: str) -> dict | None:
    row = PENDING_OTPS_FALLBACK.get(email)
    if not row:
        return None
    return {
        "email": email,
        "code_hash": row.get("code_hash"),
        "expires_at": row.get("expires_at"),
        "user_data": row.get("user_data") or {},
        "attempts": int(row.get("attempts") or 0),
        "last_sent_at": row.get("last_sent_at"),
        "created_at": row.get("created_at"),
        "updated_at": row.get("updated_at"),
    }


def _save_pending_row(row: dict) -> None:
    payload = {
        "email": row["email"],
        "code_hash": row["code_hash"],
        "expires_at": row["expires_at"],
        "user_data": row.get("user_data") or {},
        "attempts": int(row.get("attempts") or 0),
        "last_sent_at": row.get("last_sent_at"),
        "created_at": row.get("created_at"),
        "updated_at": row.get("updated_at"),
    }
    try:
        supabase.table(PENDING_VERIFICATIONS_TABLE).upsert(payload, on_conflict="email").execute()
        PENDING_OTPS_FALLBACK[row["email"]] = payload
    except Exception:
        PENDING_OTPS_FALLBACK[row["email"]] = payload


def _get_pending_row(email: str) -> dict | None:
    try:
        res = (
            supabase.table(PENDING_VERIFICATIONS_TABLE)
            .select("*")
            .eq("email", email)
            .limit(1)
            .execute()
        )
        if res.data:
            row = res.data[0]
            row["user_data"] = _safe_json_user_data(row.get("user_data"))
            row["attempts"] = int(row.get("attempts") or 0)
            PENDING_OTPS_FALLBACK[email] = row
            return row
    except Exception:
        pass
    return _pending_row_from_fallback(email)


def _delete_pending_row(email: str) -> None:
    try:
        supabase.table(PENDING_VERIFICATIONS_TABLE).delete().eq("email", email).execute()
    except Exception:
        pass
    PENDING_OTPS_FALLBACK.pop(email, None)


def _validate_email_format(email: str) -> bool:
    if "@" not in email or email.startswith("@") or email.endswith("@"):
        return False
    local, _, domain = email.partition("@")
    return bool(local) and "." in domain and " " not in email


def _clean_uuid(value: str | None) -> str | None:
    if not value:
        return None
    raw = str(value).strip()
    if raw.startswith("local_service_"):
        raw = raw[len("local_service_"):]
    try:
        return str(uuid.UUID(raw))
    except ValueError:
        return None


def _sanitize_service_payload(service: dict | None) -> dict | None:
    if not isinstance(service, dict):
        return None
    name = str(service.get("name") or "").strip()
    if not name:
        return None
    payload = {
        "name": name,
        "organization": str(service.get("organization") or service.get("category") or "Other").strip() or "Other",
        "category": str(service.get("category") or "other").strip().lower() or "other",
        "wilaya": str(service.get("wilaya") or "").strip(),
        "address": str(service.get("address") or service.get("location") or "").strip(),
        "opens_at": str(service.get("opensAt") or service.get("opens_at") or "08:00").strip() or "08:00",
        "closes_at": str(service.get("closesAt") or service.get("closes_at") or "17:00").strip() or "17:00",
        "is_open": bool(service.get("isOpen", service.get("is_open", True))),
        "is_queue_active": bool(service.get("isQueueActive", service.get("is_queue_active", True))),
        "now_serving": int(service.get("nowServing", service.get("now_serving", 0)) or 0),
        "waiting_count": int(service.get("waitingCount", service.get("waiting_count", 0)) or 0),
        "est_wait_minutes": int(service.get("estWaitMinutes", service.get("est_wait_minutes", 0)) or 0),
        "open_counters": int(service.get("openCounters", service.get("open_counters", 1)) or 1),
        "allow_walk_ins": bool(service.get("allowWalkIns", service.get("allow_walk_ins", True))),
    }
    return payload


def _create_service_for_provider(user_id: str, service_payload: dict) -> dict | None:
    payload = dict(service_payload)
    candidates = [
        {**payload, "provider_id": str(user_id)},
        {**payload, "user_id": str(user_id)},
        payload,
    ]
    last_error = None
    for candidate in candidates:
        try:
            res = supabase.table("services").insert(candidate).execute()
            if res.data:
                return res.data[0]
        except Exception as e:
            last_error = e
            continue
    if last_error:
        raise last_error
    return None


def _link_provider_to_service(user_id: str, service_id: str) -> dict | None:
    for field in ("service_id",):
        try:
            res = (
                supabase.table("users")
                .update({field: str(service_id)})
                .eq("id", str(user_id))
                .execute()
            )
            if res.data:
                return res.data[0]
        except Exception:
            continue
    return None


def _fetch_service_by_id(service_id: str | None) -> dict | None:
    clean_id = _clean_uuid(service_id)
    if not clean_id:
        return None
    try:
        res = supabase.table("services").select("*").eq("id", clean_id).limit(1).execute()
        if res.data:
            return res.data[0]
    except Exception:
        return None
    return None


def _ensure_provider_service(user_row: dict) -> tuple[dict, dict | None]:
    if (user_row.get("role") or "").lower() != "provider":
        return user_row, None

    user_id = str(user_row.get("id") or "")
    service_row = _fetch_service_by_id(user_row.get("service_id"))

    if not service_row and user_id:
        for col in ("provider_id", "user_id"):
            try:
                res = supabase.table("services").select("*").eq(col, user_id).limit(1).execute()
                if res.data:
                    service_row = res.data[0]
                    break
            except Exception:
                continue

    if not service_row and user_id:
        default_name = f"{user_row.get('full_name') or 'Delti'} Branch".strip()
        service_row = _create_service_for_provider(user_id, {
            "name": default_name,
            "organization": "Other",
            "category": "other",
            "wilaya": "",
            "address": "",
            "opens_at": "08:00",
            "closes_at": "17:00",
            "is_open": True,
            "is_queue_active": True,
            "now_serving": 0,
            "waiting_count": 0,
            "est_wait_minutes": 0,
            "open_counters": 1,
            "allow_walk_ins": True,
        })

    if service_row and service_row.get("id") and str(user_row.get("service_id") or "") != str(service_row["id"]):
        linked = _link_provider_to_service(user_id, str(service_row["id"]))
        if linked:
            user_row = linked
        else:
            user_row = {**user_row, "service_id": str(service_row["id"])}

    return user_row, service_row


def send_fcm_push(fcm_token: str | None, title: str, body: str, data: dict | None = None) -> bool:
    if not fcm_token or not firebase_admin._apps:
        return False
    try:
        message = messaging.Message(
            token=fcm_token,
            notification=messaging.Notification(title=title, body=body),
            android=messaging.AndroidConfig(
                priority="high",
                notification=messaging.AndroidNotification(
                    channel_id="delti_alerts_channel",
                    sound="default",
                ),
            ),
            data={k: str(v) for k, v in (data or {}).items()},
        )
        messaging.send(message)
        return True
    except Exception as e:
        app.logger.warning("FCM send failed: %s", e)
        return False


def send_otp_email(to_email: str, code: str) -> None:
    brevo_api_key = os.getenv("BREVO_API_KEY")
    brevo_sender_email = os.getenv("BREVO_SENDER_EMAIL")
    brevo_sender_name = os.getenv("BREVO_SENDER_NAME", "Delti")
    resend_api_key = os.getenv("RESEND_API_KEY")
    resend_from = os.getenv("RESEND_FROM")

    subject = f"{code} is your Delti verification code"
    text_body = (
        f"Welcome to Delti!\n\n"
        f"Your 6-digit verification code is: {code}\n"
        f"This code expires in {OTP_EXPIRES_MINUTES} minutes.\n\n"
        f"If you did not create a Delti account, you can safely ignore this email."
    )

    if brevo_api_key:
        if not brevo_sender_email:
            raise RuntimeError("BREVO_SENDER_EMAIL must be set when using BREVO_API_KEY")
        payload = {
            "sender": {"name": brevo_sender_name, "email": brevo_sender_email},
            "to": [{"email": to_email}],
            "subject": subject,
            "textContent": text_body,
        }
        req = urllib.request.Request(
            "https://api.brevo.com/v3/smtp/email",
            data=json.dumps(payload).encode("utf-8"),
            headers={
                "api-key": brevo_api_key,
                "Content-Type": "application/json",
                "accept": "application/json",
            },
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=20) as resp:
                if resp.status < 200 or resp.status >= 300:
                    raise RuntimeError(f"Brevo API returned status {resp.status}")
        except urllib.error.HTTPError as e:
            detail = e.read().decode("utf-8", errors="ignore")
            raise RuntimeError(f"Brevo API error {e.code}: {detail[:300]}")
        return

    if resend_api_key:
        if not resend_from:
            raise RuntimeError("RESEND_FROM must be set when using RESEND_API_KEY")
        payload = {
            "from": resend_from,
            "to": [to_email],
            "subject": subject,
            "text": text_body,
        }
        req = urllib.request.Request(
            "https://api.resend.com/emails",
            data=json.dumps(payload).encode("utf-8"),
            headers={
                "Authorization": f"Bearer {resend_api_key}",
                "Content-Type": "application/json",
            },
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=20) as resp:
                if resp.status < 200 or resp.status >= 300:
                    raise RuntimeError(f"Resend API returned status {resp.status}")
        except urllib.error.HTTPError as e:
            detail = e.read().decode("utf-8", errors="ignore")
            raise RuntimeError(f"Resend API error {e.code}: {detail[:300]}")
        return

    smtp_host = os.getenv("SMTP_HOST", "smtp.gmail.com")
    smtp_port = int(os.getenv("SMTP_PORT", "587"))
    smtp_user = os.getenv("SMTP_USER")
    smtp_pass = os.getenv("SMTP_PASS")

    if not smtp_user or not smtp_pass:
        raise RuntimeError("SMTP_USER/SMTP_PASS not set (and RESEND_API_KEY not set)")

    msg = EmailMessage()
    msg["Subject"] = subject
    msg["From"] = f"Delti <{smtp_user}>"
    msg["To"] = to_email
    msg.set_content(text_body)

    if smtp_port == 465:
        with smtplib.SMTP_SSL(smtp_host, smtp_port, timeout=20) as server:
            server.login(smtp_user, smtp_pass)
            server.send_message(msg)
    else:
        with smtplib.SMTP(smtp_host, smtp_port, timeout=20) as server:
            server.ehlo()
            server.starttls()
            server.ehlo()
            server.login(smtp_user, smtp_pass)
            server.send_message(msg)


def create_jwt_token(user_id: str, role: str) -> str:
    payload = {
        "sub": str(user_id),
        "role": role,
        "exp": datetime.now(timezone.utc) + timedelta(days=7),
    }
    return jwt.encode(payload, JWT_SECRET, algorithm="HS256")


def serialize_user(row: dict) -> dict:
    return {
        "id": str(row.get("id", "")),
        "fullName": row.get("full_name") or row.get("name") or "",
        "email": row.get("email", ""),
        "phone": row.get("phone", ""),
        "role": row.get("role", "client"),
        "serviceId": row.get("service_id"),
    }


def get_bearer_token() -> str | None:
    auth_header = request.headers.get("Authorization", "")
    if not auth_header.startswith("Bearer "):
        return None
    token = auth_header.split(" ", 1)[1].strip()
    return token or None


def get_auth_user(required: bool = True):
    token = get_bearer_token()
    if not token:
        if required:
            return None, (jsonify({"message": "Missing authorization token"}), 401)
        return None, None
    try:
        decoded = jwt.decode(token, JWT_SECRET, algorithms=["HS256"])
        user_id = _clean_uuid(decoded.get("sub"))
    except jwt.PyJWTError:
        if required:
            return None, (jsonify({"message": "Invalid or expired token"}), 401)
        return None, None

    if not user_id:
        if required:
            return None, (jsonify({"message": "Invalid user ID in token"}), 401)
        return None, None

    res = supabase.table("users").select("*").eq("id", user_id).limit(1).execute()
    if not res.data:
        if required:
            return None, (jsonify({"message": "User not found"}), 404)
        return None, None
    return res.data[0], None


def serialize_service(row: dict) -> dict:
    return {
        "id": str(row.get("id", "")),
        "providerId": str(row.get("provider_id") or row.get("user_id") or ""),
        "name": row.get("name", ""),
        "organization": row.get("organization", ""),
        "category": row.get("category", "other"),
        "wilaya": row.get("wilaya", ""),
        "address": row.get("address", ""),
        "opensAt": row.get("opens_at", "08:00"),
        "closesAt": row.get("closes_at", "17:00"),
        "nowServing": int(row.get("now_serving", 0)),
        "waitingCount": int(row.get("waiting_count", 0)),
        "estWaitMinutes": int(row.get("est_wait_minutes", 0)),
        "isOpen": bool(row.get("is_open", True)),
        "isQueueActive": bool(row.get("is_queue_active", True)),
        "openCounters": int(row.get("open_counters", 1)),
        "allowWalkIns": bool(row.get("allow_walk_ins", True)),
    }


def serialize_ticket(row: dict, service_name: str = "", closes_at: str = "17:00") -> dict:
    raw_status = str(row.get("queue_status") or row.get("status") or "active").lower()
    if raw_status in ("waiting", "active"):
        normalized_status = "Active"
    elif raw_status in ("served", "completed"):
        normalized_status = "Completed"
    elif raw_status in ("cancelled", "skipped"):
        normalized_status = "Cancelled"
    else:
        normalized_status = raw_status.capitalize()

    return {
        "id": str(row.get("id", "")),
        "qrToken": str(row.get("qr_token") or row.get("id") or ""),
        "ticketNumber": int(row.get("ticket_number", 1)),
        "serviceId": str(row.get("service_id", "")),
        "serviceName": row.get("service_name") or service_name,
        "category": row.get("category", ""),
        "queueStatus": normalized_status,
        "aheadOfYou": int(row.get("ahead_of_you", 0)),
        "stillInQueue": int(row.get("still_in_queue", 0)),
        "remainingPlaces": int(row.get("remaining_places", 12)),
        "estWaitMinutes": int(row.get("est_wait_minutes", 0)),
        "expectedTime": row.get("expected_time", ""),
        "closesAt": row.get("closes_at") or closes_at,
        "notifyMe": bool(row.get("notify_me", True)),
        "notifyBeforeMinutes": int(row.get("notify_before_minutes") or 15),
        "verifiedAt": row.get("verified_at"),
        "createdAt": row.get("created_at") or datetime.now(timezone.utc).isoformat(),
    }


# ---------------------------------------------------------------------------
# Health Check
# ---------------------------------------------------------------------------

@app.route("/", methods=["GET"])
def health():
    return jsonify({"status": "ok", "service": "Delti API"}), 200


# ---------------------------------------------------------------------------
# Auth & OTP Routes
# ---------------------------------------------------------------------------

def _email_error_tag(error: Exception) -> str:
    msg = str(error)
    low = msg.lower()
    if "resend api error" in low or "resend api returned" in low:
        for token in msg.replace(":", " ").split():
            if token.isdigit():
                return f"resend {token}"
        return "resend"
    if "brevo api error" in low or "brevo api returned" in low:
        for token in msg.replace(":", " ").split():
            if token.isdigit():
                return f"brevo {token}"
        return "brevo"
    if "must be set" in low or "not set" in low:
        return "email not configured"
    if isinstance(error, OSError) or "network is unreachable" in low or "timed out" in low or "connection" in low:
        return "smtp unreachable"
    return "smtp"


def _cooldown_seconds_remaining(row: dict) -> int:
    last_sent = _parse_iso_dt(row.get("last_sent_at"))
    if not last_sent:
        return 0
    elapsed = (_utcnow() - last_sent).total_seconds()
    remaining = int(OTP_RESEND_COOLDOWN_SECONDS - elapsed)
    return max(0, remaining)


@app.route("/auth/register", methods=["POST"])
def register():
    data = request.get_json(silent=True) or {}
    full_name = (data.get("fullName") or "").strip()
    email = _normalize_email(data.get("email"))
    phone = (data.get("phone") or "").strip()
    password = data.get("password") or ""
    role = (data.get("role") or "client").strip().lower()
    service_payload = _sanitize_service_payload(data.get("service")) if role == "provider" else None

    if not full_name or not email or not password:
        return jsonify({"message": "Full name, email, and password are required"}), 400
    if not _validate_email_format(email):
        return jsonify({"message": "Please enter a valid email address"}), 400
    if len(password) < 6:
        return jsonify({"message": "Password must be at least 6 characters"}), 400
    if role not in ("client", "provider"):
        return jsonify({"message": "Invalid account type"}), 400
    if role == "provider" and not service_payload:
        return jsonify({"message": "Provider service details are required"}), 400

    existing = supabase.table("users").select("id").eq("email", email).limit(1).execute()
    if existing.data:
        return jsonify({"message": "An account with this email already exists. Please log in."}), 409

    existing_pending = _get_pending_row(email)
    cooldown = _cooldown_seconds_remaining(existing_pending) if existing_pending else 0
    if existing_pending and cooldown > 0:
        return jsonify({
            "message": f"Please wait {cooldown} seconds before requesting another code.",
            "retryAfterSeconds": cooldown,
        }), 429

    code = f"{random.randint(0, 999999):06d}"
    now = _utcnow()
    pending_row = {
        "email": email,
        "code_hash": _hash_otp(email, code),
        "expires_at": (now + timedelta(minutes=OTP_EXPIRES_MINUTES)).isoformat(),
        "user_data": {
            "fullName": full_name,
            "email": email,
            "phone": phone,
            "password_hash": generate_password_hash(password),
            "role": role,
            "service": service_payload,
        },
        "attempts": 0,
        "last_sent_at": now.isoformat(),
        "created_at": (existing_pending or {}).get("created_at") or now.isoformat(),
        "updated_at": now.isoformat(),
    }

    try:
        send_otp_email(email, code)
    except Exception as e:
        app.logger.warning("OTP send failed for %s: %s", email, e)
        return jsonify({"message": f"We couldn't send the verification email ({_email_error_tag(e)}). Please try again."}), 502

    _save_pending_row(pending_row)

    return jsonify({
        "message": "Verification code sent to your email.",
        "email": email,
        "expiresInMinutes": OTP_EXPIRES_MINUTES,
        "cooldownSeconds": OTP_RESEND_COOLDOWN_SECONDS,
    }), 200


@app.route("/auth/resend-otp", methods=["POST"])
def resend_otp():
    data = request.get_json(silent=True) or {}
    email = _normalize_email(data.get("email"))

    if not email:
        return jsonify({"message": "Email is required"}), 400

    pending = _get_pending_row(email)
    if not pending:
        return jsonify({"message": "No pending registration found for this email. Please sign up again."}), 404

    existing = supabase.table("users").select("id").eq("email", email).limit(1).execute()
    if existing.data:
        _delete_pending_row(email)
        return jsonify({"message": "This email is already registered. Please log in."}), 409

    cooldown = _cooldown_seconds_remaining(pending)
    if cooldown > 0:
        return jsonify({
            "message": f"Please wait {cooldown} seconds before requesting another code.",
            "retryAfterSeconds": cooldown,
        }), 429

    code = f"{random.randint(0, 999999):06d}"
    now = _utcnow()
    pending["code_hash"] = _hash_otp(email, code)
    pending["expires_at"] = (now + timedelta(minutes=OTP_EXPIRES_MINUTES)).isoformat()
    pending["attempts"] = 0
    pending["last_sent_at"] = now.isoformat()
    pending["updated_at"] = now.isoformat()
    pending["user_data"] = _safe_json_user_data(pending.get("user_data"))

    try:
        send_otp_email(email, code)
    except Exception as e:
        app.logger.warning("OTP resend failed for %s: %s", email, e)
        return jsonify({"message": f"We couldn't resend the verification email ({_email_error_tag(e)}). Please try again."}), 502

    _save_pending_row(pending)
    return jsonify({
        "message": "A new verification code was sent to your email.",
        "cooldownSeconds": OTP_RESEND_COOLDOWN_SECONDS,
        "expiresInMinutes": OTP_EXPIRES_MINUTES,
    }), 200


@app.route("/auth/verify-otp", methods=["POST"])
def verify_otp():
    data = request.get_json(silent=True) or {}
    email = _normalize_email(data.get("email"))
    otp = str(data.get("otp") or data.get("code") or "").strip()

    if not email or not otp:
        return jsonify({"message": "Email and verification code are required"}), 400

    pending = _get_pending_row(email)
    if not pending:
        return jsonify({"message": "No verification request found for this email. Please sign up again."}), 404

    expires_at = _parse_iso_dt(pending.get("expires_at"))
    if not expires_at or _utcnow() > expires_at:
        return jsonify({"message": "This verification code has expired. Please request a new code."}), 400

    attempts = int(pending.get("attempts") or 0)
    if attempts >= OTP_MAX_ATTEMPTS:
        return jsonify({"message": "Too many incorrect attempts. Please request a new code."}), 429

    if pending.get("code_hash") != _hash_otp(email, otp):
        pending["attempts"] = attempts + 1
        pending["updated_at"] = _utcnow_iso()
        _save_pending_row(pending)
        remaining = max(0, OTP_MAX_ATTEMPTS - pending["attempts"])
        return jsonify({
            "message": "Invalid verification code.",
            "remainingAttempts": remaining,
        }), 400

    user_data = _safe_json_user_data(pending.get("user_data"))
    full_name = (user_data.get("fullName") or "").strip()
    phone = (user_data.get("phone") or "").strip()
    role = (user_data.get("role") or "client").strip().lower()
    service_payload = _sanitize_service_payload(user_data.get("service")) if role == "provider" else None
    hashed_pw = user_data.get("password_hash") or ""
    if not hashed_pw and user_data.get("password"):
        hashed_pw = generate_password_hash(str(user_data.get("password")))

    if not full_name or not hashed_pw:
        return jsonify({"message": "Registration data is incomplete. Please sign up again."}), 400

    existing = supabase.table("users").select("*").eq("email", email).limit(1).execute()
    if existing.data:
        _delete_pending_row(email)
        return jsonify({"message": "This email is already registered. Please log in."}), 409
    insert_payload = {
        "full_name": full_name,
        "email": email,
        "phone": phone,
        "password_hash": hashed_pw,
        "role": role,
    }

    try:
        res = supabase.table("users").insert(insert_payload).execute()
    except Exception as e:
        msg = str(e).lower()
        if "duplicate" in msg or "unique" in msg:
            _delete_pending_row(email)
            return jsonify({"message": "This email is already registered. Please log in."}), 409
        app.logger.exception("User creation failed during OTP verification")
        return jsonify({"message": "Could not create your account. Please try again."}), 500

    if not res.data:
        return jsonify({"message": "Could not create your account. Please try again."}), 500

    created_user = res.data[0]
    service_row = None
    if role == "provider" and service_payload:
        try:
            service_row = _create_service_for_provider(str(created_user["id"]), service_payload)
            if service_row and service_row.get("id"):
                linked = _link_provider_to_service(str(created_user["id"]), str(service_row["id"]))
                if linked:
                    created_user = linked
                else:
                    created_user["service_id"] = service_row.get("id")
        except Exception:
            app.logger.exception("Provider service creation/link failed for user %s", created_user.get("id"))
            _delete_pending_row(email)
            token = create_jwt_token(created_user["id"], created_user.get("role", "client"))
            user_payload = serialize_user(created_user)
            if service_row:
                user_payload["serviceId"] = str(service_row.get("id"))
                user_payload["service"] = serialize_service(service_row)
            return jsonify({
                "token": token,
                "user": user_payload,
                "message": "Account created, but the service profile could not be linked. Please contact support or retry profile setup.",
            }), 201

    _delete_pending_row(email)
    token = create_jwt_token(created_user["id"], created_user.get("role", "client"))

    user_payload = serialize_user(created_user)
    if service_row:
        user_payload["serviceId"] = str(service_row.get("id"))
        user_payload["service"] = serialize_service(service_row)
    elif created_user.get("service_id"):
        svc = _fetch_service_by_id(created_user.get("service_id"))
        if svc:
            user_payload["serviceId"] = str(svc.get("id"))
            user_payload["service"] = serialize_service(svc)

    return jsonify({
        "token": token,
        "user": user_payload,
    }), 201


@app.route("/auth/me", methods=["GET"])
def get_current_user():
    row, err = get_auth_user(required=True)
    if err:
        return err
    return jsonify({"user": serialize_user(row)}), 200


@app.route("/auth/profile", methods=["PATCH"])
def update_profile():
    current, err = get_auth_user(required=True)
    if err:
        return err

    data = request.get_json() or {}
    updates = {}
    if "fullName" in data:
        updates["full_name"] = str(data["fullName"]).strip()
    if "email" in data:
        updates["email"] = str(data["email"]).strip().lower()
    if "phone" in data:
        updates["phone"] = str(data["phone"]).strip()

    if not updates:
        return jsonify({"message": "Nothing to update"}), 400

    res = (
        supabase.table("users")
        .update(updates)
        .eq("id", str(current["id"]))
        .execute()
    )
    if not res.data:
        return jsonify({"message": "User not found"}), 404

    row = res.data[0]
    return jsonify({"user": serialize_user(row)}), 200


@app.route("/auth/login", methods=["POST"])
def login():
    data = request.get_json() or {}
    email = (data.get("email") or "").strip().lower()
    password = data.get("password") or ""

    if not email or not password:
        return jsonify({"message": "Email and password are required"}), 400

    res = supabase.table("users").select("*").eq("email", email).limit(1).execute()
    if not res.data:
        return jsonify({"message": "Invalid email or password"}), 401

    user_row = res.data[0]
    stored_hash = user_row.get("password_hash") or user_row.get("password") or ""
    if not check_password_hash(stored_hash, password):
        return jsonify({"message": "Invalid email or password"}), 401

    user_row, service_row = _ensure_provider_service(user_row)
    token = create_jwt_token(user_row["id"], user_row.get("role", "client"))
    user_payload = serialize_user(user_row)
    if service_row:
        user_payload["serviceId"] = str(service_row.get("id"))
        user_payload["service"] = serialize_service(service_row)

    return jsonify({
        "token": token,
        "user": user_payload,
    }), 200


@app.route("/auth/account", methods=["DELETE"])
def delete_account():
    current, err = get_auth_user(required=True)
    if err:
        return err

    data = request.get_json(silent=True) or {}
    password = data.get("password") or ""
    if not password:
        return jsonify({"message": "Please enter your password"}), 400

    stored_hash = current.get("password_hash") or current.get("password") or ""
    if not stored_hash or not check_password_hash(stored_hash, password):
        return jsonify({"message": "Password is incorrect"}), 400

    user_id = str(current["id"])
    role = str(current.get("role") or "client").lower()

    try:
        if role == "provider":
            service_id = _clean_uuid(current.get("service_id"))
            if not service_id:
                try:
                    svc_res = supabase.table("services").select("id").eq("provider_id", user_id).limit(1).execute()
                    if not svc_res.data:
                        svc_res = supabase.table("services").select("id").eq("user_id", user_id).limit(1).execute()
                    if svc_res.data:
                        service_id = str(svc_res.data[0]["id"])
                except Exception:
                    pass

            if service_id:
                try:
                    supabase.table("tickets").delete().eq("service_id", str(service_id)).execute()
                except Exception:
                    pass
                try:
                    supabase.table("services").delete().eq("id", str(service_id)).execute()
                except Exception:
                    pass
        else:
            try:
                supabase.table("tickets").delete().eq("user_id", user_id).execute()
            except Exception:
                pass

        try:
            supabase.table("pending_verifications").delete().eq("email", str(current.get("email") or "").lower()).execute()
        except Exception:
            pass

        supabase.table("users").delete().eq("id", user_id).execute()
    except Exception:
        app.logger.exception("Account deletion failed for user %s", user_id)
        return jsonify({"message": "Could not delete account. Please try again."}), 500

    return jsonify({"message": "Account deleted successfully"}), 200


@app.route("/auth/change-password", methods=["POST"])
def change_password():
    current, err = get_auth_user(required=True)
    if err:
        return err

    data = request.get_json() or {}
    current_password = data.get("currentPassword") or ""
    new_password = data.get("newPassword") or ""
    if not current_password or not new_password:
        return jsonify({"message": "All password fields are required"}), 400
    if len(new_password) < 6:
        return jsonify({"message": "New password must be at least 6 characters"}), 400

    stored_hash = current.get("password_hash") or current.get("password") or ""
    if not check_password_hash(stored_hash, current_password):
        return jsonify({"message": "Current password is incorrect"}), 400

    supabase.table("users").update({
        "password_hash": generate_password_hash(new_password)
    }).eq("id", str(current["id"])).execute()

    return jsonify({"message": "Password updated"}), 200


# ---------------------------------------------------------------------------
# Services & Provider Queue Routes
# ---------------------------------------------------------------------------

@app.route("/services", methods=["GET"])
def get_services():
    res = supabase.table("services").select("*").order("name").execute()
    services = [serialize_service(row) for row in (res.data or [])]
    return jsonify(services), 200


# ---------------------------------------------------------------------------
# Ticket Booking, Listing & Cancellation Routes
# ---------------------------------------------------------------------------

@app.route("/tickets/book", methods=["POST"])
def book_ticket():
    data = request.get_json() or {}
    raw_service_id = str(data.get("serviceId") or "").strip()
    service_id = _clean_uuid(raw_service_id)
    user_id = _clean_uuid(data.get("userId"))
    guest_device_id = data.get("guestDeviceId")

    if not user_id:
        auth_user, _ = get_auth_user(required=False)
        if auth_user:
            user_id = _clean_uuid(auth_user.get("id"))

    if not raw_service_id:
        return jsonify({"message": "serviceId is required"}), 400
    if not service_id:
        return jsonify({"message": "Invalid serviceId format"}), 400

    svc_res = supabase.table("services").select("*").eq("id", service_id).limit(1).execute()
    if not svc_res.data:
        return jsonify({"message": "Service branch not found"}), 404

    service = svc_res.data[0]
    now_serving = int(service.get("now_serving", 0))
    waiting_count = int(service.get("waiting_count", 0))

    last_tkt = (
        supabase.table("tickets")
        .select("ticket_number")
        .eq("service_id", service_id)
        .order("ticket_number", desc=True)
        .limit(1)
        .execute()
    )
    highest_num = int(last_tkt.data[0]["ticket_number"]) if last_tkt.data else now_serving
    next_ticket_number = max(now_serving + waiting_count + 1, highest_num + 1)
    ahead_of_you = max(0, next_ticket_number - now_serving - 1)
    est_wait = ahead_of_you * 2

    now = datetime.now(timezone.utc)
    expected_dt = now + timedelta(minutes=est_wait)

    guest_name = str(data.get("guestName") or "").strip()
    if not guest_name and user_id:
        u_res = supabase.table("users").select("full_name").eq("id", str(user_id)).limit(1).execute()
        if u_res.data:
            guest_name = (u_res.data[0].get("full_name") or "").strip()

    fcm_token = str(data.get("fcmToken") or "").strip()
    if not fcm_token and user_id:
        u_tok = supabase.table("users").select("fcm_token").eq("id", str(user_id)).limit(1).execute()
        if u_tok.data:
            fcm_token = (u_tok.data[0].get("fcm_token") or "").strip()

    insert_payload = {
        "service_id": service_id,
        "service_name": service.get("name", ""),
        "category": f"{service.get('organization', '')} • Counter 1",
        "ticket_number": next_ticket_number,
        "queue_status": "active",
        "visitor_name": guest_name or "App Client",
        "source_type": str(data.get("sourceType") or "App"),
        "qr_token": str(uuid.uuid4()),
        "ahead_of_you": ahead_of_you,
        "still_in_queue": waiting_count + 1,
        "est_wait_minutes": est_wait,
        "expected_time": expected_dt.strftime("%H:%M"),
        "closes_at": service.get("closes_at", "17:00"),
        "notify_me": bool(data.get("notifyMe", True)),
        "notify_before_minutes": int(data.get("notifyBeforeMinutes") or 15),
        "notified_near_turn": False,
        "created_at": now.isoformat(),
    }
    if user_id:
        insert_payload["user_id"] = str(user_id)
    if guest_device_id:
        insert_payload["guest_device_id"] = str(guest_device_id)
    if fcm_token:
        insert_payload["fcm_token"] = fcm_token

    tkt_res = supabase.table("tickets").insert(insert_payload).execute()
    if not tkt_res.data:
        return jsonify({"message": "Failed to book ticket"}), 500

    supabase.table("services").update({
        "waiting_count": waiting_count + 1,
        "est_wait_minutes": (waiting_count + 1) * 2,
    }).eq("id", service_id).execute()

    ticket = serialize_ticket(
        tkt_res.data[0],
        service_name=service.get("name", ""),
        closes_at=service.get("closes_at", "17:00"),
    )
    return jsonify({"ticket": ticket}), 201


@app.route("/tickets/my", methods=["GET"])
def my_tickets():
    guest_device_id = request.args.get("guestDeviceId")
    auth_header = request.headers.get("Authorization", "")
    user_id = None

    if auth_header.startswith("Bearer "):
        token = auth_header.split(" ", 1)[1].strip()
        try:
            decoded = jwt.decode(token, JWT_SECRET, algorithms=["HS256"])
            user_id = _clean_uuid(decoded.get("sub"))
        except jwt.PyJWTError:
            pass

    query = supabase.table("tickets").select("*").order("created_at", desc=True)
    if user_id:
        query = query.eq("user_id", str(user_id))
    elif guest_device_id:
        query = query.eq("guest_device_id", str(guest_device_id))
    else:
        return jsonify([]), 200

    res = query.execute()
    tickets = [serialize_ticket(row) for row in (res.data or [])]
    return jsonify(tickets), 200


@app.route("/tickets/<ticket_id>/cancel", methods=["POST"])
def cancel_ticket(ticket_id: str):
    clean_ticket_id = _clean_uuid(ticket_id)
    if not clean_ticket_id:
        return jsonify({"message": "Invalid ticket ID"}), 400

    tkt_res = supabase.table("tickets").select("*").eq("id", clean_ticket_id).limit(1).execute()
    if not tkt_res.data:
        return jsonify({"message": "Ticket not found"}), 404

    ticket_row = tkt_res.data[0]
    was_active = (ticket_row.get("queue_status") or "active").lower() in ("active", "waiting")

    updated_res = (
        supabase.table("tickets")
        .update({"queue_status": "cancelled"})
        .eq("id", clean_ticket_id)
        .execute()
    )

    if was_active and ticket_row.get("service_id"):
        svc_res = (
            supabase.table("services")
            .select("waiting_count")
            .eq("id", ticket_row["service_id"])
            .limit(1)
            .execute()
        )
        if svc_res.data:
            new_waiting = max(0, int(svc_res.data[0].get("waiting_count", 1)) - 1)
            supabase.table("services").update({
                "waiting_count": new_waiting,
                "est_wait_minutes": new_waiting * 2,
            }).eq("id", ticket_row["service_id"]).execute()
        _notify_queue_updates(str(ticket_row["service_id"]))

    row = updated_res.data[0] if updated_res.data else {**ticket_row, "queue_status": "cancelled"}
    return jsonify({"ticket": serialize_ticket(row)}), 200


# ---------------------------------------------------------------------------
# FCM Token & Reminder Preference Routes
# ---------------------------------------------------------------------------

@app.route("/users/fcm-token", methods=["POST"])
def save_fcm_token():
    data = request.get_json(silent=True) or {}
    fcm_token = str(data.get("fcmToken") or "").strip()
    guest_device_id = str(data.get("guestDeviceId") or "").strip()

    if not fcm_token:
        return jsonify({"message": "fcmToken is required"}), 400

    auth_user, _ = get_auth_user(required=False)
    if auth_user:
        supabase.table("users").update({"fcm_token": fcm_token}).eq("id", str(auth_user["id"])).execute()
        supabase.table("tickets").update({"fcm_token": fcm_token}).eq("user_id", str(auth_user["id"])).in_("queue_status", ["active", "waiting"]).execute()
    elif guest_device_id:
        supabase.table("tickets").update({"fcm_token": fcm_token}).eq("guest_device_id", guest_device_id).in_("queue_status", ["active", "waiting"]).execute()

    return jsonify({"status": "ok"}), 200


@app.route("/tickets/<ticket_id>/reminder", methods=["PATCH"])
def update_ticket_reminder(ticket_id: str):
    clean_ticket_id = _clean_uuid(ticket_id)
    if not clean_ticket_id:
        return jsonify({"message": "Invalid ticket ID"}), 400

    data = request.get_json(silent=True) or {}
    updates = {}
    if "notifyMe" in data:
        updates["notify_me"] = bool(data["notifyMe"])
    if "notifyBeforeMinutes" in data:
        updates["notify_before_minutes"] = int(data["notifyBeforeMinutes"])
        updates["notified_near_turn"] = False
    if "fcmToken" in data and data["fcmToken"]:
        updates["fcm_token"] = str(data["fcmToken"]).strip()

    if not updates:
        return jsonify({"message": "Nothing to update"}), 400

    res = supabase.table("tickets").update(updates).eq("id", clean_ticket_id).execute()
    if not res.data:
        return jsonify({"message": "Ticket not found"}), 404
    return jsonify({"ticket": serialize_ticket(res.data[0])}), 200


# ---------------------------------------------------------------------------
# Provider / queue compatibility endpoints
# ---------------------------------------------------------------------------

def _require_service_owner_or_provider(service_id: str, current_user: dict):
    role = (current_user.get("role") or "client").lower()
    if role != "provider":
        return jsonify({"message": "Provider account required"}), 403
    clean_service_id = _clean_uuid(service_id)
    if not clean_service_id:
        return jsonify({"message": "Invalid service ID"}), 400
    svc = supabase.table("services").select("*").eq("id", clean_service_id).limit(1).execute()
    if not svc.data:
        return jsonify({"message": "Service not found"}), 404
    row = svc.data[0]
    owner = row.get("provider_id") or row.get("user_id") or row.get("owner_id")
    user_service = _clean_uuid(current_user.get("service_id"))
    if owner and str(owner) != str(current_user.get("id")):
        return jsonify({"message": "Not allowed for this service"}), 403
    if (not owner) and user_service and str(user_service) != str(clean_service_id):
        return jsonify({"message": "Not allowed for this service"}), 403
    return row, None


def _serialize_provider_account(user_row: dict, service_row: dict | None):
    user = serialize_user(user_row)
    if service_row:
        user["serviceId"] = str(service_row.get("id"))
        user["service"] = serialize_service(service_row)
    return user


@app.route("/providers/me", methods=["GET"])
def provider_me_get():
    current, err = get_auth_user(required=True)
    if err:
        return err
    if (current.get("role") or "").lower() != "provider":
        return jsonify({"message": "Provider account required"}), 403

    current, service_row = _ensure_provider_service(current)
    return jsonify(_serialize_provider_account(current, service_row)), 200


@app.route("/providers/me", methods=["PATCH"])
def provider_me_patch():
    current, err = get_auth_user(required=True)
    if err:
        return err
    if (current.get("role") or "").lower() != "provider":
        return jsonify({"message": "Provider account required"}), 403

    data = request.get_json() or {}
    provider = data.get("provider") or {}
    service = data.get("service") or {}

    user_updates = {}
    if "fullName" in provider:
        user_updates["full_name"] = str(provider["fullName"]).strip()
    if "email" in provider:
        user_updates["email"] = str(provider["email"]).strip().lower()
    if "phone" in provider:
        user_updates["phone"] = str(provider["phone"]).strip()

    user_row = current
    if user_updates:
        res = supabase.table("users").update(user_updates).eq("id", str(current["id"])).execute()
        if res.data:
            user_row = res.data[0]

    service_id = _clean_uuid(service.get("id") or current.get("service_id"))
    service_row = None
    if service_id:
        service_updates = {}
        for src, dst in [
            ("name", "name"),
            ("category", "category"),
            ("location", "location"),
            ("address", "address"),
            ("wilaya", "wilaya"),
            ("opensAt", "opens_at"),
            ("opens_at", "opens_at"),
            ("closesAt", "closes_at"),
            ("closes_at", "closes_at"),
            ("openCounters", "open_counters"),
            ("open_counters", "open_counters"),
            ("waitingCount", "waiting_count"),
            ("waiting_count", "waiting_count"),
            ("estWaitMinutes", "est_wait_minutes"),
            ("est_wait_minutes", "est_wait_minutes"),
            ("isOpen", "is_open"),
            ("is_open", "is_open"),
            ("isQueueActive", "is_queue_active"),
            ("is_queue_active", "is_queue_active"),
        ]:
            if src in service:
                service_updates[dst] = service[src]
        if service_updates:
            upd = supabase.table("services").update(service_updates).eq("id", str(service_id)).execute()
            service_row = upd.data[0] if upd.data else None
        if not service_row:
            got = supabase.table("services").select("*").eq("id", str(service_id)).limit(1).execute()
            service_row = got.data[0] if got.data else None

    return jsonify(_serialize_provider_account(user_row, service_row)), 200


@app.route("/services/<service_id>/queue", methods=["GET"])
def provider_queue_get(service_id):
    current, err = get_auth_user(required=True)
    if err:
        return err
    row, err2 = _require_service_owner_or_provider(service_id, current)
    if err2:
        return err2
    clean_service_id = str(row["id"])

    try:
        tickets = (
            supabase.table("tickets")
            .select("id, ticket_number, queue_status, visitor_name, source_type, created_at, counter, action_at")
            .eq("service_id", clean_service_id)
            .order("ticket_number", desc=False)
            .execute()
        ).data or []
    except Exception:
        tickets = (
            supabase.table("tickets")
            .select("*")
            .eq("service_id", clean_service_id)
            .order("ticket_number", desc=False)
            .execute()
        ).data or []

    visitors = []
    for t in tickets:
        status = (t.get("queue_status") or "waiting").lower()
        ui_status = "Waiting" if ("wait" in status or "active" in status) else ("Served" if ("served" in status or "completed" in status) else "Skipped")
        visitors.append({
            "id": t.get("id"),
            "ticket": t.get("ticket_number"),
            "ticketNumber": t.get("ticket_number"),
            "name": t.get("visitor_name") or "Client",
            "type": t.get("source_type") or "App",
            "status": ui_status,
            "counter": t.get("counter"),
            "actionAt": t.get("action_at"),
            "createdAt": t.get("created_at"),
        })

    service_payload = serialize_service(row)
    service_payload["visitors"] = visitors
    return jsonify({
        "service": service_payload,
        "visitors": visitors,
        "queue": service_payload,
    }), 200


@app.route("/services/<service_id>/queue", methods=["PATCH"])
def provider_queue_patch_compat(service_id):
    current, err = get_auth_user(required=True)
    if err:
        return err
    row_svc, err2 = _require_service_owner_or_provider(service_id, current)
    if err2:
        return err2
    clean_service_id = str(row_svc["id"])
    data = request.get_json() or {}
    updates = {}
    if "isOpen" in data:
        updates["is_open"] = bool(data["isOpen"])
    if "isQueueActive" in data:
        updates["is_queue_active"] = bool(data["isQueueActive"])
    if "openCounters" in data:
        updates["open_counters"] = int(data["openCounters"])
    if "waitingCount" in data:
        updates["waiting_count"] = int(data["waitingCount"])
    if "estWaitMinutes" in data:
        updates["est_wait_minutes"] = int(data["estWaitMinutes"])
    if not updates:
        return jsonify({"message": "No queue updates provided"}), 400
    res = supabase.table("services").update(updates).eq("id", clean_service_id).execute()
    row = res.data[0] if res.data else {"id": clean_service_id, **updates}
    return jsonify({"service": serialize_service(row)}), 200


@app.route("/services/<service_id>/queue/settings", methods=["PATCH"])
def provider_queue_settings(service_id):
    current, err = get_auth_user(required=True)
    if err:
        return err
    row_svc, err2 = _require_service_owner_or_provider(service_id, current)
    if err2:
        return err2
    clean_service_id = str(row_svc["id"])
    data = request.get_json() or {}
    updates = {}
    if "isOpen" in data:
        updates["is_open"] = bool(data["isOpen"])
    if "isQueueActive" in data:
        updates["is_queue_active"] = bool(data["isQueueActive"])
    if "openCounters" in data:
        updates["open_counters"] = int(data["openCounters"])
    if "closesAt" in data:
        updates["closes_at"] = str(data["closesAt"])
    if not updates:
        return jsonify({"message": "No settings provided"}), 400
    res = supabase.table("services").update(updates).eq("id", clean_service_id).execute()
    row = res.data[0] if res.data else {"id": clean_service_id, **updates}
    return jsonify({"service": serialize_service(row)}), 200


@app.route("/services/<service_id>/tickets/walk-in", methods=["POST"])
def provider_add_walk_in(service_id):
    current, err = get_auth_user(required=True)
    if err:
        return err
    svc_row, err2 = _require_service_owner_or_provider(service_id, current)
    if err2:
        return err2
    clean_service_id = str(svc_row["id"])
    data = request.get_json() or {}
    name = (data.get("name") or "Walk-in").strip() or "Walk-in"
    source_type = (data.get("type") or "Walk-in").strip() or "Walk-in"
    now = datetime.now(timezone.utc)
    max_res = supabase.table("tickets").select("ticket_number").eq("service_id", clean_service_id).order("ticket_number", desc=True).limit(1).execute()
    next_num = (int(max_res.data[0]["ticket_number"]) + 1) if max_res.data else 1
    row = {
        "service_id": clean_service_id,
        "service_name": svc_row.get("name", ""),
        "ticket_number": next_num,
        "queue_status": "waiting",
        "source_type": source_type,
        "visitor_name": name,
        "guest_device_id": f"walkin_{uuid.uuid4()}",
        "qr_token": str(uuid.uuid4()),
        "created_at": now.isoformat(),
    }
    ins = supabase.table("tickets").insert(row).execute()
    ticket_row = ins.data[0] if ins.data else row
    try:
        waiting = int(svc_row.get("waiting_count") or 0) + 1
        supabase.table("services").update({"waiting_count": waiting, "est_wait_minutes": waiting * 2}).eq("id", clean_service_id).execute()
    except Exception:
        pass
    _notify_queue_updates(clean_service_id)
    return jsonify({
        "ticket": serialize_ticket(ticket_row),
        "visitor": {
            "id": ticket_row.get("id"),
            "ticket": ticket_row.get("ticket_number"),
            "name": name,
            "type": source_type,
            "status": "Waiting",
        },
    }), 201


def _get_next_waiting_ticket(service_id: str):
    res = supabase.table("tickets").select("*").eq("service_id", str(service_id)).in_("queue_status", ["waiting", "Active", "active"]).order("ticket_number", desc=False).limit(1).execute()
    if res.data:
        return res.data[0]
    res = supabase.table("tickets").select("*").eq("service_id", str(service_id)).order("ticket_number", desc=False).execute()
    for row in (res.data or []):
        st = str(row.get("queue_status") or "").lower()
        if "wait" in st or "active" in st:
            return row
    return None


def _dec_service_waiting(service_id: str):
    svc_res = supabase.table("services").select("waiting_count").eq("id", str(service_id)).limit(1).execute()
    if svc_res.data:
        new_waiting = max(0, int(svc_res.data[0].get("waiting_count", 0) or 0) - 1)
        supabase.table("services").update({"waiting_count": new_waiting, "est_wait_minutes": new_waiting * 2}).eq("id", str(service_id)).execute()
        return new_waiting
    return None


def _resolve_ticket_fcm_token(ticket_row: dict) -> str | None:
    if ticket_row.get("fcm_token"):
        return ticket_row["fcm_token"]
    uid = _clean_uuid(ticket_row.get("user_id"))
    if uid:
        res = supabase.table("users").select("fcm_token").eq("id", uid).limit(1).execute()
        if res.data:
            return res.data[0].get("fcm_token")
    return None


def _notify_queue_updates(service_id: str, called_ticket: dict | None = None):
    svc_res = supabase.table("services").select("name, avg_service_minutes").eq("id", str(service_id)).limit(1).execute()
    svc = svc_res.data[0] if svc_res.data else {}
    service_name = svc.get("name") or "Delti"
    avg_mins = max(1, int(svc.get("avg_service_minutes") or 2))

    if called_ticket and called_ticket.get("notify_me", True):
        token = _resolve_ticket_fcm_token(called_ticket)
        send_fcm_push(
            token,
            title="It's Your Turn!",
            body=f"Ticket #{called_ticket.get('ticket_number')} is now called at {service_name}.",
            data={"ticketId": called_ticket.get("id"), "type": "TURN_CALLED"},
        )

    waiting_res = (
        supabase.table("tickets")
        .select("*")
        .eq("service_id", str(service_id))
        .in_("queue_status", ["waiting", "active", "Active"])
        .order("ticket_number", desc=False)
        .execute()
    )
    waiting_list = waiting_res.data or []
    total_waiting = len(waiting_list)

    for idx, t in enumerate(waiting_list):
        ahead = idx
        est_wait = ahead * avg_mins
        threshold = int(t.get("notify_before_minutes") or 15)

        supabase.table("tickets").update({
            "ahead_of_you": ahead,
            "still_in_queue": total_waiting,
            "est_wait_minutes": est_wait,
        }).eq("id", t["id"]).execute()

        if not t.get("notify_me", True):
            continue

        token = _resolve_ticket_fcm_token(t)
        if not token:
            continue

        # 1. Direct alert when you become the very next person in line (ahead == 0)
        if ahead == 0 and called_ticket is not None:
            sent = send_fcm_push(
                token,
                title=f"You're Next! • Ticket #{t.get('ticket_number')}",
                body=f"{service_name}: You are next in line. Please get ready.",
                data={"ticketId": t.get("id"), "type": "NEXT_IN_LINE"},
            )
            if sent and not t.get("notified_near_turn", False):
                supabase.table("tickets").update({"notified_near_turn": True}).eq("id", t["id"]).execute()
            continue

        # 2. Time-based reminder when estimated wait drops within user's threshold
        if not t.get("notified_near_turn", False) and est_wait <= threshold:
            sent = send_fcm_push(
                token,
                title=f"Queue Reminder • Ticket #{t.get('ticket_number')}",
                body=f"{service_name}: About {est_wait} min left before your turn ({ahead} ahead).",
                data={"ticketId": t.get("id"), "type": "BEFORE_TURN"},
            )
            if sent:
                supabase.table("tickets").update({"notified_near_turn": True}).eq("id", t["id"]).execute()


@app.route("/services/<service_id>/queue/call-next", methods=["POST"])
def provider_call_next(service_id):
    current, err = get_auth_user(required=True)
    if err:
        return err
    row_svc, err2 = _require_service_owner_or_provider(service_id, current)
    if err2:
        return err2
    clean_service_id = str(row_svc["id"])
    row = _get_next_waiting_ticket(clean_service_id)
    if not row:
        return jsonify({"message": "No waiting visitors"}), 400
    now = datetime.now(timezone.utc).isoformat()
    upd = supabase.table("tickets").update({"queue_status": "served", "action_at": now}).eq("id", row["id"]).execute()
    _dec_service_waiting(clean_service_id)
    try:
        ticket_num = int(row.get("ticket_number") or 0)
        if ticket_num > int(row_svc.get("now_serving") or 0):
            supabase.table("services").update({"now_serving": ticket_num}).eq("id", clean_service_id).execute()
    except Exception:
        pass
    out = upd.data[0] if upd.data else {**row, "queue_status": "served", "action_at": now}
    _notify_queue_updates(clean_service_id, called_ticket=out)
    return jsonify({"ticket": serialize_ticket(out)}), 200
@app.route("/services/<service_id>/queue/skip-next", methods=["POST"])
def provider_skip_next(service_id):
    current, err = get_auth_user(required=True)
    if err:
        return err
    row_svc, err2 = _require_service_owner_or_provider(service_id, current)
    if err2:
        return err2
    clean_service_id = str(row_svc["id"])
    row = _get_next_waiting_ticket(clean_service_id)
    if not row:
        return jsonify({"message": "No waiting visitors"}), 400
    now = datetime.now(timezone.utc).isoformat()
    upd = supabase.table("tickets").update({"queue_status": "skipped", "action_at": now}).eq("id", row["id"]).execute()
    _dec_service_waiting(clean_service_id)
    out = upd.data[0] if upd.data else {**row, "queue_status": "skipped", "action_at": now}
    _notify_queue_updates(clean_service_id)
    return jsonify({"ticket": serialize_ticket(out)}), 200


@app.route("/services/<service_id>/tickets/<ticket_id>/skip", methods=["POST"])
def provider_skip_ticket(service_id, ticket_id):
    current, err = get_auth_user(required=True)
    if err:
        return err
    row_svc, err2 = _require_service_owner_or_provider(service_id, current)
    if err2:
        return err2
    clean_service_id = str(row_svc["id"])
    clean_ticket_id = _clean_uuid(ticket_id)
    if not clean_ticket_id:
        return jsonify({"message": "Invalid ticket ID"}), 400
    res = supabase.table("tickets").select("*").eq("id", clean_ticket_id).eq("service_id", clean_service_id).limit(1).execute()
    if not res.data:
        return jsonify({"message": "Ticket not found"}), 404
    row = res.data[0]
    now = datetime.now(timezone.utc).isoformat()
    upd = supabase.table("tickets").update({"queue_status": "skipped", "action_at": now}).eq("id", row["id"]).execute()
    if str(row.get("queue_status") or "").lower() in ("waiting", "active"):
        _dec_service_waiting(clean_service_id)
    out = upd.data[0] if upd.data else {**row, "queue_status": "skipped", "action_at": now}
    _notify_queue_updates(clean_service_id)
    return jsonify({"ticket": serialize_ticket(out)}), 200


@app.route("/services/<service_id>/tickets/scan-qr", methods=["POST"])
def provider_scan_ticket_qr(service_id: str):
    current, err = get_auth_user(required=True)
    if err:
        return err
    svc_row, err2 = _require_service_owner_or_provider(service_id, current)
    if err2:
        return err2
    clean_service_id = str(svc_row["id"])

    data = request.get_json(silent=True) or {}
    qr_token = str(data.get("qrToken") or data.get("qr_token") or "").strip()
    if not qr_token:
        return jsonify({"message": "QR token is required"}), 400

    res = supabase.table("tickets").select("*").eq("qr_token", qr_token).limit(1).execute()
    if not res.data:
        clean_qr_id = _clean_uuid(qr_token)
        if clean_qr_id:
            res = supabase.table("tickets").select("*").eq("id", clean_qr_id).limit(1).execute()
    if not res.data:
        return jsonify({"message": "Invalid QR code. Ticket not found."}), 404

    ticket = res.data[0]
    if str(ticket.get("service_id")) != clean_service_id:
        return jsonify({"message": "This ticket belongs to a different service branch."}), 403

    status = str(ticket.get("queue_status") or "").lower()
    if status in ("served", "completed") or ticket.get("verified_at"):
        return jsonify({"message": f"Ticket #{ticket.get('ticket_number')} was already scanned."}), 409
    if status in ("cancelled", "skipped"):
        return jsonify({"message": f"Ticket #{ticket.get('ticket_number')} is {status}."}), 400

    now_iso = _utcnow_iso()
    upd = (
        supabase.table("tickets")
        .update({"queue_status": "served", "verified_at": now_iso, "action_at": now_iso})
        .eq("id", ticket["id"])
        .execute()
    )

    if status in ("waiting", "active"):
        _dec_service_waiting(clean_service_id)
        try:
            current_serving = int(svc_row.get("now_serving") or 0)
            ticket_num = int(ticket.get("ticket_number") or 0)
            if ticket_num > current_serving:
                supabase.table("services").update({"now_serving": ticket_num}).eq("id", clean_service_id).execute()
        except Exception:
            pass
        _notify_queue_updates(clean_service_id)

    out = upd.data[0] if upd.data else {**ticket, "queue_status": "served", "verified_at": now_iso}
    return jsonify({
        "message": f"Ticket #{out.get('ticket_number')} verified!",
        "ticket": serialize_ticket(out, service_name=svc_row.get("name", "")),
    }), 200


if __name__ == "__main__":
    port = int(os.getenv("PORT", "8080"))
    debug = os.getenv("FLASK_DEBUG", "0") == "1"
    app.run(host="0.0.0.0", port=port, debug=debug)