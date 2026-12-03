# Contributing to NutroFactor

Thank you for contributing to **NutroFactor** — an open-source, local-first Flutter adaptive macro, TDEE expenditure, step counter, hydration, fasting, and body-metrics application.

This document outlines the project architecture, non-negotiable engineering standards, local development setup, and pull request workflow.

---

## 1. Architecture Overview

NutroFactor follows a strict **feature-first modular architecture** designed for offline-first resilience, deterministic metabolic math, and 60fps UI responsiveness.

```text
lib/
├── main.dart                         # App entry point, ProviderScope, service boot
├── app.dart                          # MaterialApp, obsidian ThemeData, root navigation shell
├── core/
│   ├── theme/
│   │   ├── app_colors.dart           # Obsidian monochromatic palette + high-contrast mode
│   │   ├── app_typography.dart       # Tabular figures, geometric display & monospace styles
│   │   └── app_theme.dart            # Dark Obsidian primary theme + high-contrast overrides
│   ├── database/
│   │   ├── app_database.dart         # Drift SQLite schema (11 tables) & offline food seeding
│   │   ├── app_database.g.dart       # Generated Drift code
│   │   └── daos/                     # Strongly-typed reactive DAOs (watch* streams)
│   │       ├── profile_dao.dart
│   │       ├── nutrition_dao.dart
│   │       ├── expenditure_dao.dart
│   │       ├── wellness_dao.dart
│   │       └── metrics_dao.dart
│   ├── services/
│   │   ├── notification_service.dart # Exact wake-window hydration & check-in scheduler
│   │   ├── pedometer_service.dart    # Hardware step stream + reboot/midnight rollover logic
│   │   ├── backup_service.dart       # Full JSON backup/restore, CSV export, SHA-256 PIN lock
│   │   └── haptic_service.dart       # Tactile feedback utilities
│   └── widgets/
│       ├── mono_card.dart            # Matte charcoal card with 1px hairline border
│       ├── rolling_number.dart       # TweenAnimationBuilder + FontFeature.tabularFigures()
│       ├── mono_bottom_sheet.dart    # Drag-to-dismiss obsidian modal bottom sheet
│       └── fa_badge.dart             # Monochromatic Font Awesome icon container
└── features/
    ├── onboarding/                   # 6-step initial profile, goal, coaching & TDEE setup
    ├── dashboard/                    # Command center (Macro Rings, TDEE, Steps, Water, Habits)
    ├── nutrition/                    # 24h timeline, 520+ foods, OpenFoodFacts v2, Barcode, NLP parser, Recipes, Micros
    ├── expenditure/                  # Pure Dart Adaptive TDEE math engine & Macro Allocator
    ├── strategy/                     # Goal editor, Collaborative day-shifting, Weekly Check-In wizard
    ├── analytics/                    # Interactive fl_chart analytics suite (6 charts)
    └── wellness/                     # Fasting timer, 8-site Body Measurements, PIN Photo Vault, Settings
```

---

## 2. Core Engineering Conventions

### 2.1 State Management & Local Persistence (Riverpod + Drift SQLite)
- **Single Source of Truth:** All user data lives locally in SQLite managed by **Drift** (`lib/core/database/app_database.dart`) across 11 normalized tables: `UserProfiles`, `WeightLogs`, `ExpenditureLogs`, `WeeklyPrograms`, `FoodItems`, `FoodLogs`, `StepLogs`, `WaterLogs`, `FastingSessions`, `BodyMeasurements`, and `DailyHabits`.
- **Reactive Streams:** Expose DAO queries as reactive `Stream<T>` (`watch*`) methods and bind them to UI widgets via **Riverpod** (`flutter_riverpod` / `riverpod_annotation`) `StreamProvider`s. Never cache stale database snapshots in mutable widget state.
- **Offline-First Networking:** External network requests are strictly limited to opt-in OpenFoodFacts v2 barcode and keyword lookups (`lib/features/nutrition/data/openfoodfacts_api.dart`). Every fetched product is immediately cached into Drift `FoodItems` so repeat logging works 100% offline.
- **No Telemetry:** Never introduce analytics SDKs, crash reporters that exfiltrate user logs, remote config trackers, or account sign-in walls.

### 2.2 Adaptive TDEE & Metabolic Science Engine
- Keep all metabolic math inside pure, side-effect-free Dart modules under `lib/features/expenditure/` (`tdee_engine.dart` and `macro_allocator.dart`) so every equation can be exhaustively unit-tested without mocking UI or platform channels.
- Key algorithms maintained in `lib/features/expenditure/`:
  - **Cold-Start BMR:** Katch-McArdle (when body fat % is known) and Mifflin-St Jeor (fallback), scaled by initial activity/step multiplier.
  - **Gap-Interpolated EWMA Trend Weight:** Exponentially weighted moving average ($\alpha = 2 / 11 \approx 0.1818$) with multi-day $k$-step gap interpolation so missed weigh-ins never create artificial spikes.
  - **Dynamic Expenditure (TDEE) Solver:** Rolling 14-day (with 21-day stabilization) caloric intake & trend-weight delta solver ($7700\text{ kcal/kg}$), filtering out incomplete nutrition days ($<40\%$ of target), applying a confidence-weighted EMA update clamped to $[1.05\times\text{BMR}, 2.60\times\text{BMR}]$, and outputting a `0–100%` confidence score.
  - **Collaborative Macro Allocator:** Computes daily calorie targets with safety floors (`1500 kcal` male / `1200 kcal` female), protein-per-kg targeting, `0.5 g/kg` essential fat floor, preset splits (`Balanced`, `High Protein`, `Low Carb`, `Keto`), and 7-day Collaborative calorie shifting that preserves exact weekly caloric totals.
