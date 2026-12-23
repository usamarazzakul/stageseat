# StageSeat PRD (Product Requirements and Build Plan)

Project: StageSeat, a concert seat booking app for the ASR Tech Ltd Flutter Developer Intern assessment. Purpose of this file: one source of truth so any AI or person can continue the work without losing context. Status: draft v1. Update the Decisions Log (section 16) whenever something is decided.

## 1. Assessment summary

- Company: ASR Tech Ltd. Role: Flutter Developer Intern.
- Deadline: 3 days from receiving the brief. Brief received 22 Dec 2026, so the deadline is 25 Dec 2026. Expected effort: 5 to 6 hours.
- Stack: Flutter with Bloc or Riverpod (pick one).
- Data: stageseat-venue.json, local only, no backend.
- Event: Echoes of Dhaka Live (fictional), Bashundhara Arena (fictional), 12 Feb 2027, 19:00 (UTC+6), currency BDT.
- Deliverables: GitHub repo, APK, 1 to 2 minute screen recording in profile mode with performance overlay, NOTES.md (one page max).
- Next step if shortlisted: 30 minute interview, walk through decisions and make a small change to your own code. So every line must be code you can explain.

### Marking scheme (100 marks)

| Criteria | Marks | What it means for us |
| --- | --- | --- |
| Visual design and animation | 25 | Dark concert mood, smooth transitions, polished seat map |
| Performance and efficiency | 20 | CustomPainter, minimal repaints, 60 fps in profile mode |
| UX thinking and signature moment | 20 | Seat conflict recovery, one original feature |
| Architecture and code quality | 15 | Riverpod or Bloc, clean layers, small files |
| Tests | 10 | Unit tests for pricing and selection, one widget test |
| Notes and design reasoning | 10 | Clear NOTES.md, honest AI usage |

The brief says they value visual taste, smooth motion and thoughtful handling of the user’s situation over number of features. Do fewer things, do them very well.

## 2. Hard requirements checklist

A requirement counts as done only when its check has been run. Work through the rows top to bottom and tick them off in the Status column.

| # | Requirement | Done when | How to check | Status |
| --- | --- | --- | --- | --- |
| 1 | Seat map shows every seat | All 2,880 seats are drawn at the fit-to-screen zoom, none clipped or overlapping, sold and blocked seats look different | Log the seat count on load, check a screenshot at full zoom out | Not started |
| 2 | Select up to 6 seats, price per tier, running total | Tap selects and deselects. A 7th seat is refused with a message. The legend shows the four tier prices. The total updates at once and animates. The limit is read from the JSON | Unit tests on pricing and selection, then manual taps | Not started |
| 3 | Conflict handling | A selected seat that gets sold is removed from the selection, a banner names the seat and tier, the seat pulses, and one tap on Find similar suggests replacements. Checkout re-checks every seat and is all or nothing | Widget test with a controllable simulator, scenarios 6, 7 and 18 in section 10 | Not started |
| 4 | No full-screen loading indicator | The event page shows on the first frame. JSON parsing runs in an isolate. The map shows a section skeleton while seats fill in. No spinner covers the screen anywhere | Cold start on the S22, search the code for full-screen spinners | Not started |
| 5 | 60 fps in profile mode | UI and raster times stay under 8 ms on the S22 while panning, zooming, selecting and receiving live sales, for one minute with no spikes | Performance overlay and DevTools timeline in flutter run --profile | Not started |
| 6 | Responsive layout | Phone: map with a bottom total bar. Tablet, width above about 840 dp: map on the left and order summary on the right, same state. Rotation keeps the selection and camera | Resize a tablet emulator, rotate the phone | Not started |
| 7 | Clean architecture and tests | Riverpod, three layers, no Flutter imports in domain. Unit tests for pricing and selection, at least one widget test. flutter analyze is clean | flutter test and flutter analyze | Not started |
| 8 | Live demand simulation | Every 2 to 4 seconds one random available seat becomes sold. Blocked seats are never picked. It stops when sold out and when the map closes. Random is injectable for tests | Unit test with a fixed Random, watch the map for a minute | Not started |
| 9 | Signature moment | Best seats together: choose a party size, the app finds adjacent seats near the stage, previews them, and one tap selects them. Explained in NOTES.md | Demo it in the screen recording | Not started |
| 10 | Three screens | Event page, seat map, checkout and ticket, joined by smooth transitions. The ticket shows seats, event details and a booking code | Walk the full flow on the phone | Not started |

### 2.1 Added requirements (from the brief’s small print and our own standards)

The first ten are the headline items. These are the ones people forget, and several decide marks or the interview.

