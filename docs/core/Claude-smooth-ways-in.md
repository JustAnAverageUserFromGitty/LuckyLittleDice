# No lag on the way into a fear, hair, cars, clothes · Claude, 23 December 2026

**Tested prototype.** Asked for by the user after playing: "the transition is just so laggy", in every fear, in the demo and in the full game. No question before 3D. No skin through clothes. New cars and hair for everybody.

## What the lag was

1. **Graphics programs, two layers.** The rooms make most materials in code. Godot builds a program for each the first time it is drawn, and its export tool only finds the ones that are files. So every player's computer stood still for 2 to 4 seconds at the first way into each room.
   Then the **graphics driver** translates each program once more for its own card, 0.25 to 0.5 s each, while the picture waits. It keeps the result per program file, so a computer that has never run this very `.exe` starts from nothing. In the shadows that was 17 s of standing still at the dice table, in pieces of up to 3.6 s.
   **My first numbers missed this**, because the test program had run here many times. Measure with an `.exe` the driver has never seen (a hard link in a new folder is enough).
2. **Long steps.** A room is made while he plays dice. Single steps took up to 0.38 s (June's drawing, a door cut into a wall, 18 garden pots), and the table stood still for each.
3. **Files.** Each picture and model a room opened was read while the table waited.
4. **Two bugs in the shadows (F002).** Seven guests were made in one moment when they come in, and every footstep of a guest was started again and again until dozens of sounds ran together.
5. Tests of mine ran on the same computer while the user was playing. They now wait while the game is in front.

## What changed

| Part | What it does |
|---|---|
| `core/ready_programs.gd`, `tools/ready_programs.py` | 282 programs (79 MB) made in the test rounds come with the game and are laid where Godot looks for them. Other graphics cards that need different ones make them as before |
| `core/card.gd` (new) | `Card.settle()` lets the driver finish all new programs on the other processor cores before anything new is drawn. `room.breathe`, `room_prep` and the last poses of a room await it. **New things in a room: add them, `await Card.settle()`, then draw** |
| `project.godot` `msaa_3d=1`, `graphics._fit` | Godot prepares programs in the background only for the edge smoothing named there. It was unset, so everything was prepared for the wrong kind of picture and made again |
| `menus._card_first` | the button of the content warning waits until `first_light` is done, 25 s at most. On a new computer about 4.5 s stand still behind that page, and nothing after it |
| `trypano._prepare_view` | the six reflections are drawn last, once the card knows the whole room. They stopped the table for 2 s |
| `core/room_files.json`, `room_prep.fetch` | everything a room reads comes from the disk on other processor cores first |
| `room.breathe` | about 80 more pauses in 15 rooms. In the needles, the needles, the bodies' surfaces and joining the pieces moved to other processor cores |
| `people.fit_ahead` | the movements of everybody of another height are fitted on another core |
| `core/first_light.gd` | now in the full game too: one lit scene with one whole person, with the 2D effects of the way in, drawn while the logo and the content warning are up |
| `core/campaign.gd` | the hall (F001) is made ahead like the others. Only the boat (M008) is not |
| `f014.gd` | his hands learn the shaft before it is seen. It stood still for 0.4 s when he took the winch |

## Before and after

One computer (RX 9060 XT), 1080p, a new player's folder every time.

| The driver has seen the program before | Before | After |
|---|---|---|
| Longest standstill at the way in, opened from F9 | 1.1 to 4.7 s, stairs 0.2 s | 0.16 to 0.48 s, boat 1.8 s |
| All of the way in from F9, picture of the table | 1.9 to 7.1 s, stairs 0.8 s | 0.5 to 3.6 s |
| Longest stutter at the dice table while the next room is made | up to 1.9 s | 0.04 to 0.14 s |
| From Pip's line to the room, in the story | | 0.04 s (hall), 0.09 s (shadows) |
| Programs a new player's computer has to make | 48 to 110 for each room | 0 |
| A picture inside the rooms | about 6 ms | about 6 ms |

The first time on a computer, the finished demo, an `.exe` the driver has never seen (`way_in_time`):

| | Before | After |
|---|---|---|
| Longest standstill at the dice table while the shadows are made | 3.56 s, about 17 s in all | 0.41 s |
| The same for the needles | 2.1 s | 0.42 s |
| The way in itself | up to 0.2 s | shadows none over 34 ms, needles one of 74 ms, 162 to 165 pictures a second |
| Longest picture inside, played through (`scopo_play`, `trypano_play`) | not measured | 99 ms, 35 ms |
| First start | first picture after 8.2 s | 2.4 s, the rest behind the content warning (`first_start`) |

The other rooms with nothing ready at all, the worst case (`steps_look` from the project): longest standstill at the table 0.1 to 0.77 s. The arcade had 2.1 s and the shaft 2.6 s, now 0.27 and 0.21 s. **The boat is the exception:** it is not made ahead, and the first time on a computer it stands behind a still picture of the shop for about 13 s, later about 2 s. A trial that prepared it at the table cost 5 s of stutter to save 4 s, so it was taken out.

## No question

Pip no longer asks. The player rolls, the dice land, Pip says one line, and the table turns into the room (`campaign.lead`). Esc still leaves. A fear switched off in Settings never comes. F9 "Campaign test" keeps its question and its old numbers.

## People, hair, cars

- **Clothes:** the body under skirts and gowns is taken out of the models, so nothing can come through. All twelve people were looked at walking, standing and sitting (`skin_check`), and in the street (`cars_look folk`).
- **Hair:** MakeHuman hairstyles (CC0, [credits](../../game/assets/people/CREDITS.md)), fitted to our heads, with painted strands. 1,000 to 8,000 triangles instead of about 29,000.
- **Cars:** made here (`tools/build_cars.py`): a saloon, an estate and a hatchback, with seats, wheels, lamps, plates and mirrors. The free ones found were toys.

## Tests

All after the last edit unless it says otherwise, 23 December.

| Test | Result |
|---|---|
| `story_rooms story`, all 15 rooms of the story | PASS: opened 0.0 to 0.2 s after Pip's line, table unchanged afterwards. Boat 14 s, because two tests shared one graphics driver |
| `hall_test`, `warning_test`, `onboarding_test`, `all_scripts`, `fear_test` (931 checks) | PASS |
| `scopo_play`, `trypano_play` | PASS: longest picture in the room 60 ms and 31 ms, on the way in 78 ms and 44 ms |
| `story_route story 3` | PASS: all 15 rooms in order, 162 min, 19 runs |
| Finished demo: `demo_test` (both rooms, end, bad friend, asleep), `demo_guide_test`, `demo_through` twice (369 and 405 clicks) | PASS |
| `first_start`, finished games, driver new to them | PASS: nothing over 90 ms after the warning page in the demo, nothing over 34 ms in the full game. The button waited 4.7 to 8.1 s. One demo run beside another test had one picture of 257 ms and failed |
| Both real `.exe` files started and closed, 3 times each | clean |

**Not tested:** another computer or graphics card, a person playing. Earlier today about 2 of 40 automatic closings of the exported game in the middle of loading ended in a crash report. It has not come back in the last 10 starts, and I did not find the cause.