- Any modification to metabolic equations **must** include updated mathematical documentation in `README.md` and regression assertions in `test/tdee_engine_test.dart`.

### 2.3 Strict Obsidian Monochromatic Design System
NutroFactor enforces a luxury, distraction-free obsidian monochrome visual language (`lib/core/theme/app_colors.dart`):

| Token | Hex | Role |
| :--- | :--- | :--- |
| `voidBlack` | `#000000` | Scaffold background |
| `obsidian` | `#09090B` | Primary surfaces & bottom navigation bar |
| `charcoal` | `#121215` | Standard cards & 24-hour timeline tiles |
| `elevated` | `#18181B` | Modals, bottom sheets & active inputs |
| `hairline` | `#27272A` | `1.0px` precision card borders & dividers |
| `graphite` | `#52525B` | Inactive tracks & tertiary labels |
| `silver` | `#A1A1AA` | Secondary text, subtitles & secondary arcs |
| `alabaster` | `#FAFAFA` | Primary text, primary buttons & primary arcs |
| `pureWhite` | `#FFFFFF` | High-emphasis numerals & active indicators |

- **No Chromatic Accent Creep:** Do not introduce saturated brand colors (neon green, blue, red, orange, etc.) into cards, rings, or charts. Communicate hierarchy through luminance steps, stroke weights, opacity, typography, and dashed vs. solid patterns.
- **High-Contrast Accessibility:** Ensure every new chart, ring, or badge respects the user's `highContrastMode` setting using crisp solid/dashed differentiation and enhanced hairline borders.
- **Typography & Motion:** Always use `FontFeature.tabularFigures()` (via `RollingNumber` or `AppTypography`) for numerical readouts so dynamic updates never jitter horizontally. Keep custom painters and animations smooth at 60fps.

### 2.4 100% Font Awesome Iconography Law
- **MANDATORY:** Use `FaIcon(FontAwesomeIcons.*)` from `font_awesome_flutter` for **every icon** across the application.
- **FORBIDDEN:** Do not import or mix default Material icons (`Icons.*`) anywhere in feature UI or shared widgets (the only permitted exception is internal icons rendered privately by Flutter framework widgets themselves).

### 2.5 Strict Zero-Stub Contract
Every commit merged to `main` must uphold our zero-stub contract:
- **FORBIDDEN:** `TODO`, `FIXME`, `UnimplementedError`, empty callbacks `() {}`, dead buttons, placeholder copy, skipped tests (`skip: true`), or hardcoded fake charts/metrics.
- Every UI control, modal, slider, sensor stream, DAO query, notification scheduler, and CI step must be fully wired, functional, and covered by tests.

---

## 3. Local Development Setup

### Prerequisites
- **Flutter SDK:** `stable` channel (`3.24+`, Dart SDK `>=3.5.0 <4.0.0`)
- **Java:** JDK 17 (Eclipse Temurin recommended)
- **Android SDK:** `compileSdk 35`, `targetSdk 35`, `minSdk 24`

### Bootstrap & Verification Commands

1. **Clone the repository and install packages:**
   ```bash
   git clone https://github.com/taezeem14/NutroFactor.git
   cd NutroFactor
   flutter pub get
   ```

2. **Generate Drift database & Riverpod provider code:**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

3. **(Optional) Regenerate brand icons & native splash assets:**
   Run this whenever modifying `tool/generate_brand_assets.dart` or icon/splash config in `pubspec.yaml`:
   ```bash
   dart run tool/generate_brand_assets.dart
   dart run flutter_launcher_icons
   dart run flutter_native_splash:create
   ```

4. **Run static analysis (must report 0 errors):**
   ```bash
   flutter analyze
   ```

5. **Run the full test suite (must pass 100% with 0 skipped tests):**
   ```bash
   flutter test
   ```

6. **Run the app on an Android device or emulator:**
   ```bash
   flutter run
   ```

---

## 4. Pull Request Guidelines

Before opening a pull request against `main`, please verify every item on this checklist:

1. **Branching:** Create a focused topic branch off `main` (e.g., `feat/export-macro-summary`, `fix/pedometer-midnight-rollover`, `math/ewma-gap-edge-case`).
2. **Code Generation:** Run `dart run build_runner build --delete-conflicting-outputs` whenever modifying Drift tables, DAOs, or `@riverpod` providers, and commit the generated `.g.dart` files if tracked cleanly with your changes.
3. **Zero-Stub Verification:** Confirm zero `TODO`/`FIXME`/`UnimplementedError` markers and zero unwired callbacks exist in your diff.
4. **Design & Iconography Audit:**
   - All new UI strictly uses `AppColors` monochromatic tokens and supports `highContrastMode`.
   - Every icon uses `FaIcon(FontAwesomeIcons.*)` (zero `Icons.*`).
5. **Automated QA:**
   - `flutter analyze --no-fatal-infos` exits with **0 errors**.
   - `flutter test` passes **100%** with new unit tests for domain logic/parsers and widget tests for new screens or components.
6. **GitHub Actions CI:** Every PR to `main` automatically triggers `.github/workflows/build_apk.yml`, which verifies dependency resolution, brand asset generation, codegen, static analysis, unit & widget tests, and full release APK compilation (`universal` + `split-per-abi`). All CI steps must pass green before merge.
7. **PR Description:** Clearly explain the *why*, list affected modules/tables, include screenshots for UI changes (showing both standard Obsidian and High-Contrast modes when relevant), and note any database schema migration version bumps.

---

## 5. License

By contributing to NutroFactor, you agree that your contributions will be licensed under the [MIT License](LICENSE).
