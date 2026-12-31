"""
PickupSafe Persistent Backend API Server (SQLite + Role-Based Auth)
Runs with Python 3 standard library only:
    python server.py
"""
import hashlib
import hmac
import json
import os
import sqlite3
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse

DB_PATH = os.path.join(os.path.dirname(__file__), "pickupsafe.db")
SCHEMA_PATH = os.path.join(os.path.dirname(__file__), "schema.sql")
SECRET = os.environ.get("PICKUPSAFE_SECRET", "pickupsafe-dev-secret-change-me")


def now_iso() -> str:
    return datetime.now(timezone.utc).isoformat()


def hash_password(password: str, salt: str) -> str:
    return hashlib.sha256(f"{salt}::{password}".encode("utf-8")).hexdigest()


def make_token(user_id: int, role: str) -> str:
    payload = f"{user_id}:{role}"
    sig = hmac.new(SECRET.encode(), payload.encode(), hashlib.sha256).hexdigest()[:24]
    return f"{payload}:{sig}"


def verify_token(auth_header: str):
    if not auth_header or not auth_header.startswith("Bearer "):
        return None
    token = auth_header[7:].strip()
    parts = token.split(":")
    if len(parts) != 3:
        return None
    user_id, role, sig = parts
    expected = hmac.new(
        SECRET.encode(), f"{user_id}:{role}".encode(), hashlib.sha256
    ).hexdigest()[:24]
    if not hmac.compare_digest(sig, expected):
        return None
    return {"user_id": int(user_id), "role": role}


def init_db() -> None:
    conn = sqlite3.connect(DB_PATH)
    with open(SCHEMA_PATH, "r", encoding="utf-8") as f:
        conn.executescript(f.read())
    conn.commit()
    conn.close()


def log_audit(conn, actor_user_id, actor_role: str, action: str, details: str) -> None:
    conn.execute(
        "INSERT INTO audit_logs (actor_user_id, actor_role, action, details, created_at) VALUES (?, ?, ?, ?, ?)",
        (actor_user_id, actor_role, action, details, now_iso()),
    )


