# PickupSafe

> **Every Journey, Every Child, Every Time**  
> A secure, mobile-first school student pickup and drop management application connecting **Parents**, **Drivers**, **Class Teachers**, and **School Administrators**.

---

## Key Features

- **Role-Based Dashboards:** Dedicated portals for **Parents**, **Drivers**, **Class Teachers**, and **School Administrators**.
- **Authentication & Recovery:** Email/mobile login with password visibility toggle, persistent **Remember Me**, role-based session redirect, **Sign Out**, and a 3-step **OTP / Email Password Recovery** flow.
- **Parent Registration & Multi-Child Linking:** Dedicated 3D glassmorphic registration form with relationship dropdown, emergency contact, profile picture preview/save, and linking multiple children by admission number.
- **Authorized Pickup Management:** Parents can register and manage approved collectors with name, relationship, and contact number; drivers verify collector identity and OTP before handover.
- **Live GPS Vehicle Tracking:** Interactive zoomable/pannable route map with live bus marker, next stop, ETA, and GPS coordinates.
- **Automatic Pickup & Drop Logging:** Records date, exact time, location, and driver details automatically, notifying parents and class teachers on pickup and drop confirmations.
- **Attendance & Reports:** Separate Pickup and Drop records, uncollected student verification (Absent / Pickup Not Completed), and Daily / Weekly / Monthly filterable reports with PDF/Excel export controls.
- **Real-Time Alerts & Driver SOS:** Chronological communication feed and a prominent **EMERGENCY SOS ALERT** button for drivers.
- **Student QR Pass & Visual Journey Timeline:** Deterministic unique QR code per student and step-by-step journey tracker.
- **Safety Intelligence Dashboard:** Rule-based monitoring for delayed pickups, missing drop confirmations, unauthorized collection attempts, and route deviations.
- **3D Glassmorphism UI & Responsive Layout:** Animated 3D glass background, Material 3 light/dark themes, and adaptive bottom navigation (`< 600px`) / side `NavigationRail` (`>= 600px`).

---

## Project Structure

```text
.
├── .github/workflows/
│   └── build-apk.yml            # GitHub Actions CI: builds Android APK, Web & Release
├── greatest-main/
│   ├── Source-Code/             # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
│   ├── backend/
│   │   ├── schema.sql           # Relational SQLite / PostgreSQL schema
│   │   ├── server.py            # Role-based REST API server (Python stdlib + SQLite)
│   │   └── .env.example         # Production environment variables template
│   ├── assets/                  # Screenshots & visual assets
│   ├── apk/                     # Release APK output folder
│   └── PRODUCTION_DEPLOYMENT.md # Production deployment checklist
├── IMPLEMENTATION_PLAN.md       # M1–M6 implementation plan
└── README.md                    # This file
```

---

## Download Android APK

The Android APK is built automatically via **GitHub Actions**:

- **Direct Release Download:** [PickupSafe v1.0.0 Release](https://github.com/sandya25bscit-maker/pickupsafe/releases/tag/v1.0.0) → expand **Assets** → download `app-release.apk`.
- **Actions Artifacts:** [GitHub Actions](https://github.com/sandya25bscit-maker/pickupsafe/actions) → latest green run → **Artifacts**.

---

## Running Locally

### Flutter App
```bash
cd greatest-main/Source-Code
flutter pub get
flutter run -d chrome --web-port=8080   # Web / Laptop preview
flutter run                              # Connected Android device
```

### Backend API Server (Python 3, zero external dependencies)
```bash
cd greatest-main/backend
python server.py
```
The API listens on `http://localhost:8081` (health check: `GET /api/health`).

---

## Tech Stack

- **Frontend:** Flutter, Dart, Material 3, `shared_preferences`
- **Backend:** Python 3 REST API, SQLite (`schema.sql`), salted SHA-256 hashing, HMAC Bearer tokens
- **CI/CD:** GitHub Actions (`build-apk.yml`)
