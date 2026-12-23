# Out of Reach underwater · Claude · 2026-12-18

Kept apart because Astra lists AI_HANDOFF, TODO, DEVELOPMENT_LOG, APPROVED_FEATURES and code-map in "Working now".
Merge into those files when they are free. Claude's "Working now" row is still open.

## Development log entry
Changed (status **Tested**; user approval of the result still open):
- One thing in view at a time; each leaves with a cave-like sound, and the next begins with a deep reverberant boom.
- Things arrive as a silhouette, then partly lit, then whole.
- Statue 1.7 km tall, 175 m ahead, wholly behind the mitten, mouth and hands. The flashlight reaches it.
- The red flare and the flashlight both lie inside the closed fist.
- Shark resculpted: pointed snout, underslung jaw on a real hinge, broad teeth, gums, longer gills, one continuous body. Smooth wet skin instead of stone.
- Real humpback calls. First from a NOAA recording the user allowed, since 23 December from a CC0 one ([source](../../tools/sources/cc0_freesound/SOURCES.md)).
- Fast white particles. Rust, algae, stone and barnacles on the big things.
- N switches to near-black water, T the flashlight, F a flare, G drops it.
- Textures with mipmaps and a shared noise block: the statue view went from 38 ms to 8.6 ms a frame.
Files: `game/scripts/rooms/dive/*` (new: `acts.gd`, `eye.gd`, `crust.gd`, `crust.gdshaderinc`, `eye_hide.gdshader`),
`game/assets/dive/*`, `game/audio/dive/*`, `tools/build_{monk,grin,relics}.py`, `tools/make_dive_audio.py`,
`game/tests/{dive_test,bodycam_test,swim_tour_test,dive_sheet,dive_cost,dive_film}.gd`.
Tests, all after the last code edit: `dive_test` pass (45 checks), `bodycam_test` pass (10), `smoke_test` pass, `m032_checks` 0 issues.
Speed, `swim_tour_test`, 1080p window with a 4K 3D view, RX 9060 XT:

| Part | Mean | 99th percentile | Worst frame |
|---|---|---|---|
| Leg 1 | 8.73 ms (115 fps) | 10.29 ms | 145 ms |
| Leg 2 | 7.93 ms (126 fps) | 10.63 ms | 144 ms |

Each leg is 6.1 min of game time in normal water. The full swim was timed before the new shark head. With it, the shark's stretch (470 to 560 m) averages 151 fps. Near-black water was not timed over a full swim.
Recording: `docs/dive/out-of-reach-deep.mp4` (1080p, with sound; a scripted swim past the shark, statue and eye, then a cut to the face on the way up).
Failed or untested: nobody has listened to the sounds, which are synthesised except the humpbacks. One hitch of about 0.15 s at the start of each leg.
Needs a decision: see below.

## Asked for by the user (for APPROVED_FEATURES, as requests; the finished look is not approved)
Brighter teal water darkening with depth; near-black option; flashlight and red flare; long, weaker, round light without a streak;
things growing with depth; low cello at big things; giant eye; one thing at a time; vanish sounds; boom between depths;
silhouette-first arrival; weathered surfaces; smooth shark skin; reshaped shark head; real whale recordings; a far bigger statue that does not cover the mitten or hands
("good proportion").

## Decisions for the user
1. Default water: teal (now) or near-black.
2. Playtest by ear with headphones.
