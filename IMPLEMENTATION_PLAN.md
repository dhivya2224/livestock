# Livestock Health Log - Implementation Plan

## 1. Objective

Build `livestock_health_log`, an offline-first Flutter application for farmers
and livestock caretakers to record animal health details, symptoms, treatments,
vaccinations, vet visits, and follow-up schedules.

The result should open as a complete mobile app where users can register
animal groups or individual animals, maintain health records, see upcoming
tasks, filter history, and review treatment summaries without internet access.
No account or cloud service is required. Data remains on the device.

## 2. Scope and features

- Register animals or animal groups with ID, name, species, breed, sex,
  birth date or age, source, and notes.
- Record health observations with date, symptoms, severity, temperature,
  weight, diagnosis, veterinarian, and attachments/status notes.
- Track vaccinations, medication/treatment courses, dosage, schedule,
  administration status, and follow-up dates.
- Record vet visits, recommendations, diagnosis, cost, and next-visit date.
- Schedule and complete reminders for vaccination, medication, deworming,
  vet visits, and follow-up checks.
- Search and filter records by animal, record type, severity, date range,
  and completion status.
- View an animal health timeline and dashboard summaries.
- Use confirmation dialogs before deleting animals or records.
- Preserve local data across app restarts and work in airplane mode.

Out of scope for the first release: accounts, telemedicine, cloud backup,
diagnostic claims, regulated veterinary prescriptions, inventory billing,
and automatic sharing with authorities or veterinarians.

## 3. Screens and navigation

Use a five-destination Material 3 `NavigationBar` on phones and a
`NavigationRail` on wider layouts.

| Destination | Purpose |
|---|---|
| Dashboard | Health alerts, overdue tasks, recent observations, and quick actions. |
| Animals | Search, add, view, edit, and manage animals or groups. |
| Add Record | Create observations, treatments, vaccinations, or vet visits. |
| Health History | Timeline with search, filters, sorting, edit, and delete actions. |
| Reports | Trends, visit summaries, vaccination coverage, and follow-up status. |

Supporting routes:

- Add/Edit Animal
- Animal Details and Health Timeline
- Record Details
- Add/Edit Health Observation
- Add/Edit Treatment
- Add/Edit Vaccination
- Add/Edit Vet Visit
- Reminders and Follow-ups

Use named, restorable routes and pass record IDs rather than mutable models.
Dashboard shortcuts open Add Record or Health History. Destructive actions
require confirmation. Successful saves refresh the dashboard, timeline,
reminders, and reports.

## 4. Flutter architecture

Use a feature-oriented presentation/domain/data structure:

- **Presentation:** screens, form state, reusable widgets, and providers.
- **Domain:** immutable entities, validation rules, health summaries,
  date calculations, severity ordering, and unit conversions.
- **Data:** Drift repositories for reads/writes and model/row mapping.
- **Navigation:** GoRouter with shell navigation and named routes.
- **State:** Riverpod providers for repositories and reactive derived lists.
- **Database:** typed SQLite tables, foreign keys, transactions, migrations,
  indexes, and tested reopen behavior.

Calculation and validation logic remains outside widgets so it can be unit
tested. Storage failures are surfaced in the UI; they are not silently
converted to empty or demo data. Seed data is not used in production.

## 5. Data models

### Animal

- `id`: stable UUID
- `name`: required display name or group name
- `species`: required species
- `breed`: optional text
- `sex`: optional category
- `birthDate`: optional date
- `ageMonths`: optional derived or entered value
- `tagNumber`: optional unique identifier
- `notes`: optional text
- `createdAt`, `updatedAt`: timestamps

### HealthRecord

- `id`: stable UUID
- `animalId`: required animal foreign key
- `recordType`: observation, treatment, vaccination, or vet visit
- `recordedAt`: local date and time
- `title`: required summary
- `notes`: optional text
- `severity`: low, moderate, high, or critical
- `temperatureC`: optional finite value
- `weightKg`: optional finite value
- `status`: open, monitoring, resolved, or scheduled
- `nextActionAt`: optional follow-up date
- `createdAt`, `updatedAt`: timestamps

### Symptom

- `id`: stable UUID
- `healthRecordId`: health record foreign key
- `name`: required symptom name
- `observedAt`: timestamp

### Treatment

- `id`: stable UUID
- `healthRecordId`: health record foreign key
- `medicineName`: required text
- `dosage`: required text
- `route`: oral, injection, topical, or other
- `startDate`, `endDate`: dates
- `completed`: boolean
- `instructions`: optional text

### Vaccination