| # | Requirement | Source | Done when | Status |
| --- | --- | --- | --- | --- |
| 11 | Submission package complete | Brief | GitHub repo, APK and screen recording all delivered. A private repo is allowed if shared with internship@asrtechltd.com | Not started |
| 12 | APK installs and runs | Brief | A release APK from flutter build apk --release installs on the S22 and runs the full flow with no crash | Not started |
| 13 | Screen recording | Brief | 1 to 2 minutes, recorded in profile mode with the performance overlay visible. Shows pan, zoom, select, live sales, a conflict and recovery, checkout, ticket | Not started |
| 14 | NOTES.md, one page at most | Brief | Four parts: how the map is rendered plus one rejected alternative, how the conflict is handled, the signature moment, how AI tools were used | Not started |
| 15 | Honest AI usage statement | Brief | NOTES.md says what AI helped with and what you wrote and understood yourself | Not started |
| 16 | Submit one day early | Ours | Submitted on 24 Dec 2026, leaving 25 Dec as a spare day | Not started |
| 17 | Local data only | Brief | The JSON is a bundled asset, registered in pubspec.yaml. No backend and no network calls | Not started |
| 18 | Every status handled | Ours | Available, sold and blocked each look different and behave correctly. Blocked is never selectable or sold by the simulator | Not started |
| 19 | Sold-out states | Ours | A sold-out tier is greyed in the legend. A fully sold-out venue shows a clear message and disables selecting | Not started |
| 20 | Pan and zoom feel good | Ours | Scale is clamped, double tap zooms in, a reset button returns to the full view, and the camera animates | Not started |
| 21 | Inline progress only | Ours | Confirming a booking shows progress inside the button, never a full-screen overlay | Not started |
| 22 | Selection survives interruptions | Ours | Rotating, backing out of checkout, and leaving the app and returning keep the selection, minus any seat that was sold meanwhile | Not started |
| 23 | Booking updates the venue | Ours | Confirmed seats become sold in the same store, so the map reflects the booking when the user returns | Not started |
| 24 | README | Ours | Commands to run, test, profile and build the APK, plus the folder structure | Not started |
| 25 | Readable git history | Ours | Small commits with clear messages, not one giant commit | Not started |
| 26 | Interview ready | Brief | You can explain every file and make a small change live, such as the seat limit, a tier, or the conflict message. Constants live in one place | Not started |
| 27 | Basic accessibility | Ours | Touch targets of at least 48 dp, text readable at 1.3 times scale, tier not shown by color alone, summary list labeled for screen readers | Not started |
| 28 | Clean analyzer | Ours | flutter analyze shows no warnings and all tests pass before submitting | Not started |

Build priority if time runs short: rows 1, 2, 4, 5 and 8 first, then 3, then 7, then 10, 6 and 9.

## 3. Scope

### In scope (must build)

- Event page with hero, details, and Book Now button.
- Seat map with pan, zoom, tap to select, tier legend, running total bar.
- Live sold-seat simulation.
- Conflict handling for lost seats.
- Checkout summary and generated ticket (no payment).
- Tablet side-by-side layout.
- Tests, NOTES.md, README, APK, screen recording.

### Out of scope (do not build)

- Real backend, login, payments, push notifications, real QR scanning.
- Multiple events, seat holds with server timers, refunds.

### Nice to have (only if time remains)

- Haptic feedback on select and conflict.
- Mini-map overview in a corner.
- Share ticket as image.
- Dark and light theme (dark only is fine).

## 4. Data: what stageseat-venue.json gives us

### 4.1 Top level shape

- meta: event name, venue, date (ISO 8601 with +06:00), currency BDT, coordinate\_note, max\_seats\_per\_order (6).
- price\_by\_tier\_bdt: platinum 8000, gold 5000, silver 3000, bronze 1500.
- stage: x 400, y 20, width 400, height 70. Centered at top of a 1200 by 760 canvas.
- seats: array of about 2,880 seat objects.

### 4.2 Seat object fields

- id: string like FLOOR-L-1-3 (SECTION-ROW-NUMBER). Unique. Use as the key everywhere.
- section: one of FLOOR-L, FLOOR-C, FLOOR-R, LOWER-L, LOWER-C, LOWER-R, UPPER-L, UPPER-C, UPPER-R.
- row, number: integers starting at 1.
- x, y: abstract canvas units. Seats are spaced 10 units apart in x and 12 in y.
- tier: platinum, gold, silver or bronze.
- status: available, sold, or blocked.
- accessible: optional boolean, only present when true.

### 4.3 Section layout (counted from the file)

| Section | Rows x seats | Seats | Tier |
| --- | --- | --- | --- |
| FLOOR-L | 10 x 16 | 160 | gold |
| FLOOR-C | 10 x 16 | 160 | platinum rows 1 to 6, gold rows 7 to 10 |
| FLOOR-R | 10 x 16 | 160 | gold |
| LOWER-L | 14 x 18 | 252 | silver |
| LOWER-C | 16 x 30 | 480 | gold rows 1 to 10, silver rows 11 to 16 |
| LOWER-R | 14 x 18 | 252 | silver |
| UPPER-L | 16 x 24 | 384 | bronze |
| UPPER-C | 18 x 36 | 648 | silver rows 1 to 10, bronze rows 11 to 18 |
| UPPER-R | 16 x 24 | 384 | bronze |

