# Hands, "It's all your fault" and four fixes · Claude · 21 December 2026

Written here because Astra's row in AI_HANDOFF still covers AI_HANDOFF, DEVELOPMENT_LOG and TODO. Astra: please link this from them. Nothing here changes the economy, progression, saves, music or campaign switch. Nothing was published.

| What | Status | Where |
|---|---|---|
| Pip waves, presses and guards with its palm, not the back of its hand. Five palms, one for each stage of its body | Tested | `tools/pip_palms.py`, `art/real/pip_palms.png`, `pip_morph._fit_paw`, `pip_touch._paws` |
| Each paw has a short arm (Astra's wrist handoff) | Tested | `paw_arm.gd` |
| "It's all your fault": with the third torn piece the scream is muffled for 1.7 s, then a hard cut to the bloody face for 5 s and four words | Tested. The scene is the user's request. Its place at the third piece and the two lights in the eyes were left to Claude and kept, provisional until the user has seen them in play | `all_your_fault.gd`, `tools/all_your_fault.py`, `pip_morph.tear_next` (`FAULT_AT`) |
| The man in the shaft no longer disappears. He steps over the rail to the ladder while his light fades | Tested | `rooms/f014._meeting` |
| The mirror's hand: a flat palm on the glass that leans, opens and comes through. It was a limp wrist | Pictures reviewed, `house_play` passed | `rooms/f095._closer` |
| Marco's freeze on impact | Fixed, see below | `rooms/marco._prepare_view` |
| After every 3D room the cursor came back on top of Biscuit, which counted as petting and cut Pip's return line off after one second | Tested | `friends.gd` `pet_ready` |

With flashing images off, the blood scene fades in and out, is darker, and has no jitter or eye lights. The pause menu holds and hides it. See it with F9 → Pip tears (next part), the third time.

## Marco's freeze

Cold runs stopped for 680 to 970 ms at clock 8.1. The sparks were already previewed while loading, but without his hands in the picture. Skin switches the renderer to a second set of pipelines, so everything seen beside it is built again. The preview now shows sparks, smoke and arcs with and without the hands, and the mannequin where it waits.

`tests/pipeline_watch.gd -- ROOM [seconds] [why]` prints every graphics build that happens after loading and what appeared in that frame. DRAW builds are the ones that stop the game. Marco now has none in its first 14 s. The last timing run had a slowest frame of 10.0 ms (300 frames). The driver cache was not purged, so the build count is the evidence, not the milliseconds.

**Still open:** F001 has a draw build at −1.5 s (+2), F014 has a surface build at 10.5 s, F095 has one draw build at 7.2 s. M008 was not measured. Leaving Marco still shows a 120 to 960 ms gap in `stage_perf`. It is in older logs too and was not investigated. The rule about skin probably explains several of these.

## Tests, after the last edit of what they cover

- fault_test (normal, calm), pip_touch_test, itch_test, alive_test, smoke_test, continuity_test: passed.
- marco_room_test, shaft_ways man, shaft_play (whole route, late none), house_play stare: passed.
- `shaft_play` first failed "comes back" on the old scripts too: it waited 1,200 frames, and the way out takes more than 20 s. It now waits 45 s.
- `mirror_play.gd` is out of date: it asks for stage DARK, which the rebuilt F095 does not have. `house_play.gd` is the current test. Not changed.
- Not checked: real audio by ear, a purged driver cache, other graphics cards, `record_wrap`. The laptop cuff at 5.7 s and the grip at 6.9 s in Marco's opening are still to be reviewed.

## Alpha

`builds/DiceAlpha` was rebuilt. Two 900-frame launches in throwaway profiles exited 0. `tools/alpha_build.ps1` now also runs in Windows PowerShell 5.1, because PowerShell 7 is not on this machine's path.
