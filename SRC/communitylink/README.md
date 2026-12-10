# CommunityLink

CommunityLink helps community kitchens estimate how many meals to cook. It
combines current meal registrations with past attendance and a configurable
safety buffer, then scales the ingredient list to the suggested quantity.

The app is offline-first: all data is stored locally with SQLite. There is no
account, login, analytics, or network dependency.

## Features

- Dashboard with today's meals, registrations, and suggested quantities
- Meal plans by date and meal type (breakfast, lunch, dinner)
- Registrations with group name, headcount, and notes
- Transparent quantity estimate with a calculation breakdown
- Ingredient list with per-meal quantities scaled to the estimate
- Post-meal actual attendance recording
- History and insights (meals served, average attendance, turnout)
- Adjustable safety buffer (0–50%)
- Sample data for a quick demo, plus clear-all-data

## Tech stack

- Flutter 3.50 / Dart 3.14
- Material UI (`material_ui` package), Material 3
- `provider` for app state
- `sqflite` + `path` for local storage
- `intl` for date formatting
- `uuid` for stable local IDs

## Project structure

```
lib/
  app.dart                 App and providers
  main.dart                Entry point
  core/                    Theme, dates, shared widgets
  data/
    app_database.dart      SQLite schema and connection
    meal_repository.dart   Queries and writes
    models/models.dart     Meal plans, registrations, ingredients
  features/
    dashboard/             Home screen
    plans/                 List, form, detail, estimate card
    registrations/         Add/edit registration sheet
    ingredients/           Add/edit ingredient sheet
    history/               Completed meals and insights
    settings/              Buffer, sample data, about
    shell/                 Bottom navigation shell
  state/app_state.dart     Loads plans/settings/history and mutations
test/
  estimate_service_test.dart
```

## Estimation

1. Sum the registered headcounts for the meal.
2. Average actual attendance for the same meal type over the last 8 completed
   meals (before the meal's date).
3. Baseline = the larger of registrations and the historical average.
4. Suggested meals = `ceil(baseline × (100 + buffer) / 100)`.

The calculation breakdown is visible on each meal's detail screen.

## Run

On an Android device or emulator:

```powershell
flutter pub get
flutter run
```

### Preview in Chrome (development only)

The web preview runs the same UI with SQLite compiled to WebAssembly
(`sqflite_common_ffi_web`), persisting data in the browser's IndexedDB:

```powershell
flutter run -d web-server --web-port=8080
# then open http://127.0.0.1:8080
```

If `web/sqflite_sw.js` or `web/sqlite3.wasm` are missing, regenerate them once:

```powershell
dart run sqflite_common_ffi_web:setup
```

## Test and analyze

```powershell
flutter test
flutter analyze
```

## Build

```powershell
flutter build apk --release
flutter build appbundle --release
```

Artifacts:

- `build/app/outputs/flutter-apk/app-release.apk`
- `build/app/outputs/bundle/release/app-release.aab`

The generated Android project currently uses the debug signing configuration for
release builds. Configure a production keystore before publishing to a store.