Total: 2,880 seats. Tier can change inside one section (FLOOR-C, LOWER-C, UPPER-C), so always read tier from the seat, never from the section name.

### 4.4 Rough position map (x ranges)

- Stage: x 400 to 800, y 20 to 90.
- Floor: left 330 to 480, center 520 to 670, right 710 to 860, y 130 to 238.
- Lower: left x 100 to 270 (y 140 to 296), center x 450 to 740 (y 290 to 470), right x 920 to 1090 (y 140 to 296).
- Upper: left x 60 to 290 (y 340 to 520), center x 420 to 770 (y 520 to 724), right x 900 to 1130 (y 340 to 520).
- Visual gaps between sections are the aisles. The floor sections do not sit centered under the stage (stage center is x 600, floor spans 330 to 860), so compute the bounding box from data, do not hardcode it.

## 5. Data problems and edge cases (read before coding)

1. Blocked seats: show as a distinct muted style, never selectable, never picked by the simulation, never counted as available.
2. Accessible seats: most are sold. Some are blocked (for example UPPER-C-16-25). Show a small accessibility marker and add an Accessible filter or highlight if time allows.
3. Mixed tiers in one section: pricing must use seat.tier.
4. Very uneven availability: many rows are mostly sold. Group seat suggestions will often fail in premium rows, so the fallback logic must be graceful.
5. Row spacing is tight (10 by 12 units). At low zoom, seats are tiny. Tap targets need a hit-test that picks the nearest seat within a radius, not exact bounds.
6. Row-based adjacency: two seats are neighbors only if same section, same row, and numbers differ by 1. Do not use x distance alone because aisles exist between sections.
7. Coordinates are abstract: scale to the screen with a single transform. Never multiply per seat in widgets.
8. The data is mutable at runtime (simulation), the JSON is not. Keep the parsed list immutable and store status changes in a separate structure.
9. Date is given in +06:00. Format with the intl package and keep timezone consistent.
10. Counting the sold seats at launch gives the starting demand. The simulation will eventually sell everything, so decide what happens when the venue sells out (show a Sold out state and disable selection).

## 6. Architecture

### 6.1 Principles

- Layers: data, domain, presentation. Dependencies point inward only.
- Domain is plain Dart. No Flutter imports. This makes pricing and selection trivially testable.
- One state management library. Recommendation: Riverpod (less boilerplate, good for fast per-seat updates).
- Immutable models, small files, one responsibility each.

### 6.2 Suggested folder structure

```
lib/
  main.dart
  app/
    app.dart            // MaterialApp, theme, routes
    router.dart
    theme/              // colors, text styles, tier colors
  core/
    constants.dart      // max seats, canvas size
    utils/              // currency formatter, debouncer
  data/
    seat_dto.dart       // JSON mapping
    venue_repository.dart   // loads asset, parses (use compute/isolate)
    demand_simulator.dart   // timer/stream selling random seats
  domain/
    seat.dart
    seat_status.dart
    tier.dart
    venue.dart
    selection_rules.dart    // max 6, can select, toggle
    pricing.dart            // total, subtotal by tier
    seat_finder.dart        // nearest alternatives, best seats together
  presentation/
    event/                  // event page
    seat_map/
      seat_map_screen.dart
      seat_map_painter.dart
      seat_hit_tester.dart
      widgets/              // legend, total bar, conflict banner
    checkout/               // summary, ticket
    state/                  // providers or blocs
test/
  domain/pricing_test.dart
  domain/selection_rules_test.dart
  domain/seat_finder_test.dart
  presentation/checkout_widget_test.dart
assets/
  stageseat-venue.json
NOTES.md
README.md
PRD.md
```

### 6.3 State design (Riverpod flavor)

- venueProvider: parsed immutable seat list, geometry, bounding box. Loaded once.
- seatStatusProvider: mutable map of seatId to status. Only the simulator and booking write to it.
- selectionProvider: ordered set of selected seat ids, capped at 6.
- pricingProvider: derived from selection and venue. Returns total and tier breakdown.
- conflictProvider: list of lost seats awaiting user acknowledgment.
- checkoutProvider: order and ticket state.
- Rule: the painter listens to a repaint signal (ChangeNotifier or ValueNotifier) and not to widget rebuilds, so a sold seat never rebuilds the tree.

## 7. Seat map rendering (the most important decision)

### 7.1 Chosen approach: one CustomPainter inside an InteractiveViewer