- `id`: stable UUID
- `healthRecordId`: health record foreign key
- `vaccineName`: required text
- `doseNumber`: optional integer
- `administeredAt`: timestamp
- `nextDueAt`: optional follow-up date
- `batchNumber`: optional text

### VetVisit

- `id`: stable UUID
- `healthRecordId`: health record foreign key
- `veterinarianName`: optional text
- `visitAt`: timestamp
- `diagnosis`: optional text
- `recommendations`: optional text
- `cost`: optional non-negative decimal
- `nextVisitAt`: optional date

### Reminder

- `id`: stable UUID
- `animalId`: required animal foreign key
- `healthRecordId`: optional source-record foreign key
- `title`: required text
- `type`: vaccination, medication, deworming, vet visit, or follow-up
- `dueAt`: local date and time
- `completedAt`: optional timestamp
- `notes`: optional text

Use restrict delete behavior for animal records that contain health history.
Require reassignment or explicit removal of dependent records before deleting
the animal. Historical records remain linked to their original entities.

## 6. Offline storage

Use Drift over SQLite as the local source of truth. The implementation should:

- Define a schema version and a migration path.
- Enable foreign-key enforcement and explicit indexes.
- Use transactions for multi-table record creation and edits.
- Store timestamps consistently in local or normalized form and display in
  the device timezone.
- Provide Android and supported Web SQLite backends.
- Handle database-open, read, write, and migration errors visibly.
- Retain data after app restart and avoid network dependencies.

Expected direct packages:

- `flutter_riverpod`
- `drift` and `drift_flutter`
- `drift_dev` and `build_runner`
- `go_router`
- `uuid`
- `intl`
- `fl_chart`

Package versions will be resolved after the app scaffold is created. Prefer
Flutter and Material APIs over extra packages when they provide equivalent
behavior.

## 7. UI theme

- Material 3 with light and dark coordinated themes.
- System theme mode initially, with optional in-app theme selection if needed.
- Calm livestock palette: deep green primary, cream surfaces, muted earth
  accents, amber warnings, and clear red critical states.
- Readable type scale, 48-pixel control targets, clear labels, and generous
  spacing for outdoor use.
- Reusable cards, buttons, text fields, chips, dialogs, empty states, loading
  states, severity badges, and timeline items.
- Responsive layouts for phones, tablets, and Web.
- Accessible chart text summaries alongside visual charts.
- Avoid health-critical red only; combine color with text and icons.

## 8. Folder structure

```text
lib/
  main.dart
  app.dart
  core/
    navigation/
      app_router.dart
      app_shell.dart
    providers/
      app_providers.dart
    errors/
  database/
    app_database.dart
    tables/
    migrations/
  models/
    animal.dart
    health_record.dart
    symptom.dart
    treatment.dart
    vaccination.dart
    vet_visit.dart
    reminder.dart
  repositories/
    animal_repository.dart
    health_record_repository.dart
    treatment_repository.dart
    vaccination_repository.dart
    vet_visit_repository.dart
    reminder_repository.dart
  features/
    dashboard/
      screens/
      widgets/
      providers/
    animals/
      screens/
      widgets/
      providers/
    add_record/
      screens/
      widgets/
      providers/
    health_history/
      screens/
      widgets/
      providers/
    reminders/
      screens/
      widgets/
      providers/
    reports/
      screens/
      widgets/
      providers/
  theme/
    app_theme.dart
    app_colors.dart
    app_spacing.dart
    app_typography.dart
  utils/
    input_validators.dart
    date_formatters.dart
    health_units.dart
  widgets/
    app_button.dart
    app_card.dart
    app_text_field.dart
    confirm_delete_dialog.dart
    empty_state.dart
    loading_state.dart
    severity_badge.dart
    timeline_item.dart
```

Generated Drift code remains adjacent to its database source and is not
hand-edited.

## 9. Development milestones

| Milestone | Delivery | Verification | Screenshot |
|---|---|---|---|
| M1 - Scaffold and theme | Android/Web scaffold, package ID, app shell, five navigation destinations, light/dark theme, reusable widgets. | `flutter analyze`, `flutter test`, Android debug build. | `01-dashboard-shell.png` |
| M2 - Animals and health data | Drift schema/repositories, animal CRUD, observation CRUD, validation, and guarded deletion. | Schema, migration, model, repository, validation tests. | `02-animals.png` |
| M3 - Treatments and vaccinations | Treatment courses, vaccination records, dosages, status, and follow-up dates. | Form, persistence, date, and conversion tests. | `03-vaccinations.png` |
| M4 - Vet visits and reminders | Vet visits, reminders, due/overdue calculations, completion, and notification-safe scheduling model. | Reminder/date-boundary and repository tests. | `04-reminders.png` |
| M5 - History and reports | Search/filter/sort timeline, dashboard alerts, summaries, charts, and accessible report text. | Filter, aggregate, severity, and date-boundary tests. | `05-reports.png` |
| M6 - Finalization and release | Responsive polish, error/empty states, documentation, integration checks, APK and AAB output. | Full analyze/test, Web and Android release verification. | `06-dashboard-final.png` |

