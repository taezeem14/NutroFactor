<div align="center">

<img src="assets/icon/nutrofactor_icon.svg" alt="NutroFactor Emblem" width="112" height="112" />

# NutroFactor

**Adaptive TDEE, Macro Coaching, Sensor-Fused Step Telemetry & Wellness Science — 100% Local, Offline-First & Open Source.**

[![Build NutroFactor Release APKs](https://github.com/taezeem14/NutroFactor/actions/workflows/build_apk.yml/badge.svg)](https://github.com/taezeem14/NutroFactor/actions/workflows/build_apk.yml)
[![Latest Release](https://img.shields.io/github/v/release/taezeem14/NutroFactor?label=Release&labelColor=09090B&color=E8734A)](https://github.com/taezeem14/NutroFactor/releases/latest)
[![Flutter](https://img.shields.io/badge/Flutter-3.41.3%20%7C%20Dart%203.5%2B-09090B?labelColor=18181B&color=5B8DEF)](https://flutter.dev)
[![Android](https://img.shields.io/badge/Android-API%2024%2B%20(7.0%2B)-09090B?labelColor=18181B&color=34D399)](https://github.com/taezeem14/NutroFactor/releases)
[![Storage](https://img.shields.io/badge/Storage-Local%20SQLite%20(WAL)-09090B?labelColor=18181B&color=8B7CF6)](#privacy--data-sovereignty)
[![License: MIT](https://img.shields.io/badge/License-MIT-09090B?labelColor=18181B&color=FAFAFA)](LICENSE)

<p>
  <a href="#download-android-apk"><strong>Download APK</strong></a>
  &nbsp;·&nbsp;
  <a href="#core-capabilities"><strong>Capabilities</strong></a>
  &nbsp;·&nbsp;
  <a href="#studio-design-system"><strong>Studio UI</strong></a>
  &nbsp;·&nbsp;
  <a href="#system-architecture"><strong>Architecture</strong></a>
  &nbsp;·&nbsp;
  <a href="#mathematical-specification"><strong>Metabolic Math</strong></a>
  &nbsp;·&nbsp;
  <a href="#privacy--data-sovereignty"><strong>Privacy</strong></a>
  &nbsp;·&nbsp;
  <a href="#local-build--verification"><strong>Build Locally</strong></a>
</p>

</div>

---

**NutroFactor** is a zero-paywall, privacy-hardened **Flutter & Kotlin** metabolic coaching and health telemetry application. Modeled around the adaptive energy-balance principles of modern nutrition science, it pairs a pure-Dart **Adaptive TDEE & Macro Allocation Engine** with an always-active **Native Android Step Sensor Service**, **Home-Screen Widget & Quick Tile**, **Offline NLP Meal Parser**, **20-Nutrient RDA Tracker**, **Intermittent Fasting Chronograph**, **11-Site Body Measurement Suite**, and a **PIN-Locked Local Progress Photo Vault**.

Every calculation, sensor baseline, meal log, physique photo, and adaptive check-in stays on your device inside a WAL-mode **SQLite (Drift)** database — with zero accounts, zero subscriptions, and zero telemetry.

---

## Why NutroFactor?

| Traditional Trackers | NutroFactor |
| :--- | :--- |
| Static BMR calculators that never learn from real intake vs. weight trends | **Closed-loop Adaptive TDEE Solver** updating weekly from logged intake & EWMA trend weight |
| Cloud accounts, paywalled macros, subscription nags, ad SDKs | **100% Free, Offline-First & MIT Licensed** — all features unlocked on Day 1 |
| Pedometer resets on reboot or drops steps when app closes | **Always-Active Foreground Kotlin Step Engine** fusing hardware counter, step detector & accelerometer cadence |
| Single-day logging friction | **Batch timeline copy/move**, **624 bundled foods**, **Offline NLP parser**, **Macro portion solvers**, and **QR recipe sharing** |
| Adult-only age gates (`16+`) | **Inclusive `8–110` year support** with youth stature/weight bounds (`100 cm+`, `20 kg+`) & pediatric floor scaling |

---

## Download (Android APK)

Every push to `main` and every `v*` tag is analyzed, unit/widget tested, signed with NutroFactor's persistent release certificate (enabling seamless in-place updates), and published via [`.github/workflows/build_apk.yml`](.github/workflows/build_apk.yml).

### Install Directly

- **Recommended (Stable Release Builds):** **[GitHub Releases — Latest APK](https://github.com/taezeem14/NutroFactor/releases/latest)**
- **Development Artifacts (`main` / PR runs):** **[GitHub Actions Workflow Runs](https://github.com/taezeem14/NutroFactor/actions/workflows/build_apk.yml)**

### Choosing the Right ABI Build

| APK Artifact | Target Devices | Notes |
| :--- | :--- | :--- |
| **`NutroFactor-arm64-v8a-release.apk`** | **Modern 64-bit Android smartphones (Recommended)** | Smallest package & native 64-bit performance for virtually all Android devices since 2017. |
| **`NutroFactor-universal-release.apk`** | **All Android devices (Fallback)** | Fat APK bundling every CPU architecture when device ABI is unknown. |
| `NutroFactor-armeabi-v7a-release.apk` | Legacy 32-bit ARM devices | Older 32-bit ARMv7 phones & tablets. |
| `NutroFactor-x86_64-release.apk` | Android emulators & `x86_64` devices | Native 64-bit x86 builds (built in CI ABI splits). |

<details>
<summary><strong>Installation Instructions (Android 7.0+ / API 24+)</strong></summary>

1. Download **`NutroFactor-arm64-v8a-release.apk`** (or `universal` as fallback) on your Android device.
2. Open the `.apk` file from your browser downloads or Android Files app.
3. If prompted, grant **Install unknown apps** permission for your browser/file manager.
4. Tap **Install** and launch **NutroFactor** — no sign-in or network connection required.

</details>

---

## Core Capabilities

### 1. Adaptive Expenditure, Coaching & Goal Forecasting
- **Closed-Loop Adaptive TDEE Solver:** Continuously infers true maintenance expenditure from trailing 14-day (with 21-day sparse-data fallback) energy intake and smoothed EWMA mass deltas, surfacing a `0–100%` data-confidence score.
- **Gap-Interpolated EWMA Trend Weight:** Eliminates daily glycogen, sodium, and hydration noise while handling multi-day weigh-in gaps seamlessly without lagging.
- **Goal Weight Trajectory Forecaster & Adherence Scorecard:** Projects goal-weight arrival ETA, flags goal-vs-rate misalignment, and grades 7-day logging & expenditure output inside `StrategyScreen`.
- **Day Log Status Awareness:** Mark any day as `Tracked`, `Fasted Day` (validly included at `0 kcal` in expenditure math), or `Exclude from TDEE` (travel/unlogged days excluded from TDEE regression without penalty).
- **Three Coaching Modes:** Switch between **Coached**, **Collaborative** (day-by-day calorie shifting locked mathematically to an exact 7-day budget), and **Manual**, with interactive **Weekly Check-In** proposals.
- **Inclusive Onboarding & Profile Bounds:** Supports ages **`8–110`** years, height **`100–235 cm`**, and weight **`20–250 kg`** with responsive tap-to-edit inputs and scaled pediatric safety floors (`age < 16`).

### 2. Offline Nutrition Timeline, Solvers & QR Sharing
- **24-Hour Chronological Timeline:** Expandable `06:00–23:00` meal slots with per-day **Daily Food Notes**, empty-day **"Copy Yesterday"** / **"Copy Any Date"** shortcuts, and multi-select batch Copy/Move/Recipe conversion.
- **624 Bundled Whole Foods + OpenFoodFacts v2 Cache:** Pre-seeded local SQLite catalog (`assets/data/staple_foods_500.json`) spanning global and South Asian staples with full macro and 20-nutrient profiles. Live OpenFoodFacts v2 searches & scanned barcodes automatically cache locally for permanent offline reuse.
- **Deterministic Offline NLP Meal Parser:** Parses natural phrases locally (`"200g chicken breast, 150g cooked basmati rice, 2 whole eggs, 1 tbsp olive oil"`) across units (`g`, `kg`, `oz`, `lb`, `ml`, `cup`, `tbsp`, `tsp`, `scoop`, `slice`, `piece`) with zero external LLM calls.
- **`Fill Remaining` & `Fit Remaining` Portion Solvers:** Automatically solve gram quantities for single items or recipes to match remaining daily calories or protein/carbs/fat headroom, plus **Explode Recipe to Ingredients**.
- **QR Code & Compact Recipe/Meal Sharing (`NFREC1:`):** Export and import recipes or logged meals offline via camera-scannable QR codes, compact Base64/ZLib `NFREC1:` share strings, or formatted JSON snippets.
- **20-Nutrient RDA Engine & Contributors Explorer:** Tracks daily targets for Fiber, Sugar, Saturated Fat, Sodium, Potassium, Magnesium, Calcium, Iron, Zinc, Vitamins A/C/D/B12, and drill-down top food contributors per nutrient.

### 3. Modular Dashboard & 7-Chart Analytics Suite
- **Customizable Studio Dashboard:** Reorder or toggle 8 dashboard modules (`Primary Focus` 7-day Nutrition & Energy Balance carousel, `Insights & Analytics` 2×2 mini-sparklines, `Pinned Nutrients`, Concentric `Macro Rings`, `Expenditure`, `Steps`, `Hydration`, and `Daily Habits`).
- **7 Interactive `fl_chart` Visualizations (`AnalyticsScreen`):**
  1. **Expenditure Trend** (TDEE line with confidence ribbon & check-in markers)
  2. **Weight Trend** (EWMA spline + raw scale scatter nodes)
  3. **Energy Balance** (Daily caloric intake vs. expenditure bars)
  4. **Macro Breakdown** (Stacked `% P / C / F` timeline rows)
  5. **Step Velocity** (Daily step counts vs. target line)
  6. **Hydration Consistency** (Effective fluid intake vs. goal)
  7. **Weight Velocity** (Weekly rate of change vs. target rate)
- **Flexible Aggregations & Weekly Recap:** Filter across **`1W / 1M / 3M / 6M / 1Y / All`**, toggle **`D / W / M` Chart Averaging** (Daily, Weekly, Monthly buckets), and review holistic summaries in **Weekly Recap**.

### 4. Native Android Step Engine, Home Widget & Quick Tile
- **Always-Active Foreground Step Service (`StepTrackerForegroundService.kt`):** Runs reliably in background via a low-priority `FOREGROUND_SERVICE_HEALTH` notification, surviving screen-off doze and restoring cleanly on boot (`StepBootReceiver.kt`).
- **3-Source Sensor Fusion:** Fuses `TYPE_STEP_COUNTER` (hardware odometer baseline + reboot recovery) and `TYPE_STEP_DETECTOR` with a custom 3-stride rhythmic **`TYPE_ACCELEROMETER`** cadence lock (de-duplicated against hardware steps).
- **Tunable Accuracy:** Choose between **`Strict`**, **`Balanced`**, and **`High`** cadence sensitivity, set a custom stride length (`cm`/`in`) or auto height-derived stride, and add manual treadmill steps (`+500` to `+5,000`).
- **Home-Screen Widget & Quick Settings `+250ml` Tile:** Glanceable Android widget (`NutroHomeWidgetProvider.kt`) displaying remaining `kcal`, `P/C/F`, steps, and hydration — plus one-tap **`+250 ml`** water logging from either the Home Widget or Android Quick Settings tile (`NutroQuickWaterTileService.kt`), synchronized atomically into Drift SQLite.

### 5. Hydration, Fasting, 11-Site Measurements & Vault
- **Smart Wake-Window Hydration:** Dynamic body-mass + step-scaled targets (`1,500–6,000 ml`), beverage retention factors (`water`, `electrolytes`, `tea`, `coffee`), animated dual-sine wave liquid fill gauge, and exact boot-resilient notifications limited strictly to your wake window.
- **Intermittent Fasting Chronograph:** Supports `14:10`, `16:8`, `18:6`, `20:4`, `OMAD (23:1)`, and `Custom` windows with live stage progression (`Anabolic` → `Catabolic` → `Fat Burning` → `Ketosis & Autophagy`).
- **11-Site Body Measurements & Comparison:** Grouped `Upper Body` (`Neck`, `Shoulders`, `Chest`, `Waist`, `Hips`), `Arms` (`Left/Right Arm`, `Forearm`), and `Legs` (`Left/Right Thigh`, `Calf`) comparison views with automatic **US Navy Body Fat %**.
- **PIN-Locked Local Progress Photo Vault:** Front/Side/Back physique check-ins stored solely inside app-private `vault/`, protected by a local SHA-256 4-digit PIN in `flutter_secure_storage` and rendered with an interactive split-screen comparison slider.

---

## Studio Design System

NutroFactor pairs a clean **Obsidian / Alabaster Studio aesthetic** with bundled offline typography (`PlusJakartaSans` for crisp UI hierarchy and `JetBrainsMono` with `FontFeature.tabularFigures()` for jitter-free rolling metrics), `100%` **Font Awesome** iconography (`FaIcon`), `FadeForwards` page transitions, `TickerMode`-gated off-screen tabs, and `RepaintBoundary`-isolated 60/120fps canvas gauges.

| Layer / Token | Hex | Role |
| :--- | :--- | :--- |
| **Canvas / Surface / Card / Elevated** *(Dark)* | `#000000` / `#09090B` / `#121216` / `#1A1A20` | Obsidian structural hierarchy with `1px` `#23232A` hairline borders |
| **Canvas / Surface / Card / Elevated** *(Light)* | `#FFFFFF` / `#FAFAFA` / `#F4F4F5` / `#FFFFFF` | Daylight high-legibility monochrome mode |
| **Expenditure / Steps (`Coral`)** | `#E8734A` | TDEE trend curve, confidence ribbon & step velocity |
| **Weight Trend (`Violet`)** | `#8B7CF6` | EWMA trend spline & goal weight trajectory |
| **Protein / Balance (`Cobalt`)** | `#5B8DEF` | Protein progress rings, energy balance & pinned nutrients |
| **Carbs / Habits (`Emerald`)** | `#34D399` | Carbohydrate targets & daily habit heatmap |
| **Fat / Fasting (`Amber`)** | `#EAB308` | Dietary fat targets & intermittent fasting chronograph |
| **Hydration / Micros (`Cyan`)** | `#38BDF8` | Dual-sine wave hydration gauge & micronutrient RDAs |

Toggle between **MacroFactor Studio Colors**, **Pure Monochrome** (collapses all data-viz accents cleanly to calibrated grayscale luminance shades), **Dark / Light Theme**, and **High-Contrast Mode** directly in **Settings**.

---

## System Architecture

```mermaid
flowchart LR
    subgraph Android ["Android Native Layer (Kotlin)"]
        Sensors["Hardware Step Counter, Detector & Accelerometer"] --> Service["StepTrackerForegroundService"]
        Boot["StepBootReceiver"] --> Service
        Widget["NutroHomeWidgetProvider"]
        Tile["NutroQuickWaterTileService"]
    end

    subgraph Storage ["Local Persistence (WAL Mode)"]
        DB[("Drift SQLite v3 · 11 Tables")]
        Secure["Android Keystore / SecureStorage"]
        Vault[("App-Private Photo Vault")]
    end

    subgraph Domain ["Pure Dart Science & Parsers"]
        TDEE["TdeeEngine (BMR, EWMA, Solver, Trajectory)"]
        Macro["MacroAllocator & Weekly Check-In"]
        NLP["NlpMealParser & Share Codec (NFREC1)"]
    end

    subgraph UI ["Flutter Studio UI (Riverpod)"]
        Bridge["PedometerService & HomeWidgetSyncService"]
        Tabs["5 TickerMode-Gated Tabs + Quick Action Center"]
    end

    Service -- "EventChannel & MethodChannel" --> Bridge
    Bridge <--> DB
    Widget <-- "SharedPreferences & Background Callback" --> DB
    Tile -- "Quick Water Queue" --> DB
    DB <--> Domain
    Domain --> Tabs
    DB <-- "Reactive StreamProviders" --> Tabs
    Tabs --> Secure
    Tabs --> Vault
```

<details>
<summary><strong>Repository Layout & Key Modules</strong></summary>

```text
lib/
├── main.dart                                  # App bootstrap & Riverpod ProviderScope
├── app.dart                                   # Lifecycle midnight rollover, TickerMode shell & Quick Action Center
├── core/
│   ├── database/
│   │   ├── app_database.dart                  # Drift v3 schema (11 tables), WAL + busy_timeout & food seeding
│   │   ├── tables.dart                        # UserProfiles, WeightLogs, ExpenditureLogs, FoodLogs, StepLogs, etc.
│   │   └── daos/                              # Reactive DAOs (Profile, Nutrition, Expenditure, Wellness, Metrics)
│   ├── providers/app_providers.dart           # Riverpod reactive streams & NutroActions orchestrator
│   ├── services/
│   │   ├── pedometer_service.dart             # Android native step bridge & legacy pedometer fallback
│   │   ├── home_widget_service.dart           # Home Widget sync & background +250ml water callback
│   │   ├── notification_service.dart          # Exact wake-window water & check-in notification scheduler
│   │   ├── recipe_share_service.dart          # QR / NFREC1 ZLib+Base64 / JSON recipe encoder & decoder
│   │   ├── backup_service.dart                # 11-table JSON backup/restore, CSV export & SHA-256 PIN hash
│   │   └── haptic_service.dart                # Subtle tactile feedback utilities
│   ├── theme/                                 # AppColors (Studio + Monochrome), AppTypography, AppTheme
│   └── widgets/                               # MonoCard, StudioChrome, RollingNumber, MonoBottomSheet, FaBadge
└── features/
    ├── onboarding/                            # 6-step biometric setup (ages 8-110) & Goal Weight selector
    ├── dashboard/                             # Modular dashboard, Macro Rings, Hydration Wave, Steps, Habits, Recap
    ├── nutrition/                             # 24h Timeline, Search, Barcode Scanner, NLP Parser, Recipes, Micros, Share
    ├── expenditure/                           # Pure Dart TdeeEngine & MacroAllocator
    ├── strategy/                              # Goal Trajectory Forecaster, Adherence Scorecard & 7-Day Shifter
    ├── analytics/                             # 7 fl_chart telemetry views with 1W-All ranges & D/W/M averaging
    └── wellness/                              # Fasting Chronograph, 11-site Body Metrics, Photo Vault & Settings

android/app/src/main/kotlin/org/nutrofactor/app/
├── MainActivity.kt                            # Flutter MethodChannel + live EventChannel step stream
├── StepTrackerForegroundService.kt            # Always-active 3-sensor step fusion foreground service
├── StepBootReceiver.kt                        # Auto-restart foreground step service after BOOT_COMPLETED
├── NutroHomeWidgetProvider.kt                 # Native Android Home-Screen Widget with +250ml quick action
└── NutroQuickWaterTileService.kt              # Android Quick Settings +250ml water tile service
```

</details>

---

## Mathematical Specification

All metabolic equations execute deterministically inside pure-Dart modules ([`tdee_engine.dart`](lib/features/expenditure/tdee_engine.dart), [`macro_allocator.dart`](lib/features/expenditure/macro_allocator.dart)).

### 1. Cold-Start BMR & Baseline TDEE

- **Katch-McArdle** (active whenever Body Fat `%` is provided):

$$\text{BMR}_{\text{Katch}} = 370 + 21.6 \times \text{Weight}_{\text{kg}} \times \left(1 - \frac{\text{BF\%}}{100}\right)$$

- **Mifflin-St Jeor** (fallback):

$$\text{BMR}_{\text{Mifflin}} = 10 \times \text{Weight}_{\text{kg}} + 6.25 \times \text{Height}_{\text{cm}} - 5 \times \text{Age} + s, \quad s = \begin{cases} +5 & \text{male} \\ -161 & \text{female} \end{cases}$$

- **Initial Expenditure:** $\text{TDEE}_0 = \text{BMR} \times \operatorname{Clamp}(M_{\text{act}},\, 1.2,\, 2.2)$.

### 2. Gap-Interpolated EWMA Trend Weight

With $\alpha = \frac{2}{10 + 1} \approx 0.1818$, any missed weigh-in span of $k \ge 1$ days updates cleanly without lag or artificial step spikes:

$$W_{\text{trend}}(t) = W_{\text{trend}}(t - k) + \left(1 - (1 - \alpha)^k\right) \cdot \left(W_{\text{raw}}(t) - W_{\text{trend}}(t - k)\right)$$

### 3. Dynamic Adaptive Expenditure Solver

Over a rolling $14\text{-day}$ (or $21\text{-day}$ fallback) window combining valid nutrition logs ($I_d \ge 0.40 \times C_{\text{target}}$ plus user-marked `fasted` days at $0\text{ kcal}$, while omitting `excluded` days):

$$\text{TDEE}_{\text{implied}} = \bar{I}_{D} - \frac{\left(W_{\text{trend}}(t) - W_{\text{trend}}(t - D)\right) \times 7700}{D}$$

$$\text{TDEE}(t) = (1 - \gamma) \cdot \text{TDEE}(t - 1) + \gamma \cdot \operatorname{Clamp}\!\left(\text{TDEE}_{\text{implied}},\, 1.05 \times \text{BMR},\, 2.60 \times \text{BMR}\right)$$

where $\gamma = 0.15 \times c$ scales with logging completeness $c \in [0, 1]$.

### 4. Macro Allocator & Collaborative Weekly Invariant

For target weekly body-weight rate $r\%$ per week:

$$C_{\text{target}} = \max\!\left(\text{Floor},\; \operatorname{Round}\!\left(\text{TDEE}(t) + \frac{W_{\text{trend}} \times (r / 100) \times 7700}{7}\right)\right)$$

Default adult safety floors are $1500\text{ kcal}$ (male) / $1200\text{ kcal}$ (female), scaling safely for youth (`age < 16`) via $\min(\text{AdultFloor},\, \max(950,\, \operatorname{Round}(0.88 \times \text{TDEE})))$. Collaborative weekday shifting strictly enforces:

$$\sum_{d=1}^{7} m_d = 7.0 \implies \sum_{d=1}^{7} \left(C_{\text{target}} \times m_d\right) = 7 \cdot C_{\text{target}}$$

### 5. US Navy Body Fat %, Hydration & Step Energy

- **Male BF%:** $\frac{495}{1.0324 - 0.19077 \log_{10}(\text{waist} - \text{neck}) + 0.15456 \log_{10}(\text{height})} - 450$ *(cm)*
- **Female BF%:** $\frac{495}{1.29579 - 0.35004 \log_{10}(\text{waist} + \text{hips} - \text{neck}) + 0.22100 \log_{10}(\text{height})} - 450$ *(cm)*
- **Dynamic Hydration Goal:** $\text{Clamp}\!\left(\operatorname{Round}\!\left(35 \times \text{Weight}_{\text{kg}} + \frac{\text{Steps}}{1000} \times 50\right),\, 1500,\, 6000\right)\text{ ml}$
- **Step Burn Estimate:** $\text{Steps} \times \text{Weight}_{\text{kg}} \times 0.00057\text{ kcal}$

---

## Privacy & Data Sovereignty

- **Zero Telemetry / Zero Accounts:** No login flows, no analytics trackers, no Crashlytics, and zero external profile sync.
- **SQLite WAL Persistence:** All 11 tables persist locally on device with `PRAGMA journal_mode = WAL` and `busy_timeout = 5000` so background widget taps never lock out foreground writes.
- **Opt-In Network Only:** Network calls happen *exclusively* when you scan a barcode or query OpenFoodFacts v2, and fetched foods cache locally for permanent offline access.
- **Full Portability:** Export/restore all 11 database tables as portable **JSON**, export **CSV** nutrition/metric logs, or share single recipes via offline **QR / `NFREC1:` codes**.

<details>
<summary><strong>Android Permissions Breakdown</strong></summary>

| Permission | Reason |
| :--- | :--- |
| `INTERNET`, `ACCESS_NETWORK_STATE` | Opt-in OpenFoodFacts v2 product & barcode search |
| `CAMERA` | Live ML Kit barcode / recipe QR scanning & app-private Vault photos |
| `ACTIVITY_RECOGNITION` | Hardware step counter & step detector streams |
| `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_HEALTH`, `WAKE_LOCK` | Always-active background step fusion service & cadence detection |
| `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` | Exact wake-window water reminders, weekly check-in reminders, and reboot recovery for step & notification state |

</details>

---

## Local Build & Verification

### Prerequisites
- **Flutter SDK:** `stable` (`3.41.3` used in CI; Dart `>=3.5.0 <4.0.0`)
- **Java:** JDK 17 (Eclipse Temurin)
- **Android SDK:** `compileSdk 35`, `targetSdk 35`, `minSdk 24`

### Commands

```bash
# 1. Clone and enter repository
git clone https://github.com/taezeem14/NutroFactor.git
cd NutroFactor

# 2. Fetch packages
flutter pub get

# 3. Generate Drift database & Riverpod code
dart run build_runner build --delete-conflicting-outputs

# 4. Run static analysis & automated unit + widget tests
flutter analyze --no-fatal-infos
flutter test

# 5. Build Release APKs (Universal & Split-per-ABI)
flutter build apk --release
flutter build apk --release --split-per-abi
```

Output APKs are written to `build/app/outputs/flutter-apk/`.

---

## Contributing, Author & License

- **Author:** **Muhammad Taezeem Tariq** — [@taezeem14](https://github.com/taezeem14)
- **Contributing:** See [CONTRIBUTING.md](CONTRIBUTING.md) for architecture conventions, Studio UI & Font Awesome standards, and PR guidelines.
- **License:** Released under the **[MIT License](LICENSE)** — Copyright (c) 2026 NutroFactor Contributors.
