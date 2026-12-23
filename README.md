<div align="center">

<img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="96" height="96" alt="StageSeat App Icon" />

# StageSeat

**Offline-first concert seat booking for 2,880 real-arena seats — built with Flutter, Riverpod 3.x, and a two-layer `CustomPainter`.**

![Flutter](https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13.7-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-3.x-2B6CB0)
![Tests](https://img.shields.io/badge/Tests-24%2F24%20passing-38D996)
![Analyzer](https://img.shields.io/badge/Analyzer-0%20issues-38D996)
![Offline](https://img.shields.io/badge/Data-100%25%20local-FF3D8B)

<br />

<img src="assets/images/hero_arena.jpg" width="320" alt="StageSeat Arena After Dark Hero" />

</div>

---

## Overview

**StageSeat** is a dark-themed concert ticketing app (`Echoes of Dhaka Live` at `Bashundhara Arena` — fictional assessment data) designed around speed, clarity under live seat demand, and intentional visual craft (**Arena After Dark**).

Everything runs **100% locally** with zero backend, zero network calls, zero runtime font fetches, and zero logins.

## Key Features

| Feature | Implementation |
| --- | --- |
| **2,880-seat interactive arena map** | Two-layer `CustomPainter` (`drawRawPoints` batching, zero per-frame allocations) wrapped in separate `RepaintBoundary` layers inside `InteractiveViewer`. |
| **Instant O(1) hit testing** | Single shared `CanvasTransform` (`toCanvas` / `toLogical` exact inverses) paired with a `20 × 20` logical-unit spatial hash grid. |
| **Live demand & conflict recovery** | Injectable `DemandSimulator` (`Random` + `Clock`) marks seats sold every 2–4 s via an O(1) swap-remove pool. Lost selections trigger a grouped `liveRegion` banner with one-tap **Find similar** recovery. |
| **Best seats together** | Pure-Dart row-adjacency sliding window finder (`seat_finder.dart`) that never crosses aisles, previews blocks with ghost rings, and animates the camera there. |
| **Atomic booking & demo payment flow** | `Checkout` → `Confirm booking` → `Select payment` (`bKash`, `Nagad`, `Rocket`, `Card`) → 2-step demo gateway (`Account → 4-digit demo PIN`) → all-or-nothing `confirmBookingAtomic()`. |
| **Saved receipts & PNG export** | Local JSON receipt archive (`My tickets` via `path_provider`) plus `3×` PNG ticket download to Android `Pictures/StageSeat/` via a permission-free `MediaStore` channel. |
| **Adaptive phone & tablet layout** | Material 3 `WindowSizeClass`: compact dock + open typographic tier legend on phones; side-by-side map (`flex: 3`) + summary (`flex: 2`) at `>= 840 dp`. |
| **Arena After Dark design system** | Two-tier `ThemeExtension` tokens, hand-authored `ColorScheme.dark`, bundled `Space Grotesk` & `Inter` (OFL), feathered volumetric spotlights, and interactive 3D tilt pass cards. |
| **Accessibility built in** | WCAG 2.2 AA contrast verified via unit test, monotonic luminance-stepped tiers, `ExcludeSemantics` + sibling `Semantics`, and an accessible list-based seat picker sheet. |

## Architecture

```mermaid
flowchart TD
  UI["Presentation Layer\n(Event · SeatMap · Checkout · Payment · Ticket · MyTickets)"]
  STATE["Riverpod 3.x State\n(Notifier / AsyncNotifier / derived Providers)"]
  DOMAIN["Pure Dart Domain Layer\n(Venue · Pricing · SelectionRules · SeatFinder · SavedTicket)"]
  DATA["Data Layer\n(Isolate JSON Parser · VenueStatusStore · DemandSimulator · TicketRepository)"]

  UI --> STATE
  STATE --> DOMAIN
  STATE --> DATA
  DATA --> DOMAIN
```

- **`lib/domain/`** has **zero `package:flutter` imports** — trivially testable in pure Dart.
- **`VenueStatusStore`** is the single write path holding compact `Uint8List` seat statuses, an O(1) swap-remove pool, and `ValueNotifier<int> statusRevision` driving the static canvas painter without rebuilding the widget tree.
- **`lib/app/theme/`** is the sole location permitted raw hex, radius, curve, duration, or font-size literals.

## Project Structure

```text
stageseat/
├── android/                  # Branded icon mipmaps, dark splash (API 21–36), MediaStore saver
├── assets/
│   ├── stageseat-venue.json  # Bundled venue data (2,880 seats, fictional)
│   ├── images/hero_arena.jpg # Bundled concert arena hero artwork
│   └── fonts/                # Space Grotesk + Inter static .ttf + OFL licenses
├── lib/
│   ├── main.dart             # Thin entrypoint -> bootstrap()
│   ├── bootstrap.dart        # OFL licenses, error hooks, ProviderScope(retry: null)
│   ├── app/                  # StageSeatApp + Arena After Dark ThemeExtensions
│   ├── core/                 # Result/Failure, AppConstants, clockProvider, formatters
│   ├── data/                 # Isolate parser, VenueStatusStore, DemandSimulator, storage
│   ├── domain/               # Pure Dart models, pricing, selection rules, seat finder
│   └── presentation/
│       ├── event/            # Hero landing with spotlights & 3D Event Pass
│       ├── seat_map/         # Two-layer painter, spatial grid, legend, dock, sheets
│       ├── checkout/         # Checkout, demo payment gateway, notched 3D Ticket
│       ├── tickets/          # Saved receipt archive (My tickets)
│       ├── shared/           # StageSpotlightPainter, Tilt3DCard
│       └── state/            # Riverpod 3.x providers & notifiers
└── test/                     # Unit, contrast, parser, simulator, transform, & widget tests
```

## Getting Started

```bash
# Install dependencies
flutter pub get

# Static analysis
flutter analyze

# Run all unit & widget tests
flutter test

# Profile mode on a physical device (recommended for frame timing)
flutter run --profile

# Build release APK
flutter build apk --release
```

## Quality & Verification

| Check | Result |
| --- | --- |
| `flutter analyze` | `No issues found!` (`strict-casts`, `strict-inference`, `strict-raw-types`) |
| `flutter test` | `24/24` passing (contrast, pricing, selection, finder, JSON parser, simulator, atomic confirm, `CanvasTransform` inverse, checkout, payment, conflict, frame-1 smoke) |
| Custom static gates | `0` failures (theme token confinement, domain purity, painter hygiene, Riverpod 3.x discipline, accessibility bans) |
| `flutter-unslop` | `5/100` (`designed`) |

## Technical Notes

### 1. Seat Map Rendering & Rejected Alternative
- **Chosen approach:** Two-layer `CustomPainter` inside `InteractiveViewer` separated into independent `RepaintBoundary` layers:
  - **Static layer** (`SeatMapStaticPainter`): draws all 2,880 seats from compact `Float32List` positions and `Uint8List` statuses via batched `Canvas.drawRawPoints`, measure-fitted aisle labels, and LOD tiers — repaints only when `VenueStatusStore.statusRevision` increments or the zoom LOD bucket changes (zero widget-tree rebuilds).
  - **Dynamic layer** (`SeatMapDynamicPainter`): draws selected seat rings/checks, ghost previews, just-sold flashes, and conflict pulse rings — driven directly by `AnimationController`s passed as `repaint:` `Listenable`s.
- **Hit testing:** One shared `CanvasTransform` (`toCanvas` / `toLogical` exact inverses) feeds both painters and a `20 × 20` spatial hash grid (`O(1)` cell lookup picking the nearest seat within radius).
- **Rejected alternative:** Widget-per-seat (`Stack` / `GridView` of 2,880 widgets), rejected for element/render-object overhead and layout/rebuild churn during pinch-zoom and live sales. A pre-rendered bitmap was also rejected due to blurry zoom and awkward per-seat live updates.

### 2. Conflict Handling & Atomic Booking
- `DemandSimulator` (injectable `Random` + `Clock`, O(1) swap-remove pool) sells random available seats every 2–4 s and pauses cleanly when backgrounded or off-route (never bursting missed ticks).
- If a selected seat sells, `VenueStatusStore` removes it, pulses the seat on the dynamic layer, announces the loss via `liveRegion`, and shows one grouped dock with **Find similar** and **Dismiss**.
- At payment confirmation, `confirmBookingAtomic()` re-validates every seat all-or-nothing — zero partial tickets are ever created, and a `barrierDismissible: false` dialog handles `Back to map`, `Continue with remaining`, and explicit dismissal distinctly.

### 3. Signature Moment — *Best Seats Together*
- Pure-Dart `seat_finder.dart` scans consecutive same-section, same-row available seats (never crossing aisles), scores windows by distance to stage center `(600, 55)`, animates the camera there, and renders a ghost preview with one-tap acceptance.
- The exact same finder powers **Find similar** conflict recovery (prioritizing row adjacency to remaining selections, with tier fallback showing explicit BDT price deltas).

### 4. AI Usage (Honest Statement)
- **AI-assisted:** Planning and design-system contrast checks, scaffolding boilerplate files, static verification gates, unit/widget test drafts, concert hero artwork & app icon generation, and iterative visual polish review.
- **Owned & reviewed:** Architecture decisions (Riverpod 3.x + `VenueStatusStore` + two-layer painter), real-device Samsung S22 visual QA & feedback iterations (label overlap, tier legend redesign, payment gateway flow, compact map controls, release packaging), and final verification.

## Release Download

Grab the latest signed Android APK (`StageSeat-release.apk`) and `SHA256.txt` from the [GitHub Releases](https://github.com/usamarazzakul/stageseat/releases) page (`v1.0.0`).

## Demo Notice

All event details (`Echoes of Dhaka Live`, `Bashundhara Arena`), seat availability, and payment screens (`bKash`, `Nagad`, `Rocket`, `Card`) are **100% fictional local simulations**. Do not enter real account numbers or PINs in the demo payment gateway.

## License

Bundled fonts (`Space Grotesk`, `Inter`) are licensed under the SIL Open Font License 1.1 (`assets/fonts/licenses/`). Assessment project built by **Usama Razzakul**.
