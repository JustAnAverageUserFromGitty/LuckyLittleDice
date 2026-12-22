# Release 004 · Alpha review
18 December 2026 · Astra · Six playable routes. Only the workshop is in the default campaign. The studies are isolated F9 previews. Approval of the entry at Round 10 does not approve a creature design, reward or story order.

[Watch the 19-second stairwell test](Almost-There.mp4) · Godot recording with automated turns and position changes. The extra 100 transitions at the end are a logic stress test, not 100 walked flights.

## Play from a disposable slot
Open F9 at the dice table. Find **FEARS** in the left column and **CORE TESTS** on the right. Use WASD to move, the mouse or left and right arrows to turn, E to interact and Esc to pause. L leaves from pause in the shared rooms. The boat has its own controls.

| Route | Where to start | What to try |
|---|---|---|
| Workshop · Tested | Round 10 or F001 → Try 3D room. Toggle Workshop peripheral before entering for M036. | Follow chores, use H for a hint, fetch water and stop when the crickets stop. Compare the [original approach](Approach.png) with the [doorway](Doorway.png) and [stationary reveal](Reveal.png). |
| Out of Reach · Tested entry | Arm next shop in F9. | Boat, mitten search, return. Claude owns dive and cinematic files. This pass tested the entry, cancellation and completion callback. The full current dive has Claude's separate 32-check report. |
| Marco Polo · Prototype | Marco room. Enable Marco echo relays for the second objective. | Original route powers three machines and returns to the entrance. Echo route uses M or optional speech, turning toward the answer and pressing E twice from positions at least four metres apart, then returning to the entrance. M calls Marco even up close. N simulates an audible sound. K closes a live microphone for this visit. [Echo](Echo.png) |
| Spectrophobia · Tested prototype | Mirror | Rebuilt on 2026-12-19 as a [full encounter](Spectrophobia.md) ([film](Mirror-encounter.mp4)). The earlier version: [reflection](Mirror.png), [slip](Slip.png). |
| Bathophobia · Prototype | Shaft | Rebuilt on 2026-12-19 as a [full encounter](Bathophobia.md) ([film](bathophobia/pull-the-line.mp4)). The earlier version: [shaft](Shaft.png), [slack](Cable.png). |
| Apeirophobia · Prototype | Stairs | Remember the chalk at 04, descend, turn around and transfer it on the matching side. Repeat through three copies and open the original door. [Stairwell](Stairs.png) · [Landing](Landing.png) |

## What the comparison can answer
- **Workshop.** The original could show a figure during repeated lamp failures. The variant checks two real doorways at intervals, caps sightings at two, substitutes quiet or spatial foley and drops the rush sound. Standing still remains a valid response. Compare player anticipation, missed sightings and navigation trouble. The preliminary feedback came from individual players.
- **Marco.** Machines are easy to explain and support free exploration, but players can ignore sound. Echoes make listening necessary with matching direction text for quiet play. Timing and repeated calls could frustrate players. The laptop, mechanical seeker, catch and exit remain shared. Neither objective is final.
- **Mirror.** A second camera costs an extra render pass. It allows a real viewpoint change and reflection-only objects. Since 2026-12-19 the man is rigged and the player uses his own hands ([film](Mirror-man.mp4)). Face, desk detail and cue readability need human review. 
- **Shaft.** The room exaggerates depth through geometry and a peripheral shader. The cable stays measurable. Brake timing, lighting and perceived discomfort need review.
- **Stairs.** Four physical flights are reused. A duplicate landing and transferable marks test recognition without requiring a procedural building. The three transfers may become repetitive. Test whether players remember the plaque or guess by trial and error.
- **Boat.** Preserve the deliberate version. Proposed shorter comparison would remove empty travel between existing landmarks only. Claude added the shorter variant on 2026-12-19: a tide through four empty stretches, 6.5 minutes against 9.1, off by default. Claude retains ownership. The last cinematic frame and first controllable frame should share water, sky and moonlight parameters before the existing depth gradient takes over.

## Marco Polo · Tested prototype

**2026-12-19:** the walk was rebuilt with planted feet and loose limbs ([film](Mannequin-walk.mp4), [steps](Mannequin-steps.png)). The older film below shows the previous walk. The balance trial below gave the same result with it: 22 of 24 caught, 30.6 m a minute.

[Watch the 10-second Godot capture](Marco.mp4) · [Sight line](Observed.png) · [Reply](Reply.png). The camera and first approach were staged in `alpha_watch.gd`. The actual mannequin stayed still 5.3 m from the camera, advanced two metres while the camera turned away, then stopped again. The call in view still received a reply. Audio uses the existing two-note placeholder and a caption until the player records Polo.

