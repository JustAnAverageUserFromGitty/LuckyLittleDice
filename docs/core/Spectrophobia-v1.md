# M038 · Spectrophobia · Next in the Mirror

**Frozen on 2026-12-19 until playtesting.** What the original design asked for and this does not have: [Spectrophobia-gaps](Spectrophobia-gaps.md).

**Tested prototype · Claude, 2026-12-19.** Playable from start to finish through F9 → FEARS → Mirror. Not in the campaign. No person has played it or listened to it yet. Nothing here is approved as story.

[Film of a full run](Mirror-encounter.mp4) (2:34, recorded from the game) · [Pictures](Mirror-encounter.png) · the earlier prototype: [film](Mirror-man.mp4)

## What happens

| Stage | The player | The glass |
|---|---|---|
| A · Ordinary | Switches on the table lamps. Finds the drawer locked | Honest. Every object, lamp and hand movement matches |
| A · Useful | Finds the key. It hangs behind the locker and can only be seen in the mirror, so he reaches round and watches his own hand in the glass | Honest. This is where trust is earned |
| B · Small errors | Takes June's drawing, on the back of his playtest log. She wrote it backwards. Holds it to the glass to read it | The clock says 11:58. One bulb has failed. The locker stands open. He moves 0.14 s late, later 0.24 s. No line mentions any of it |
| C · Needed | Sees a second chair in the glass that the room doesn't have. Carries a crate of old builds to that spot | Shows where the chair goes, then who sits in it |
| D · On his own | Must open the drawer he doesn't choose. Finds Bo, and sits him on the crate | He points first. The lamps on his side burn brighter. After Bo is seated he stays bent over the chair while you walk away, then looks up at you |
| E · Conflict | Reads the slip, "4,812 / PLAYTESTS" | He has turned his back |
| F · Climax | Gets down beside the empty place | He looks round, gets down too, looks at the chair, then at you. The lamps cut. He is at the glass with his palm on it, looking past you at the door. They cut again. He and Bo are gone, his door is open, and a handprint is left |
| G · Way out | Opens his own door | Shows the room without him in it |

The player ends by doing what the reflection did: leaving the table.

## Canon it leans on, and what is new

Already in the game: June "drew another chair on the back of dad's paper" (tape 006). She wanted "the one where you sit down and play with me" (tape 014). "There's no second chair. There never was." (the Christmas memory). 11:58 PM. 4,812.

**Needs Max's yes.** These are my choices, not approved story:
1. June's drawing itself: two chairs, and "SIT DOWN AND PLAY WITH ME" written backwards.
2. The second chair exists only in the glass, and he makes one from a crate.
3. The reflection leaves through the door with Bo, and the player follows alone.
4. The clock in the glass stopped at 11:58.

## Dialogue for review

Removed: "That light is only in the glass.", "He moved first.", "There was never a handle there.", "He already knew I'd pick that one." and the caption naming the right drawer. They explained the trick before the player could find it.

Kept: "I counted every game. Did I ever sit with her?"

New, always heard: "One drawer. Then back to work." · "Locked. I hung the key up somewhere."

New, only after 25 to 45 seconds without progress:
- "The switch is on the table."
- "Left side. Second drawer down."
- "I can't see it from here. The glass can."
- "She writes backwards when she's excited."
- "There's one more chair in there than in here."
- "He's got that side." In the gentle version: "In there, the lamps only reach one side."
- "He has a place already."
- "Not the one he wants."
- "There's room next to it."
- "The door."

## Research and what it changed

