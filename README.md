# Credit Samadhaan – Loan EMI Calculator

A Flutter loan EMI calculator converted from the Figma Make design. It calculates monthly EMI, total interest and total repayment, and shows a principal-vs-interest donut chart and a month-by-month amortization schedule. It runs on Android, iOS, tablets, desktop and web.

## Features

- Loan amount, annual interest rate and tenure inputs (tenure in years or months)
- Sliders kept in sync with the text fields, plus quick presets (Home, Personal, Car, Custom)
- Validation on blur and on calculate, with messages that match the design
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
- **Errors**: validation failures become per-field messages in `EmiState.fieldErrors`. Values too large to represent throw `LoanCalculationException`, and the BLoC turns that into `calculationError`.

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
│   └── theme/                    # colours, theme, card decoration
└── features/emi_calculator/
    ├── data/                     # LoanPresetRepository
    ├── domain/                   # calculator, validator, schedule, models
    └── presentation/
        ├── bloc/                 # EmiBloc, EmiState, EmiEvent
        ├── emi_calculator_screen.dart
        ├── info_panel.dart       # header/footer panel copy
        └── widgets/              # one widget per file
test/
├── core/formatting/              # formatting and parsing
└── features/emi_calculator/
    ├── domain/                   # calculator, validator, schedule
    └── presentation/
        ├── bloc/                 # BLoC tests (bloc_test)
        └── widgets/              # input formatter and responsive widget tests
```

## Responsive layout

| Layout  | Width     | Behaviour                                         |
|---------|-----------|---------------------------------------------------|
| compact | < 720 px  | Single column, 16 px side padding                 |
| medium  | 720–1023 px | Form and summary side by side once calculated, 24 px padding |
| expanded| ≥ 1024 px | Same as medium, 32 px padding, content capped at 912 px |

The form is capped at 512 px before a result exists, as in the design.

## Dependencies

| Package        | Purpose                                 |
|----------------|-----------------------------------------|
| flutter_bloc   | BLoC state management                   |
| equatable      | Value equality for states and models    |
| google_fonts   | Inter typeface from the design          |
| material_ui    | Material library used by this project   |
| bloc_test (dev)| BLoC unit tests                         |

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

- **Figma preview tooling was not carried over.** The source included a viewport switcher, an error-state page and a component sheet. These are design review aids, not calculator features, so they are not in the app. The header and footer links that opened them are removed.
- **Tenure label** reads "years" or "months" to match the unit toggle. The design's combined label was dropped.
- **No loading state.** The calculation is synchronous and finishes within the frame, so a spinner would only flash.
