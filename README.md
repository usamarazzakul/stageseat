# StageSeat

A concert seat booking Flutter app built for the **ASR Tech Ltd Flutter Developer Intern** assessment (`Echoes of Dhaka Live` at `Bashundhara Arena`).

> **Status:** Initialized Flutter project and documentation scaffold. App implementation has not started yet — see [PRD.md](PRD.md) for the full requirements and build plan.

## Prerequisites

- **Flutter SDK:** `3.47.9` (channel `stable`, Dart `3.13.7`)
- **Data Asset (to be added):** Place `stageseat-venue.json` at `assets/stageseat-venue.json` and register it in `pubspec.yaml` before building the venue loader.

## Common Commands

Run all commands from the `stageseat/` project root:

```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run unit and widget tests
flutter test

# Run the app in debug mode
flutter run

# Run in profile mode (use on a physical device for 60 fps verification)
flutter run --profile

# Build release APK
flutter build apk --release
```

## Planned Folder Structure

```text
stageseat/
  assets/
    stageseat-venue.json       # Bundled local venue data (no backend)
  lib/
    main.dart                  # ProviderScope & app entrypoint
    app/                       # App theme, router, top-level MaterialApp
    core/                      # Constants, currency/date utils
    data/                      # JSON DTOs, isolate repository, demand simulator
    domain/                    # Pure Dart models, pricing, selection rules, seat finder
    presentation/              # Event, seat map (CustomPainter), checkout & ticket UI
  test/
    domain/                    # Pure Dart unit tests (pricing, selection, finder, simulator)
    presentation/              # Widget tests
  PRD.md                       # Product Requirements and Build Plan
  NOTES.md                     # Architecture, conflict recovery, signature moment & AI usage
  README.md                    # Setup, commands, and folder structure
```

## Documents

- [PRD.md](PRD.md) — Full product requirements, marking criteria, architecture, and build checklist.
- [NOTES.md](NOTES.md) — One-page technical notes (rendering, conflict handling, signature moment, AI usage).
