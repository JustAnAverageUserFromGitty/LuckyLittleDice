# The whole story, two new fears, and what was learned from Fears to Fathom · Claude, 23 December 2026

**Status:** tested prototypes on branch `feature/phobias-round-2`. The user decided the four points marked "decided". Every new line of text is Proposed. No person has played any of it yet, and nobody has listened to the new sounds.

## Decided by the user, 23 December

1. All finished 3D fears are part of the main story, in the order of its chapters.
2. The story ends with the father going after June. He is too late, and nothing is shown. Then Pip lets go, and the next time the table is empty.
3. No question before a fear (later the same day). It comes out of the dice game with one line from Pip. [How, and what became of the lag](Claude-smooth-ways-in.md).
4. New fears follow Astra's script: spiders and dolls (`docs/phobia-design-bible.md`, F042 and F032).
5. Good CC0 files may be downloaded without asking. Anything that isn't CC0 still needs a yes.
6. "TAKE NOTES AND COPY THAT FEELING" about Fears to Fathom. Its methods only, not its scenes, sounds or models. [Notes](../scare-notes-fears-to-fathom.md).

## The order

Measured by `story_route.gd`, a player who never stops to think and takes five minutes for each fear. The whole story takes about 2 h 45 min that way. A person will need longer.

| Minute | Fear | Room |
|---|---|---|
| 4 | The hall | F001 |
| 12 | Sciophobia, shadows | F002 |
| 23 | Scopophobia, being looked at | SCOPO |
| 35 | Thalassophobia, the boat | M008 |
| 49 | Marco Polo | MARCO |
| 63 | Phonophobia, sounds | F065 |
| 75 | **Pediophobia, dolls (new)** | F032 |
| 83 | Spectrophobia, mirrors | F095 |
| 97 | Trypanophobia, needles | TRYPANO |
| 111 | **Arachnophobia, spiders (new)** | F042 |
| 121 | Claustrophobia | F071 |
| 131 | The stairs | F051 |
| 144 | Bathophobia, the depth | F014 |
| 153 | Phobophobia, the theatre | F094 |
| 162 | **January 9 (new), then his goodbye** | ROUTE9 |

The debug switch "Campaign test" in F9 keeps its old 20 to 30 minute numbers and its five fears.

## January 9, Route 9 (`rooms/route9.gd`)

He sits at his desk with his headphones on. He takes them off, finds June's bed empty and her footprints at the door, and follows them across the snow to the road. The car, the accident and June are never shown. Back at the table comes the ending "Somebody Came" (`endings`). Next time, nobody sits at the table, and JUN gives the number 4,813. After his last line the button "Go" closes the game.

## Tension Map, spiders (`rooms/f042.gd`, F042)

- **Chore:** he waters June's five plants in the greenhouse, shuts the vents and wants to go in before it rains.
- **What it does:** threads are tied to everything he has to touch. If one shakes, she comes to look. He lets them go in the right order.
- **Never shown whole.** Legs, a shape behind wet glass, the weight on a thread.
- Files: `f042_glasshouse.gd` (place), `f042_silk.gd` (threads), `f042_legs.gd`, `glass_fog.gdshader`, `silk` sounds by `tools/greenhouse_sound.py`.

## Joint Custody, dolls (`rooms/f032.gd`, F032)

**Replaced on 24 December, night, at the user's wish: 35 dolls instead of somebody who lifts the roof.** What happens now is in the [log](../DEVELOPMENT_LOG.md), why in the [notes](../scare-notes-by-fear.md). The chore and the puzzle below are the same, "The moment" is not.

- **Chore:** he carries three of June's boxes to the attic and puts June's mother, a doll, to bed in the little house.
- **Puzzle:** the little house and the attic are the same place. What he moves up here has moved in there. `f032_judge.gd` proves that every right arrangement is accepted and no wrong one.
- **Wrong and never mentioned:** the little house already has each box, and there is somebody under a sheet beside the hatch after the second one.
- **The moment:** somebody lifts the roof of the big house, the way he lifted the little one.
- Files: `f032_attic.gd`, `f032_outside.gd`, `attic_wood.gdshader`, `doll.gdshader`, `tools/build_doll.py`, `tools/attic_sound.py`. The doll was shaped from a CC0 body by Blender Studio.

