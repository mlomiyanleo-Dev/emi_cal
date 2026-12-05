# Loan EMI Calculator

A cross-platform Loan EMI Calculator built with Flutter. It calculates the monthly EMI, total interest and total repayment for a loan, and presents the result as a principal-versus-interest breakdown and a month-by-month amortization schedule.

The application is built with BLoC state management, an MVVM-style presentation layer and clean architecture. It runs on Android, iOS, tablets, desktop browsers and the web, and is covered by unit and widget tests.

## Features

- Loan amount, annual interest rate and tenure inputs (tenure in years or months)
- Sliders kept in sync with the text fields, plus quick presets (Home, Personal, Car, Custom)
- Validation on blur and on calculate, with a clear message for each invalid field
- English and Hindi (हिन्दी), switchable from the header; the choice is saved and restored on the next visit
- EMI, total interest and total payment; zero-interest loans handled explicitly
- Animated principal vs interest donut chart
- Amortization table (first 360 months), plus How EMI Works, Credit Assistance and Consult an Expert panels
- Responsive layout: single column on phones, side-by-side form and summary from 720 px up

## Architecture

The app follows clean architecture with a BLoC presentation layer:

```
Widgets (stateless)  ──events──▶  EmiBloc (ViewModel)  ──▶  Domain (pure Dart)
        ▲                              │                       ├─ EmiCalculator
        └────────── EmiState ──────────┘                       ├─ LoanInputValidator
                                                               └─ amortization schedule
                                           │
                                           ▼
                                   LoanPresetRepository (data)
```

- **Domain** (`features/emi_calculator/domain`) has no Flutter imports. It holds the EMI formula, input parsing and validation, and the amortization schedule, so it is covered by plain unit tests.
- **Presentation state** (`presentation/bloc`) is the BLoC. It takes raw form text and events, runs validation and calculation, and emits `EmiState`. It plays the MVVM ViewModel role. Widgets never compute values.
- **Widgets** are stateless, except `LoanInputField`. That one owns a `TextEditingController` so presets, slider and reset can update the text. No `setState` is used anywhere.
- **Dependency injection** is by constructor. `EmiBloc` takes an `EmiCalculator`, a `LoanInputValidator` and a `LoanPresetRepository`, all with defaults, so tests can substitute them.
- **Errors**: the domain reports failures as codes, not text. Validation returns a `LoanInputError` per field, stored in `EmiState.fieldErrors`. Values too large to represent throw `LoanCalculationException`, which the BLoC turns into a `CalculationFailure`. The presentation layer maps both codes to localized messages.
- **Localization**: `LocaleCubit` holds the active language and persists it. `AppStringsDelegate` provides `AppStrings` through Flutter's `Localizations`, so changing the language rebuilds every screen without a restart. Calculations never depend on the language.

### Calculation

EMI = P · r · (1 + r)ⁿ / ((1 + r)ⁿ − 1), where r = annual rate / 1200 and n = tenure in months. At 0% interest, EMI = P / n and total payment equals the principal exactly.

## Folder structure

```
lib/
├── main.dart                     # entry point
├── app.dart                      # MaterialApp and theme
├── core/
│   ├── formatting/               # number parsing, Indian digit grouping
│   ├── layout/screen_layout.dart # width breakpoints
│   ├── localization/             # locales, translation catalog, delegate, language cubit
│   └── theme/                    # colours, theme, card decoration
└── features/emi_calculator/
    ├── data/                     # LoanPresetRepository
    ├── domain/                   # calculator, validator, schedule, models, error codes
    └── presentation/
        ├── bloc/                 # EmiBloc, EmiState, EmiEvent
        ├── emi_calculator_screen.dart
        ├── error_messages.dart   # error code → localized text
        ├── info_panel.dart       # panel title and body keys
        └── widgets/              # one widget per file
assets/
└── translations/
    ├── en.json                   # English strings (default, fallback for Hindi)
    └── hi.json                   # Hindi strings; same keys as en.json
test/
├── core/formatting/              # formatting and parsing
├── core/localization/            # translation files, AppStrings, LocaleCubit
├── support/                      # shared test app and fake preference store
└── features/emi_calculator/
    ├── domain/                   # calculator, validator, schedule
    └── presentation/
        ├── bloc/                 # BLoC tests (bloc_test)
        └── widgets/              # input formatter and responsive widget tests
```

