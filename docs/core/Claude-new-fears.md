# Two new fears and harder hits · Claude · 2026-12-21

The user asked for more phobias, and for jumpscares that are louder, hit harder and leave the creature to the player's imagination.
Status: **Tested prototypes, F9 only** (PHOBIAS buttons). Not in the campaign. Nobody has judged them by eye and ear yet.
`AI_HANDOFF`, `DEVELOPMENT_LOG` and `TODO` were listed by Astra during this session, so the notes are here. Please copy them over.

## The rule behind both
The creature is never shown. The player gets one honest piece of evidence, and it follows a rule they can work out. The room goes silent. Then one hit, cut off dead.

## F002 · Sciophobia · Borrowed Shade (`rooms/f002.gd`)
A lamp repair shop. Someone has chalked round every shadow on the wall. The player slides a work lamp until the shadows fit, then stands on a cross to fit their own. One outline is left over.
- What fills it has a body that only casts a shadow. The floor where it stands is empty.
- Its shadow obeys the lamp: bigger means nearer the lamp, so nearer the player's back. It moves when the player looks away, or in a blink of the lamp if they won't.
- Turning the lamp off is worse. The player has to turn it back on.
- Ending: only the player's own shadow is left. It turns its head and lifts its arms by itself.
- Outlines are made from the real shadows, so moving a prop moves its chalk line.

## F065 · Phonophobia · Through the Wall (`rooms/f065.gd`, in the house from F095)
Three knocks on the bedroom wall. The player knocks back, any number, any rhythm. It copies the exact timing, then adds one, then answers before he has touched the wall.
- With an ear on the wall: breathing, dragging, nails, and something passing the lamp behind him. Then his own rhythm, from the bed.
- There is a shape under the cover. He pulls it back: nobody. The lamp goes out, and the rhythm comes round the room one knock short.
- He turns on the lamp and the cover is standing beside it. The light goes before he sees a face. The missing knock is the hit.

## The hit (`rooms/shock.gd`, sounds from `tools/shock_sound.py`)
`build()`, `hush()`, `strike(kind)`: silence first, then a low, short, stereo hit with a camera jolt. The sound slider applies. Pause holds it.
Reduced effects or the gentler version: one soft low note, no jolt, no lunge.

| Where | Before | Now |
|---|---|---|
| Marco Polo, caught | cut to black in silence | same cut, with the hit in the dark |
| Mirror (F095), the hand | cut to the table after half a second | hit, then 1.75 s before the table |
| Workshop (F001), the figure | distant metal at -12 dB | a hit under it, a little below full. It still only passes |
| Warning Email, the face | scream only | the hit under the scream, cut off with it |

Bathophobia is untouched, as decided. Stairs (F051) has no scare, and none was added.

## For Astra
- `hall.gd` is in your area and was not listed. I added one line in `_breach` (normal play) and a small block in `_reveal` (the F9 peripheral version). Please review.
- `hall_test.gd` already failed on the unchanged `hall.gd`: it read the room before the loading cover lifted. It now waits for the room. Classic and peripheral pass.
- `house._throw` takes an optional second value. `house_wall.gdshader` fades threads finer than a pixel, which removes the swimming lines on bed linen in F095 too.
- The "Usual areas" table in AI_HANDOFF has a stray empty row above it.

## Decisions for the user
Campaign entry for either fear, final names, and whether the hits are loud enough on headphones.

## Tests, all after the last game edit, in disposable profiles
- PASS `hall_fears_play`: F002 (normal, gentle, stare + pause), F065 (normal, gentle, pause). Each plays start to finish with real keys. Checks one hit only, that Escape holds it, and that the dice table is unchanged.
- PASS `phobia_menu`, `kit_test`, `hall_test` classic and peripheral, `hall_audio_test`, `house_play` normal and gentle, `marco_room_test`, `email_play` normal and gentle, `fear_test`, `f9_test`.
- Loudness from the films: the hit is -12 to -13 dB (loudest tenth of a second). The quiet just before it is -42 dB or lower. The loudest knock is -19 dB, footsteps in F002 mostly -24 or lower.
- Speed on this PC at 1080p: 1.5 to 2.6 ms a frame. Worst single frames 33 ms (F065) and 17 ms (F002).
- Not checked: listening by a person, headphones, a slower PC, a packaged build. The new hits in F001, F095, Marco and the email were tested for running, not measured for loudness.

Films: `films/fear-F002-shadows.mp4`, `films/fear-F065-wall.mp4`.