- Draw all 2,880 seats in a single CustomPainter on one canvas. One render object instead of thousands of widgets.
- Wrap it in InteractiveViewer for pan and pinch zoom (minScale about 0.5, maxScale about 6). Use a TransformationController so we can animate to a section or to a suggestion.
- Use a fixed virtual canvas of 1200 by 760 units. Scale it to fit the viewport once, then let InteractiveViewer handle the rest.
- Group seats by tier and status and batch them with Canvas.drawRawPoints or drawPoints with round caps (one call per color), or drawAtlas. Avoid 2,880 separate drawCircle calls with a new Paint each time.
- Precompute everything that does not change: seat positions as a Float32List, paints per tier, the section outlines, the stage shape.
- Keep two layers: a static layer (sold, blocked, available seats and section labels) and a dynamic layer (selected seats, pulses, conflict highlight). Wrap each in its own RepaintBoundary so a selection does not repaint the static layer.
- Status changes (a seat sold by the simulator) update a mutable Uint8List of statuses indexed by seat index, then call notifyListeners on a repaint Listenable passed to the painter. No widget rebuild.
- Level of detail: when zoom is low, draw seats as small squares or dots with no borders. When zoom passes a threshold, draw rounded seats and show row letters and seat numbers. Skip text unless zoomed in.
- shouldRepaint returns true only when the repaint signal fires or the transform bucket changes.

### 7.2 Hit testing

- Tap position, convert to canvas coordinates with the inverse of the controller matrix.
- Find the nearest seat with a spatial grid: bucket seats into cells of about 20 by 20 units at load. A tap checks only its cell and neighbours. This is O(1) instead of scanning 2,880 seats.
- Accept a hit only if the distance is under about 7 units (scaled so the on-screen target is at least 24 to 32 logical pixels). If two seats are close, pick the nearest.
- Ignore sold and blocked seats on tap, but give soft feedback (tiny shake or haptic) so the user knows why nothing happened.

### 7.3 Rejected alternative (write this in NOTES.md)

- Widget per seat (a Stack of 2,880 Positioned widgets or GridView): rejected. Each seat becomes an element, a render object and a layout pass. A sold seat update would rebuild or mark thousands of widgets dirty, and pinch zoom would re-layout them. Memory and frame time both blow up on mid-range phones.
- Second rejected option: pre-rendered image of the map with an overlay for selections. Loses crisp zoom, makes live status changes awkward, and needs re-rasterizing.
- Mention what you measured: frame build and raster times in the Performance overlay for both approaches if you have time to try the widget version once.

### 7.4 Visual language of the map

| State | Look |
| --- | --- |
| Available | Filled with tier color |
| Selected | Bright accent fill, white ring, subtle glow, small scale up |
| Sold | Dark grey, low opacity, no interaction |
| Blocked | Dark with a thin cross or hatch, different from sold |
| Accessible | Small wheelchair glyph when zoomed in |
| Just sold (live) | Brief flash that fades to sold, so the user notices demand |
| Lost by me | Pulsing red ring until acknowledged |

Tier colors: pick four with good separation and color-blind safety. Example: platinum violet, gold amber, silver cool blue-grey, bronze copper. Never rely on color alone: legend, and different shapes or outline for blocked and selected.

## 8. Live demand simulation

- Implementation: a Timer (or Stream.periodic with a random delay) in the data layer. Each tick waits a random 2 to 4 seconds, then picks one random seat from the currently available list and sets it to sold.
- Picking efficiently: keep a list or set of available seat indices. Pick a random index, swap-remove it. Do not filter 2,880 seats every tick.
- Emits an event {seatId, soldAt}. The status store applies it and notifies the painter. The conflict logic listens to the same stream.
- Must start when the seat map opens and stop when it closes (cancel timer in dispose). Optionally keep running from app start so the state is consistent between screens.
- Edge cases: no available seats left (stop and publish Sold out), the simulator picking a seat the user just confirmed (confirmed seats are sold by the user, so they are no longer available), app paused and resumed (do not burst-sell the missed time).
- Make it deterministic for tests: inject a Random and a clock so tests can force which seat is sold.
- Bonus idea: slightly bias selling toward premium and front rows to make competition feel real. Explain it in NOTES.md if used.

## 9. Seat conflict handling (the assessed behavior)

Goal: when a seat the user selected is sold to someone else, the user is told clearly, is not blocked in their flow, and gets a one-tap way to recover.

### 9.1 Flow

1. Simulator sells seat S. Selection store sees S in the user’s selection.
2. S is removed from the selection and added to the lost list. Total updates immediately.
3. Visual: the seat on the map pulses red once, then settles to sold.
4. A non-modal banner or bottom sheet slides in: “Seat B7 in Lower Center was just taken. You still have 3 seats.” Show the lost seat and its tier and price.
5. Primary action: “Find similar”. It highlights up to 3 closest available seats in the same tier, near the lost seat, and animates the camera there. One tap on a suggestion selects it.
6. Secondary action: “Dismiss”.
7. Haptic tap and a short accessibility announcement (screen reader): seat lost.