class PickupSafeHandler(BaseHTTPRequestHandler):
    def _send_json(self, status: int, data) -> None:
        body = json.dumps(data).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _read_json(self) -> dict:
        length = int(self.headers.get("Content-Length", "0"))
        if length == 0:
            return {}
        return json.loads(self.rfile.read(length).decode("utf-8"))

    def do_GET(self) -> None:
        path = urlparse(self.path).path
        conn = sqlite3.connect(DB_PATH)
        conn.row_factory = sqlite3.Row
        try:
            if path == "/api/health":
                return self._send_json(200, {"status": "ok", "service": "PickupSafe API"})

            user = verify_token(self.headers.get("Authorization", ""))
            if not user:
                return self._send_json(401, {"error": "Unauthorized"})

            if path == "/api/students":
                # Parents can only access their own family's student records
                if user["role"] == "parent":
                    rows = conn.execute(
                        """SELECT s.* FROM students s
                           JOIN parents p ON s.parent_id = p.id
                           WHERE p.user_id = ?""",
                        (user["user_id"],),
                    ).fetchall()
                else:
                    rows = conn.execute("SELECT * FROM students").fetchall()
                return self._send_json(200, [dict(r) for r in rows])

            if path == "/api/pickups":
                rows = conn.execute("SELECT * FROM pickup_records ORDER BY id DESC").fetchall()
                return self._send_json(200, [dict(r) for r in rows])

            if path == "/api/drops":
                rows = conn.execute("SELECT * FROM drop_records ORDER BY id DESC").fetchall()
                return self._send_json(200, [dict(r) for r in rows])

            if path == "/api/attendance":
                rows = conn.execute("SELECT * FROM attendance ORDER BY id DESC").fetchall()
                return self._send_json(200, [dict(r) for r in rows])

            if path == "/api/notifications":
                rows = conn.execute("SELECT * FROM notifications ORDER BY id DESC").fetchall()
                return self._send_json(200, [dict(r) for r in rows])

            if path == "/api/audit-logs":
                if user["role"] != "admin":
                    return self._send_json(403, {"error": "Admin access required"})
                rows = conn.execute("SELECT * FROM audit_logs ORDER BY id DESC").fetchall()
                return self._send_json(200, [dict(r) for r in rows])

            return self._send_json(404, {"error": "Not found"})
        finally:
            conn.close()

    def do_POST(self) -> None:
        path = urlparse(self.path).path
        data = self._read_json()
        conn = sqlite3.connect(DB_PATH)
        try:
            if path == "/api/auth/register":
                email = data["email"].strip().lower()
                pw_hash = hash_password(data["password"], email)
                cur = conn.execute(
                    "INSERT INTO users (full_name, email, phone, password_hash, role, created_at) VALUES (?, ?, ?, ?, ?, ?)",
                    (data["full_name"], email, data["phone"], pw_hash, data["role"], now_iso()),
                )
                uid = cur.lastrowid
                if data["role"] == "parent":
                    conn.execute(
                        "INSERT INTO parents (user_id, relationship, emergency_contact) VALUES (?, ?, ?)",
                        (uid, data.get("relationship", "Guardian"), data.get("emergency_contact", "")),
                    )
                log_audit(conn, uid, data["role"], "REGISTER", f"Registered {email}")
                conn.commit()
                return self._send_json(201, {"user_id": uid, "token": make_token(uid, data["role"])})

            if path == "/api/auth/login":
                email = data["email"].strip().lower()
                pw_hash = hash_password(data["password"], email)
                row = conn.execute(
                    "SELECT id, full_name, role, password_hash FROM users WHERE email = ?",
                    (email,),
                ).fetchone()
                if not row or not hmac.compare_digest(row[3], pw_hash):
                    return self._send_json(401, {"error": "Invalid credentials"})
                return self._send_json(
                    200,
                    {
                        "user_id": row[0],
                        "full_name": row[1],
                        "role": row[2],
                        "token": make_token(row[0], row[2]),
                    },
                )

            user = verify_token(self.headers.get("Authorization", ""))
            if not user:
                return self._send_json(401, {"error": "Unauthorized"})

            if path == "/api/pickups":
                conn.execute(
                    "INSERT INTO pickup_records (student_id, driver_id, collector_name, collector_relationship, gps_location, status, picked_up_at) VALUES (?, ?, ?, ?, ?, ?, ?)",
                    (
                        data["student_id"],
                        data.get("driver_id"),
                        data.get("collector_name"),
                        data.get("collector_relationship"),
                        data.get("gps_location", ""),
                        "Picked Up",
                        now_iso(),
                    ),
                )
                conn.execute(
                    "INSERT INTO attendance (student_id, attendance_date, status, reason, updated_at) VALUES (?, ?, 'Present', 'Auto-marked on pickup', ?)",
                    (data["student_id"], now_iso()[:10], now_iso()),
                )
                conn.execute(
                    "INSERT INTO notifications (target_role, student_id, category, message, created_at) VALUES ('parent,teacher', ?, 'pickup', ?, ?)",
                    (data["student_id"], f"Pickup confirmed for student #{data['student_id']}", now_iso()),
                )
                log_audit(conn, user["user_id"], user["role"], "PICKUP", f"Student #{data['student_id']}")
                conn.commit()
                return self._send_json(201, {"status": "pickup recorded"})

            if path == "/api/drops":
                conn.execute(
                    "INSERT INTO drop_records (student_id, driver_id, gps_location, status, dropped_at) VALUES (?, ?, ?, 'Dropped Successfully', ?)",
                    (data["student_id"], data.get("driver_id"), data.get("gps_location", ""), now_iso()),
                )
                conn.execute(
                    "INSERT INTO notifications (target_role, student_id, category, message, created_at) VALUES ('parent,teacher', ?, 'drop', ?, ?)",
                    (data["student_id"], f"Drop confirmed for student #{data['student_id']}", now_iso()),
                )
                log_audit(conn, user["user_id"], user["role"], "DROP", f"Student #{data['student_id']}")
                conn.commit()
                return self._send_json(201, {"status": "drop confirmed"})

            return self._send_json(404, {"error": "Not found"})
        except Exception as exc:
            return self._send_json(400, {"error": str(exc)})
        finally:
            conn.close()


if __name__ == "__main__":
    init_db()
    server = HTTPServer(("0.0.0.0", 8081), PickupSafeHandler)
    print("PickupSafe Backend API listening on http://localhost:8081")
    server.serve_forever()
