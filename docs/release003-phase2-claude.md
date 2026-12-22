# Release 003 · Phase 2 dive layout, flares and collision (Claude, 2026-12-17)

Written as a separate file because Astra currently holds AI_HANDOFF, DEVELOPMENT_LOG, TODO and
code-map in "Working now". Fold this into those files when they are free.

Status: **Implemented**, gate checks **Tested** (see below). **Approved by the user on 2026-12-17** ("Approve Phase 2"); recorded in APPROVED_FEATURES. The shark licence, Worn tape default and ship name stay open.

## What the user asked for

- A longer dive: about 10 minutes down, 5 minutes or less back up.
- Nothing visible the first time; each object revealed one at a time ("trickle each object once").
- A bigger shark with pure black eyes, no white.
- No clipping: the diver, shark and whale never pass into structures.
- No torch beam: total darkness on entry, lit by hand-held pyrotechnic marine flares, dim
  enough that the light shows a small piece and never a whole structure.

## What changed

| Area | Change | Files |
|---|---|---|
| Layout | The mitten is now 196 m down, 590 m from the boat (`Set3D.DROP`). A 644 m yellow shot line (`Set3D.LINE`, depth tags every 10 m) leads past each stage in turn: the sailing wreck on the container ship's deck, then the hull (294 m), the platform jacket, the stone figure's face, the shark crossing, and finally the mooring rope down to the mitten. The mooring weight, beacon, intake and stone hands were moved down with the mitten; the boat stays at the surface. | `rooms/dive/set.gd`, `rooms/dive/wreck.gd` |
| Staged reveal | Each stage is its own group, hidden until the diver's progress along the line reaches it. It always appears while still 100+ m away in the dark, so nothing pops in on screen. Progress only ever goes up. | `wreck.gd` (`stages`, `_staged`), `out_of_reach.gd` (`stage_at`, `reached`, `line_progress`) |
| Pace | Kick strength lowered: about 1.26 m/s steady, 8.5 min straight down the line, longer with stops. The ascent is a winch: Dad reels the line in at 2.6 m/s, never more than 7 m ahead of the diver; measured at 265 s. | `out_of_reach.gd` (`_swim`, `_reel`) |
| Flares | New `Flare` class, studied from real red hand flares: about 60 s burn, red-orange, restless flicker with brief dips, a stream of gas bubbles and a faint smoke cloud. **F** strikes one, **G** drops it (it sinks at about 0.5 m/s, still burning). 12 per dive. The flicker is steadier with reduced motion or flashes off. The torch is off in the dive (kept only for the material and colour benches). The light is deliberately dim: energy 4.2, range 4–8 m, steep falloff. The camera's light-meter gain is capped at 1.4 so it can't brighten the darkness back up. | new `rooms/dive/flare.gd`, `out_of_reach.gd`, `bodycam.gd` (meter) |
| Collision | Static bodies (boxes, cylinders, or the real triangles) on every wreck structure larger than 3 m, plus the bottom (intake, hands). The diver moves as a 0.45 m sphere: sweep, slide, then push back out of any surface. | `wreck.gd` (`_solid`), `set.gd`, `out_of_reach.gd` (`_move`) |
| Shark | 90 m long (was 58 m). Pure black eyes: the albedo texture is removed from the eye material and set to 0,0,0, so no white remains. It crosses 95 m down, straight, above the figure's head; the diver sees it from below against the last light. The cue radius was raised to 40 m. | `rooms/dive/shark.gd`, `out_of_reach.gd` |
| Guide | The guide follows the line ("Line ↓ 420 m"), shows "Mitten" near the end and "Boat" on the way up, plus the flare hint and count. | `out_of_reach.gd` |
| Ship form (user: "way too blocky") | The hull is no longer a straight extrusion. The stern quarters round in plan. The bottom narrows aft into a skeg and forward into the entrance, so the sides flare out. The keel rises aft, so the shallow transom hangs over the propeller and rudder (both moved under the counter). The sheer rises 4 m to the bow, there is a bulbous bow, and the deck edge is a rounded gunwale. 150 sections (was 90). The accommodation block gets deck ledges with rails, and the funnel is oval and raked instead of a box. | `wreck.gd` (`_half`, `_bottom`, `_sheer`, `_keel`, `_side`, `_section`, `_hull`, `_house`, `_stern`, `_fittings`) |
| Rope (user: "sharply turns") | The shot line is a smooth Catmull-Rom curve through its points with slack between them. It sways in the current in the vertex shader: up to 0.6 m mid-water, steady at both ends, pieces always joined. | `set.gd` (`_line`, `_sway_paint`) |
| Visibility (user: "slightly bigger like real life") | Flare reach 6–12 m (was 4–8), energy 6. Water scatter 0.011 (was 0.013), volumetric fog density 0.008 (was 0.011). | `flare.gd`, `water_scatter.gdshader`, `out_of_reach.gd` |
| Ship refinements | The stem rakes up to 7 m forward at the deck. The bulb is slimmer. The rudder is a streamlined foil, not a plank. | `wreck.gd` (`_raked`, `_hull`, `_stern`) |
| VHS (user: "add more vhs effect") | A new `vhs` strength in the shared tape shader, **0 by default, so every other room is unchanged**. The dive sets 0.6 for Tape and 1.0 for Worn tape; Clean stays clean. It adds line wobble (time-base error), a tracking bar that rolls down every ~14 s, a taller head-switching band, more colour bleed, and more dropout lines. Motion is frozen when flashes are off. The director's brief said "without relying on VHS filters", so this is a setting to compare, not a replacement. | `scripts/hall_camera.gdshader`, `out_of_reach.gd` |
| Tests | Gate shots moved to the new layout and taken by flare light. New checks: nothing visible before it is reached; the line clears every structure; the diver stops at the hull. The dive test skips along the line and checks the ascent takes 5 minutes or less. The tour test follows the line and reports descent time and flares used. | `tests/bodycam_test.gd`, `tests/dive_test.gd`, `tests/swim_tour_test.gd`, `tests/torch_compare_test.gd`, `tests/colour_chart_test.gd` |

