# CommunityLink — Project Context

Last updated: 2026-12-10

## 1. Purpose

Community kitchens often cook too much or too little because attendance is uncertain.
CommunityLink estimates meals needed from past attendance and current registrations, and
helps coordinators plan quantities and ingredients.

- Domain: Social Service (community kitchen)
- Target user (proposed MVP): Kitchen coordinator / admin on a single device
- Core outcome: Reliable meal quantity estimate + ingredient list per meal

## 2. Scope (MVP)

Features:
1. Dashboard for today's meal (registered count, estimate, quick actions)
2. Meal plans: date, meal type, menu name
3. Meal registrations / headcount entries
4. Quantity estimate from registrations + historical attendance + adjustable buffer
5. Ingredient list with per-serving quantities scaled to estimated servings
6. Attendance history and simple insights
7. Record actual attendance after a meal (feeds future estimates)
8. Settings (buffer %, defaults, about)
9. Local persistence, offline-first

Out of scope for MVP: accounts/login, cloud sync, multi-device collaboration,
notifications/push, payments, advanced analytics.

## 3. Decisions & Assumptions (approved 2026-12-10)

Approved defaults (A/A/A):
- A1. Coordinator-only usage on one device
- A2. Local storage only (SQLite), offline
- A3. No login/auth

If accounts/cloud/member self-service are requested later, scope and tasks must be revised
before that work starts.

## 4. Tech Stack

- Flutter stable 3.50.2 / Dart 3.14.2, Material 3
- State management: provider
- Storage: sqflite + path
- Utilities: intl, uuid
- Charts: optional, prefer simple built-in widgets (add fl_chart only if needed)

## 5. Architecture

Feature-first layers:
- `lib/core/` — theme, constants, shared widgets, utils
- `lib/data/` — database, models, repositories/DAOs
- `lib/features/<feature>/` — screens, widgets, providers, services

Estimation formula (transparent):
```
registered   = sum(registration.headcount)
historicalAvg = average(actualCount) for same meal type over recent records
suggested    = ceil(max(registered, historicalAvg * attendanceRate) * (1 + bufferPct/100))
```
Fallbacks: if no history, use registered count; display the breakdown on the estimate screen.

## 6. Proposed Structure

```
application-01/
  setup/                       # existing template + commit skill (reuse, do not modify unnecessarily)
  SRC/communitylink/           # Flutter app (to be created after approval)
  project_context.md           # this file
  README.md                    # app-level documentation (added at delivery)
```

## 7. Environment

- OS: Windows 11 Home Single Language (10.0.26200), AMD64, non-admin user
- Git: 2.56.1 (available)
- Flutter/Dart: not installed initially
- JDK: not installed initially
- Android SDK: not installed initially
- Toolchain root chosen: `C:\Users\keerthi\dev`
  - Flutter: `C:\Users\keerthi\dev\flutter`
  - JDK 17: `C:\Users\keerthi\dev\jdk17`
  - Android SDK: `C:\Users\keerthi\dev\android-sdk`
- Setup log: `C:\Users\keerthi\dev\setup.log`

## 8. Task Status

Legend: `[ ]` todo, `[~]` in progress, `[x]` done, `[!]` blocked

- [x] T01 Scope/defaults approved by user (A/A/A) on 2026-12-10
- [x] T02 Flutter 3.50.2, JDK 17, Android SDK 36 installed; `flutter doctor` Android toolchain OK
- [x] T03 Flutter project created at `SRC/communitylink`
- [x] T04 App label/config set (CommunityLink), Android SDK 36 toolchain
- [x] T05 Dependencies added (provider, sqflite, path, intl, uuid, sqflite_common_ffi_web for preview)
- [x] T06 Folder structure, entry, provider and navigation shell
- [x] T07 Material 3 light/dark theme, shared widgets
- [x] T08 Models: MealPlan, Registration, Ingredient, AttendanceSample
- [x] T09 SQLite schema, DAOs, settings, seed and clear
- [x] T10 Sample demo data implemented
- [x] T11 Meal plans list/form/detail/delete
- [x] T12 Registrations add/edit/delete with totals
- [x] T13 Dashboard with today/upcoming and quick add
- [x] T14 Estimation service with history + buffer
- [x] T15 Estimate card with transparent breakdown
- [x] T16 Ingredient list scaled to suggested servings
- [x] T17 Ingredient add/edit forms and validation
- [x] T18 History and insights screen
- [x] T19 Actual attendance recording
- [x] T20 Buffer setting persistence
- [x] T21 Navigation, empty/loading/error states
- [x] T22 Input validation and edge cases
- [x] T23 Tests pass (13/13: 9 estimation unit + 4 UI smoke) and `flutter analyze` clean
- [~] T24 Web preview checked in Chrome at localhost:8080 (sample data, detail screen, no console errors); device performance pass pending
- [x] T25 Release APK built and verified: `build/app/outputs/flutter-apk/app-release.apk` (53.63 MB, v1.0.0, minSdk 24 / target 36); desktop copy at `C:\Users\keerthi\Desktop\CommunityLink-release.apk`
- [ ] T26 Release AAB build + verify
- [~] T27 README written incl. web preview; final project context update pending artifacts
- [ ] T28 Git delivery via commit-progression skill (only after explicit authorization)

## 9. Delivery Notes

- Reuse `.agents/skills/commit-progression-changelog-builder/SKILL.md` for changelog/commit flow.
- Do not run or compile the `setup/keylogger` component; it is unrelated to this app.
- No commits or pushes without explicit user authorization.