| Source | Finding | Used here |
|---|---|---|
| P.T. ([Press Start essay](https://press-start.gla.ac.uk/index.php/press-start/article/download/121/78), [Wireframe](https://wireframe.raspberrypi.com/articles/the-lasting-influence-of-hideo-kojimas-p-t)) | One familiar corridor changes a little at a time. The fear comes from the familiar turning strange | One small room. The same few objects are learned first and changed later |
| Layers of Fear ([developer article](https://gamedeveloper.com/audio/terrifying-players-with-unstable-level-design-in-i-layers-of-fear-i-)) | Changes fire by position or by where the player looks. Players adapt and walk backwards to keep things in view | Small changes happen only while that spot can't be seen. The chair, Bo and his turned back also have a fallback: if the player never looks away, the lamps blink and it is done |
| Visage ([interview](https://wccftech.com/visage-interview-pt-influence-next-gen-ports-future-plans/)) | The team first wanted no direction at all and learned from Early Access | Silence first, one hint per stage after a long wait |
| SOMA ([Frictional on design](https://pcgamesn.com/indie/somantics-design-philosophy-frictionals-soma)) | Themes should be carried by what the player does | Making the chair and getting down beside it are the story |
| Silent Hill 2 ([the mirror scene](https://kotaku.com/james-might-actually-be-looking-at-you-in-the-silent-hi-1844675881)) | Players have argued for years about where James is looking. The artist says the theory is wrong | Where he looks does the work. He watches you, then looks past you, and nobody comments |
| Delayed sight of your own hand ([2010 study](https://link.springer.com/doi/10.1007/s00221-009-2028-6), [2012 study](https://link.springer.com/doi/10.1007/s00221-012-3224-3)) | Detection starts at roughly 0.1 to 0.2 s, depending on the task | The reflection's lag rises from 0.14 to 0.24 s: from barely there to noticeable |
| Faces in dim mirrors ([2023 review](https://uhra.herts.ac.uk/id/eprint/10250/1/1_s2.0_S105381002300017X_main.pdf)) | About 58% of people report strange faces after long gazing in low light | The last scene asks the player to sit still and look |
| Mirror cameras ([Lengyel](https://terathon.com/lengyel/Lengyel-Oblique.pdf)) | The near plane must lie in the mirror or things behind it leak in | A flat mirror facing one axis allows an exact off-axis view with no special projection |

I read search summaries of these, not every full text.

## The mirror

- A second camera in a SubViewport renders the same room from behind the glass. Measured error against real mirror geometry, from four standing points: **0.0 pixels of 1920**. Nothing behind the glass leaks in.
- The old prototype applied the picture's tone twice, which flattened the face. The glass now passes linear light and the room's camera grades it once.
- Normal and supernatural are separate. `rooms/looking_glass.gd` is only an honest mirror plus four tools: things on one side only, late replay, "can the player see this spot?", and "change this when they can't". Everything strange is in `rooms/f095.gd`. Any later room can use the mirror.
- The room and its reflection can be lit separately. While they are lit alike they share lamps.
- Works with Clean, Tape and Worn tape. The tape keeps its look but runs finer with about 60% less grain in this room only (`clean` in `hall_camera.gdshader`, off everywhere else).
- **Speed:** 8.9 ms a frame with the glass in view, 7.2 ms facing away, worst 12.7 ms. The 3D view was 3840 × 2160 on this computer. The old prototype took 3.2 ms. The extra goes to the detailed materials and the second view. Untested on weaker machines.

## Gentle version

Used when motion is set to gentle or flashes are off. The man, the lamp cuts and the sudden moment are left out. The puzzles and the discovery stay. The lamps in the glass show which drawer to leave. Near the end the light goes down slowly, and when it returns the door in the glass is open. An empty mirror could be unsettling in its own way, so this needs a real player's opinion.

## Tests, all after the last edit

| Test | Result |
|---|---|
| `mirror_play -- F095 look` full route with a wrong drawer first, pause twice, board restored | PASS |
| `mirror_play -- F095 odd` door tried early, key found before the drawer, glass stared at for 15 s; mirror accuracy | PASS |
| `mirror_play -- F095_gentle` no man, full route; mirror accuracy | PASS |
| `mirror_play -- F095 film` at a person's pace | PASS, 147 s in the room |

After it, because the tape shader is shared: `hall_test classic`, `marco_room_test` and `alpha_test MARCO` PASS.

Before the last small door fix: `alpha_test` F014 and F051, `alpha_menu`, `smoke_test` and `maker_cost` all finished without errors. Each route test also checks avoidance, that a preview gives no completion, and that dice, score, coins and held dice return unchanged. Leaving, closing and saving mid-room use the shared room code, which I did not change.

**Not tested:** a human player, listening, other computers, a packaged build.

## Against the prototype

| | Prototype | Now |
|---|---|---|
| Time before something strange | About as soon as you press E | After lamps, drawer and key |
| Is the mirror needed? | No, a caption gave the answer | Yes: key, drawing, chair, Bo, both drawers |
| Player actions | 5 | 17, or 18 with the first locked try |
| Ending | Step away from the slip | The reflection leaves, then the player does |
| Room | Plain boxes | Modelled furniture, worn paint, lamps, clock, clutter |

**Does it still work once you know?** My judgement, not a test result. The surprise at the glass works mostly once. The drawer side is random, but after one visit the rule is known. What should last is spotting the silent changes, which many players will miss the first time, and the "he stays" and "he gets down" moments, which depend on watching and not on surprise. The weakest part on a second visit is the key, which is always in the same place. Moving it between two hiding places would be the cheapest fix.

## Known weak spots

- The man's face and hair are still below the quality of the room.
- Distant details in the glass are small, such as the clock. On Worn tape they may be missed completely.
- The opened drawers stay open for the rest of the scene.