Milestones are commit-ready increments. If a milestone is too large, split it
into multiple meaningful commits rather than creating empty commits.

## 10. Testing strategy

- **Unit tests:** required text, positive measurements, date ranges,
  severity ordering, due/overdue calculations, and unit conversions.
- **Database tests:** CRUD, reopen persistence, foreign keys, migrations,
  transactions, indexes, and restrict-delete behavior.
- **Repository tests:** filtering, sorting, timeline composition, reminder
  calculations, and report aggregates.
- **Widget tests:** navigation, forms, validation, save feedback, empty states,
  delete confirmation, timeline rendering, and dashboard updates.
- **Integration checks:** add animals, observations, treatments, vaccinations,
  vet visits, and reminders; complete a follow-up; restart; and verify local
  persistence.
- Run `flutter analyze` and `flutter test` after each milestone and paste real
  command output. No success or test result is fabricated.

## 11. Screenshots

Use Chrome for one real screenshot for each milestone:

- Run `flutter run -d chrome --web-port=8080`.
- Keep Chrome focused and maximized.
- Capture the whole primary screen with a Windows PowerShell screen capture.
- Save exact milestone files under `assets/screenshots/`.
- Name files `01-dashboard-shell.png` through `06-dashboard-final.png`.
- Reference the screenshot in the corresponding changelog entry.
- If capture fails, report `screenshot not captured`; never reuse or fabricate
  an image.

## 12. APK and release generation

- Scaffold Android and Web with app name `livestock_health_log`.
- Use package ID `com.livestock.healthlog` unless Android configuration
  requires a correction.
- Start at version `1.0.0+1`.
- Run `flutter build apk --release`.
- Copy the APK to `apk/livestock_health_log-1.0.0.apk`.
- Run `flutter build appbundle --release`.
- Copy the AAB to `apk/livestock_health_log-1.0.0.aab`.
- Never overwrite an existing artifact without approval.
- Do not commit `.apk` or `.aab` files unless explicitly approved.
- Report APK/AAB paths and sizes.
- Keep release builds labeled as debug-signed until a production keystore is
  configured through an approved secure process.
- Never commit secrets or `android/local.properties`.

## 13. Commit and push workflow

Before any change, modify only the files directly required by the approved
checkpoint. Before every commit:

1. List changed files.
2. Propose a commit message.
3. Wait for approval.
4. Stage only user-approved files.
5. Commit the primary change.
6. Prepend the progression entry to `CHANGELOG.md`.
7. Commit the changelog separately as
   `docs(changelog): record progression for <hash>`.
8. Push both commits to `origin` only after approval.

No push or commit is permitted without the user's response.

## 14. Keylogger and template configuration

- Preserve `setup/.agents/skills/commit-progression-changelog-builder/SKILL.md`.
- Preserve `setup/AGENTS.md`, `setup/COMMIT_COMMAND.md`, and `opencode.json`.
- Keep the commit workflow in `setup/`; do not duplicate it at repository root.
- On Windows, check `setup/keylogger/Windows/check.ps1` during finalization.
- Report `NOT BUILT`, `NOT RUNNING`, or `RUNNING + LOGGING` honestly.
- Do not start or modify the keylogger without a separate approved step.
- Keep keylogger binaries and session logs out of app commits.

## 15. Risks and open questions

- **Android SDK:** verify Android SDK and `adb` before Android build milestones.
- **C++ workload:** Visual Studio C++ is required only for the optional Windows
  keylogger build, not for Flutter Web or Android Java/Kotlin app code.
- **Web SQLite:** confirm the Drift Web/WASM backend and required browser assets
  against the installed package versions.
- **Existing source:** [Source-Code/](/C:/Users/acer/Desktop/livestock mobileapp/Common-Template/Source-Code)
  currently contains a Livestock Feed Log implementation. This plan does not
  authorize overwriting or removing it; the approved implementation phase must
  decide whether to replace, rename, or separately transform the existing app.
- **Medical scope:** the app records observations and logistics only. It must
  not present itself as a diagnosis or substitute for veterinary judgment.
- **Measurements:** temperature and weight units need consistent storage and
  display conversion rules.
- **Notification support:** device notifications require platform permissions
  and native integration and may move to a later milestone if package/toolchain
  support is unavailable.
- **Production signing:** no production keystore is assumed or requested.
