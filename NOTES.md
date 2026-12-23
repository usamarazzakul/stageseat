# StageSeat — Technical Notes

> Target length: **1 page max** (to be completed as each part is implemented and measured in `flutter run --profile`).

## 1. Seat Map Rendering & Rejected Alternative
- **Chosen approach:** Single `CustomPainter` inside an `InteractiveViewer`, split into a static layer (venue seats, stage, section outlines) and a dynamic layer (selection, conflict pulses, live flashes) separated by `RepaintBoundary` and driven by a repaint `Listenable` without widget rebuilds.
- **Hit testing:** Spatial grid lookup in canvas coordinates (`O(1)` cell lookup) selecting the nearest available seat within radius.
- **Rejected alternative:** Widget-per-seat (`Stack` / `GridView` of 2,880 seat widgets), rejected due to element/render-object overhead and layout/rebuild cost during pan/zoom and live status updates.
- **Measured profile numbers (S22):** _TBD after profile-mode testing._

## 2. Seat Conflict Handling
- **Live conflict flow:** When the simulator sells a selected seat, it is removed from the selection, highlighted on the map, and surfaced in a grouped non-modal banner with a one-tap **Find similar** action.
- **Checkout & atomic confirmation:** All selected seats are re-validated at confirmation; booking is all-or-nothing.

## 3. Signature Moment
- **Feature:** _Best seats together_ (party size selector + contiguous row search near stage center with animated camera preview and one-tap accept; powers **Find similar** recovery too).
- **Why it fits:** Reduces friction when scanning 2,880 seats under live demand.

## 4. Honest AI Usage
- **AI-assisted:** _Document specifically what AI helped scaffold, plan, or review._
- **Self-written & verified:** _Document what was written, tested, profiled, and understood line by line._