The mannequin starts behind the machines. Five rays from the camera test the head, trunk, shoulders and lower body against solid arcade geometry. One clear sample in frame freezes the pose. A separate sight check lets the mannequin pursue a player it sees. Audible non-command input gives it a displaced search point from the time of the sound. Silence and whispers give no new sound clues. Pausing clears pending sound reports. Never store audio. Speaker protection masks input during a reply or mechanical step and its short tail, so real speech can also be missed there. An unusually late recognition result could arrive after the 1.05 s classification window.

### What changed after testing

In the earlier simulation repeated calls stopped the approach, with zero catches versus 15 of 24 in silence. Removing the movement hold and shuffling patrol visits across real aisles made the routes independent of calls. The current `alpha_balance.gd` uses seeds 771–794 and four stationary positions, up to 90 seconds each, with creature sight enabled and no player gaze.

| Trial | Caught | Time with reply playing | Mean distance from last reply |
|---|---|---|---|
| Silent | 22/24 | 0% | — |
| Request every 0.3 s, merge overlaps | 22/24 | 50.6% | 0.51 m |
| Same calls, wait an extra stride for repeated answers | 22/24 | 32.7% | 0.76 m |

All three averaged 30.7 m travelled and seven audible steps per active minute. The extra wait improved uncertainty by only 25 cm and slowed the response, so it remains a test variant. A reply marks a place at the moment of speaking. It does not follow the creature. Repeated calls still give good bearings. The trial measures location accuracy and exposure, not whether listening makes a moving player's route too easy.

Unbroken sight holds indefinitely. The logic test held for 24 s. The rendered test checked a broken view and a blocked view separately. Standing still earns no progress in either objective. Players could still backpedal while watching. Compare completion times and time spent staring in voluntary playtests before adding constraints.

## Continuity · M014 and M016
June played 4,812 runs. The Maker built the game from her drawings. June's desire for time together and his reliance on engagement counts are different interpretations of that time. Pip can care for the player while mistaking another round for companionship. The slip, shaft and stair dialogue are proposed fragments of reconstructions. They do not establish a literal mine visit, a new event in June's life, a change to her mother's history or an answer about Pip's consciousness. The three return lines are transient. No new story credit, order, reward or ending is assigned.

## Reproduction and limits
Run one Godot 4.8 test at a time with the renderer, dummy audio, 30 fixed frames per second and a fresh profile under `.wipe-check/core/`. Both APPDATA and LOCALAPPDATA must point to the disposable directory. The tests use `user://test_save.json`.
- `hall_test.gd` with classic and peripheral covers Round 10, clues, silence, the return and the dark dice hand. `core_live.gd` entry exercises M008 callbacks and independent scheduling controls.
- `marco_room_test.gd` checks the original machines, caught route, laptop and keyboard. `alpha_test.gd` with MARCO checks two responses, turning the wrong way then aligning, returning to the door and restoring the board.
- `alpha_menu.gd` checks F9, switches, cancellation and no completion award. `mirror_play.gd` with F095, and `alpha_test.gd` with F014 or F051, and their `_gentle` variants checks avoidance, pause, objectives and return. In the stairs test, mesh counts stayed at 156 standard and 117 gentle after three walks and 100 simulated transitions.
- `marco_test.gd` passed ten offline speech trials using two synthetic voices. Each Marco was recognized without a noise clue. Market, Hello there, Taco and Polo each gave one clue per voice. Quiet, whisper, delayed location and masked feedback passed at controlled input levels. No physical microphone, subjective audio or live-player fear test was performed.

## Evidence and limits
- Godot 4.8, isolated profiles, dummy audio driver. Existing room kit supplies the camera, audio bus, transitions, pause, inputs, accessibility and board restoration. No external plugins or assets were added. Screenshots are runtime frames.
- The workshop comparison uses the uncertainty principle discussed by [Frictional Games](https://frictionalgames.com/2019-10-9-years-9-lessons-on-horror/). [Rosenholtz's peripheral vision review](https://www.annualreviews.org/content/journals/10.1146/annurev-vision-082114-035733) motivates testing silhouettes and movement. Camera angle is only a proxy for gaze. Neither source validates the chosen timing or fear level.
- [Godot Camera3D](https://docs.godotengine.org/en/stable/classes/class_camera3d.html) and [SubViewport](https://docs.godotengine.org/en/stable/classes/class_subviewport.html) informed the reflection projection. The [GDC account of Antichamber's iteration](https://www.gdcvault.com/play/1020586/Antichamber-Three-Years-of-Hardcore) supports testing a small puzzle before expanding it.
- Automated checks cover logic and rendered play. They cannot establish emotional impact, human comfort or real microphone quality. No claim of a finished six-encounter campaign.