### 9.2 Alternative suggestion logic (seat\_finder.dart)

- Same tier first. Rank by same section and row proximity, then by distance between x,y.
- If the user had adjacent seats (a group), prefer a replacement adjacent to the remaining seats so the group stays together. If none, offer a new block of the same size.
- If nothing in the same tier, offer the nearest tier and show the price difference clearly (plus or minus BDT).
- If nothing at all, say so honestly and suggest changing section.

### 9.3 Conflict at checkout

- If the seat is lost while the user is on the checkout screen, show a blocking but friendly dialog: “One of your seats was just taken”, with Back to map (selection preserved minus the lost seat) and Continue with the remaining seats.
- Re-validate all seats at the moment of confirming the booking. If any is no longer available, do not create the ticket. Confirmation must be atomic: all seats or none.
- Several seats lost at once: group them in one banner, never stack several banners.

## 10. User scenarios and situations

Each scenario should be handled on purpose. Use this list as a test and demo checklist.

| # | Situation | Expected behavior |
| --- | --- | --- |
| 1 | First open, slow phone | Event page shows instantly, seat data parses in the background, map shows a skeleton of sections then fills in. No full-screen spinner |
| 2 | Wants 2 seats together | Taps adjacent seats, or uses the signature feature to find a pair |
| 3 | Tries to pick a 7th seat | Seat does not select, counter shakes, message: “You can select up to 6 seats” |
| 4 | Taps a sold seat | Gentle shake and haptic, tooltip “This seat is taken” |
| 5 | Taps a blocked seat | Different message: “This seat is not available for sale” |
| 6 | Seat sold while selected | Conflict flow in section 9 |
| 7 | Two seats lost at once | One grouped banner, not two |
| 8 | Entire tier sold out | Legend shows the tier greyed with Sold out; suggestions skip it |
| 9 | Venue fully sold out | Map shows Sold out state, disabled actions, sensible message |
| 10 | Wants cheapest option | Legend or filter chips show only a tier; price per tier visible at all times |
| 11 | Needs accessible seating | Accessible filter highlights accessible seats; clear message if none available |
| 12 | Deselects a seat | Tap again or remove from the summary list; total updates with animation |
| 13 | Rotates phone or opens on tablet | Layout switches, selection and camera position preserved |
| 14 | Pinches too far in or out | Clamp scale; double-tap zoom to a section; reset button |
| 15 | App goes to background and returns | Simulator resumes without a burst; selection preserved; lost seats checked |
| 16 | Back button from checkout | Selection preserved; no accidental loss |
| 17 | Confirms booking | Brief success animation, then ticket with seat details, event info, booking code, QR-style code |
| 18 | Confirm with a seat just lost | Booking blocked, user told which seat, can continue with the rest |
| 19 | Reduced motion or large text | Respect system settings; no layout overflow |
| 20 | Screen reader user | Summary list and buttons are labeled; selection changes announced |

## 11. UI and UX design

### 11.1 Visual direction

- Mood: night concert. Near-black background, one vivid accent (electric magenta or neon amber), soft glows, generous spacing.
- Typography: one display font for headings (for example Space Grotesk or Sora) and one clean body font (Inter). Use google\_fonts or bundle the fonts in assets so the first frame does not wait on the network.
- Material 3 base, fully custom theme. Rounded cards, 16 to 24 px radii, subtle gradients, no default blue.
- Event page imagery: no network images that can fail. Use a generated gradient hero, abstract shapes or a bundled asset. If a stage-light effect is used, make it cheap (gradients, not blur layers).

### 11.2 Screen specs

#### Event page

- Hero with event name, date, time, venue, and a lineup or tagline.
- Price range chip (from BDT 1,500 to BDT 8,000) and a tier strip preview.
- Sticky bottom button: Select seats. Hero to map transition (Hero animation or shared element on the title).
- Entry animation: staggered fade and slide for hero text, under 600 ms total.

#### Seat map screen

- Phone layout: map fills the screen. Top bar with back and event name. Floating tier legend (tappable to highlight a tier). Bottom sheet that collapses to a total bar (seat count, total price, Checkout button) and expands to the selected seats list with remove buttons.
- Stage drawn at the top so orientation is obvious. Section labels (Floor, Lower, Upper, Left, Center, Right) appear when zoomed out and fade as seats become readable.
- Controls: zoom in, zoom out, reset view, jump to section chips.
- Selecting a seat: scale pop (about 150 ms), glow, haptic light impact, total counter rolls to the new value (AnimatedSwitcher or tween).
- Tablet layout (width over about 840 dp): row with map on the left (flex 2 to 3) and a persistent order summary panel on the right. Same state, no duplicated logic. Use LayoutBuilder or MediaQuery, not device sniffing.

