# Hands that touch things · Claude · 2026-12-21

**Status:** Implemented. Tests below. Not yet judged by a person.
**Request:** "MAKE handmovement mek them natural they are all jst same postition and many of them clip through the world which is impossible"

## What was wrong

- Every grip was one fixed pose, put near the object. Nothing knew where the object's surface was.
- The hand went from hip to target in a straight line, through table edges and counters.
- Beyond arm's length the hand simply came off the thing. Picked-up objects floated with no hand at all.
- His heavy steps shake the view, and a hand on a lever shook along with it.

## What happens now

| Part | File |
|---|---|
| Feels the real surfaces. The palm comes to rest on the surface, and each finger closes joint by joint until that joint touches | `game/scripts/rooms/touch.gd` (new) |
| Solves each grip on a background thread. Slightly different tilt each time. Hand travels with what it holds. Lifts first, then reaches. Hops over things in the way. Leans when it is far. Steps do not shake a gripping hand | `game/scripts/rooms/worker.gd` |
| Fingers close at their own pace, sleeve swings round obstacles, shoulder follows a long reach | `game/scripts/cinema/arm_motion.gd` |
| Picking up: he steps closer, bends down and takes it. Wide things between two palms, small things from above. Cartons are taken square | `game/scripts/rooms/loose.gd` |
| Own grips: lamp pole, light cord, brake, crank, rail (holds one place, then the next), trunk lid, box lid, door lever, sign card (thumb and finger), curtain rope (hand over hand), cupped hands at the sink | `f002 f014 f071 f094 f095` |

## Using it in a new room

`reach_for(side, point, where_he_stands, {...})` as before, plus:

- `with`: the Node3D he takes. The hand then travels and turns with it. **Move that node before `hand(dt)` in the frame**, or it runs a frame ahead of the hand.
- `clutch(u)` 0..1 loosens the fingers in between. `other(u)` returns the second hand's plan. `clear` keeps a hand that far off the surface.
- `fingers` of .3 or less means a flat hand. Its surface is checked every frame.
- `pinch` and `wrist` in `shape`: something thin between thumb and first finger.
- `no_touch` as metadata on a node makes it unfelt.

**Engine trap:** `TriangleMesh.intersect_segment` misses very small triangles on short segments (4000 of 4000 against a 34 mm pole, 0 of 4000 at ten times the size). `touch.gd` therefore feels everything enlarged a hundred times. Do not use the engine call at real size for finger work.

## For Astra

- `hand_contact.gd` was not touched. The rig is still `hands.gd` and was not duplicated.
- `arm_motion.gd` is shared with `boat_take.gd` and `dressing_room_v1.gd`. The only change they feel is the shoulder following a reach that is longer than the arm.

## Where it stopped (usage limit, 2026-12-21)

The finger check had missed thin objects until the enlargement fix above, so older clip counts are too low. Do not quote them.
Frames with a bone inside something. "Old" is the code from before this work, measured with the corrected check:

| Room | Old | Now |
|---|---|---|
| F002 | 47 of 242 | 20 of 271 |
| F065 | 1 of 211 | **18 of 218, worse: see below** |
| F071 | 993 of 1514 | 114 of 1542 |
| F094 | 140 of 447 | 34 of 624 |
| F095 | 913 of 2506 | **524 of 2517**, breakdown in `.wipe-check/core/cl_t95.log` |
| F014 | not re-measured | 210 of 8775, breakdown in `.wipe-check/core/cl_t14.log` |

Open:
0. F095 is the largest remainder. Start there.
1. F065, phase `lifting`: fingers go into `SubViewport/18`. Not looked into.
2. F071: thumb on the switch (`wait`), fingertips on the shelf (`squeeze`). F094: sleeve against the rope.
3. A full test round was started after the last code edit. Results are the `cl_t*.log` files in `.wipe-check/core/`. Read them before calling anything Tested. The dive (`dive_test`), speed and old/new film were not run.
4. Picking a ball off the floor: at that moment the open sleeve ends could be seen in F094 and one arm looked wrong in F065. Not fixed.
5. F051 has no arms. Not added.
6. code-map lines not written. The "Working now" row in AI_HANDOFF.md stays until this is finished.

**Test round finished, 2026-12-21.** 28 of 28 runs passed after the last code edit, no script errors: F002, F065, F071, F094 (normal, gentle, pause), F002 stare, `house_play` (normal, gentle, odd), `shaft_play` (normal, gentle), `hall_loose` (F002, F014, F051, F065, F071, F094, F095, MARCO), `kit_test`, `hall_body_look`.
These tests do not fail on clipping. Clip counts of this round: F002 15 of 271, F014 210 of 8775, F065 18 of 218, F071 83 of 1542, F094 36 of 624, F095 524 of 2517. Still not run: `dive_test`, speed.
