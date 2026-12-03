<div align="center">

<img src="assets/icon/nutrofactor_icon.svg" alt="NutroFactor Emblem" width="120" height="120" />

# N U T R O F A C T O R

**Obsidian-Grade Adaptive TDEE, Macro, Step, Hydration & Wellness Science — 100% Local, Free & Open Source.**

[![Build NutroFactor Release APKs](https://github.com/taezeem14/NutroFactor/actions/workflows/build_apk.yml/badge.svg)](https://github.com/taezeem14/NutroFactor/actions/workflows/build_apk.yml)
[![MIT License](https://img.shields.io/badge/license-MIT-09090B?style=flat&labelColor=18181B&color=FAFAFA&logoColor=000000)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.24%2B%20%7C%20Dart%203.5%2B-09090B?style=flat&labelColor=18181B&color=A1A1AA)](https://flutter.dev)
[![Android API](https://img.shields.io/badge/Android-API%2024%2B%20(7.0%2B)-09090B?style=flat&labelColor=18181B&color=A1A1AA)](https://github.com/taezeem14/NutroFactor/releases)
[![Zero Telemetry](https://img.shields.io/badge/Privacy-100%25%20Local%20SQLite-09090B?style=flat&labelColor=18181B&color=FAFAFA)](#privacy-manifesto)

[Download Latest APK](#direct-download-android-apk) · [Feature Showcase](#feature-showcase) · [Metabolic Math Engine](#mathematical-architecture) · [Privacy Manifesto](#privacy-manifesto) · [Build Locally](#local-build--verification)

</div>

---

**NutroFactor** is a zero-paywall, offline-first, privacy-hardened **Flutter** mobile application inspired by the adaptive metabolic science of MacroFactor — unified with a hardware **Daily Step Counter**, **Smart Wake-Window Hydration Engine**, **Intermittent Fasting Metabolic Timer**, **20-Micronutrient RDA Tracker**, **8-Site US Navy Body Fat % Calculator**, and a **PIN-Locked Local Progress Photo Vault**.

Engineered in a stark, high-precision **Obsidian Monochromatic** aesthetic (`#000000` / `#09090B` / `#FAFAFA`) with **100% Font Awesome iconography**, 60fps custom-painted gauges, tabular rolling numerals, and automated **GitHub Actions Cloud APK CI/CD**.

---

## Direct Download (Android APK)

Every commit to `main` and every version tag (`v*`) is automatically analyzed, tested, compiled, and published directly from GitHub's cloud runners via [`.github/workflows/build_apk.yml`](.github/workflows/build_apk.yml).

### Option 1: GitHub Releases (Recommended)
Download ready-to-install release APKs directly from the Releases page:

> **[Download from GitHub Releases](https://github.com/taezeem14/NutroFactor/releases)**

### Option 2: GitHub Actions Build Artifacts (Latest `main` & PR Builds)
Grab the freshest cloud-compiled APK bundle (`NutroFactor-Android-APKs-<run_number>`) from any passing workflow run:

> **[Browse GitHub Actions Artifacts](https://github.com/taezeem14/NutroFactor/actions)**

### Choosing the Right APK

| APK File | Target Devices | Notes |
| :--- | :--- | :--- |
| **`NutroFactor-arm64-v8a-release.apk`** | **Modern 64-bit Android smartphones (Recommended)** | Smallest download & optimal native performance for virtually all phones made since 2017. |
| **`NutroFactor-universal-release.apk`** | **All Android devices (Universal Fallback)** | Bundles every ABI into one package if you are unsure of your device CPU architecture. |
| `NutroFactor-armeabi-v7a-release.apk` | Older 32-bit ARM Android phones | Legacy 32-bit ARMv7 devices. |
| `NutroFactor-x86_64-release.apk` | Android emulators & x86_64 tablets/Chromebooks | Native 64-bit x86 builds. |

### Installation Steps (Android 7.0+ / API 24+)
1. Download **`NutroFactor-arm64-v8a-release.apk`** (or **`NutroFactor-universal-release.apk`**) on your Android device.
2. Open the downloaded `.apk` from your Files app or browser downloads.
3. If prompted, enable **Install unknown apps** for your browser or file manager in Android Settings.
4. Tap **Install** and launch **NutroFactor** — no account creation, sign-in, or internet connection required.

---

## Feature Showcase

### Adaptive TDEE & EWMA Trend Weight Engine
- **True Metabolic Feedback Loop:** Continuously recalculates your real Total Daily Energy Expenditure (TDEE) from your logged caloric intake and trend-weight trajectory rather than relying on static textbook calculators.
- **Noise-Free Scale Tracking:** Gap-interpolated Exponentially Weighted Moving Average (EWMA) smooths daily water, glycogen, and sodium fluctuations without breaking when you miss weigh-in days.
- **Confidence Scoring (`0–100%`):** Surfaces logging completeness and weigh-in consistency alongside every expenditure estimate, while automatically ignoring partial/unlogged nutrition days (`<40%` of target).

### 24-Hour Timeline Food Logger
- **Chronological Precision:** Expandable `06:00`–`23:00` hourly meal timeline with collapsed empty slots for rapid visual scanning.
- **Zero-Friction Batch Actions:** Multi-select food entries to **Copy to Today**, **Copy to Tomorrow**, **Move Hour**, **Save as Recipe**, or **Delete**, plus a one-tap **"Copy Yesterday's Meals"** shortcut on empty days.
- **Quick Macro Keypad & Recipe Builder:** Direct Calorie/Protein/Carbs/Fat quick-add entry and a multi-ingredient Custom Recipe Builder with total cooked yield weight scaling.

### 520+ Offline Foods, OpenFoodFacts v2, Barcode Scanner & Offline NLP Parser
- **520+ Bundled Whole Foods:** Pre-seeded local SQLite catalog (`assets/data/staple_foods_500.json`) spanning global and regional staples (chicken breast, eggs, paneer, tofu, basmati/brown rice, chapati/roti, oats, whey isolate, Greek yogurt, dal, salmon, nuts, fruits, oils) with full macro and micronutrient profiles.
- **OpenFoodFacts v2 Live API + Auto-Caching:** Instant barcode lookup and keyword search against the open-source OpenFoodFacts v2 database; every searched or scanned item is automatically cached into your local Drift database for permanent offline reuse.
- **ML Kit / Camera Barcode Scanner (`mobile_scanner`):** Fullscreen obsidian viewfinder with monochromatic corner brackets, animated scanline, hardware torch toggle, haptic confirmation, and immediate portion sheet.
- **Deterministic Offline Natural-Language Meal Parser:** Type or paste multi-item meals such as `"200g grilled chicken breast, 150g cooked white rice, 2 whole eggs, 1 tbsp olive oil"`. Parses quantities, converts units (`g`, `kg`, `oz`, `lb`, `ml`, `cup`, `tbsp`, `tsp`, `scoop`, `slice`, `piece`), fuzzy-matches local foods, and logs the complete meal in one tap — 100% offline with zero LLM API keys.

### Hardware Step Counter
- **Battery-Efficient Hardware Sensor (`pedometer`):** Reads Android's native step counter stream directly.
- **Reboot & Midnight-Rollover Safe:** Persists `lastHardwareBootReading` and daily baselines across `SharedPreferences` and SQLite `StepLogs` so phone restarts or midnight rollovers never wipe or double-count steps.
- **Manual Step Quick-Adds & Telemetry:** One-tap `+500`, `+1,000`, `+2,500`, and `+5,000` step additions for treadmill or phone-free walks, alongside live distance (`km`/`mi`), active minutes, and estimated step calorie burn.

### Smart Hydration & Wake-Window Reminders
- **Dynamic Activity-Adjusted Hydration Target:** Automatically adapts your daily fluid goal from your body weight and daily step volume, or locks to a custom `1,500–6,000 ml` target.
- **Effective Hydration Multipliers:** Quick-log chips (`250 ml Glass`, `500 ml Bottle`, `750 ml Shaker`, `330 ml Electrolytes`, `Custom`) track beverage types (`water`, `electrolytes`, `tea`, `coffee`) with animated dual-sine-wave liquid fill visualization.
- **Exact Wake-Window Notifications:** Schedules exact interval reminders (`45`, `60`, `90`, or `120` min) strictly inside your configured wake window (e.g., `07:30–23:00`), survives device reboots via `BOOT_COMPLETED`, and automatically cancels remaining alerts once you hit `100%` of your daily target.

### Intermittent Fasting Metabolic Stage Timer
- **Flexible Protocols:** Built-in `14:10`, `16:8`, `18:6`, `20:4`, `OMAD (23:1)`, and `Custom` fasting windows with elapsed/remaining live countdowns and full session history.
- **Physiological Stage Progression:** Real-time phase indicators tracking **Anabolic (`0–4h`)** → **Catabolic (`4–12h`)** → **Fat Burning (`12–16h`)** → **Ketosis & Autophagy (`16h+`)**.

### 20-Micronutrient RDA Engine
- Tracks daily intake against Recommended Dietary Allowances across key micronutrients and electrolytes: **Fiber, Sugar, Saturated Fat, Sodium, Potassium, Magnesium, Calcium, Iron, Zinc, Vitamin A, Vitamin C, Vitamin D, Vitamin B12**, and supporting micronutrients computed per food entry.

### 8-Site US Navy Body Fat % & PIN-Locked Local Photo Vault
- **8-Site Circumference Log:** Tracks `Neck`, `Chest`, `Waist`, `Hips`, `Left/Right Arm`, and `Left/Right Thigh` over time with automatic **US Navy Body Fat %** calculation.
- **Private On-Device Photo Vault:** Captures or imports Front, Side, and Back physique check-ins into app-private storage (`getApplicationDocumentsDirectory()/vault/`), shielded by an optional **SHA-256 hashed 4-digit PIN** stored in `flutter_secure_storage`, complete with an interactive before/after split-screen comparison slider.

### Collaborative Weekly Check-Ins, Habit Strip & 6-Chart Analytics Suite
- **Three Coaching Modes:** `Coached` (full adaptive updates), `Collaborative` (interactive day-by-day calorie shifting — e.g., lighter Mon–Thu and higher Fri–Sun — locked mathematically to your exact 7-day budget), and `Manual`.
- **Interactive Weekly Check-In Wizard:** MacroFactor-style weekly review summarizing TDEE shift, trend weight velocity, adherence confidence, and proposed macro adjustments before applying.
- **Daily Biofeedback & Supplement Strip:** One-tap logging for Creatine, Electrolytes, Multivitamin, Omega-3, Sleep hours, and 1–5 Hunger, Energy, and Stress ratings.
- **Interactive `fl_chart` Analytics Suite:** 6 precision monochromatic charts (Dynamic TDEE with confidence band, Raw Scale Scatter vs. EWMA Trend Spline, Daily Calorie/Macro Stacked Bars vs. Target, Daily Steps vs. Goal, Daily Hydration vs. Goal, and Weight Velocity) plus a **High-Contrast Accessibility Toggle**.

---

## Mathematical Architecture

Every metabolic, anthropometric, and wellness calculation runs deterministically on-device inside pure Dart engines (`lib/features/expenditure/tdee_engine.dart`, `lib/features/expenditure/macro_allocator.dart`, and wellness utilities).

### 1. Cold-Start Basal Metabolic Rate (Day 1 Baseline)

When a user first completes onboarding without prior intake/weight history, Day 1 Expenditure is initialized using the best available BMR model:

- **Katch-McArdle BMR** (used when Body Fat % is known, accounting directly for lean body mass):

$$\text{BMR}_{\text{Katch}} = 370 + 21.6 \times \text{Weight}_{\text{kg}} \times \left(1 - \frac{\text{BF\%}}{100}\right)$$

- **Mifflin-St Jeor BMR** (default fallback when Body Fat % is omitted):

$$\text{BMR}_{\text{Mifflin}} = 10 \times \text{Weight}_{\text{kg}} + 6.25 \times \text{Height}_{\text{cm}} - 5 \times \text{Age} + s \quad \text{where } s = \begin{cases} +5 & \text{male} \\ -161 & \text{female} \end{cases}$$

- **Initial Seeded TDEE:** Multiplied by the user's baseline lifestyle and daily step activity multiplier ($M_{\text{act}} \in [1.35, 1.85]$):

$$\text{TDEE}_{0} = \text{BMR} \times M_{\text{act}}$$

---

### 2. Gap-Interpolated EWMA Trend Weight

Scale weight fluctuates daily due to water retention, bowel content, sodium, and muscle glycogen. NutroFactor computes an **Exponentially Weighted Moving Average (EWMA)** with smoothing constant:

$$\alpha = \frac{2}{N + 1} = \frac{2}{10 + 1} \approx 0.1818$$

To guarantee that missed scale days never cause artificial lagging or abrupt step jumps, when a weigh-in occurs on day $t$ after a gap of $k \ge 1$ days since the previous weigh-in, NutroFactor applies exact multi-step exponential gap interpolation:

$$W_{\text{trend}}(t) = W_{\text{trend}}(t - k) + \left(1 - (1 - \alpha)^k\right) \cdot \left(W_{\text{raw}}(t) - W_{\text{trend}}(t - k)\right)$$

For consecutive daily weigh-ins ($k = 1$), this simplifies to the standard EWMA recurrence $W_{\text{trend}}(t) = \alpha \cdot W_{\text{raw}}(t) + (1 - \alpha) \cdot W_{\text{trend}}(t - 1)$.

---

### 3. Dynamic Expenditure (Adaptive TDEE) Solver

Over a rolling $D = 14\text{-day}$ (and $21\text{-day}$ stabilization) lookback window:

1. **Valid Intake Filtering:** Only days with logged energy intake $I_d \ge 0.40 \times C_{\text{target}}$ are included in the rolling intake mean $\bar{I}_{14}$. This prevents unlogged days or accidental partial entries from artificially depressing TDEE.
2. **Trend Mass Change:** Compute smoothed tissue mass delta across the window:

$$\Delta W_{\text{trend}} = W_{\text{trend}}(t) - W_{\text{trend}}(t - 14)$$

3. **Raw Implied Expenditure:** Using the standard energy density constant of $7700\text{ kcal/kg}$ of body mass change:

$$\text{TDEE}_{\text{implied}} = \bar{I}_{14} - \frac{\Delta W_{\text{trend}} \times 7700}{14}$$

4. **Confidence-Weighted EMA Stabilization:** Let $c \in [0, 1]$ denote the logging completeness ratio across the window, giving update gain $\gamma = 0.15 \times c$. Implied TDEE is physiologically bounded to prevent extreme outlier corruption:

$$\text{TDEE}(t) = (1 - \gamma) \cdot \text{TDEE}(t - 1) + \gamma \cdot \operatorname{Clamp}\!\left(\text{TDEE}_{\text{implied}},\; 1.05 \times \text{BMR},\; 2.60 \times \text{BMR}\right)$$

5. **Confidence Score (`0–100%`):** Derived jointly from the fraction of valid logged nutrition days and weigh-in frequency over the trailing 14-day window, visibly displayed on the Expenditure card and Weekly Check-In wizard.

---

### 4. Smart Calorie & Collaborative Macro Allocator

Given goal weekly weight-change rate $r\%$ of current trend weight ($r < 0$ for fat loss, $r = 0$ for maintenance, $r > 0$ for lean gain):

- **Daily Caloric Delta & Safety-Floored Target:**

$$\Delta \text{Kcal}_{\text{daily}} = \frac{W_{\text{trend}} \times (r / 100) \times 7700}{7}$$

$$C_{\text{target}} = \max\!\left(\text{SafetyFloor},\; \operatorname{Round}\!\left(\text{TDEE}(t) + \Delta \text{Kcal}_{\text{daily}}\right)\right)$$

where default $\text{SafetyFloor} = 1500\text{ kcal}$ (male) or $1200\text{ kcal}$ (female), user-overridable in Strategy settings.

- **Protein Target ($4\text{ kcal/g}$):**

$$P_{\text{g}} = \operatorname{Round}\!\left(W_{\text{trend}} \times \text{proteinPerKg}\right)$$

- **Essential Fat Floor ($9\text{ kcal/g}$) & Carb/Fat Preset Splits ($4\text{ kcal/g}$ carbs):**
  All presets enforce a physiological essential fat floor of $F_{\min} = \operatorname{Round}(0.5 \times W_{\text{trend}})$ grams:

| Macro Preset | Protein | Remaining Calorie Split (Fat / Carbs) |
| :--- | :--- | :--- |
| **Balanced** | User `proteinPerKg` (default `2.0 g/kg`) | `35%` Fat / `65%` Carbs |
| **High Protein** | `2.4 g/kg` | `30%` Fat / `70%` Carbs |
| **Low Carb** | User `proteinPerKg` | `55%` Fat / `45%` Carbs |
| **Keto** | User `proteinPerKg` | Carbs capped at `30 g`, remaining energy to Fat |

- **Collaborative 7-Day Shifting Invariant:**
  Each day $d \in \{1, \dots, 7\}$ carries a multiplier $m_d$ constrained so the weekly total energy remains exact:

$$\sum_{d=1}^{7} m_d = 7.0 \implies \sum_{d=1}^{7} \left(C_{\text{target}} \times m_d\right) = 7 \cdot C_{\text{target}}$$

---

### 5. US Navy Body Fat % & Wellness Equations

- **US Navy Body Fat % (all circumferences and height in centimeters):**
  - **Male:**

$$\text{BF\%}_{\text{male}} = \frac{495}{1.0324 - 0.19077 \log_{10}(\text{waist} - \text{neck}) + 0.15456 \log_{10}(\text{height})} - 450$$

  - **Female:**

$$\text{BF\%}_{\text{female}} = \frac{495}{1.29579 - 0.35004 \log_{10}(\text{waist} + \text{hips} - \text{neck}) + 0.22100 \log_{10}(\text{height})} - 450$$

- **Dynamic Daily Hydration Target:**

$$\text{WaterGoal}_{\text{ml}} = 35 \times \text{Weight}_{\text{kg}} + \frac{\text{Steps}}{1000} \times 50$$

- **Estimated Step Energy Expenditure:**

$$\text{StepBurn}_{\text{kcal}} = \text{Steps} \times \text{Weight}_{\text{kg}} \times 0.00057$$

---

## Privacy Manifesto

Your body weight, nutrition logs, measurements, and physique photos are deeply personal biometric records. **NutroFactor is built on an uncompromising local-first privacy contract:**

- **100% On-Device SQLite Storage:** Every table — profiles, meals, weights, TDEE history, steps, water, fasting logs, measurements, and daily habits — is stored strictly locally on your device via **Drift (SQLite)**.
- **Zero Accounts & Zero Paywalls:** No email sign-ups, no passwords, no subscriptions, no locked "Pro" tiers, and no server-side profile ever created.
- **Zero Cloud Telemetry:** No Firebase Analytics, no Crashlytics, no ad networks, no behavioral trackers, and zero silent background uploads.
- **Transparent Opt-In Network Access:** Network requests are made *only* when you explicitly scan a barcode or query OpenFoodFacts v2 for packaged food nutrition facts — and every result is cached locally so future logs require zero network access.
- **App-Private PIN-Protected Photo Vault:** Progress photos are written exclusively to app-private storage (`vault/`) and protected by a locally SHA-256 hashed 4-digit PIN inside Android Keystore / `flutter_secure_storage`. Photos never leave your phone.
- **Complete Data Sovereignty (JSON & CSV):** Export your entire SQLite database as a portable **JSON** archive for device migration or backup, import backups cleanly at any time, or export **CSV** spreadsheets for your own offline analysis.

### Android Permissions Transparency

| Permission | Purpose |
| :--- | :--- |
| `INTERNET` & `ACCESS_NETWORK_STATE` | Opt-in OpenFoodFacts v2 barcode & food keyword search |
| `CAMERA` | Live barcode scanning & local Progress Photo Vault capture |
| `ACTIVITY_RECOGNITION` | Hardware step counter sensor stream (`pedometer`) |
| `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` | Exact local wake-window hydration reminders & weekly check-in notifications (restored automatically after reboot) |

---

## Local Build & Verification

### Prerequisites
- Flutter SDK (`stable`, `3.24+`, Dart `>=3.5.0 <4.0.0`)
- Java 17 (Eclipse Temurin)
- Android SDK (`compileSdk 35`, `minSdk 24`)

### Build & Test Commands

```bash
# 1. Clone the repository
git clone https://github.com/taezeem14/NutroFactor.git
cd NutroFactor

# 2. Fetch Flutter & Dart dependencies
flutter pub get

# 3. Generate monochromatic brand assets, adaptive launcher icons & native splash
dart run tool/generate_brand_assets.dart
dart run flutter_launcher_icons
dart run flutter_native_splash:create

# 4. Generate Drift SQLite & Riverpod code
dart run build_runner build --delete-conflicting-outputs

# 5. Verify zero static analysis errors
flutter analyze --no-fatal-infos

# 6. Execute unit & widget test suites
flutter test

# 7. Compile Release APKs (Universal + Split-per-ABI)
flutter build apk --release
flutter build apk --release --split-per-abi
```

Compiled APKs are written to `build/app/outputs/flutter-apk/`.

---

## Contributing & License

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for the feature-first architecture guide, Riverpod + Drift conventions, obsidian monochromatic design tokens, 100% Font Awesome iconography law, and pull request checklist.

NutroFactor is released under the **[MIT License](LICENSE)** — Copyright (c) 2026 NutroFactor Contributors.
