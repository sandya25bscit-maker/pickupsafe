# Implementation Plan

## 1. Goal (Restated from Statement & Outcome)

- **Statement:** Build an offline-first Flutter mobile application inside `greatest-main/Source-Code/` based on the current template (`rainwater_calculator` starter scaffold) with Material 3 light/dark theming, bottom navigation, and local persistence. *(Note: the `<App Name>`, `<Statement>`, and `<Outcome>` placeholders in `PROMPT.md` have not yet been filled in—see Risks / Open Questions below.)*
- **Outcome:** A working, commit-ready Flutter app with 4 functional screens, bottom navigation, offline-first local storage via `shared_preferences`, verified with `flutter analyze` and `flutter test`, 5–6 real development screenshots in `assets/screenshots/`, and release APK/AAB builds documented in `CHANGELOG.md`.

---

## 2. Screens & Bottom Navigation

| Tab # | Nav Label | Icon | Screen | Summary |
| :---: | :--- | :--- | :--- | :--- |
| 1 | Dashboard | `Icons.dashboard` | `dashboard_screen.dart` | Home summary showing key metrics, latest activity, and quick actions. |
| 2 | Calculator | `Icons.calculate` | `calculator_screen.dart` | Primary interactive form/calculator with validation and live result preview. |
| 3 | History | `Icons.history` | `history_screen.dart` | Offline list of saved records with search/filter and delete actions. |
| 4 | Guide | `Icons.menu_book` | `guide_screen.dart` | Reference guide, usage instructions, and theme/app info. |

---

## 3. Data Model & Local Persistence (Offline-First)

- **Persistence Engine:** `shared_preferences` (already declared in `Source-Code/pubspec.yaml` as `shared_preferences: ^2.5.3`).
- **Storage Strategy:** JSON-encoded list of records stored under a single versioned key (e.g., `saved_entries_v1`), plus theme preference key (`theme_mode`).
- **Core Model (`lib/models/calculation_entry.dart`):**
  - `id` (`String`)
  - `title` / `label` (`String`)
  - `inputValues` (`Map<String, double>` or typed fields depending on finalized app domain)
  - `resultValue` (`double`)
  - `createdAt` (`DateTime`, ISO-8601 serialized)
- **Service (`lib/services/storage_service.dart`):** Loads, saves, deletes, and clears entries locally with safe fallback when empty or corrupted.
- **No login / no backend required:** Runs completely offline.

---

## 4. Theme & Folder-by-Folder File Structure (`lib/`)

- **Theme:** Material 3 (`useMaterial3: true`) with both **Light** and **Dark** `ThemeData` in `lib/theme/app_theme.dart`, seeded from a unified `ColorScheme.fromSeed(...)` palette.

```text
Source-Code/lib/
├── main.dart                     # App entrypoint
├── app.dart                      # Root MaterialApp (theme + bottom nav shell)
├── core/                         # Constants, keys, shared config
├── models/                       # Data models (JSON toMap / fromMap)
├── providers/                    # ChangeNotifier / state management
├── routes/                       # Named route helpers (if needed)
├── screens/
│   ├── dashboard_screen.dart     # Tab 1: Overview & quick stats
│   ├── calculator_screen.dart    # Tab 2: Main input/calculation flow
│   ├── history_screen.dart       # Tab 3: Saved entries list
│   └── guide_screen.dart         # Tab 4: Reference guide & settings
├── services/                     # Local persistence service (shared_preferences)
├── theme/
│   └── app_theme.dart            # Material 3 light & dark themes
├── utils/                        # Formatting, validation, calculation helpers
└── widgets/                      # Reusable cards, inputs, empty-state widgets
```

---

## 5. Milestones (M1 – M6)

| Milestone | Scope / Deliverable | Screenshot |
| :--- | :--- | :--- |
| **M1** | App shell, Material 3 light/dark theme toggle, and 4-tab bottom navigation wiring | `assets/screenshots/01-app-shell.png` *(baseline)* / `02-m1-shell.png` |
| **M2** | Data model, `storage_service.dart` (`shared_preferences`), and state provider | `assets/screenshots/03-m2-state.png` |
| **M3** | Dashboard screen with summary cards, recent entries, and quick-action navigation | `assets/screenshots/04-m3-dashboard.png` |
| **M4** | Calculator screen with validated inputs, live calculation, and save-to-history | `assets/screenshots/05-m4-calculator.png` |
| **M5** | History screen with persisted list, filtering/search, empty state, and delete | `assets/screenshots/06-m5-history.png` |
| **M6** | Guide screen, light/dark polish, error/edge-case handling, and full test pass | `assets/screenshots/07-m6-guide.png` |

Each milestone is a single, working, commit-ready increment tracked with the two-commit workflow (feature commit + `docs(changelog)` commit).

---

## 6. Verification at Each Milestone

At the end of every milestone (`M1` … `M6`):
1. Run `flutter analyze` inside `Source-Code/` → target **0 errors / 0 issues**.
2. Run `flutter test` inside `Source-Code/` → target **all unit and widget tests passing**.
3. Run the app (`flutter run -d chrome --web-port=8080`) and capture the milestone screenshot into `assets/screenshots/`.
4. Commit via the two-commit progression workflow (feature commit + changelog commit referencing the screenshot).

---

## 7. Risks / Open Questions

1. **App Name & Domain Mismatch:** The GitHub repo is named `pickupsafe`, while the template in `greatest-main/Source-Code/` is currently named `rainwater_calculator`. Please confirm the final app name, Statement, and Outcome before Step 3/4.
2. **Missing Local Tools:** `flutter` and `adb` were reported as `MISSING` in `PATH` during Step 1. Flutter SDK must be installed or added to `PATH` before `flutter analyze`, `flutter test`, Chrome screenshots, and APK/AAB builds can run.
3. **Nested Repo Layout:** The workspace root contains `greatest-main/`, `greatest/`, and `pickupsafe/`. Confirm whether development should continue inside `greatest-main/Source-Code/`.
4. **Missing Agent Wiring Files:** `setup/.agents/skills/commit-progression-changelog-builder/SKILL.md` and `setup/keylogger/Windows/logs/.gitkeep` were reported missing in Step 1 (though top-level `.agents/skills/commit-progression-changelog-builder/SKILL.md` exists).
