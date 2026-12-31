# PickupSafe — Production Deployment Guide

## 1. Environment Configuration
1. Copy `backend/.env.example` to `backend/.env` and replace every placeholder with strong production secrets.
2. Never commit `backend/.env` or `android/local.properties`.

## 2. Database & Backend API
1. Initialize the relational schema from `backend/schema.sql` (PostgreSQL recommended for production; SQLite supported for local testing).
2. Run the backend behind HTTPS (Nginx / Caddy / Cloud Load Balancer) and restrict `ALLOWED_ORIGINS`.
3. Enable rate limiting, strict Bearer token expiry, and audit log retention.

## 3. Authentication & Security Checklist
- [ ] Passwords hashed with salted SHA-256 / Argon2id (never stored in plaintext).
- [ ] `PICKUPSAFE_SECRET` rotated to a 64+ character random value.
- [ ] Role-based access verified (`parent` restricted strictly to own family's students; `driver` restricted to assigned route; `admin` required for audit logs).
- [ ] Demo sample records replaced with real school onboarding imports.

## 4. Notification Services
- Configure Firebase Cloud Messaging (`FCM_SERVER_KEY`) for real-time push alerts.
- Configure SMS/Email provider keys for OTP recovery and daily attendance reports.

## 5. Flutter Production Builds
Run inside `Source-Code/`:
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
flutter build web --release
```
Copy the signed release `.apk` and `.aab` into `apk/`.