#### Checkout and ticket

- Order summary: event header, list of seats grouped by tier with seat label (Section, Row, Seat), subtotal per tier, grand total in BDT.
- Optional service fee line only if clearly documented (keep it out unless asked; simpler is safer).
- Confirm button with a short success animation (check mark draw or confetti, cheap).
- Ticket: a card styled like a physical ticket (notched edges via a custom clipper), event name, date and time, venue, seats, total, booking code (for example SS-27F4K9), and a QR-style code drawn locally (qr\_flutter or a custom painter). Option to Book more seats.
- Do not use a full-screen spinner when confirming. Disable the button, show an inline progress state inside the button.

### 11.3 Motion principles

- Every animation has a purpose: orient, confirm, or warn. No decorative animation that costs frames.
- Durations: 120 to 200 ms for micro feedback, 250 to 400 ms for transitions. Use easeOutCubic or a spring.
- Animate only transform and opacity where possible. Avoid animating layout in big subtrees and avoid saveLayer (Opacity with big children, ShaderMask, BackdropFilter).
- Respect MediaQuery.disableAnimations.

### 11.4 Accessibility and polish

- Minimum 48 by 48 dp targets for buttons. Seats use a larger hit radius than their drawn size.
- Contrast at least 4.5 to 1 for text. Tier is never communicated by color alone.
- Semantics on the map: since the painter is not accessible by default, expose a Semantics node for the summary and a list-based alternative (section, row, pick seat) so a screen reader user can select without the canvas.
- Support text scaling up to 1.3 without overflow.
- Dark theme is the default and only theme unless time remains.

### 11.5 How to improve the UI later (backlog)

- Add a mini-map overview in a corner showing the current viewport.
- Add a view-from-seat illustration per section.
- Add price filter slider and tier toggle chips.
- Add shimmer skeleton for the map while the isolate parses.
- Add a seat heat layer showing where the most recent sales are happening.
- Add haptic patterns and subtle sound (optional, off by default).
- Add localization (English and Bangla) and a taka symbol format with Bangla digits option.

## 12. Signature moment (pick one, build it well)

The company explicitly wants our own idea. Candidate options, ranked by value for effort:

1. Best seats together (recommended). A sheet asks how many people (1 to 6) and an optional tier or budget. The app finds the best contiguous block: same row, adjacent numbers, closest to the stage center, within budget. It animates the camera to the block and previews it as a ghost selection. Tap Accept to select all. Directly supports the conflict feature because the same finder powers Find similar.
2. Budget mode. User enters a budget and party size, the app suggests combinations and shows what each tier gets.
3. Live heat pulse. A subtle ripple where seats just sold, so the user feels competition and decides faster.
4. Seat peek. Long-press a seat to see a small card with tier, price, row, and a mini view-direction arrow toward the stage.

Recommendation: build option 1, add a very small touch of option 3 (the flash on newly sold seats). Document the algorithm and the reason in NOTES.md.

### Algorithm sketch for best seats together

1. For each section and row, sort seats by number.
2. Find runs of consecutive available seats (numbers differ by 1, same row, status available).
3. For each run of length at least n, slide a window of size n.
4. Score each window: lower is better. Score = distance of the window center to the stage center point, plus a penalty for each tier above the budget, plus a small bonus for being the same tier as the user’s current seats.
5. Return the top few windows. Show the best first, allow Next option.
6. Complexity is linear in the seat count, fast enough to run on the main isolate, but cache runs per row and update on seat status change.

## 13. Data handling and performance plan

### 13.1 Loading

- The JSON is around 400 KB of text for about 2,880 seats. Parsing on the UI thread can cost a visible hitch.
- Load with rootBundle.loadString and parse with compute or Isolate.run. Meanwhile the event page is already on screen.
- Convert into compact structures once: parallel arrays (positions as Float32List, tier and status as Uint8List) plus a lookup map from id to index. Keep the original Seat objects only if needed for display.
- Do not reparse on every screen. Hold the venue in one provider for the app lifetime.

### 13.2 Data problems that can happen and how to handle them

| Problem | Why it matters | Mitigation |
| --- | --- | --- |
| Parsing blocks the UI | Jank on first open | Isolate parse; event page first; map shows skeleton |
| Duplicated state | Seat status stored in several places gets out of sync | One source of truth for status; selection stores only ids |
| Rebuild storms | Every sold seat rebuilds the tree | Painter listens to a Listenable; widgets watch only derived small values (count, total) |
| Memory churn | New Paint, Path or lists per frame | Cache paints and paths, reuse buffers, avoid allocation in paint() |
| Linear scans | Picking random available seat or hit testing scans 2,880 items | Maintain an available index list; spatial grid for hit testing |
| Race conditions | Seat sold at the same moment user confirms | Single status store, validate again in confirm, confirm is atomic |
| Selection of stale seat | User holds a seat that is sold | Remove on event, show banner, validate at checkout |
| Bad JSON | Missing field, unknown tier or status | Defensive parsing with clear fallbacks; skip bad rows and log; unit test the parser |
| Timezone confusion | Event date shown wrong | Parse with offset, format with intl, keep one formatter |
| Large lists in UI | Summary list of 6 is small, but ticket history could grow | Use builders, not Column of everything |

