import os
import random
import smtplib
from datetime import datetime, timedelta, timezone
from email.message import EmailMessage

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

# Temporary in-memory store for pending email verifications:
# email -> {"code": "123456", "expires": datetime, "user_data": {...}}
PENDING_OTPS: dict[str, dict] = {}


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def send_otp_email(to_email: str, code: str) -> None:
    smtp_host = os.getenv("SMTP_HOST", "smtp.gmail.com")
    smtp_port = int(os.getenv("SMTP_PORT", "587"))
    smtp_user = os.getenv("SMTP_USER")
    smtp_pass = os.getenv("SMTP_PASS")

    if not smtp_user or not smtp_pass:
        raise RuntimeError("SMTP_USER and SMTP_PASS must be set in .env")

    msg = EmailMessage()
    msg["Subject"] = f"{code} is your Delti verification code"
    msg["From"] = f"Delti <{smtp_user}>"
    msg["To"] = to_email
    msg.set_content(
        f"Welcome to Delti!\n\n"
        f"Your 6-digit verification code is: {code}\n"
        f"This code expires in 10 minutes.\n\n"
        f"If you did not create a Delti account, you can safely ignore this email."
    )

    with smtplib.SMTP(smtp_host, smtp_port, timeout=10) as server:
        server.starttls()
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


def serialize_service(row: dict) -> dict:
    return {
        "id": str(row.get("id", "")),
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
        "isQueueActive": bool(row.get("is_queue_active", True)),
    }


