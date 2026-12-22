# Movement, objects, way-finding and Pip's hands · Claude · 21 December 2026

Written here because Astra's row in AI_HANDOFF covers AI_HANDOFF, DEVELOPMENT_LOG and TODO. Astra: please link this from them. The campaign, economy, saves and approved endings are unchanged. Nothing was published. F002 and F065 are still F9 only.

All of it was asked for by the user. "Tested" means the named test ran after the last edit to that part. How it feels is still for the user to judge.

## In the 3D fears

| What | Status | Where |
|---|---|---|
| Walking with weight: it starts and stops like a body, the head rises and falls about 4 cm and sways, no two steps are the same, breath follows effort | Tested (`hall_walk_look`, `kit_test`) | `rooms/gait.gd`, `room.walk` |
| You have a body when you look down: legs, boots, sleeves, swinging hands, a shadow. F001, F002 (no shadow), F065, F095, Marco. Not F014, the stairs or the dive | Tested (`hall_body_look`) | `rooms/own_body.gd`, `rooms/maker.gd` |
| After a hit he ducks, breathes hard, shakes for some seconds and drops what he holds | Tested (`hall_fears_play`) | `gait.startle`, `shock.strike` |
| Things that fall, roll, slide and sound like what they are. Walk into them, or E to pick up, carry and throw | Tested (`hall_loose` in six rooms) | `rooms/loose.gd`, `_loose_things()` in each room |
| Where to go: a warm light at the goal, then marks, then a spoken line. H asks at once | Tested (`hall_loose`) | `rooms/guide.gd`, `goal()` in each room |
| No more TV static between table and room. The table goes out of focus, its lights become the room's lights, and back again | Tested (`hall_test`, `kit_test`) | `rooms/crossing.gd`, `crossing.gdshader`, `core/room_prep.gd` |
| F065 after the lamp dies: moonlight to walk by. The duvet folds in a roll without a jagged edge | Tested (`hall_fears_play -- F065`) | `rooms/f065.gd`, `rooms/house.gd` |

Outside Claude's usual area and changed here: `hall.gd` and `core/room_prep.gd` (transition, body, goals). `hall_static.gdshader` is no longer used.

## Pip

| What | Status | Where |
|---|---|---|
| Every finger has a joint. Arms have an elbow, begin behind Pip, and never fade | Tested (`pip_touch_test`, `itch_test`) | `paw.gdshader`, `paw_pose.gd`, `paw_arm.gd`, `pip_touch._hands`, `pip_morph._limbs` |
| The black square round Pip at the edge of the screen: both desktop windows are now cut to Pip's outline by Windows itself, whether or not the driver can make a window see-through | Tested (`edge_shape_test` asks Windows for the shape). Not seen on the user's own monitor | `edge_pip.outline`, `outside.peek`, `desk_pip._cut` |
| Open wounds: torn skin, fat, muscle, a socket with its nerve, teeth through the cheek, skull. Wet, with a pulse | Tested (`wound_look`) | `pip_wound.gd`, `pip_alive.gdshader` |
| "It's all your fault" moved from the third piece to the last one, longer and slower | Tested, also with flashing images off (`fault_test`) | `pip_morph.FAULT_AT`, `all_your_fault.gd` |
| The wipe: five new ways it can go (bare palm, breath on the glass, a second hand, it stops, and the old ones), two more sets of lines, a quiet breathing room instead of silence | Tested (`wipe_test`, `wipe_ways`) | `round_wipe.gd`, `tools/wipe_sound.py`, `audio/wipe/` |
| The punch: 26 in 100 instead of 4, never two wipes running, no longer once per ending. 82 of 400 in the test | Tested (`wipe_ways -- odds`) | `round_wipe.start` |
| Pip takes the cursor: throws it, chews it, bends it, stains it, or keeps it a moment. Poke Pip four times, or leave it lying on Pip for three seconds | Tested (`cursor_grab_test`) | `cursor_grab.gd`, `pip_touch._grab` |

Cursor rules: only the game's own cursor in its own window. A click elsewhere, any key, a menu, leaving the window or pulling hard gives it back at once. The tip still clicks in the same place. Marks last 45 seconds.

## Not checked

Loudness by ear, a slower computer, a packaged build.