### 13.3 Performance targets and how to prove them

- Target: 60 fps (16 ms per frame) on a mid-range Android phone in profile mode, during pan, zoom, selection, and live sold updates.
- Always measure with flutter run --profile on a real device. Never judge in debug mode.
- Tools: Performance overlay (both UI and raster graphs green), Flutter DevTools timeline, repaint rainbow (debugRepaintRainbowEnabled) to confirm only the dynamic layer repaints, Widget rebuild counts.
- Budgets: first frame of the event page under 1 second after launch; seat map first interactive paint under 500 ms after navigation; a paint pass of 2,880 seats under 4 ms.
- Checklist: no saveLayer in the map, no Opacity wrapping the map, no BackdropFilter, no per-frame setState on the whole screen, const constructors, ValueListenableBuilder or select for small rebuilds, release mode shaders (consider the Impeller default).
- Record the screen capture only after these checks pass.

## 14. Testing plan

### Unit tests (domain, plain Dart)

- pricing\_test: total for each tier, mixed tiers, empty selection is 0, six seats max total (all platinum is 48,000 BDT), tier breakdown sums to the total.
- selection\_rules\_test: can select available seat, cannot select sold or blocked, cannot exceed 6, toggle deselects, removing a lost seat updates the selection, duplicate selection ignored.
- seat\_finder\_test: adjacency detection ignores aisles between sections, best seats together returns contiguous seats in one row, falls back when none fit, replacement suggestions stay in tier.
- demand\_simulator\_test: with an injected Random, sells only available seats, never blocked ones, stops when sold out.
- parser\_test: the venue JSON parses to 2,880 seats, unknown fields are ignored, bad rows are skipped.

### Widget tests

- At least one required. Recommended: pump the checkout screen with a fixed selection and assert the seats list and total text. Second: seat map screen shows the total bar updating after a simulated selection, and the conflict banner appears when a selected seat is sold (inject a controllable simulator).

### Manual QA script

- Run through the 20 scenarios in section 10 on a phone and a tablet (or tablet emulator).
- Let the simulator run for several minutes and check for memory growth and frame drops.

## 15. Deliverables, timeline and submission

### 15.1 Build order (fits 5 to 6 hours of focused work)

| Step | Task | Time |
| --- | --- | --- |
| 1 | Create project, add Riverpod, theme, folders, load JSON into models in an isolate | 45 min |
| 2 | Domain: Seat, Tier, pricing, selection rules, with unit tests | 45 min |
| 3 | Seat map painter, InteractiveViewer, hit testing, selection | 90 min |
| 4 | Simulator, status store, conflict banner and recovery | 60 min |
| 5 | Event page, checkout, ticket | 60 min |
| 6 | Tablet layout with side-by-side summary | 30 min |
| 7 | Signature moment (best seats together) | 45 min |
| 8 | Profile-mode tuning, widget test, polish animations | 45 min |
| 9 | NOTES.md, README, APK build, screen recording | 30 min |

Cut order if time runs short: mini-map, accessibility filter, fancy ticket animation. Never cut: painter performance, conflict handling, tests, notes.

### 15.2 Submission checklist

- [ ] GitHub repo (private is allowed, share with internship@asrtechltd.com)
- [ ] Release APK built with flutter build apk --release
- [ ] 1 to 2 minute screen recording in profile mode with the performance overlay visible, showing pan, zoom, select, live sold seats, a conflict and recovery, checkout and ticket, and the tablet layout if possible
- [ ] NOTES.md, one page maximum
- [ ] README with run, test and build commands
- [ ] Unit tests pass (flutter test), at least one widget test
- [ ] flutter analyze is clean
- [ ] Commit history is readable (small meaningful commits)

### 15.3 NOTES.md outline (one page)

1. Rendering: how the seat map is drawn (CustomPainter, layers, spatial grid), plus the one alternative rejected and why, with any measured numbers.
2. Seat conflict: the flow, the recovery options, the atomic confirm.
3. Signature moment: what it is, why it helps, how it works in two or three sentences.
4. AI usage: honest list of what AI helped with (planning, boilerplate, review) and what you wrote, tested and understood yourself.

### 15.4 Interview preparation

- Be ready to explain every file, especially the painter, the state flow and the finder algorithm.
- Expect a live change request, for example: change the max seats, add a tier, change the conflict message, add a filter. Keep the code easy to modify: constants in one place, small functions, clear names.
- Know your measured performance numbers and what you would do next with more time.