## Tests run after the last edit

| Test | Result |
|---|---|
| `tests/bodycam_test.gd` (gate) | exit 0, 0 script errors. PASS: nothing shown before reached, shark route clears, whale route clears, shot line clears, diver stops at the hull, room closes |
| `tests/dive_test.gd` (Astra's) | exit 0, 0 script errors, 32 PASS. Ascent 265 s |
| `tests/f9_test.gd` | exit 0, F9 PASS |
| `tests/smoke_test.gd` | exit 0, DONE |
| `tests/swim_tour_test.gd -- leg=all` | see Performance |

The gate, dive and smoke tests were rerun after every change listed here, including the ship,
rope, flare reach and VHS. f9 ran before the ship, rope and VHS edits (it doesn't touch the dive).

## Performance (measured)

`tests/swim_tour_test.gd -- leg=all`, `--fixed-fps 60`, AMD Radeon RX 9060 XT, window 1920×1080,
3D view 3840×2160, the whole line from the boat to the mitten by autopilot, striking flares as needed:

- **Descent: 547 s of game time (9.1 min)** swimming the line with brief glides; with real
  stops to look it reaches the ~10 min target. 10 of the 12 flares used. Ended 4.5 m from the mitten.
- Frame time: mean 8.76 ms (114 fps), 95th percentile 16.14 ms, 99th 18.54 ms, worst 150.58 ms
  (a one-off hitch). Gate 1 tours were 9.8–11.0 ms mean: the staged reveal (far stages hidden)
  more than pays for the longer world.
- **Ascent (winch): 265 s**, from `tests/dive_test.gd`.
- Measured before the ship reshape (150 sections instead of 90, a few extra meshes), rope
  shader and VHS. Those should cost little, but they are not re-measured.

## Pictures

- `docs/r003-phase2-gate.png`: all 22 gate shots (jump in dark, flare struck, near, mid, far, compositions, shark).
- `docs/r003-phase2-before-after.png`: Gate 1 torch shots vs the same places by flare
  (taken before the flare reach was widened to 12 m).
- `docs/r003-phase2-vhs.png`: Clean vs Worn tape with the new VHS strength.
- r1–r3 in the gate sheet are shape-review shots lit by a strong bench torch, **not** what the
  player sees; they show the hull form.
- Full resolution (3840×2160 view): `.wipe-check/m008/r3_clean_*.png`; Gate 1 originals in `.wipe-check/m008/before_directive/`.

## Still wrong or open

1. The flare's smoke still reads a little like a soft blob in the first second; the stick is lit
   pink by its own light. Next step: a proper soft smoke texture and a darker grip end.
2. Shot 5 (inside the sailing wreck) is very bright red when the flare is within a metre of the
   planks. That is physically right but harsh; consider a tighter gain floor.
3. Gameplay recordings are still to make (Godot `--write-movie`; no ffmpeg on this PC). The tour
   test can drive them: `tests/swim_tour_test.gd -- leg=all` with `--write-movie`.
4. LODs and visibility ranges are still not done; the staged reveal hides far stages, which helps.
5. The shark model is still the trial from the user's zip, **licence unknown, do not ship**.
6. Fish are still flat discs (marine-life gate).
7. Open decisions: the Worn tape default and the ship name "MERIDIAN TIDE / MONROVIA".

## Needs the user's decision

- Approve or reject the flare look and the darkness level (from the pictures).
- Approve the new depth (196 m) and line layout as story geography.
- VHS strength: keep the stronger look in the dive, tone it down, or extend it to the other rooms?
- 12 flares per dive: keep, fewer (more tension), or a hard fail when they run out?
- Shark: the licence or Sketchfab page for "BT Shark", or permission to buy a licensed model.