Both have a gentle version (no hits, slower, no chase), pause, and can be lost and tried again.

## One wrong thing each for three older fears

| Fear | What | Gentle version |
|---|---|---|
| Scopophobia | the man from the playground stands across the road when he opens his front door, and is gone once he looks away | not there |
| Trypanophobia | somebody in white at the end of the corridor until the first lamp fails. The waiting number changes to 014 | only the number |
| Marco Polo | the balls lie in a row before the door, and one "Polo" nobody called for | same |

## Speed

**Newer numbers and the rest of the lag: [Claude-smooth-ways-in.md](Claude-smooth-ways-in.md).** What follows is from the night before.

The room for the next fear is made while the player rolls dice. On a new computer that made the table stand still for 2.0 s once, and for 0.2 to 0.8 s in most rooms.

- The first real skin makes the graphics card build its programs a second time. `core/first_skin.gd` shows it a piece of skin while the game starts.
- Eleven rooms are now built in many small steps (`await breathe()`), and big models are read from the disk in the background (`core/room_prep.gd fetch`).
- The exported game takes its shaders with it (`shader_baker/enabled` in `export_presets.cfg`). This only works when Godot exports with a window, so `tools/alpha_build.ps1` and `demo_build.ps1` no longer use `--headless`.

| Longest standstill at the table while a room is made, 1080p | Before | After |
|---|---|---|
| Very first launch, spiders | 2.0 s | 0.4 s (exported game) |
| Very first launch, dolls | 0.6 s | 0.4 s (exported game) |
| Very first launch, the start picture | nothing | 0.4 s (exported game) |
| Later launches, the shadows | 0.8 s | 0.3 s |
| Later launches, Marco Polo | 0.8 s | 0.3 s |
| Later launches, the depth | 0.7 s | 0.2 s |
| Later launches, spiders | 0.4 s | 0.2 s |

In play both new rooms need about 6 ms a picture at 1080p (one PC, RX 9060 XT). Video memory is 735 to 775 MB inside and 315 MB after leaving.

## Tests

All on 23 December, after the last change to the file they test, unless it says otherwise.

- **The story:** `story_route story` PASS (every fear comes, in order, nothing left over). `story_rooms story` PASS for all twelve rooms made ahead, plus F001, M008 and January 9 with the goodbye. `campaign_route study`, `campaign_state`, `endings_two_test`, `tour_test` (39 steps), `phobia_menu`, `all_scripts` PASS.
- **Spiders:** `f042_play` whole and gentle PASS. Caught, and in the wrong order: PASS before the last changes to loading and light. `room_pause` PASS before them too.
- **Dolls:** `f032_play play` PASS. `f032_judge` PASS (27,938 arrangements, 724 right, no disagreement), gentle, caught and `room_pause` PASS before the change to loading.
- **January 9:** `route9_play play` PASS, 114 s.
- **Older rooms, played from start to end after their building was split:** `house_play`, `shaft_play`, `hall_fears_play` F002 and F065, `hall_safe_play` F071 and F094, `trypano_play x`, `scopo_play shots`, `marco_room_test` PASS. The gentle versions of needles and Scopophobia: first part only. `alpha_test F051` PASS.
- **Weak graphics part** (built into the processor, 1080p window, picture drawn at 45 percent): dolls 21 to 30 ms a picture. Spiders were 30 to 43 ms. Leaves outside no longer cast shadows and the trees have half as many, which took the card's time from 40 to 26 ms.
- `stage_checks`: everything passes but the two questions about see-through windows, which the hidden test screen cannot answer. One check still looked for a hand that fades, and since the new hands it is hidden instead. The check was corrected, not the game.

- **The exported game** `builds/DiceAlpha`, rebuilt after the last commit of code: starts from an empty profile, and `story_rooms` F002 F032 F042 F014 ROUTE9 PASS on its own file.

## Open

- The lines, June's notes and the name of the new ending are Proposed.
- Why June went out that night is told in two ways (the cat, and her plan in the diary). [Continuity](Continuity.md) has Astra's suggestion.
- One PC only. No ears, no human player.
