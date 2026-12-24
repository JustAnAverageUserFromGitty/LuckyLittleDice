# Moving like a game, and scares that belong to their fear

**Tested prototype** · 24 December 2026 · Claude · asked for by the user: "make sure that all phobias are related with what they player is experiancing and improve the look and how the player moves"

## What other games do, and what we took

| What they do | Source | Here |
|---|---|---|
| The mouse is raw: add up the events of a frame, no smoothing, never times the frame time | [Mouse input in Godot 4](https://yosoyfreeman.github.io/article/godot/tutorial/achieving-better-mouse-input-in-godot-4-the-perfect-camera-controller) | The picture turns exactly with the mouse. Our old lag of the neck is gone |
| Any difference between what the hand does and what the camera does must be avoidable. The same for bob and tilt | [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/avoid-or-provide-option-to-disable-any-difference-between-controller-movement-and-camera-movement/) | Mouse speed (40 to 260 %) and up/down swapped, in Settings and in the pause box of a room. Reduced motion as before |
| The camera imitates eyes, not a head. Its bob follows the speed | [Mirror's Edge, interview](https://www.gamedeveloper.com/design/the-philosophy-of-faith-a-mirror-s-edge-interview) | The body bobs, the look stays steady |
| Seeing one's own body makes one believe in it | [First-person perspective](https://www.gamedeveloper.com/design/making-the-most-out-of-the-first-person-perspective), [A Body in the Dark](https://www.gamedeveloper.com/game-platforms/opinion-diamond-in-the-rough---a-body-in-the-dark-) | His arms come up and pump when he runs |
| Horror keeps even the run slow, so that one does not outrun the fear | [Resident Evil 7, PC Gamer](https://www.pcgamer.com/how-resident-evil-7-saved-a-troubled-series/), [analysis](https://medium.com/@Urzashottub/you-cant-go-home-again-an-analysis-of-resident-evil-vii-4137976ece18) | He runs at most 2.95 m/s, for nine seconds |

No source gave measured walking speeds. Ours are chosen by feel and are Proposed.

## The keys

| Key | What he does |
|---|---|
| Shift | Runs. Out of breath after about 9 seconds, back after 6.5. The breath is the user's own recording |
| Ctrl or C | Crouches: lower, slower, quieter |
| Right mouse button | Careful steps, the lamp held still |

A row of keycaps shows them once, the first time he may walk in a 3D room, and always in the pause box. Rooms where he already runs for his life keep the speed they were tuned for. Narrow places barely allow a run.

Along a wall or round the workshop chair he slides on instead of stopping dead.

In the gentle version (reduced motion) nobody appears suddenly, the picture does not jump, the endless stairs are a flat corridor, and the arcade (MARCO) is not offered at all.

## Every scare against its fear

The question for each: what does this have to do with *this* fear? Before, all rooms drew from one common box: a face, a slammed door, a voice at the ear, steps, long fingers. The fingers are left only in F071, where the user asked for them.

| Fear | Was | Is now |
|---|---|---|
| TRYPANO, needles | face, slam, ear, steps, rush, glimpse, long fingers | a member of staff with a syringe seen for a moment, a tray falls, a syringe rolls to his feet, a point before his eye, drops that get faster, wheels of a trolley behind him, a glove snaps |
| F095, mirrors | slam, ear, steps, glimpse, long fingers, a moved thing | a tap from behind the glass, a reflection that moves late, somebody behind him only in the mirror, glass that cracks as he passes |
| F002, shadows | face, slam, ear, steps, a moved thing | his shadow is late, a shadow without a body crosses, a huge one rises over his |
| F051, endless stairs | a stranger's face, slam, ear, steps, rush, a far scream | a face in his own clothes, steps and a rush on the stairs, a ball that comes down the stairs, doors shutting floor by floor, a cry far below |
| F071, tight spaces | steps, glimpse, a moved thing | the ceiling settles and dust falls, the shelves lean in, a lock turns |
| MARCO, mannequins | slam, glimpse, a moved thing | a figure under a sheet that is nearer each time, one that starts to move |
| F032, dolls | steps in boots | small porcelain feet |
| F094, F001 | | kept: steps, a glimpse, a slammed door belong to being afraid of fear and of the dark |
| F013, F031, F042, F014, F065, SCOPO, M008, ROUTE9 | | have none of these random scares, or only their own |

Code: `rooms/frights/` (one file for each fear, on `own.gd`), `rooms/tempo.gd`, `core/look.gd`, `core/key_row.gd`. Tests: `fright_test -- ROOM [just KIND] [gentle] [shots x]`, `move_test -- ROOM [shots]`.