## 16. Decisions log (update as we go)

| Decision | Status | Notes |
| --- | --- | --- |
| State management | Decided: Riverpod | Pick one and do not mix |
| Rendering | Decided | CustomPainter in InteractiveViewer, two layers |
| Hit testing | Decided | Spatial grid plus nearest seat within radius |
| Signature moment | Open, recommend best seats together | Reuses the finder for conflict recovery |
| Theme | Open | Dark concert theme, choose accent color |
| Fonts | Open | Bundle fonts to avoid network wait |
| Ticket QR | Open | qr\_flutter package or custom painter |
| Tablet breakpoint | Open | About 840 dp width |
| Packages | Open | flutter\_riverpod, intl, qr\_flutter (optional), google\_fonts or bundled fonts |

## 17. Improvement backlog (after the core works)

- Performance: drawAtlas for seats, cached Picture for the static layer, tile the canvas at very high zoom, reduce paint area using the visible viewport rect (cull seats outside the view).
- Data: store compact binary seat data at build time instead of JSON, lazy status updates by section, versioned status store.
- UX: undo for the last deselection, remember the user’s tier preference, saved selection if the app is killed, warm tips on first use (pinch to zoom).
- Visual: parallax on the event page, animated stage lights, seat ripple on selection.
- Quality: integration test for the full flow, golden tests for ticket and legend, CI running analyze and test.
- Product: waitlist for a sold-out tier, price drop alerts, share booking, multiple events.

## 18. Prompts to reuse with other AIs

- Review: “Here is my PRD for StageSeat. Find gaps against the assessment brief and rank them by marks lost.”
- Painter: “Write a Flutter CustomPainter that draws 2,880 seats grouped by tier using drawRawPoints, with a separate repaint Listenable, a static layer and a dynamic layer. Explain each performance choice.”
- Finder: “Write a pure Dart function that finds the best N adjacent available seats in a row, scored by distance to the stage center and budget, with unit tests.”
- Tests: “Write unit tests for pricing and selection rules for this domain code: (paste code).”
- Profile: “Here is my DevTools timeline (paste). Identify the cause of jank and suggest fixes.”
- Notes: “Turn these bullet points into a one-page NOTES.md in my own voice. Keep AI usage honest.”

Tip for honesty: ask AIs to explain code line by line until you could write it yourself. The interview will test this.

## Appendix A. JSON reference (what the file gives us)

### A.1 Meta and pricing

```json
{
  "meta": {
    "event": "Echoes of Dhaka Live (fictional)",
    "venue": "Bashundhara Arena (fictional)",
    "date": "2027-02-12T19:00:00+06:00",
    "currency": "BDT",
    "max_seats_per_order": 6
  },
  "price_by_tier_bdt": { "platinum": 8000, "gold": 5000, "silver": 3000, "bronze": 1500 },
  "stage": { "x": 400, "y": 20, "width": 400, "height": 70 }
}
```

### A.2 One seat

```json
{ "id": "FLOOR-L-1-3", "section": "FLOOR-L", "row": 1, "number": 3,
  "x": 350, "y": 130, "tier": "gold", "status": "available" }
```

An optional “accessible”: true appears on some seats.

### A.3 Field to feature map

| Field | Used for |
| --- | --- |
| id | Key for selection, conflict events, tickets |
| section, row, number | Seat label on summary and ticket, adjacency logic |
| x, y | Painter position, hit grid, distance scoring |
| tier | Color, price, legend, suggestions |
| status | Painter state, selectable or not, simulator pool |
| accessible | Marker and optional filter |
| price\_by\_tier\_bdt | Pricing and totals |
| max\_seats\_per\_order | Selection cap, no hardcoded 6 |
| stage | Drawn stage and distance-to-stage scoring |
| meta.date, venue, event | Event page and ticket |

### A.4 Root files of the project

- pubspec.yaml: dependencies and the asset entry assets/stageseat-venue.json (remember to register the asset).
- analysis\_options.yaml: use flutter\_lints, keep analyze clean.
- assets/stageseat-venue.json: the data file, unchanged.
- lib/main.dart: ProviderScope and app root.
- test/: unit and widget tests.
- NOTES.md, README.md, PRD.md: documents in the repo root.
- .gitignore: standard Flutter ignore, keep the APK out of git or attach it as a release.

## Appendix B. Open questions to resolve

- Riverpod is chosen. Be ready to explain in the interview why Riverpod and not Bloc.
- Which accent color and font pair?
- Do we simulate a hold timer on selected seats? (not required, probably skip)
- Should confirmed seats really become sold in the same store so the map reflects the booking when the user returns? (recommended yes)
- Profile-mode device: a real Android phone connected by USB with debugging on (Samsung S22). The S22 is a flagship with a 120 Hz screen, so aim for frame times well under 8 ms to be safe on a mid-range device.