def serialize_ticket(row: dict, service_name: str = "", closes_at: str = "17:00") -> dict:
    return {
        "id": str(row.get("id", "")),
        "ticketNumber": int(row.get("ticket_number", 1)),
        "serviceId": str(row.get("service_id", "")),
        "serviceName": row.get("service_name") or service_name,
        "category": row.get("category", ""),
        "queueStatus": row.get("queue_status") or row.get("status") or "active",
        "aheadOfYou": int(row.get("ahead_of_you", 0)),
        "stillInQueue": int(row.get("still_in_queue", 0)),
        "remainingPlaces": int(row.get("remaining_places", 12)),
        "estWaitMinutes": int(row.get("est_wait_minutes", 0)),
        "expectedTime": row.get("expected_time", ""),
        "closesAt": row.get("closes_at") or closes_at,
        "notifyMe": bool(row.get("notify_me", True)),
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

@app.route("/auth/register", methods=["POST"])
def register():
    data = request.get_json() or {}
    full_name = (data.get("fullName") or "").strip()
    email = (data.get("email") or "").strip().lower()
    phone = (data.get("phone") or "").strip()
    password = data.get("password") or ""
    role = (data.get("role") or "client").strip().lower()

    if not full_name or not email or not password:
        return jsonify({"message": "Full name, email, and password are required"}), 400

    existing = supabase.table("users").select("id").eq("email", email).execute()
    if existing.data:
        return jsonify({"message": "An account with this email already exists"}), 409

    code = f"{random.randint(0, 999999):06d}"
    PENDING_OTPS[email] = {
        "code": code,
        "expires": datetime.now(timezone.utc) + timedelta(minutes=10),
        "user_data": {
            "fullName": full_name,
            "email": email,
            "phone": phone,
            "password": password,
            "role": role,
        },
    }

    try:
        send_otp_email(email, code)
    except Exception as e:
        return jsonify({"message": f"Failed to send verification email: {e}"}), 500

    # Empty token signals Flutter's AuthCubit to navigate to VerificationScreen
    return jsonify({
        "token": "",
        "user": {
            "id": "",
            "fullName": full_name,
            "email": email,
            "phone": phone,
            "role": role,
        },
        "message": "Verification code sent to your email",
    }), 200


@app.route("/auth/resend-otp", methods=["POST"])
def resend_otp():
    data = request.get_json() or {}
    email = (data.get("email") or "").strip().lower()

    pending = PENDING_OTPS.get(email)
    if not pending:
        return jsonify({"message": "No pending registration found. Please sign up again."}), 404

    code = f"{random.randint(0, 999999):06d}"
    pending["code"] = code
    pending["expires"] = datetime.now(timezone.utc) + timedelta(minutes=10)

    try:
        send_otp_email(email, code)
    except Exception as e:
        return jsonify({"message": f"Failed to resend verification email: {e}"}), 500

    return jsonify({"message": "A new verification code was sent"}), 200


@app.route("/auth/verify-otp", methods=["POST"])
def verify_otp():
    data = request.get_json() or {}
    email = (data.get("email") or "").strip().lower()
    otp = str(data.get("otp") or data.get("code") or "").strip()

    pending = PENDING_OTPS.get(email)
    if not pending:
        return jsonify({"message": "No verification request found. Please sign up again."}), 400
    if datetime.now(timezone.utc) > pending["expires"]:
        return jsonify({"message": "Verification code expired. Tap Resend code."}), 400
    if pending["code"] != otp:
        return jsonify({"message": "Invalid verification code"}), 400

    user_data = pending.pop("user_data")
    hashed_pw = generate_password_hash(user_data["password"])

    res = supabase.table("users").insert({
        "full_name": user_data["fullName"],
        "email": user_data["email"],
        "phone": user_data["phone"],
        "password_hash": hashed_pw,
        "role": user_data["role"],
    }).execute()

    if not res.data:
        return jsonify({"message": "Failed to create user account"}), 500

    created_user = res.data[0]
    token = create_jwt_token(created_user["id"], created_user.get("role", "client"))

    return jsonify({
        "token": token,
        "user": serialize_user(created_user),
    }), 201

@app.route("/auth/me", methods=["GET"])
def get_current_user():
    auth_header = request.headers.get("Authorization", "")
    if not auth_header.startswith("Bearer "):
        return jsonify({"message": "Missing authorization token"}), 401

    token = auth_header.split(" ", 1)[1].strip()
    try:
        decoded = jwt.decode(token, JWT_SECRET, algorithms=["HS256"])
        user_id = decoded.get("sub")
    except jwt.PyJWTError:
        return jsonify({"message": "Invalid or expired token"}), 401

    res = (
        supabase.table("users")
        .select("*")
        .eq("id", str(user_id))
        .limit(1)
        .execute()
    )
    if not res.data:
        return jsonify({"message": "User not found"}), 404

    row = res.data[0]
    return jsonify({
        "user": {
            "id": row.get("id"),
            "fullName": row.get("full_name", ""),
            "email": row.get("email", ""),
            "phone": row.get("phone", ""),
        }
    }), 200


@app.route("/auth/profile", methods=["PATCH"])
def update_profile():
    auth_header = request.headers.get("Authorization", "")
    if not auth_header.startswith("Bearer "):
        return jsonify({"message": "Missing authorization token"}), 401

    token = auth_header.split(" ", 1)[1].strip()
    try:
        decoded = jwt.decode(token, JWT_SECRET, algorithms=["HS256"])
        user_id = decoded.get("sub")
    except jwt.PyJWTError:
        return jsonify({"message": "Invalid or expired token"}), 401

    data = request.get_json() or {}
    updates = {}
    if "fullName" in data:
        updates["full_name"] = str(data["fullName"]).strip()
    if "email" in data:
        updates["email"] = str(data["email"]).strip()
    if "phone" in data:
        updates["phone"] = str(data["phone"]).strip()

    if not updates:
        return jsonify({"message": "Nothing to update"}), 400

    res = (
        supabase.table("users")
        .update(updates)
        .eq("id", str(user_id))
        .execute()
    )
    if not res.data:
        return jsonify({"message": "User not found"}), 404

    row = res.data[0]
    return jsonify({
        "user": {
            "id": row.get("id"),
            "fullName": row.get("full_name", ""),
            "email": row.get("email", ""),
            "phone": row.get("phone", ""),
        }
    }), 200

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

    token = create_jwt_token(user_row["id"], user_row.get("role", "client"))
    # Inside your /auth/login and /auth/verify-otp return statement in app.py:
    return jsonify({
        "token": token,
        "user": {
            "id": user_row.get("id"),
            "fullName": user_row.get("full_name", ""),
            "email": user_row.get("email", ""),
            "phone": user_row.get("phone", ""),
        }
    }), 200


# ---------------------------------------------------------------------------
# Services & Provider Queue Routes
# ---------------------------------------------------------------------------

@app.route("/services", methods=["GET"])
def get_services():
    res = supabase.table("services").select("*").order("name").execute()
    services = [serialize_service(row) for row in (res.data or [])]
    return jsonify(services), 200


@app.route("/services/<service_id>/queue", methods=["PATCH"])
def update_queue(service_id: str):
    data = request.get_json() or {}
    updates = {}
    if "nowServing" in data:
        updates["now_serving"] = int(data["nowServing"])
    if "waitingCount" in data:
        updates["waiting_count"] = int(data["waitingCount"])
    if "isQueueActive" in data:
        updates["is_queue_active"] = bool(data["isQueueActive"])

    res = (
        supabase.table("services")
        .update(updates)
        .eq("id", service_id)
        .execute()
    )
    if not res.data:
        return jsonify({"message": "Service not found"}), 404

    return jsonify(serialize_service(res.data[0])), 200


# ---------------------------------------------------------------------------
# Ticket Booking, Listing & Cancellation Routes
# ---------------------------------------------------------------------------

@app.route("/tickets/book", methods=["POST"])
def book_ticket():
    data = request.get_json() or {}
    service_id = str(data.get("serviceId") or "").strip()
    user_id = data.get("userId")
    guest_device_id = data.get("guestDeviceId")

    if not service_id:
        return jsonify({"message": "serviceId is required"}), 400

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

    insert_payload = {
        "service_id": service_id,
        "service_name": service.get("name", ""),
        "category": f"{service.get('organization', '')} • Counter 1",
        "ticket_number": next_ticket_number,
        "queue_status": "active",
        "ahead_of_you": ahead_of_you,
        "still_in_queue": waiting_count + 1,
        "est_wait_minutes": est_wait,
        "expected_time": expected_dt.strftime("%H:%M"),
        "closes_at": service.get("closes_at", "17:00"),
        "created_at": now.isoformat(),
    }
    if user_id:
        insert_payload["user_id"] = str(user_id)
    if guest_device_id:
        insert_payload["guest_device_id"] = str(guest_device_id)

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
            user_id = decoded.get("sub")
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
    tkt_res = supabase.table("tickets").select("*").eq("id", ticket_id).limit(1).execute()
    if not tkt_res.data:
        return jsonify({"message": "Ticket not found"}), 404

    ticket_row = tkt_res.data[0]
    was_active = (ticket_row.get("queue_status") or "active") == "active"

    updated_res = (
        supabase.table("tickets")
        .update({"queue_status": "cancelled"})
        .eq("id", ticket_id)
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

    row = updated_res.data[0] if updated_res.data else {**ticket_row, "queue_status": "cancelled"}
    return jsonify({"ticket": serialize_ticket(row)}), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080, debug=True)