## Input limits

Inputs are validated before calculation. Values above these limits are rejected with a field message, so every displayed amount stays within the range that can be calculated and formatted exactly:

| Field | Limit |
|---|---|
| Loan amount | ₹10,00,00,00,00,000 (one lakh crore) |
| Annual interest rate | 100% |
| Loan tenure | 50 years (600 months) |

## Languages

All user-facing text comes from `assets/translations/en.json` and `hi.json`. Keys are nested in the JSON (for example `validation.amount_required`) and flattened when loaded. Widgets never contain UI copy.

- **Default:** English. A returning visitor gets the language they last chose.
- **Fallback:** a key missing from `hi.json` shows the English text. A key missing from both shows the key itself, and a test checks that both files have identical keys and placeholders.
- **Numbers:** amounts keep Indian digit grouping (₹12,45,501) and Western digits in both languages, so figures stay the same in each language.
- **Font:** Hindi uses Noto Sans Devanagari, loaded through `google_fonts`. Web browsers need network access to load it the first time.
- **Adding a language:** add a JSON file with the same keys, add the locale to `AppLocales`, and add its native name.

## Responsive layout

| Layout  | Width     | Behaviour                                         |
|---------|-----------|---------------------------------------------------|
| compact | < 720 px  | Single column, 16 px side padding                 |
| medium  | 720–1023 px | Form and summary side by side once calculated, 24 px padding |
| expanded| ≥ 1024 px | Same as medium, 32 px padding, content capped at 912 px |

Before a result exists, the form is capped at 512 px wide and centred.

## Dependencies

| Package        | Purpose                                 |
|----------------|-----------------------------------------|
| flutter_bloc   | BLoC state management                   |
| equatable      | Value equality for states and models    |
| google_fonts   | Inter (English) and Noto Sans Devanagari (Hindi) |
| material_ui    | Material library used by this project; also provides the localization delegates |
| shared_preferences | Saves the chosen language on device and in the browser |
| bloc_test (dev)| BLoC unit tests                         |

## Live demo

**https://emi-calculator-demo-lo.web.app**

The web build is hosted on Firebase Hosting. No sign-in is needed.

## Web deployment

The app is a Flutter web build served as a single-page app.

```bash
flutter build web --release        # output in build/web/
firebase deploy --only hosting     # uses firebase.json and .firebaserc
```

`firebase.json` publishes `build/web` and rewrites every path to `index.html`, so deep links and browser refresh work. The project ID is in `.firebaserc`. Firebase credentials are not stored in the repository.

## Running

Requirements: the Flutter SDK matching `environment.sdk` in `pubspec.yaml`.

```bash
flutter pub get
flutter run                   # mobile, desktop or web device
flutter run -d chrome         # web
```

## Quality checks

```bash
flutter analyze
flutter test
```

The test suite covers:

- EMI results against independently computed reference values, including zero interest, long tenures and overflow
- Validation rules, including whole-month tenure and negative and zero inputs
- Amortization schedule totals and the row cap
- BLoC transitions: calculate, blur, unit conversion, presets, reset, stale results and calculation errors
- Input formatting and caret position while typing
- Full calculate flow at 390×844, 768×1024 and 1440×900, checking for overflow at each size

## Design decisions

- **Development-only preview utilities are excluded.** Viewport switching, an error-state view and a component sheet are not part of the calculator and are not included in the application.
- **Tenure label** reads "years" or "months" to match the unit toggle, rather than a combined label.
- **No loading state.** The calculation is synchronous and completes within a single frame, so a loading indicator would not be visible.
