# StageSeat — Technical Notes

> One-page summary of key architecture decisions, UX recovery, signature moment, and honest AI usage.

## 1. Seat Map Rendering & Rejected Alternative
- **Chosen approach:** Two-layer `CustomPainter` inside `InteractiveViewer` (with `TransformationController` for animated camera jumps), isolated in separate `RepaintBoundary` layers:
  - **Static venue layer (`SeatMapStaticPainter`):** Draws all 2,880 seats from compact `Float32List` positions + `Uint8List` statuses via batched `Canvas.drawRawPoints` (zero per-frame allocations), measure-fitted aisle labels, and zoom-based LOD. Repaints only when `VenueStatusStore.statusRevision` (`ValueNotifier<int>`) increments or the LOD bucket changes — **zero widget-tree rebuilds**.
  - **Dynamic overlay layer (`SeatMapDynamicPainter`):** Draws selected rings/checks (sized inside the `dx = 10` seat pitch), ghost previews, just-sold flashes, and conflict pulses — driven directly by `AnimationController`s passed as `repaint:` `Listenable`s.
- **Hit testing:** One shared `CanvasTransform` (`toCanvas` / `toLogical` exact inverses) feeds both painters and a `20×20` spatial hash grid (`O(1)` cell lookup picking nearest seat within radius).
- **Rejected alternative:** Widget-per-seat (`Stack` / `GridView` of 2,880 widgets), rejected for element/render-object overhead and layout/rebuild cost during pinch-zoom and live sales. A pre-rendered raster image was also rejected due to blurry zoom and awkward live status updates.
- **On-device testing (Samsung S22, `SM-S901U1`):** Built and exercised end-to-end on physical hardware in both profile and release modes; live demand ticks only invalidate the static canvas layer via `statusRevision` without rebuilding the widget tree.

## 2. Seat Conflict Handling
- When `DemandSimulator` (O(1) swap-remove pool, injectable `Random` + `Clock`) sells a selected seat every 2–4 s, `VenueStatusStore` removes it, pulses it on the dynamic layer (stopped on dismiss, route exit, background, or reduced motion), announces via `liveRegion`, and shows one grouped dock with **Find similar** and **Dismiss**.
- On payment confirmation, `confirmBookingAtomic()` re-validates every seat all-or-nothing (zero partial tickets) and opens a `barrierDismissible: false` dialog with sealed outcomes (`ConfirmBack`, `ConfirmContinue`, `ConfirmDismissed`).

## 3. Signature Moment — *Best Seats Together*
- Pure-Dart `seat_finder.dart` slides a window of size 1–6 over consecutive same-section, same-row available seats (never crossing aisles), scores by distance to stage center `(600, 55)`, animates the camera there, and previews as ghost rings with one-tap accept.
- The same finder powers **Find similar** conflict recovery (preferring seats adjacent to remaining selections, falling back to nearest tier with explicit BDT price delta). Real venue check: only 1 platinum row (`FLOOR-C` row 1) has 6 contiguous seats at launch.

## 4. Honest AI Usage
- **AI-assisted:** Planning and WCAG contrast verification, boilerplate scaffolding, static verification gates, unit/widget test drafts, custom arena hero artwork & app icon generation, and iterative visual polish review.
- **Owned & directed:** Architecture choices (Riverpod 3.x + `VenueStatusStore` + two-layer painter), real-device Samsung S22 inspection & UX direction (fixing overlapping floor labels, tier legend redesign, demo bKash/Nagad/Rocket/Card gateway flow, local receipt persistence & PNG download, compact zoom pill, and GitHub release packaging).
