# Trypanophobia and Scopophobia · Claude · 2026-12-21 · IN PROGRESS

Neither fear can be played yet. Nothing is registered in F9 and nothing touches the campaign.

**User's decision, 2026-12-21:** the people have no faces ("maybe just make them faceless? just focus on body behaviour"). This changes the director's
Scopophobia brief, which asked for ordinary faces, eye contact and blinking. Staring now comes from head, shoulders, hips and feet.

| Piece | Status |
|---|---|
| `tools/build_people.py`, twelve people in `game/assets/people/` (CC0 Blender Studio Human Base Meshes) | Prototype, seen in pictures |
| `game/scripts/rooms/people.gd` + `people_*.gdshader`: clips, walking pace, watching, planted feet that step round, sitting, two-bone reach | Prototype. Walking, staring, riding and sprinting seen in the street film's stills; sitting not yet checked |
| `game/scripts/rooms/scopo_kit.gd` + `scopo_*.gdshader`: houses, a home to walk through, trees, lawn, hedge, fence, bicycle, car, bench | Street, houses, trees, car and bicycle seen in pictures; the inside of the home and the bench not yet |
| `game/tests/people_look.gd` | Passes (pictures of all twelve) |
| `game/tests/scopo_people.gd`: walker, starer, cyclist, running man in one walk | Passes, 28 s film `docs/core/films/scopophobia-people-prototype.mp4` (no sound) |
| Hospital, needles, playground, pursuit, sounds, pause/reduced motion, F9 buttons, speed measurement, films | Not started |

Known faults: the gardener holds no hose yet; clapboard and roof lines shimmer far away; the street ends in an empty lawn. 1.2 million triangles and 2421 draw calls in one frame: join the house parts before adding the crowd.
Next: the user's view of the film, then the two rooms.
Rebuild people: `blender -b <human_base_meshes_bundle.blend> --factory-startup --disable-autoexec --python tools/build_people.py -- <project> [names]`, then import.
The base mesh file and the earlier version with faces are kept in `.wipe-check/core/people-sources/`.

## Turning round · Tested 21 December 2026

The user said people looked wonky when they turned. The hips used to swing first and the feet caught up; the library's stance also bent the knees and hunched the back. Now the feet do the turning (`face()` in people.gd), the hips follow them, and people stand upright. `tests/people_turn.gd -- shots x` passes: a standing foot moves at most 1 mm a frame. The street film shows the old turning and needs filming again.
