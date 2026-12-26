# Development log

Newest first. Add an entry after every session.

## 2026-12-26, midday · Claude · Quiet Hours, the laundry cellar (F007, branch feature/phobias-round-2)

The user chose it: "The laundry cellar". The fear of what one hears and cannot see. A **tested prototype**: simulated players and pictures only, no person has played it. Story, title, all lines and the ending are Proposed.
- **Story.** Their machine is broken, June needs her jersey tomorrow. In the cellar a neighbour untwists a towel that has come out like a rope. At ten the power to all machines is cut, as the sign says, and one goes on knocking: number 3, out of order, not plugged in, empty. It knocks where his eye is, four knuckles in the steam on the inside. Then the knock goes along the row to his own machine. He pulls the jersey out and something holds on to it. Number 8 spins up without power, walks, and rams him to the floor. The neighbour upstairs does not let him out with it: "It goes where the washing goes." He runs through the cages and between the lines of washing.
- **The chase.** Nothing is ever seen but what it does: lamps swing, cage doors shake, and sheets are wrung into ropes, first the two he runs towards, then a whole aisle from the far end towards him. Whoever is caught falls and comes to six metres ahead of it.
- **The end.** In the yard it is quiet. It knocks in his own hand: June's jersey is knotted to everything it ever had. It pulls him back through the whole cellar into number 3. One evening later somebody asks if that machine is free, and he knocks. The knock heard all along was the one who was taken before.
- **Gentle.** It was a button of June's in the rubber ring, and he goes home. No chase.
- **Way in.** Two knocks from behind the table, a round door shuts over it, water comes, and it is turned over and over.
- **Made for it.** Worn enamel with rust, drips and grease (`f007_enamel.gdshader`), cloth that really winds up (`f007_sheet.gdshader`, `f007_rope.gdshader`), 26 sounds and three hits from 13 CC0 recordings (`tools/wash_sound.py`), eleven CC0 things from Poly Haven. The user's own toilet grumble is the pipe behind him, his own scream the pull.
- **Changed after looking at the pictures.** The machine stopped too far off, now its drum is at his face. All sheets were wrung behind him where nobody looks, now also before him. The rust looked like blood and is brown and small now. The rope came loose from his hand when he was dragged.
- **Why the end is not the one of the mirrors (F095).** There he sees himself walk away. Here he becomes the sound.

Files: rooms/{f007,f007_cellar}.gd, rooms/f007_{breath,drum,enamel,pane,rope,sheet,wall,wire}.gdshader, rooms/way_drum.gdshader, rooms/{ui_in,shock}.gd, core/{memories,room_prep}.gd, core/room_files.json, fears/registry.gd, follows.gd, tests/{f007_play,room_speed}.gd, export_presets.cfg, audio/wash, audio/shock/drum*, tools/{wash_sound,asset_register}.py
Tests, all pass. After the last change to the room: `f007_play` play1, play2, play3. Before it, with nothing changed since but how loud eight sounds are: `f007_play` play1 gentle, `stranger` F007 roam, slow, run, crouch, tap, carry, follow, lost, gentle (9 of 9; 74 to 171 s), `room_pause` F007, `story_rooms` F081, F007, F095, `room_speed` F007 (236 to 263 frames a second at 1080p, worst picture while walking 9.8 ms).
Not applicable: `hall_loose` F007 stops at "nowhere to stand", as it does for F081: there is nothing loose to pick up in either.
Builds: both made at 12:54 on 26 December, after the last change to the game. Demo ZIP 352,027,159 bytes (F007 is not in the demo). Demo tests, `all_scripts`, `fear_test` and `first_start` for both: pass, and a stranger played F007 to the end in the built full game (133 s).

## 2026-12-26 · Claude · Every fear played and every scare looked at (branch feature/phobias-round-2)

The user: "make sure that the jumpscare and the fears really hit the player … make sure that bugs never happen and make texture feel like you are there". Played by simulated strangers, judged from pictures. All of it is a **tested prototype**: no person has played it. New lines are Proposed.

**How it was judged.** `tests/watch.gd` is new: a stranger plays a room with real keys, and at every big hit there is a burst of pictures. That showed several scares one could not see.
- **Scares that missed, now seen.** Archive (F071): the racks came down in the dark while he looked at folders; he looks up at the noise now, and his torch is on. Stairs (F051): he turns to the man who reaches through the gate. Shop (F031): the clerk is bent across the bench when the lamp comes back, and stands in the shop behind him under tubes that light up. Bedroom (F065): the wall gives way. Attic (F032): a doll clings to his face; the riddle is gone. Mirrors (F095): his reflection throws itself against the bedroom glass and cracks it. Theatre (F094): a sandbag comes down in front of him.
- **Flying (F083).** In the drop everybody and everything is weightless, the passengers rise into their belts, and every seat screen shows the height falling.
- **Fire (F081).** After the burst the fire caught a player before he could move, up to 74 times in a row. It starts further back, waits two seconds, and whoever is caught comes to well away from it, facing the way out.
- **Dead ends found and removed.** Bedroom for somebody who crouches, spiders with gentle settings, mirrors out of the bathroom, the road (ROUTE9: 893 s down to 417 s for somebody who runs), the seat on the aeroplane. When eyes are led to a scare, his feet keep their way. After "No." at his own front door (SCOPO) the game stops asking.
- **The same fright twice in a row is gone.** Whoever had been caught by the reflection (F095) was taken again 8 s later in a third of all runs, and by the spider (F042) after 9 s. Both stay at his heels for a while now and don't take hold. The running man (SCOPO) had a slow player five times, now twice, with 16 s between. In the theatre (F094) the game turned his eyes to the sandbag and then said he had flinched.
- **Mirrors (F095) up to 65 % faster.** The tall mirror was always drawn with more points than the whole screen. Every mirror is drawn as finely as it is seen now (`looking_glass.gd`): 103 to 172 frames a second in front of the bedroom, 92 to 152 in the passage, with no jerk and no visible difference.
- **Surfaces.** Damask, veneer, hotel carpet, tiles, brushed steel (hotel), pressed plastic (cabin), doors and wallpaper of the houses, long grass that moves in the wind (F041), real fringe on the dolls.
- **The planned fears** have a page of their own: 85, each with an errand, who else has it, how it ends, and what it must not borrow. Proposed: [Claude-planned-fears.md](core/Claude-planned-fears.md).

Files: rooms/{f002,f013,f014,f031,f032,f041,f041_yard,f042,f042_errand,f051,f065,f071,f081,f081_hotel,f083,f083_cabin,f083_folk,f083_screens,f094,f094_house,f095,f095_hunt,house,looking_glass,marco,meadow,room,route9,scopo,scopo_in,scopo_kit,shock,tempo,trypano}.gd, frights/{dolls,glass}.gd, rooms/{f065_burst,f081_flame,joinery,meadow,scopo_surface}.gdshader, tests/{watch,stranger,doll_lods,room_speed}.gd, tools/build_doll.py, assets/attic/{doll.glb,doll_small.res}, core/room_files.json
Tests, all pass after the last change to each room: `stranger` over 19 rooms (all but M008) with run, roam, click, slow (76 of 76) and, before the last changes, follow, roam, tap, gentle, slow (95 of 95); after their last change F042 run, roam, slow and `f042_play` play1 to play3, SCOPO slow, crouch and `scopo_play`, F095 slow, click and `f095_play` play and six times slow; `f083_play` play1 to play3, gentle; `f081_play` play1 to play3, gentle; `f041_play`, `f032_play`, `f013_play` play1 to play3; `f032_ways`, `f031_play` play, caught, `trypano_play`, `route9_play`, `stairs_play`, `shaft_play`, `hall_safe_play` F071, F094 (also flinch and faint), `hall_fears_play` F002, F065; `room_pause` in twelve rooms, `fright_test` F031, `neck_test` F095, `story_rooms` F002, F083, F081; `room_speed` at 1920 by 1080 in 13 rooms: 91 frames a second or more on this computer.
After that also `f042_play` and `f095_play` gentle. M008 was not touched and not played.
Builds: both made at 05:04 on 26 December, after the last change to the game. Demo ZIP 351,827,456 bytes. Demo tests, `all_scripts`, `fear_test` and `first_start` for both: pass, and a stranger played F081, F083 and F095 to the end in the built full game. The first start of all waits about 7 s before the button.

## 2026-12-25, latest · Claude · Honey instead of the park, flying, fire (branch feature/phobias-round-2)

The user on the park: "change the plot and setting to something that is more natural". And: "do some common fears". All of it is a **tested prototype**: tests and pictures only, no person has played it. All lines, names and numbers are Proposed.
- **F041, honey.** June wants honey, Mr. Bell next door has bees. An orchard, an open hive, one sting. In the shed his son scrapes frames and asks him to look at his neck. The comb is on all the walls when he turns round, and in his own hand where the bee stung. Mr. Bell comes after him with the swarm and only wants to help. The park is gone.
- **F083, flying.** Night, a window seat. A passenger explains every noise, until one that nobody explains. A drop, a trolley loose in the aisle, everybody bends forward, trees in the window, and a trunk through the cabin.
- **F081, fire.** A hotel at twenty past three. He fetches ice. The alarm has gone off twice for nothing, and somebody has put a shower cap over the detector. Smoke comes out under room 314 and goes back in. He feels the door with the back of his hand. It bursts, and the fire runs after him along the ceiling. Under the smoke he can breathe, in it he coughs and has about five seconds. Two guests take the lift. He shuts the fire doors, moves the cleaners' cart, gets out, and it is quiet and dark in there. Then the backdraft. Gentle: burnt toast, no burst.
- **Found by the user in the park, fixed for every room:** running far too fast where several things push him aside (`room.gd walk()`), a hand that shook (`arm_motion.gd`), steps in grass that sounded wrong (ten new ones), grubs that only went up and down.
- **Ways in:** the table tips like an aeroplane and a blind comes down over it; one die is too hot and the table burns, because it is only paper.
Files: rooms/{f041,f041_yard,f081,f081_hotel,f083,f083_cabin,f083_folk,holes,room,shock,ui_in}.gd, rooms/{comb,bees,f041_veil,f081_flame,f081_roll,f081_smoke,burn_table,f083_clouds,f083_trees,holes_worm,audience}.gdshader, frights/cabin.gd, cinema/arm_motion.gd, core/{memories,room_prep}.gd, core/room_files.json, fears/registry.gd, follows.gd, tests/{f041_play,f081_play,f083_play,bake_audience,room_speed}.gd, tools/{honey,cabin,fire}_sound.py, tools/{grass_steps,build_cabin,asset_register}.py, export_presets.cfg (the demo leaves the new rooms out)
Tests, all pass: `f081_play` look, play1 to play3, play1 gentle; `stranger` F081 click, slow, roam, tap (80 to 139 s); `f041_play` play1 to play3, gentle, `stranger` click, slow, tap; `f083_play` play1, play2, gentle, play3, `stranger` click, slow, roam, tap; because of the change to walking also `stranger` click in F042, F051, F013, F094; `way_in_look` F041, F081, F083; `room_speed` F041, F081, F083: 215 frames a second or more at 1920 by 1080; `all_scripts`.
Builds: both made at 23:34 on 25 December, after the last change to the game. Demo ZIP 351,803,879 bytes. Demo tests, `all_scripts`, `fear_test` and `first_start` for both: pass. The first start of all waits about 8 s before the button.

## 2026-12-25, night · Claude · Five larger places (branch feature/phobias-round-2)

The user's words: "Enlarge the other rooms". All of it is a **tested prototype**: tests and pictures only, no person has played it. New lines are Proposed.
- **Bedroom (F065) and mirror house (F095).** A longer house of its own, `house_long.glb` (`tools/build_house.py -- <project> long`, `house.gd long_house`): the front 3.5 m further away, the bedroom and the living room each with a wing, wardrobe, desk, dining table, cabinet. The bedroom he can walk in is about 5.5 by 6.7 m instead of 3.3 by 3.1. The blind one has a longer round and is faster when far away. Line: "The socket's by the window."
- **Lamp shop (F002).** 9.2 by 8.8 m instead of 5.4 by 6. One can walk round the bench, lamps on three sides, two high windows, ten shadows as guests instead of eight.
- **Attic (F032).** Behind the shelf the loft goes on for 7.2 m (`f032_far.gd`): 61 more dolls along both sides. The way in is low and stands behind June's three boxes. When he looks away and back, they all look at him. June's little house ends at that wall, and he says so: "June's house stops at that wall." With gentle settings there are no dolls in there.
- **Clothes shop (F031).** A showroom behind the bench (`f031_back.gd`), the shop is 9.4 m deep instead of 6: rails, a stand with three figures, three cubicles. Under the closed curtain one sees two feet; it is only a dummy. In the dark they turn their heads to him.
- **Not larger on purpose:** the archive (F071), tightness is its fear. F001, F051 and MARCO were not touched.
**Found by the strangers, fixed:** F095, the mirror in the bedroom stands free now and the arrow led to its back: the story stopped. Now it leads to its face, and after half a minute in the bedroom it goes on by itself. F032, the little house could take a slow player up to 28 minutes (it did so before today as well): the help now counts time too, 100 and 160 s, and the dolls slow down. Three slow strangers needed about 170 to 190 s.
Files: rooms/{house,f002,f031,f031_back,f031_shop,f032,f032_attic,f032_far,f065,f065_it,f095,f095_hunt}.gd, core/{room_prep.gd,room_files.json}, tools/build_house.py, assets/house/house_long.glb, tests/{f031_play,f032_play,f095_play,hall_fears_play,room_pause,room_speed}.gd
Tests, all pass: `f031_play` play1 to play3, play2 gentle after the last change (play3 gentle and caught before the feet and their lamp); `f032_play` play1 to play3, play1 and play2 gentle after it (play3 gentle before the change to the little house), `f032_ways`; `f095_play` play, door, gentle (slow before the arrow was changed); `hall_fears_play` F065 and F002, F065 stand (both gentle before the last checks); `route9_play`, `room_pause` and `sounds_ready` for all five, `story_rooms`, `way_in_look`, `all_scripts`. Strangers: F095 click, roam, slow; F031 and F002 (F002 click before the windows); F032 slow with three seeds, click and roam before the help counted time. `room_speed` at 1080p: 100 to 344 pictures a second.
Builds: both made at 20:31 on 25 December, after the last change to the game. Demo ZIP 351,204,176 bytes. Demo tests, `all_scripts`, `fear_test` and `first_start` for both: pass. The first start of all waits 7 to 10 s before the button.
Known: the first time a computer ever makes one of these rooms there is one pause of 0.4 to 1.4 s during the dice game, because the graphics card builds its programs. After that 0.2 s or none in F032 and F031.

## 2026-12-25, last session · Claude · Spiders larger and on him, a real theatre, own ways in, voice and grumble (branch feature/phobias-round-2)

From the user after playing. All of it is a **tested prototype**: tests and pictures only, no person has played or heard it.
- **Park (F041).** The four faults of the last entry are gone. The runner waits out of sight, whoever is reached is caught, his own hand is shown clearly at the gate, the camera is at the height of the face at the hit.
- **Depths (F014).** The user's voice was calculated at 23 dB under full scale at the ear, now about 5. The toilet grumble was slowed five times and could not be recognised; now it comes at its own speed from below, also when he looks down for a while. `grumble0-3`, `pull_line0/1`, `pull_scream`.
- **Ways in.** Two new ones: holes that open in the table (F041), sound waves (F065). Every fear has its own now, and they take about 3 s instead of 5 (`ui_in.gd` PACE). F001, F014, MARCO and M008 come in by their own films.
- **Spiders (F042).** The palm house is 10.8 by 21.6 m instead of 6.4 by 13.6, with a third bed and a third way round. About 590 living spiders on floor, walls, beds and roof, some of them as wide as a hand; when she shows herself all of them stop. They come up his arm at fixed moments (`f042_arm.gd`): after the lemon, along the thread he pulls, over his hand under the bench. The one in his face follows his head and stays about two seconds. New: on the way out she lets herself down in front of him, and he has to stand still. Story: he finds only Walt's boot; Walt himself is behind the web, so nobody goes on watering beside a dead man.
- **Theatre (F094).** A stage with an arch and a house behind it: 150 seats instead of 54, so 149 people look at him. Side boxes, real velvet. The seats fold as one mesh each: 178 draw calls at 1080p.
- **Surfaces everywhere.** Floors and walls seen from a low angle are no longer smeared (`room_prep.sharp`). Old plaster peels and cracks (shop F031, houses). Not on the wall of F002: he has to read outlines there.
- **Found by the strangers, fixed:** the arrow in the chase led straight into a web (13 catches in a row). Now it leads round it (`big.corner`), and whoever is caught twice starts further on.
Files: rooms/{f014,f041,f042*,f065,f071,f094,f094_house,on_the_walls,room,ui_in,f002}.gd, frights/spiders.gd, core/{room_prep.gd,room_files.json}, {way_holes,way_sound,scopo_surface,house_wall}.gdshader, tests/{places_look,f041_play,f042_play,hall_safe_play,way_in_look}.gd, tools/real_takes.py
Tests after the last change to each room, all pass: `f042_play` play1 to play3, `net`, `moves`, `stands`, `look`, gentle (play1 gentle before the arrow was changed); `f041_play` 1 to 3 and gentle, `f013_play` 1 to 4, `f031_play` 1 to 3, `f032_play` 1 to 3, `f095_play` play and door, `hall_safe_play` F094 normal and gentle, F071, `hall_fears_play` F002 and F065, `scopo_play` chase, walk, robe, `trypano_play` from ward, dark, deep, `route9_play`, `shaft_play`, `stairs_play` good and flee, `dark_play`, `marco_room_test`, `marco_end`, `legs_play`, `feet_down`, `hall_body_look`, `room_pause` and `sounds_ready`, `story_rooms` for six rooms, `way_in_look` for eleven, strangers in F042 (click, slow, roam) and F094 (click, slow, roam). Lowest measured at 1080p: 87 pictures a second (F094), 123 (F042).
Builds: both made at 19:29 on 25 December, after the last change to the game. Full game and demo (ZIP 346,182,433 bytes). Demo tests, `all_scripts`, `fear_test` and `first_start` for both: pass. The first start of all waits 7 to 9 s before the button.
**Not done:** the other rooms have NOT been made larger (F002, F032, F065, F071, F095, F031, F051), only their surfaces are better. The next phobia is not begun. Not tried on a weak graphics card.

## 2026-12-25, late night · Claude · Feet, papers, legs on the bridge, a new park story (branch feature/phobias-round-2)

From the user after playing. **Not finished: usage limit reached.** Builds are NOT rebuilt.
- **Feet.** The shoes were modelled turned out by 19 to 23 degrees, and sideways his hips turned too. Both gone: every way he walks, his soles point where he looks (2 degrees at most, was 33). `maker.gd` SPLAY and "own", `own_body.gd`. Test: `feet_down`, `shoe_axis`.
- **Papers.** `read_sheet.gd`, `worker.gd hold_up(lines or picture)`: what he reads comes up big and sharp over the camera picture until E. Bridge list, June's note and the park sign use it.
- **Bridge (F013).** The stretching view only through glass, and a third as strong. Looking down makes him slower and shakier until his knees give after about 9 s; then he needs the rail. Test: `legs_play`, `f013_play` play1 to play3 pass. play4 not run since.
- **Small holes (F041): new story "One Lotus Pod"** (lines Proposed). June's note, he picks a pod, a fallen sign, the fountain, a man asks him to look at his neck, the pod opens, they all want it, he throws it, the gate, his own hand. Tests: `f041_play` play1, play2, play3, gentle pass. Strangers, room_files, speed not run.
- **Test copies** deleted with the user's yes (about 340 GB). Test runs now use hard links for the shader cache.

Known faults: at the gate the holes on his hand can hardly be seen (turned away from the camera). The runner jogs past while he looks at the neck and the pod. If he keeps the pod, the runner only gets him at the 60 s limit. The camera sits too high over the runner's face just before the hit.

## 2026-12-25, night · Claude · Spiders, small holes, needles, and what every fear has to do (branch feature/phobias-round-2)

From the user, after playing and from playtesters. Three rules for all fears came with it: **a simple errand as the story, and other people who have it too**; **sounds as one would hear them there**; and, before anything is called done, **"does this look logical or something that would happen in real life"**. [Every fear against these rules](core/Claude-which-fear.md#an-errand-and-other-people-who-have-it-too).
**(1) Small holes (F041) is a new story, "Three Times Round".** He jogs round the pond in a park, three times, past the same four people and a runner who always comes the other way. Every time there is more of it in them, and in the end in his own hand. Holes in skin, no blood, and things that live in them: grubs, something long that goes in and out, small ones that come out of the back as with one kind of toad. One realistic eye looks out. The nursery is gone.
**(2) Heights (F013).** A camp of cabins instead of one hut, the cables end in the rock, the panes are four metres wide and clear, a slower view down, birds, trees and mist below. Every step rings on glass. Where the front pane is gone he goes sideways along the ledge, hand over hand. The end is a fall: what one would see, what one would say, the user's own scream reshaped, and air, light and streaks that move the way they do when one falls (vection). The "pew" is gone.
**(3) Spiders (F042) is bigger, and she is a real spider.** Garden, greenhouse, and a second house behind it with a tree. He waters, finds spiders everywhere, and tries to pull the web off the tree. She is behind it. She runs after him by the way he took, never out of nowhere. Under a bench he holds still while she looks for him on the floor and then on the ceiling. Nets hold him: whoever stays in one is caught and starts that part again. She dies in the door, and the young come out of her, over the ground, over the lens and into the eye. Violins and a cello are plucked by as many legs as there are. He says what he has to do. Walt, the neighbour, had it before him.
**(4) Needles (TRYPANO).** He only came for a blood test. The people in the ward who are waiting too grow needles while he looks at them, and go on waiting. Nothing touches him, no blood.
**(5) Everywhere.** No echo out of doors. His legs: parallel feet, real side steps, never crossed, also slantwise. His soles stand on the floor (they hung 2 cm above it). The father has shoulders; his neck looked a hand too long.
**(6) The street (SCOPO).** The four who come to the window counted as arrived before their first step, so others were put in their way. Now nobody stands in anybody.
**(7) Smoother dice while a fear is made.** Longest single step before: needles 176 ms four times, bridge 160 ms. Now 132 once and 126 once. One picture of about 0.3 s is still there for the bridge and the spiders, where the card makes its programs.
Files: rooms/{f041*,f042*,f013*,gorge,holes,house_spider,trypano,trypano_staff,scopo,scopo_in,maker,gait}.gd, frights/spiders.gd, core/room_files.json, assets/{spider,holes}, audio/web, tools/{build_spider,spider_sound,build_father,bridge_glass,build_pitted,build_eye}.py, export_presets.cfg (the demo leaves the new rooms out)
Tests, each after the last change to its room: `f042_play play1|play2|play3`, `f041_play`, `f013_play`, `trypano_play` normal, gentle and `sick`, `scopo_play` normal and gentle, `f095_play`, `f031_play`, `stairs_play`, `dark_play`, `story_rooms` for F002 F013 F041 F042 F065 F094 F095 TRYPANO, `hall_body_look`, `boots_low`, `move_test F002`, `neck_test F013`, `fright_test F042`, `sounds_ready` F041 F042 F013 TRYPANO, strangers `follow` and `roam` in F013, F042 and TRYPANO: all pass. Frame rate at 1920 x 1080: at least 184 in F042, 135 on the bridge, 81 among the thousands of needles.
Builds: both made at 17:19, full game and demo (ZIP 346,141,950 bytes), after the last change to the game. Demo tests `scopo`, `trypano`, `back`, `asleep`, `guide`, `through`, `all`, `plain`, `all_scripts`, `fear_test`: pass. `first_start` on a computer that never saw the game: full game passes; the demo failed once (one picture of 378 ms after the button, limit 150) and passed when repeated (longest 96 ms). The first start of all still waits about 6 to 8 s before the button.
Not tested: **no person has played any of it**. Not tried on a weak graphics card. `house_play` is out of date (`f095_play` replaces it).

## 2026-12-25, evening · Claude · A bridge of glass, and people one can believe (branch feature/phobias-round-2)

From the user: the new pursuers are a "good concept but they don't look real"; study Silent Hill 2, Alien: Isolation and Resident Evil 7; and the fear of heights becomes a glass bridge in the woods, with him as the one who tests it, waking up first, and something as creative as the view of the depths, but not the same. Five pictures of real bridges came with it (references only, not in the project). [What the three games do, where ours was weak, sources](scare-notes-three-great-games.md).
**(1) Heights (F013) is a new room, "The First Crossing".** 180 m of glass, 300 m over a gorge with stone pillars, 3 kinds of trees and mist. He wakes up in a hut, reads the list, and goes out alone before the first guests. A hammer cannot break it. Cracks under his boots are only the attraction's show. While he looks down the ground goes away from him and nothing near him moves. In the mist somebody seems to walk behind him, but it is panes falling out of their frames, towards him. He runs, once along a bare steel edge. He signs that it is safe, and has signed eleven times already. Then the same alarm, the same bed, and no floor. The road sign, its man under the grating and its three moments are gone. **Reasons to differ from the wish:** nobody chases him, because a figure up there would be the fear of a man; what chases him is the bridge.
**(2) People.** Twelve people's clothes were simulated as real cloth with folds. Skin is photographed, cloth is scanned.
**(3) Sounds (F065).** The bed cover was simulated on a walking, bending and rushing body and plays back frame by frame, with bare feet under it.
**(4) Being afraid (F094).** The audience was baked again from the new people. The last one is lit from below and from behind.
**(5) Mirrors (F095).** The father in the mirror has a sculpted head with a photographed face, lids that close, a roll-neck that hangs, trousers and shoes. Same skeleton and hands. **He is also the one in June's room, in the bathroom and wardrobe mirrors (F002), and the body one sees when one looks down.** His looks are Proposed.
Bugs found and fixed on the way: the blanket had no texture (orange); `f013_play` turned round for ever at one pane; three tests still wanted the road sign.
**Proposed, all new:** the lines "Six already.", "The list first.", "Before anybody else is awake.", "One hundred and eighty metres. All of it glass.", "The hammer's by the seventh.", "Top layer. There are three.", "[ Smile! Your picture is waiting at the exit. ]", "It's the show. Sensors in the frame.", "Very funny.", "Don't look down, they say.", "Can't see the end of it any more.", "Hello?", "We're not open yet.", "The edge. Along the rail.", "Still standing.", "Sign. Then breakfast.", "...What day is it?", the papers in the hut, and the end.
Files: rooms/{f013 (new inside),f065,f065_it,f094,f094_house,maker,people,shock,steps}.gd, rooms/{f013_hut,gorge,scrawl}.gd and rooms/{bridge_glass,gorge_rock,gorge_tree,f013_blanket,father_face}.gdshader, gorge_air and people_real.gdshaderinc (new), rooms/{bedcover,audience,people_skin,people_cloth,wool}.gdshader, core/{room_prep.gd,room_files.json}, assets/{gorge,people/real,people/shroud} (new), assets/people/*.glb, assets/people/house, assets/night/maker*.glb, audio/{bridge,steps/glass} and shock/floor (new), 12 models and textures from Poly Haven, tools/{build_forest,build_gorge,glass_cracks,bridge_sound,build_shroud,build_folds,build_real,build_father}.py (new)
Everything downloaded is CC0: Poly Haven, MakeHuman, Blender Studio. Names and pages in `assets/ph/CREDITS.md`, `assets/gorge/CREDITS.md`, `assets/people/CREDITS.md`.
Tests: see the entry above, they ran again after the later changes.
Builds: see the entry above.
Not tested: **no person has played any of it**, and nobody has heard it on headphones. The bridge was not tried on a weak graphics card.
Known, small: a thin slit at the edge of the hidden face in F065's hit; the faceless father has less hair at the back than the other; `f013_gantry.gd`, `f013_crew.gd`, `f013_rope.gdshader` and `frights/heights.gd` are used by nobody now.

## 2026-12-25, morning · Claude · Mirrors, sounds, being afraid, heights: now somebody comes for him (branch feature/phobias-round-2)

From the user: "Yes, do it", to the question whether the four weaker fears shall come up to the level of the three best. [What comes, how it ends, how strong](core/Claude-which-fear.md#what-comes-for-him-and-how-it-ends). What games do with these four fears was read again first ([notes](scare-notes-by-fear.md)).
**(1) Mirrors (F095)** He touches the one that isn't him, the glass cracks, and it is out. In the room there is nobody. Only glass shows it: a hand mirror that aims itself over his shoulder, and the pane in the front door. Two bolts and a key while it comes down the hall. It pulls him in, and he watches from inside how the other one walks off.
**(2) Sounds (F065)** What lay under the bed cover gets up. It has no eyes. It knocks, listens, and goes to where the last noise was. A thing thrown into the hall sends it there. A car's headlights throw its shadow on the wall. Then it stands behind him at the socket.
**(3) Being afraid (F094)** The light goes out and comes back, and every seat but one is taken. 53 people without faces look at him. They get up row by row, and in the end they stand round him, leaning over. One is quicker.
**(4) Heights (F013)** A truck comes, and against its headlights somebody climbs up over the edge, in a vest with strips. Later, at the last gap, he hangs under the grating by both hands, right below the boots, and goes along when he goes. In the last picture he hangs on the rope with his head back.
Bugs found and fixed on the way: his hand on the upper bolt was out of the picture (F095); a stare that asked for a field of view of 0 (F013); a test that knew only one hit in F094 and F065, and none for the gentle F095.
**Proposed, all new:** "One of them isn't me. Touch it.", "It isn't in there any more.", "Only the glass shows it. Keep ahead of it.", "Don't look round. The front door.", "You finally looked.", "The door was on the other side.", "Move while it knocks. Stand still when it stops.", "Now the lamp.", the prompts "Pick up the mirror", "Draw the bolt", "Draw the lower one", "Turn the key", "Turn on the lamp", and the four who come.
Files: rooms/{f095_hunt,f065_it,f094_house}.gd and rooms/{pane_inside,bedcover,audience}.gdshader (new), rooms/{f013,f013_crew,f065,f094,f095}.gd, core/room_files.json, assets/people/house (new, 30 meshes, 7 MB, from our own people), audio/night/glass_ring.wav (new, from nothing), tools/{glass_ring (new),asset_register}.py, tests/{bake_audience (new),f095_play (new),f013_play,hall_fears_play,hall_safe_play,room_speed}.gd
Tests, PASS: `f095_play` play, play door slow, play door, play late, play gentle; `hall_fears_play F065` normal, gentle, later, later eyes with throw and with step; `hall_safe_play F094` normal, gentle, late, late speed; `f013_play` play1, play2, both also gentle; `stranger` to the end in F095 (follow, roam, tap), F065 (follow, roam), F094 (follow, roam), F013 (follow, roam); `fright_test` and `story_rooms` for all four; `sounds_ready`, 0 missing; `solid.py` for all four: nothing that hangs or goes through anything in the picture, but the recording of F094 stopped before the full house, so that part was only looked at. `room_speed` at 1920x1080, middle: F013 237 to 372, F095 105 to 224, F065 307, F094 299 to 359 pictures a second; F094 with the full house 3.9 ms in the middle, one picture of 38.6 ms.
Builds, 09:13 to 09:16: full game .pck 915,891,884, demo .pck 340,152,916, demo ZIP 351,163,580 bytes. Demo tests, `first_start` and three starts of each: PASS, 5.4 to 6.4 seconds to the button. The demo carries the audience of F094 (7 MB) without using it: leave it out of the export next time.
Not tested: **no person has played any of it**, and nobody has heard it on headphones.

## 2026-12-25 · Claude · Every fear ends scary, a chase on the stairs, dolls that climb on him, and the fear of small holes (branch feature/phobias-round-2)

From the user, in one round: the fears have to do something and not be puzzles; the level is megaphobia, shadows and being watched; every phobia ends in a jumpscare or something scary; a playtester missed a jumpscare, found the stairs a puzzle and the doll room empty; and a new fear, small holes.
**(1) Endings.** SCOPO: they break the windows and the door open, dark. F002: somebody else's torch. F042: a spider on the lens. F031: a face through the dust sheet, and whoever is caught is held by the shoulders and turned to its face. MARCO: it stands behind the door he opens. F032: the ladder full of dolls. F014 keeps the phone, ROUTE9 is no phobia. [What comes, how it ends, how strong it is](core/Claude-which-fear.md#what-comes-for-him-and-how-it-ends).
**(2) Scares that land.** `shock.seen()` and `shock.look()`: a big moment waits until he looks, or turns his head to it, also while his hands are busy. The mannequin's face stays longer.
**(3) Stairs (F051)** Not a game of finding differences any more. Nine floors down, somebody a flight behind him, a gate on every floor with one simple job (bolt, switch, wheel, chain, shoving), and a second hand on the bolt that is not his.
**(4) Dolls (F032)** They climb his legs, sit on his chest, take his place, and wait on the ladder. Nobody can leave the little house without the moment on his knees any more.
**(5) New: F041, small holes.** June's old wallpaper has dots. He wets it with a real sponge that follows his eyes, feels something warm, sees the holes on the back of his own hand, pulls off the first strip, and finds her pencil marks and one that is too high. Then every dot is a hole with an eye in it. They look at him, and then at what stands behind him: somebody who was papered into that wall from the start. No blood, nothing touches him. The gentle version has flat triangles. It is in F9 and in the story after the greenhouse (**place, story, lines: Proposed**).
Bugs found and fixed on the way: **the stairs could go on for ever** for anybody who took his time at a gate (a test player was caught 71 times): he falls further behind after every catch now, and from the third time no floor is lost. "Don't move" in F065 was never shown. A tall mirror in F095 stood wrong. Hits that came with nothing to see. The greenhouse stayed a little grey after being caught.
Files: rooms/{f041,holes,f051_down,scopo_in}.gd and holes*.gdshader, dust_cloth.gdshader (all new), rooms/{shock,worker,lunge,f002,f013,f031,f032,f032_attic,f042,f051,f051_floor,f065,f094,f095,marco,clown,scopo}.gd, core/{memories,room_prep}.gd, core/room_files.json, fears/registry.gd, audio/holes (new), audio/shock/holes*.wav, tools/{holes_sound (new),asset_register}.py, tests/{f041_play,scopo_end,marco_end,dark_play,stairs_play (new),f031_play,f032_play,room_speed,...}.gd
Sounds of F041: RPG Sound Pack by artisticdude, CC0, https://opengameart.org/content/rpg-sound-pack, cut by `tools/holes_sound.py`.
Tests, all PASS after the last edit of the room: `f041_play` normal, gentle, stay; `stairs_play` good, stand, flee, slow, gentle; `f031_play` play1, play2, play3 caught, play3 end; `f032_play` play1, play2, play3, caught, gentle; `f042_play` play3 caught; `f013_play` play2; `marco_end` won, caught, gentle; `marco_room_test`; `hall_test`; `alpha_test F051`; `campaign_state`; `phobia_menu`; `stranger` to the end in F001, F002, F013, F031, F032, F041 (five ways), F042, F051 (three ways), F065, F071, F094, F095, SCOPO, TRYPANO, and until caught in MARCO; `fright_test` for ten rooms; `sounds_ready` for ten rooms, 0 missing; `at_rest` F041, F051; `story_rooms` F041, F051, F032. `room_speed` at 1920x1080: F041 339 to 345, F051 447 to 454 pictures a second. F041 was searched for things inside each other (`tools/solid.py`): his hand and the falling strip, both fixed.
Builds, 02:34 to 02:37: full game .pck 908,685,652, demo .pck 332,946,684, demo ZIP 343,991,233 bytes. Demo tests, `first_start` and three starts of each: PASS, 5.3 to 6.7 seconds to the button.
Not tested: **no person has played any of it.** Nobody has heard the new sounds on headphones. The search for clipping was not repeated for F051, F032, F065 and F094 after today's changes. `stairs_look` and `tour_film F051` still belong to the old stairs.

## 2026-12-24, late · Claude · Nothing twice, nothing inside anything else, more on the walls (branch feature/phobias-round-2)

From the user: "add more make it better", then "review amke sure there is no overlap and add more deatils". Read as: no two fears may share a scare or a sound, no object may stand inside another, and the rooms get more to look at.
**(1) Nothing twice.** All scares and hits of all 17 rooms went into one list ([whose is what](core/Claude-which-fear.md#nothing-twice)). Four tricks were there more than once, and the same two big hits were heard in eleven rooms.
- F032: all dolls behind him hold up their arms to be picked up (was: bare feet). F095: his reflection turns its back (was: it is late, like the shadow in F002). F094: the house holds its breath, a seat goes down, the lamps count and stop (was: steps and a figure at the edge).
- F051 has a new end. Behind door 04 the stairs go on, full of men in his coat, each with a hand on the next one's shoulder. He puts his there, and one lands on his. Then they turn round. No face jumps at him any more.
- MARCO is the fear of clowns now, "Coulrophobia": F031 already is the fear of figures that look alive. A stall with five painted heads that laugh and stop turned to him, a horn, a balloon. The hunter and the laptop are unchanged. **Proposed.**
- Every hit has exactly one room now (`shock.gd` table `OF`), made of what stands in it. Last to go, found while writing the report: F001, F031 and F013 still used the wall of F065 and F042 the glass of F095. New: `slam`, `pane`. Small sounds are still shared (a lamp that goes out, knuckles and nails in F065 and F071). `core/room_files.json` no longer reads the hits of other rooms.
**(2) Nothing inside anything else.** 14 rooms were recorded and searched again (`tools/solid.py`), six of them twice.
- MARCO: a can, a carton and two balls stood in machines. F031: a whole rail of coats had its shoulders in the wall. F042: the fallen can lay in the bench. F051: the men had their heels in the step behind.
- MARCO and F051: he was 1.38 m to the eyes. He is 1.62 m now, as in the other rooms.
**(3) More to look at.** F094: four bills, cold lamps, a fly rail with ropes and sandbags, sand buckets, dropped programmes. F065: the empty frames have pictures, and the choir shuts its mouths while he looks away; egg trays over the bed, a towel along the door. F031: paper patterns, height marks (one of them has grown), spare hands on pegs. F051: a pipe with a wheel and a framed plan on every landing. All papers are drawn by `tools/wall_papers.py`. **All words on them are Proposed.**
Files: rooms/{clown_heads,on_the_walls (new),shock,loose,marco,f031,f031_shop,f032,f032_crowd,f042,f051,f065,f071,f094,scopo}.gd, rooms/clown_head.gdshader (new), rooms/frights/{clowns,stage (new),glass,porcelain,stairs}.gd, fears/registry.gd, core/room_files.json, assets/walls/ (new), rooms/{f013,fright}.gd, audio/{arcade (new),shock,theatre,attic}, tools/{scare_sound_rooms,wall_papers (new),asset_register}.py, tests/{stairs_end,at_rest,boots_down (new),fright_test,alpha_test,hall_fears_play}.gd
Sounds: three CC0 laughs from OpenGameArt ([list](../tools/sources/cc0_scares/SOURCES.md)), the rest from what the project had.
Tests, all PASS after the last edit of the room they check: `fright_test` normal and gentle for F031, F032, F051, F065, F094, F095 and normal for MARCO (gentle: MARCO is not offered); `stairs_end`; `stranger` follow or roam, to the end, for MARCO, F002, F031, F032, F042, F051, F065, F071, F094, F095, SCOPO; `hall_fears_play` F002, F065 (normal, gentle, pause); `f031_play`, `f032_play`, `alpha_test` F051 and MARCO, `marco_room_test`; `phobia_menu`; `sounds_ready` for eight rooms, 0 missing; `story_rooms` F065 F031 MARCO F051 F094; `all_shaders`, `all_scripts`. After the last change of the hits: `fright_test F001`, `stranger` follow for F001, F013, F042, `f031_play`, `sounds_ready` for F013 F031 F042 F065 F095 MARCO SCOPO. `room_speed` at 1920x1080: 174 to 391 pictures a second, the new end of the stairs 159.
Builds, 23:44 to 23:47: full game .pck 908,150,828, demo .pck 332,411,860, demo ZIP 343,509,569 bytes. Demo tests, `first_start` and three starts of each: PASS. Starting took 7 to 10 seconds, 5.3 in the last round, but another game was running on the PC. **To measure again** when it is quiet.
Old checks brought up to date: `alpha_test F051` still expected the slow walk from before today and counted the men of the new end as a leak; `fright_test F051` counted his steps before the last one had landed.
Not tested: nobody has heard the new hits on real headphones or played the new end without knowing it. M008, F001 and F014 were not searched again, nothing changed there. The clown stall is quite dark from far away.

## 2026-12-24, evening · Claude · Own scares for spiders, mannequins and noises, and arms while running (branch feature/phobias-round-2)

From the user: "keep improving", after the round below. Filmed running, crouching and looking down in six rooms first, and fixed what looked wrong.
Changed: (1) **Ten more scares that belong to their fear**: four with spiders (F042), three with mannequins (F031), three with noises (F065). [Each with its reason, and the research](core/Claude-moving-like-a-game.md). The small spider is made of the big one's legs, walks over his real hand and sleeve, and has a shadow. (2) **Running** has arms in every room: loose fists, the forearm under them (`running_arms.gd`). On the endless stairs (F051) he now has a body with a boot on every step. His torch no longer burns his own hands white. (3) **Shadows** in F002 and F031 have soft edges instead of steps: a lamp with a size of its own (`light_size`) cannot do soft edges close to a wall. The other rooms were compared both ways and look the same, so they stay. (4) **F031**: the seams round the necks of the mannequins lie on the skin (they floated beside thin necks); the coat rail in the passage is shorter, so that a mannequin can fall there. (5) **SCOPO**: in the shed his hand lies on the board that stays, no longer on the one that is torn out.
Files: rooms/{running_arms (new),house_spider (new),arm_chart (new),worker,own_body,maker,fright,scopo,f002,f031,f031_clerk,f031_shop,f042,f042_legs,f051,f065}.gd, rooms/f042_leg.gdshader, rooms/frights/{spiders,dolls,noises}.gd (new), audio/place/bark.wav, audio/shop/{topple,hand_drops}.wav (new), tools/{small_cuts.py (new),asset_register.py}, tests/{move_film,arm_map,lamp_look (new),fright_test}.gd

**Second half, from the user: "make sure that each phobia has a fear that they are targeting keep making the phobias better without any mistkakes like that watering can or that softlock and make sure that no sprites clip".** Three checks were built that find such mistakes by themselves, and every 3D room went through them.
(a) **Fear by fear** ([table](core/Claude-which-fear.md)): what he is afraid of, what he relies on, how it fails him. Two title cards did not name their fear (F051, MARCO). F013 got three random moments of its own (`frights/heights.gd`).
(b) **Dead ends.** `tests/stranger.gd` plays like somebody who has never seen the game: follow, tap, click, carry, roam, crouch, run, slow. Found and fixed:
- F031: from the back room there was no mark that led to the work table.
- F013: at the ladder the prompt and the guide pointed at different things, and a careless player stood there for good.
- F042: whoever walked straight to the tied door could not pull the lines any more (a second dead end, not the one the user found).
- TRYPANO: marks behind closed doors, and rooms one could be wedged in. A wedged player is now led out by the room itself (`room.gd`, `way_out_of`).
- ROUTE9: no mark at the front door. F095: no mark at the standing mirror. SCOPO: the shed and his front door in the chase, and one could stand between bins and fence.
- F002: the outline that has to be matched was not marked (a chalk cross now). F032: after eight tries the little house says which piece is wrong, after fourteen it accepts what is nearly right.
(c) **Floating and clipping.** `tests/scene_dump.gd` writes down every surface at up to 70 moments of a play, `tools/solid.py` finds what touches nothing and what goes through something. `tests/table_fit.gd` does the same for words at the table, in the shop and in the menus. Found and fixed:
- F032: books inside a box, suitcases hanging in the air, a rug and boards above the floor, his hand and the paper screen through the end wall of the little house, a carried box through what stands on the shelf.
- His boots stood 2 cm in the floor in every room (`maker.gd`). F094: ten stage lamps hung from nothing, the light left on had its bulb above its socket, folded seats stood in their backs.
- F051: the lamps over the stairs had nothing to hang from. F031: neither had two bulbs. F042: June's note hung 9 cm before the frame. ROUTE9: her drawings hung off the wall, snow above the chimney.
- SCOPO: people on two picnic blankets sat in each other's feet, grass came up through the blankets, the park benches stood 3 cm above the grass, the sweeping woman stood in the step. The man who washes his car had both hands through its window since the new cars; he stands at the bonnet now and both hands lie on it (`people.gd bow`: a bend from the hips, `scopo_folk.gd _lies`). TRYPANO: two people on the chairs touched.
- Everybody who sits, in every room: the soles were 3 cm in the floor, because every ankle was taken for a child's (`people.gd sit`).
- 2D: a switch that is on was white on cream paper and the knob of a slider as well. They are pink and dark now (`main.gd`, `_build_theme`). `table_fit` had been looking at the content warning instead of the menus.

**Third part, from the user:** the PHOBIAS buttons in the console say the fear ("fear of ___"); the dolls need many more dolls and another story; and in every phobia only that fear, after looking at horror games that use it.
(d) **Notes from games**, fear by fear: [scare-notes-by-fear](scare-notes-by-fear.md). Result: F051 lost a sudden face and running bare feet that could be in any room, and got his own steps, which come back from a flight above and then take one that he never took. The long hand stays in F071 only.
(e) **F032 is a new room to play.** The giant hand, the eye at the window and the opening roof are gone. 35 dolls (`f032_crowd.gd`), each with her own hair, dress and cracks, and the same 35 in June's little house. One sits on his next box and he puts her back; with every piece he sets down more of them stand round him; five with shut eyes sit behind the curtain, open them one after another, and one jumps; they stand between him and the hatch; he hides in the bed and they put him to bed; "Shut your eyes, as dolls do". They only move when he does not look or the lamp is out. Three random scares of their own (`frights/porcelain.gd`). Gentle version: wooden pegs. New sounds from `tools/attic_sound.py dolls` (no CC0 "ma-ma" and no CC0 doll models were found). `f032_outside.gd` and five sounds of the old ending are not used any more.
The way in from the dice table had two giant fingers as well. Now the lamp dips three times and more of Pip's friends are June's dolls each time; they open their eyes and stand nearer (`ui_in.gd _dolls`, pictures photographed from the room by `tests/doll_cards.gd`, `way_in_look F032` normal and gentle PASS).
(f) **The face at the start**, asked about by the user: that was an old planned scare from June's story, armed once for every save when all friends have faded, and it came right after the warning. It breaks the rule "nothing jumps at the player in 2D", so it is gone. The title now shows a file JUN that says "Loading..." for two seconds, without music, and then 4,813 runs (`menus.gd play_scare`).
(g) **Shoes for everybody**, from the user: "the hospital shoes don't look realistic". The old ones were the foot blown up by a centimetre, with the gaps between the toes in the sole. `tools/build_shoes.py` builds four kinds the way a shoe is made: laced leather with a heel and a toe cap, trainers with a rubber sole, loafers, a child's shoe with a strap. Sole, heel, upper, collar, lining, laces with a bow; seams, stitches, creases and dirt at the edge are painted by `people_cloth.gdshader` (weave 5). Twelve people in every 3D room wear them (June keeps her boots). The trousers lie over the shoe instead of ending in it. No CC0 shoe model was found: the known free one is CC BY.
(h) **Needles**, from the user: "more agonizing, sharper, more needles" ([Dead Space 2 again](scare-notes-by-fear.md)). Sharper: every needle now ends in a point with two ground edges; with seven sides they had all ended in a tiny chisel. Thinner, and the ground face catches the light, so dark walls are full of points. More: a quarter to a half more on every wall and ceiling, 47 instead of 34 in each ring with five thin ones round each, and two crowns of small ones round the needle meant for him. Slower (`trypano.gd` `COMING`, `TICKS`, `_torment`): it comes, waits, lets a drop fall, comes on in small clicks; the second one draws back first, as if that had been all; at the end it turns until the point is foremost, the small ones come up round it, and he holds his breath. 8 to 9 seconds instead of 5 to 6. The last syringe comes in three goes, he wrestles with it two seconds longer and once gets it away again, and every needle in the room turns to him meanwhile. No wound is shown. The gentle version keeps its old times and distances.
(i) **Hospital signs**: the exit signs hang on rods from the ceiling or sit on the wall, the fire extinguishers have brackets, and "FIRE" is on the wall (it stood up to 15 cm in front of it).
(j) One more dead end, found with other luck in the test: in F032 whoever looked into the little house before the boxes were done stood bent over it and nothing said how to get up again. "Straighten up [S]" shows there now.
(k) And a real trap, also F032: at the end he pushes June's drawers off the hatch, and one place in five where they can come to stand (215 of 1,037) left him no way to the hatch. Nothing could be moved any more, so he stood there for good. Now they slide on in the dark until there is a way past (`f032.gd aside`, at most 1.2 m, answered in under 12 ms spread over several pictures). The same check for the way to the window before that: 2 of 3,124 places. `tests/f032_ways.gd` tries every place they fit in, 8 turns, every 8 cm, instead of relying on luck: none shuts him in.
(l) Cloth, from the user's words "the cloth is just levetating": trouser legs and skirts were stiff tubes round the leg bones, so on a seat they stood in the air round the knee.
`tools/drape_people.py` now lets the shorts and skirts settle as cloth over the seated body, once, in Blender, and stores the result as shapes in the .glb ("chair", "bed", "floor", "cross"). `people.gd lay()` picks one; the game calculates nothing.
Order after a change of the bodies: `build_people.py`, `build_shoes.py`, `tests/sit_bones.gd`, `build_people.py bodies=<folder>`, `drape_people.py`, import.
With it: the skin goes on 11 to 13 cm further up under every hem; no gap at the waist; people in skirts sit on the ground with their legs out in front; hands lie on a sloping lap (hospital bed) and on thick trousers, not above or in them.
On the picnic blankets a man's foot stood in the basket and shoes stood on plates: everybody has a place now (`scopo_things.gd SEATS`), and the basket stands behind them.
(m) One more trap, in SCOPO, found by a test player: he shut his front door, the man broke it open again, and the room went on believing it was shut. Then it could not be shut and the chase never ended. It knows now (`scopo.gd _s_chase`, and after being caught).
Tests for (l) and (m), after the last edit, all PASS: `sit_look`, `walk_cloth` and `skin_check` (pictures looked at), `folk_seat` (17 seated people in the street, looked at), `scopo_shut` (new, for the trap), `scopo_play`, `trypano_play` full and gentle, `route9_play`, `story_rooms` TRYPANO SCOPO, `stranger` SCOPO follow (2 seeds), run, roam and TRYPANO follow, `run_feet`, `folk_hands`, `all_shaders`, `all_scripts`. `scopo_play` and `stranger` SCOPO ran again after the fix of the trap.
Measured afterwards (1920×1080): TRYPANO 87 to 213 pictures a second, SCOPO 95 to 122. The first run of `stranger` SCOPO follow was the FAIL that showed the trap.
Tests, after the last edit of what they cover, all PASS: whole rooms from start to end `f032_play` normal and gentle, `f042_play`, `f031_play`, `scopo_play`, `trypano_play` normal and gentle, `route9_play` · `story_rooms` (every room once; after the shoes again F031, F051, F094, MARCO, SCOPO, TRYPANO) · `stranger`: F032 in fourteen ways (all eight personas, other luck), TRYPANO follow and roam, SCOPO follow, run and roam, one more wandering player with other luck in F002, F013, F031, F042, F051, F065, F071, F094, F095 and MARCO · `f032_ways` (new) · `fright_test` with the new kinds, normal and gentle · `sounds_ready` F032 and TRYPANO (nothing missing) · `run_feet`, `folk_hands`, `shoes_look`, `june_row`, `leaves_busy`, `half_made`, `way_in_look` F032, `title_preview`, `phobia_menu`, `warning_test`, `settings_check`, `tour_test` (39 steps), `fear_test` (931 checks), `all_shaders`, `all_scripts`.
One wandering player was reported as stuck in TRYPANO. He was not: his trail showed him strolling round the ward behind for more than 100 s. The same player finished in the next two games.
Measured in the needle room with the denser needles (1920×1080): 87 to 206 pictures a second in its six places, before 88 to 211. The doll room with 35 dolls: 235 to 290.
Found on the way: the falling mannequin first fell through the wall, and `fright_test` said PASS. The pictures showed it. The test now checks the direction as well.
Untested: nobody has played it. All ten scares are Proposed. One grip in SCOPO is still odd (the push at the door, about 15 s in, not in the picture).
Rebuilt: both, 21:27 (full game .pck 903,847,040 bytes, demo .pck 328,123,092 bytes), demo ZIP 21:30 (339,316,294 bytes). All demo tests, `all_scripts`, `fear_test`, `first_start` for both and three starts of each exported game: PASS. **Upload this ZIP**, not the one of 16:00.

## 2026-12-24, afternoon · Claude · Scares that belong to their fear, and moving as in other games (branch feature/phobias-round-2)

From the user: "make sure that all phobias are related with what they player is experiancing" and "research how players move in video game and how you can copy that". [Research, keys, fear by fear](core/Claude-moving-like-a-game.md).
Changed: (1) **Scares.** No common box of scares any more where it did not fit: needles, mirrors, shadows, endless stairs, tight spaces and mannequins each have their own (21 new ones), the dolls have small porcelain feet. The long fingers are left only in claustrophobia. (2) **Looking.** The picture turns exactly with the mouse; before, it lagged behind by up to 17 degrees. Mouse speed (40 to 260 %) and up/down in Settings and in the pause box. (3) **Walking.** Shift runs (at most 2.95 m/s, nine seconds of breath, his arms pump, the user's own breath), Ctrl or C crouches, the right mouse button walks carefully (it was Shift before). He starts and stops sooner. (4) A row of keys, once in the full game, in both rooms of the demo, and always in the pause box. (5) The workshop: he no longer sticks to the chair in eleven places. (6) F002: people who walk past are heard with every step, before only when they turned.
Files: rooms/{tempo.gd (new),frights/ (new, 7 files),room,fright,gait,worker,wall_hand,marco,shock,trypano,f002,f032,f051,f071,f094,f095}.gd, rooms/house_glass.gdshader, core/{look.gd (new),key_row.gd (new),room_prep.gd}, hall.gd, menus.gd, demo_guide.gd, tests/{move_test (new),fright_test,steps_test}.gd
Tests: all PASS, after the last edit of what they cover. `move_test` in F001, F002, F013, F014, F031, F032, F042, F051, F065, F071, F094, F095, MARCO, SCOPO and TRYPANO (in F032 and SCOPO only looking: there is hardly room to walk) · `fright_test` in F001, F002, F032, F051, F071, F094, F095, MARCO, TRYPANO, gentle in five of them (MARCO is not offered then) · whole rooms from start to end: `f013_play`, `f031_play`, `f032_play`, `f042_play`, `scopo_play`, `marco_room_test`, `shaft_play`, `hall_test`, `trypano_play`, `house_play`, `hall_safe_play` F071 and F094, `hall_fears_play` F002 and F065, `route9_play` · `neck_test` F002, F014, ROUTE9 · `steps_test`, `room_pause`, `demo_guide_test`, `settings_check`, `sounds_ready` (nine rooms, nothing missing), `half_made all`, `leaves_busy`, `fear_test` (931 checks), `story_rooms` (all 17; the first run was stopped by its time limit after seven, the other ten ran in two parts). `dive_test`: the dive shares the mouse with the other rooms, not the walking, and has its own pause with P. Not run: the tests of the boat scene alone, which shares none of it.
Found on the way: `mirror_play` is out of date since F095 was rebuilt (it asks for a stage that no longer exists); `house_play` has taken its place. The settings page had become too tall by the new row; camera and mouse now share one.
Untested: nobody has played it. All speeds, keys and new scares are Proposed.
Rebuilt: full game 15:56 (.pck 904,725,256 bytes), demo 15:57 (.pck 329,892,364 bytes), demo ZIP 16:00 (341,084,884 bytes). All demo tests, `all_scripts`, `fear_test`, `first_start` for both and three starts of each exported game: PASS. The first try at the demo failed because new scripts had no `.uid` yet: import the game folder after adding scripts, before building. **Upload this ZIP**, not the one of 12:12.

## 2026-12-24, midday · Claude · Heights without the long hand, and a neck in every 3D room (branch feature/phobias-round-2)

From the user and the playtesters: the long fingers have nothing to do with heights, and in the fear of depths one could turn the head right round while looking down.
Changed: (1) **A neck** (`room.gd` `_turn_head`), in every 3D room: upright he turns freely, with his head down or right back only 50 degrees to either side of his chest. Steps take the chest along; the diver has no limit. His visible body follows the chest, so his boots no longer spin under him. (2) **F013**: the long hand is out. The step behind the sign drops, the rail tears out, the rope is let go, and somebody hangs from him at the end ([before and now](core/Claude-two-more-fears.md)). His free hand holds the rail while he changes a lamp. (3) **Older fault in four rooms (F013, F031, F032, F042):** every fade to black was set on a sheet without opacity and never showed. Now they do: after the catch in the greenhouse and the attic, before the morning in the shop, before the last pull up on the sign. (4) **No sound is fetched from the disk while it is heard** (`core/room_prep.gd` `SOUNDS`): nine rooms did that, mostly at the fright itself, up to 8 ms each on this PC and more on a slow disk. (5) **Older fault, in the demo of 01:48 too:** when a 3D room closed, another processor core could still be working out his elbows from arms that were already gone (script errors, at worst a crash on the way back to the table). It now gets numbers instead of the arm, and a closing room waits for it (`worker.gd` `_exit_tree`, `touch.gd` `finish`). (6) Pip's last faces were missing from the register of sources.
Files: core/{room_prep.gd,room_files.json}, rooms/{room,worker,touch,own_body,f013,f013_gantry,f013_crew,f014,f031,f032,f042,shock}.gd, dive/out_of_reach.gd, audio/{shock/gives*,gantry/nut,plate_*,loose}.wav (new), tools/{heights_sounds.py (new),asset_register.py}, tools/sources/cc0_metal (new), tests/{neck_test (new),sounds_ready (new),leaves_busy (new),story_rooms,f013_play,f042_play}.gd
Tests, after the last edit of what they cover: `f013_play` play1, play2, play2 late, play2 stays (new: he never unhooks), play gentle · `neck_test` in F013, F014, F042, F051, TRYPANO and January 9; before the last small change also F002, F031, F032, F065, F071, F094, F095, SCOPO, MARCO · `shaft_play`, `shaft_aim` · `sounds_ready` in nine rooms · `leaves_busy` in F013, F014, F031, F042, F065, TRYPANO (24 errors with the old code, none now) · `half_made` · `f031_play`, `f032_play`, `f042_play` from start to end · `scopo_play`, `marco_room_test`, `route9_play`, `dive_test`, `story_rooms` F002, F071, F094, TRYPANO, SCOPO: PASS. Earlier in the session: `shaft_ways`, `shaft_brake`, the catches of F031, F032 and F042 with the times of every black screen. The pictures of the four new moments and of the attic's end were looked at.
After the very last change (5) once more, all PASS: `f013_play` play1 and play2, `shaft_play`, `f031_play`, `f042_play`, `scopo_play`, `half_made`, `story_rooms` TRYPANO. The others above ran before it.
Measured: preparing the needle room at the table takes 31.5 s with the sounds read ahead and 31.3 s without; its longest pictures (about 0.15 s) are the same in both.
Found on the way: `story_rooms` needs the word `story` first, or it stops with a script error.
Untested: nobody has played it or heard the new sounds. What replaced the hand is Proposed. Video 26 still shows the old sign.
Rebuilt: both, 12:09 (full game .pck 904,690,248 bytes, demo .pck 329,857,356 bytes), demo ZIP 12:12 (341,056,097 bytes). All demo tests, `all_scripts`, `fear_test`, `first_start` for both and three starts of each exported game: PASS. **Upload this ZIP**, not the one of 01:48: the neck and the crash when a room closes are in the demo too.

## 2026-12-24 · Claude · What the user found while playing: greenhouse, wiping, Pip's last faces, June (branch feature/phobias-round-2)

The user played the fears: "everything worked ok", except what follows.
Changed: (1) **F042 could not be finished.** All four lines pulled, nothing happened: the last pull only counted while E was held, and a thing still in his hand blocked it. Now a tap, a hold and the mouse all count, he puts the thing down by himself, and the wrong line and the locked door say so. The can no longer hangs in the air: it stands by the door and falls over. (2) **Smashing the monitor is rare**: about one cleaning in 18, never among the first four. (3) **Wiping.** The red over the whole screen was old video memory shown before the first drawing (6,420 of 6,420 sample spots, now 0). The blood gets thinner with every pass instead of painting the board. The bare grey hand was the helper from "Many hands, light work": it has its own tissue now and wipes along. (4) **The sixth wound (the mouth) heals.** It never got a bandage. At the last stage pieces keep coming off, with at least four won rounds of rest between them. The sewing is gone from Pip's own face. Holding a friend down while Pip stitches a piece onto them stays. (5) **Three more faces, by the user's wish:** after the sixth has healed he pulls the whole face off, three times: The Kept Smile, The Hollow, The Portrait. They move, are saved, and stand on the start screen. Two of them had never been visible as built: `pip_head.gdshader` did not compile (a name used twice), so the old face simply stayed. (6) **June, Dad and all twelve others have a head.** Before, the skin ran over the skull like an egg. Now the bones show through: brow, sockets, nose, cheeks, lips, chin. Still no eyes and no mouth. June has pulled-back hair, a braid over her shoulder, wet strands at her temples, a slimmer build and a jumper that hangs. Hair ends in single strands instead of a cut edge.
Files: rooms/{f042,people}.gd, rooms/{people_skin,people_hair}.gdshader, cinema/june.gd, pip_{morph,alive}.gd, pip_{head,limb}.gdshader, tissue.gdshader, round_wipe.gd, wipe_smudge.gd, title_portrait.gd, main.gd (`_rebuild_faces`), menus.gd (F9), powers.gd, core/{story_clock,pacing_probe}.gd, assets/people/*.glb, assets/pip/last/ (24 pictures, made by tools/last_faces.gd), tools/build_people.py, tests/{heal_last,all_shaders}.gd (new), tests/{f042_play,wipe_ways,alive_test,june_look}.gd
Tests, after the last edit of what they cover: `heal_last` last, old, rest, steps, shed 1, 2, 3 · `f042_play` play with keepcan, tap, click, caught · `wipe_ways` odds, fog, stop, spray, smash, other, palm, plain with junk · `wipe_test`, `itch_test`, `alive_test`, `title_preview`, `continuity_test`, `campaign_state`, `cat_story_test`, `fear_test` (931 checks), `fault_test calm` · `m032_checks` (0 issues), `m032_clip` (0 places), `dive_test`, `ending_sheet`, `run_feet`, `skin_check`, `maw_look`, `scopo_play`, `f031_play`, `story_rooms` F051 TRYPANO ROUTE9, `all_shaders`, `all_scripts`: PASS. `pip_natural long 540` (nine minutes in real time): the first piece came off by itself after 344 s, wrapped and healed.
Untested: nobody has played the new faces or seen the new June. The new lines are Proposed.
Rebuilt: both, 01:45 (full game .pck 904,466,544 bytes, demo .pck 329,633,652 bytes), demo ZIP 01:48 (340,856,952 bytes). All demo tests, `all_scripts`, `fear_test`, `first_start` for both and three starts of each exported game: PASS. **Upload this ZIP**, not an older one: the red screen while wiping was in the demo too.

## 2026-12-23, night · Claude · Last flaws of the hands (branch feature/phobias-round-2)

Changed: (1) No skin comes through the knit any more. When his wrist bent, the end of the hand model poked through the sleeve in small triangles; the cuff now stands off 3 mm (`wide` in wool.gdshader, set in hands.gd). Drawing the skin in instead opened a hole at the cuff. (2) The shop (F031): he steps right over to the lid and to the pile, so his right hand no longer reaches across (wrist 39° and 41° → 22° and 27°). (3) The shop, older fault: "That was the last one", and yet he lifted empty hands onto the bench as if there were a box in them, with the sound of cardboard. Now he feels along the empty shelf with his fingertips and comes back with nothing.
Files: rooms/{f031,hands}.gd, wool.gdshader, tests/cuff_look.gd (new).
Tests: `cuff_look` (twelve bends of the wrist from six sides, both arms) PASS. After the last edit, from start to end: `f031_play` play (mean strain 14 → 13.8), `f013_play`, `shaft_play` play, `trypano_play` from=exam, no script errors. `f032_play` and `f042_play` PASS after the cuff, before the last change to F031 (they do not share it). Looked at the pictures of all six.
Untested: nobody has played it.
Decided by the user: 50 fears first, then think about the 100. Asked whether all 50 can be finished by 3 January; the honest answer was no.
Rebuilt: both, 21:57 (full game .pck 904,042,508 bytes, demo .pck 329,209,616 bytes), demo ZIP 21:59 (340,450,088 bytes). All demo tests, `all_scripts`, `fear_test`, `first_start` for both and three starts of each exported game: PASS. **Upload this ZIP.**

## 2026-12-23, last · Claude · Hands that hold, and the sound of the old camera (branch feature/phobias-round-2)

Changed: the user found the hands still odd: "look reliable, sturdy and intentional". A measuring tool rode along in every 3D room and showed why: most hands were laid *near* a thing with a bent wrist, and closed on air. Now every grip has two sides (thumb or palm against fingers), the wrist stays nearly straight, the shoulder belongs to the body and not to the camera, and what he holds moves with the hand ([rules and tools](core/Claude-hand-notes.md)). Redone: ladder, hooks, rope, winch, bulb and knob; the pencil in the shaft (it came out through the back of his hand and flew home by itself; now he takes it, writes with a writing grip and lays it back); boxes, lids, tape and switch; watering can; attic chain, ladder and chest; flashlight, needle tube, door handles and drawer; cords, box lid, blanket, hand mirror, cupped hands and face; the mitten in the snow; doors and the shed bar. Sleeves have a knitted cuff. **Sound:** the user's own choice of TV static (DRAGON-STUDIO, Pixabay) runs softly under every 3D room with a small slip of the picture now and then. Pixabay is not CC0, so this is the user's exception; the MP3 itself stays out of GitHub, the credits name it.
Mean strain of the wrist (degrees past comfortable), before → now: wire room 50 → 14, shop 37 → 14, attic 37 → 18, shaft 38 → 20, needle in the exam room 56 → 14, January 9 21 → 12, bathroom 13 → 4, archive 8 → 4. The street is still 59 (72 before): flat hands on walls and one push that is never in the picture. Writing is 52: a bent wrist, as in life, judged from the picture. Earlier today the user was given better numbers for the wire room and the shop; the formula had two signs the wrong way round. These are the counted-again ones, for both sides.
Fixed on the way: (1) a hand that went from a new grip straight to an old one stopped being placed at all (shaft, street). (2) **Older fault, also in the demo ZIP of 19:21:** the nurse in Trypanophobia could walk on for good, through a bed, through him and through a door. "Arrived" was 5 cm, and stopping meant "walk 5 cm further". Four places in `trypano*.gd`. (3) Crossed arms at the chest and in the crawl space.
Files: cinema/arm_motion.gd, rooms/{worker,hands,touch,grips (new),old_camera (new),room,f002,f013,f014,f031,f031_clerk,f032,f042,f065,f071,f095,route9,scopo,trypano,trypano_deep,trypano_kit,trypano_staff}.gd, wool.gdshader, dive/out_of_reach.gd (static pauses too), endings.gd (credits), audio/camera/, tools/{camera_static,hand_fit}.py, hand_rest.gd
Tests: new `hand_gauge` (word `gauge` in a play test; it now also fails on any script error, which the plays did not notice before), `grip_bench`, `old_camera_test`. All plays from start to end PASS after the last change to the shared code, with the gauge: `f013_play`, `f031_play`, `f032_play`, `f042_play`, `scopo_play`, `trypano_play` (dark, ward, work, deep, exam), `shaft_play` (also `write`, new, and `breath`), `hall_fears_play` F002 and F065, `hall_safe_play` F071 and F094, `house_play`, `route9_play`. Also `hand_acts_test` F002, `wall_hand_test` TRYPANO, `hand_life_test` (its pretend arm was out of date, corrected), `campaign_sprint rooms` (pause, also in the dive), `fear_test`, `all_scripts`.
Untested: nobody has played it. The gauge cannot measure ropes, cords and moving things: those were judged from pictures.
Weak spots left: skin shows through the cuff in a few places; the right hand reaches far across at a lid on the far left; the end of the bare forearm can show when a hand rises. Videos 26, 27 and 29 still show the old hands.
Rebuilt: both, 21:22 (full game .pck 904,041,852 bytes, demo .pck 329,208,960 bytes, demo ZIP remade 21:26). All demo tests, `all_scripts`, `fear_test`, `first_start` for both and three starts of each exported game: PASS. **Upload this ZIP, not an older one** (the nurse).

## 2026-12-23, late · Claude · Promotion without the toilet (branch feature/phobias-round-2)

Changed: the user found the promotion too much about toilets and wanted more creativity. Six new videos, six ideas: a training tape about heights (26), an advert for the mannequin shop (27), a nature film about Pip with fewer friends from shot to shot (28), the same clip with two sounds (29), a puzzle (30), and five charms that turn 1,040 into 168,480 (31). Three new pictures. The posting plan leads with these; the toilet videos are "in the drawer". Video 20 is redone as the user asked: every note is only the toilet, no other instrument, no bass, no tuning; the tape, door, chair and scream are out, and a rush and a clonk from the same toilet recording take the tape's place. Pip conducts.
Files: promo/social/{ideas.py (new),funny.py,POSTING.md,posts/}, docs
Checked: video 20 has 76 of 78 notes in tune with no help (before, with help, 101 of 104). The scores in 31 come from `rules.gd` (`evaluate`), 19,260 from `target(15, 3)`. The films of the rooms are the real game (`f013_play`, `f031_play`, both PASS), only lighter. All seven files: size, length and loudness measured.
Untested: nobody has watched or listened to them. All lines and captions are Proposed.
Rebuilt: both, 19:21 (full game .pck 903,912,364 bytes, now with the "More shop items (trial)" switch; demo .pck 329,079,472 bytes, demo ZIP remade). All demo tests, `all_scripts`, `fear_test` and `first_start` for both PASS. The demo plays the same as the 18:41 one.

## 2026-12-23, night · Claude · Astra's trial items beside today's charms; Claude covers for Astra (branch feature/phobias-round-2)

Changed: Codex is at its usage limit until 26 Dec, 17:04, so the user asked for a way round it. The 15 cards, 6 stickers and 6 treats of Astra's trial can join the ordinary shop with a switch in Settings, "More shop items (trial)". It was not enough to turn Astra's own switch on: that one takes away the 16 luck charms, brings its own prices and is not in the exported game. Three shops in ten show a card that goes with something he owns. The Grab Bag can hold them too. Receipt keeps to the 36 points its card promises. A story scene at the table gives back bought treats and a running streak. The settings page has slimmer rows, so that one more fits.
Files: core/builds.gd, main.gd (`_gen_shop`, `_build_shop`, Grab Bag), menus.gd (settings), events/events.gd, tests/{all_items,lucky_balance}.gd
Tests: `all_items` (new: all 27 turn up, are bought with a click, are copied rightly, and never show with the switch off), `dice_alpha`, `lucky_test`, `lucky_table`, `demo_test`, `grown_kept`, `settings_check`, `events_play count`, `smoke_test` PASS. Whole runs of a clever buyer, 70 each: round 24.74 with, 25.13 without.
Untested: nobody has played with them on.
Needs a decision: on for good, or not. Off until the user says yes.

## 2026-12-23, evening · Claude · Two new fears, new ways in, luck in the shop, funny videos (branch feature/phobias-round-2)

Changed: **Heights** (F013, "The Last Rung") and **mannequins** (F031, "First Shift") are built and in the story, 17 fears in order ([notes](core/Claude-two-more-fears.md)). The four newest fears each come out of the dice table in their own new way, and there are two new quiet scares ([notes](core/Claude-ways-in-and-hits.md)). **Shop:** a reroll costs one coin more each time, 16 new charms (luck, order, two that copy others), 2 stickers, 3 treats ([notes](core/Claude-luck-and-copies.md)). **Marketing:** six videos and three pictures about the toilet, and a command that turns any sound somebody sends into a monster video ([posting plan](../promo/social/POSTING.md)).
Files: rooms/{f013*,f031*,ui_in,touch,fright,f095,trypano,f002,f071,marco}.gd, hall.gd (`_frights()` only), fears/registry.gd, core/{memories,lucky,builds}.gd, rules.gd, main.gd, uneasy.gd, menus.gd, promo/social/{funny.py,POSTING.md}, tests
Tests: in the three notes. After the last change also `f042_play`, `f032_play`, `f013_play` and `f031_play` from start to end, `lucky_test`, `lucky_table`, `grown_kept` (new), `smoke_test`, `table_new_test`, `table_toys`, `notebook_test`, `demo_test`, `demo_guide_test`: all pass. `events_play` passes for its four scenes and, as before, cannot drive email and others. The tune in video 20 was measured: 101 of 104 notes are in tune. Corrected: `dice_alpha` expected the item pool of 18 December. Rebuilt games: see the end of this entry.
Failed or untested: nobody has played or listened to any of it. One computer. `story_rooms` with M008 alone as the very first fear fails; the story never does that.
Needs a decision: all new names, lines and numbers; the dice changes of F042, F032, F013 and F031 (not built); whether Astra's trial set (15 cards, 6 stickers, 6 treats, off) should join the shop.
Fixed at the end: the exported **demo damaged its own memory while closing** (0xC0000374, every time when closed within about ten seconds, often later too; the full game did not). A 3D room that is made ahead and thrown away left lights, labels and its loading screen behind. New `core/tidy.gd` frees those, and background jobs finish before the game closes. One of those jobs (the people's walks) could wait for good when its room was thrown away: it no longer reads its file again. The snow outside the mannequin shop had no picture because of a wrong file name.
Tests of that: `half_made` (new: all 17 rooms thrown away after 0, 1, 6, 30 and 75 pictures, nothing left over), `story_rooms` all 17 rooms, `f031_play`, real exit codes of the exported games.
Rebuilt: both, 18:41 (full game .pck 903,911,244 bytes, demo .pck 329,078,352 bytes, demo ZIP remade). All demo tests PASS. Closing the exported games after 2 to 30 seconds: demo 18 of 18 clean, full game 9 of 9 clean (before: 0 of 8 within the first 300 pictures). `first_start` full game PASS; demo 1 FAIL (one picture of 264 ms, 150 allowed), then 3 of 3 PASS. **The demo ZIP uploaded before this one has the fault: upload the new one.**

## 2026-12-23, afternoon · Claude · The boat: June, her mitten, after the jump (branch feature/phobias-round-2)

Changed: see [the notes](core/Claude-boat-June.md). June is a real child with one knitted mitten and acts through the whole scene. After the jump the player sees the splash, comes up, talks to her and goes down the rope. The ending is on the same boat. Runners' feet no longer slide, in every fear. The boat is made ahead in the story, so going in takes 0.2 s.
Files: cinema/{june,overboard,morning,boat_take,out_of_reach_intro,storm,wood}.gd and shaders, rooms/{people.gd,knit.gdshader}, rooms/dive/{set,life,wreck,out_of_reach}.gd, core/{campaign,room_prep}.gd, core/room_files.json, main.gd (`open_dive`), assets/m032/{Set,Door}.glb, assets/people/{june,dad,mitten}.glb, tools/{build_people,hair_strands,boat_wood}.py, tests
Tests: in the notes. All pass.
Failed or untested: nobody has played or listened to it. One computer.
Needs a decision: the four new lines after the jump.

## 2026-12-23, night, second · Claude · The music is CC0 or our own too (branch feature/phobias-round-2)

Changed: the user decided "if you made them or use CC0 then keep them". Pip's hands and the cat's voice stay. The two songs by Luis Zuno, free but not CC0, are out. In their place, found on OpenGameArt after a search through 173 pages: "Since 2 A.M." by TAD in the shop from round 4, "Covert Action" by congusbongus in rounds 8 and 9. Both are CC0, in the same key (A minor) and as loud as the ones before. "Since 2 A.M." is cut to a loop of exactly 84 bars. A Vorbis file ends on a multiple of 64 samples and is filled up with silence, which clicks in a loop: `tools/found_music.py` avoids it, and the five cat songs never had it.
Files: scripts/{audio,main}.gd (two names), audio/action, tools/{found_music,asset_register}.py, tools/alpha_build.ps1 (brings the current list of sources along), tools/sources/cc0_music, tests/action_music_test.gd, docs
Tests: `action_music_test` (brought up to date: it was older than the cat songs; it now also checks that both songs go round), `all_scripts`, `asset_register`, then on the rebuilt games all demo tests, `fear_test` 931 checks, `first_start` on both, three real starts of each. All pass. The starts took 6 to 7 s instead of 5 to 6 while another game was running on the same computer. Reading the two songs takes 9 ms each. Time the start again on a quiet computer.
Failed or untested: nobody has listened to the two songs in the game.
Needs a decision: do they suit the game.

## 2026-12-23, night · Claude · Every sound effect and picture CC0 or the user's own (branch feature/phobias-round-2)

Changed: all 1,306 sounds, pictures and models in the game were traced to a source ([list](collaboration/asset-review.csv), [what the kinds mean](collaboration/rights.md)). New and CC0 or the user's own: the knock at the player's door (the user's own knuckles, three takes), the people next door in Trypanophobia, the whales of the dive ([sources](audio-sources.md)). Out of the game: the shark without a licence, which nothing loaded any more. The hall's concrete, planks and bricks and 291 of 297 files in `assets/ph` are byte for byte the ones Poly Haven publishes.
Files: scripts/knock.gd, audio/knock, audio/place/nextdoor.wav, audio/dive/hump_1-3.wav, assets/dive/shark_trial (removed), tools/{asset_register,clean_sounds,found_sounds,make_dive_audio}.py, tools/sources/cc0_freesound, tests/{knock_test,morph_show}.gd, docs, promo/itch-page/UPLOAD-STEPS.md
Tests: `knock_test` (new), `all_scripts`, `story_rooms` F051 and M008, `trypano_play` whole, `asset_register check` (no file without a source), then on the rebuilt games all demo tests, `fear_test` 931 checks, `first_start` on both and three real starts of each. All pass. Neither finished game contains an old file any more.
Failed or untested: `morph_show` stops at an old line (it expects a new run without blood, but since an earlier change the blood stays). It did not get as far as today's change. Nobody has listened to the three new sounds.
Needs a decision: nothing. The two songs were replaced the same night, see above.

## 2026-12-23, late · Claude · Harder scares in every fear (branch feature/phobias-round-2)

Changed: see [the notes](core/Claude-harder-hits.md), with the research. Nine new hits from CC0 recordings, never the same twice running, with an echo, shut ears and a heartbeat afterwards. Four quiet things at random moments: a step too many, bare feet running up behind him, somebody at the edge of the picture, a far scream. New last moments in the arcade (the mannequin's face), the archive (a hand out of the shelf), the stairs and the theatre. Scare sounds and figures are read and made with the room. One pause of a quarter of a second in the first seconds of the demo removed.
Files: core/first_light.gd, rooms/{scopo_kit,scopo_town,shock,fright,lunge,room,clown,marco,f002,f032,f051,f071,f094,f095,trypano}.gd, hall.gd (`_frights`, two hits), core/room_files.json, audio/shock, tools/{scare_sound,shock_sound}.py, tools/sources/cc0_scares, tests/{fright_test,lunge_look,marco_room_test}.gd
Tests: in the notes.
Failed or untested: `hall_test` fails without a renderer, as it always needs one; with one it passes. No person has played or listened to it. One computer.
Needs a decision: is it frightening enough, or too loud.

## 2026-12-23, evening · Claude · No lag on the way into a fear, no question, new hair and cars (branch feature/phobias-round-2)

Changed: see [the notes](core/Claude-smooth-ways-in.md). Both exported games bring their graphics programs with them, the driver finishes its own part on other processor cores before anything new is drawn (`core/card.gd`, `msaa_3d` in project.godot), the first start does it behind the content warning, every room is made in smaller steps and reads its files on other processor cores, and the hall is made ahead too. Two bugs in the shadows (F002) fixed: seven guests made in one moment, footsteps started again and again. A 3D room starts out of the dice game, Pip asks nothing. No skin through anybody's clothes. MakeHuman hairstyles (CC0) on all twelve people, three cars made here.
Files: rooms/{room,people,people_hair,arcade,f002,f014,f032,f032_attic,f042,f042_glasshouse,f071,f095,house,marco,route9,route9_yard,scopo_kit,scopo_town,trypano,trypano_deep,trypano_kit,trypano_staff,car_paint}, core/{campaign,memories,first_light,room_prep,ready_programs,room_files,card,graphics}, cinema/out_of_reach_intro, rooms/ui_in, demo.gd, menus.gd, project.godot, hall.gd, meta.gd, main.gd, endings.gd, assets/{people,cars}, export_presets.cfg, tools/{build_people,build_cars,hair_strands,ready_programs,room_files}.py, tools/{demo,alpha}_build.ps1 (`-Stage`), tests/{way_cold,way_from_table,steps_look,room_files,make_cost,skin_check,heads_look,cars_look,first_start}, story_route, story_rooms, demo_test, demo_through.
Tests: in the notes.
Failed or untested: one computer, one graphics card. No person has played it. The boat (M008) still takes about 2 s behind a still picture of the shop, and about 13 s the first time on a computer. Numbers given earlier today were too good: the driver knew the test program already.
Needs a decision: hair, cars, rooms without a question in play.

## 2026-12-23, newest · Claude · The whole story, spiders, dolls, and no more standstill at the table (branch feature/phobias-round-2)

Changed: see [the notes](core/Claude-story-and-new-fears.md). All 3D fears are in the main story in chapter order. The story ends: January 9 as the father, "Somebody Came", an empty table. Two new fears from Astra's script, spiders (F042) and dolls (F032). One wrong thing nobody mentions in Scopophobia, the needles and Marco Polo. [Notes on Fears to Fathom](scare-notes-fears-to-fathom.md). The table no longer stands still for two seconds while a room is made, and exported games carry their shaders.
Files: rooms/{route9,f042,f042_glasshouse,f042_silk,f042_legs,f032,f032_attic,f032_outside,scopo,trypano,marco,f002,f014,f051,f065,f094,f095,house,shaft,room}.gd, core/{memories,campaign,room_prep,first_skin}.gd, fears/registry.gd, endings.gd, main.gd (one line), assets/{ph,attic}, audio/{web,attic}, tools/{greenhouse_sound,attic_sound,build_doll}.py, tools/{alpha,demo}_build.ps1, export_presets.cfg, tests/{route9_play,f042_play,f032_play,f032_judge,room_pause,story_route,story_rooms,phobia_menu,stage_checks}.gd
Tests: in the notes, with what was not run again after the last change.
Failed or untested: no person has played it, nobody has listened, one PC. Dice changes of F042 and F032 are not built. The demo in `builds/Demo` is still the one from 01:00 without the faster loading.
Needs a decision: every new line, June's notes, the ending's name, the order of the fears.

## 2026-12-23 · Claude · A louder itch.io page for the demo (branch feature/phobias-round-2)

Changed: `demo-description.html` rebuilt from the text the user has on the page: big coloured titles, coloured boxes, demo and full game side by side, a click-to-open dice joke, one nearly hidden line. The file name to open is now the one in the ZIP, `LuckyLittleDiceDemo.exe` (the live text said `LuckyLittleDice_DEMO.exe`).
Files: promo/itch-page/{demo-description.html,UPLOAD-STEPS.md}
Checked: previewed with itch.io's own stylesheet, dark and light theme, and at 375 px wide with no sideways scrolling. Every tag and style in it was found on live itch.io pages.
Untested: not pasted into itch.io. Dice joke: sections inside sections were not seen on another page. The joke hints at a missing friend, and friends can't die in the demo.

## 2026-12-23, later · Claude · The demo gets ready for itch.io, and a TikTok video (branch feature/phobias-round-2)

Changed: demo only: no Story Tour, none of Pip's questions at the start or in the pause menu. Both games: a children's game stays on the clean, bright table until it turns (it went dark and bloody at its first word). `promo/itch-page`: steps, page text and six pictures for the demo, because the old page promised things that are only in the full game. `promo/social/19-five-games-demo.mp4` with a caption in POSTING.md.
Files: scripts/{menus,friend_end,spiral}.gd, tests/{demo_test,demo_through}.gd, promo/social/{games.py,POSTING.md}, promo/itch-page/{UPLOAD-STEPS.md,demo-description.html}
Tests, PASS: demo_test (back, without the demo), all_scripts, killed_test (0 to 4, plain, leave), dead_board. On the exported demo: demo_through (446 real clicks from the warning to the end card, both fears, one lost run), demo_test (back, SCOPO, TRYPANO), demo_guide_test. way_in_time on the exported demo with the weak graphics part, 1080p: about 25 pictures a second in both fears, 14 in the first second, and one standstill of about a second at the table while a room is made.
Failed or untested: no other computer, no person, no ears. The rooms were opened and closed in demo_through, not walked through.
Found: friends can't die in the demo, so its players never see a children's game. Three pictures in `art/real` look like photos from the internet and have no record.
Needs a decision: one children's game in the demo or not; where the three pictures came from.

## 2026-12-23 · Claude · Deaths as children's games, a new end for the demo, no more waiting before 3D (branch feature/phobias-round-2)

Changed: see [the notes](core/Claude-deaths-messages-demo.md#23-december-after-the-user-played-it-again-tested). In both games: the five deaths are children's games, words in bubbles in front, the dead friend stays on the board, near-miss lines, the score bar fits. Demo only: no archive, tutorial over after round 1, a new ending, the finished file resets after "You're a bad friend.", the next 3D room is made ahead.
Files: scripts/{friend_end,friend_body,friends,speech,main,meta,menus,tapes,demo,demo_door,demo_guide,paw_pose,pip_touch}.gd, core/{first_light,room_prep}.gd, fears/director.gd, rooms/{room,worker,scopo_kit,scopo_town,trypano_deep}.gd, tests/{dead_board,nearly_test,way_in_film,way_in_time,demo_test,demo_guide_test,killed_test,pip_touch_test}.gd
Tests: in the notes.
Failed or untested: nobody has played it yet. Speed measured on one PC. `continuity_test` line 26 still fails, as before.
Needs a decision: all new lines are proposals.

## 2026-12-22 · Claude · Speed, human moments, breath (branch feature/phobias-round-2)

Changed: Scopophobia and Trypanophobia open two to four times faster and are playable on a weak graphics chip, without looking different. People fidget and freeze when they notice him. His hand goes to a wall he walks beside. His breath is twenty single breaths of the user's. Sounds behind walls are muffled. A park, a scream, bed creaks, a chair and people in the next room, all found by the user, and the user's own knocking on doors. The demo has a hand that shows what to press. A logo replaces Godot's as icon and start picture. After the user played the demo: the player's own body and shadow, the way into Scopophobia, and Pip's throw with an 8-bit "Yeet!". Pip scratches with fingertips. No Pip is a still picture any more, on the start screen either.
Files: rooms/{room,forms,touch,worker,people,scopo,scopo_kit,scopo_town,scopo_folk,trypano,trypano_deep,trypano_kit,trypano_staff,fidgets,wall_hand,lungs}.gd, scopo_leaf.gdshader, core/{graphics,room_prep}.gd, scripts/{demo,demo_guide,pip_touch,pip_alive,pip_morph,paw_pose,title_portrait,main,meta}.gd, pip_alive.gdshader, pip_pose.gdshaderinc, rooms/{own_body,maker,ui_in}.gd, assets/night/head_shade.res, tools/{head_shade.gd,yeet_sound.py}, project.godot, export_presets.cfg, icon.png, icon.ico, assets/{logo,start,demo_hand}*, tools/{leaf_cards,found_sounds,real_takes,real_combos,logo,demo_hand}.py, audio/{breath,hands/brush,scopo,shock,place,foley,ambience}, assets/plants
Tests: [speed](core/Performance.md), [human moments](core/Claude-human-moments.md#tests), [demo guide](core/Claude-deaths-messages-demo.md)
Failed or untested: one PC, no real weak computer, nobody has watched or listened. Two whale clips are left out until their source is known.
Needs a decision: whether it feels right in play.

## 2026-12-22 · Claude · The user's own recordings (branch feature/phobias-round-2)

Changed: 16 recordings by the user are cut and in the game: the shout and scream in F014 (far away, echoing), something huge that breathes under the shaft, a rumble before scares, 57 computed sounds rebuilt from combinations of them, doors, switches, typing, knuckles, breath, bare feet, a blind, a tap, pipes, vents, an office chair.
Files: tools/{real_takes,real_combos}.py, audio/{keys,hands,steps/bare,ambience,night,place,scopo,shaft,shock,trypano,email,goodbye,foley}, scripts/{audio,ambience,friend_end}.gd, rooms/{f014,f051,f071,f095,scopo,shock,steps}.gd, tests/real_takes_test.gd, docs/core/Claude-real-recordings.md
Tests: [list and results](core/Claude-real-recordings.md#tests)
Promo: twelve videos for TikTok, Reels and Shorts, 1080 x 1920, numbers 7 to 18, made by `promo/social/` `monster.py` (the user's nine steps, full and short), `guess.py`, `more.py` and `rooms.py`. Captions, order and what to measure: `POSTING.md`. Pip's new lines in them are for the videos only (**Proposed**). Frames and levels checked, nobody has listened, nothing published.
Failed or untested: nobody has listened in play. The shouts are overloaded and should be recorded again.
Needs a decision: whether the levels and places are right.

## 2026-12-22 · Claude · Deaths by hand, the father's phone, a demo (branch feature/phobias-round-2)

Changed: five new cat songs (the fifth, Waiting Up, at the end of the day: tested with cat_music_test, cat_story_test, f9_test, music_dark_test and the exported demo; not judged by ear). Pip has real hands without arms, draws exactly under the fingertip and wipes like a person, with smears. Pip kills friends by hand, and they never come back. Messages, the father's old phone, replaced the Pip Archive. The PowerShell window looks and types like a real one. A playable demo: two fears, fifteen rounds.
Files: scripts/{friend_end,texts,archive,pip_shell,demo,demo_door,paw_arm,paw_pose,round_wipe,wipe_smudge,cups,friends,horror,tapes,meta,menus,main,audio}.gd, fears/director.gd, export_presets.cfg, tools/{cat_songs,killed_sounds,long_hand}.py, tools/demo_build.ps1, tests/{killed,messages,demo,shell}_test.gd, docs/core/Claude-deaths-messages-demo.md
Tests: [list and results](core/Claude-deaths-messages-demo.md#tests)
Failed or untested: no human playtest, nobody has heard the songs, one PC.
Needs a decision: the six people and their lines, the "killed" picture, whether holding E stays.

## 2026-12-22 · Claude · How everybody walks, and what hands do (branch feature/phobias-round-2)

Changed: the new run is on every person in the 3D rooms. New walk and jog. His hand now really holds door knobs, the light switch, the drawer, the lever and buttons. It used to stop beside them. Knobs are twisted, a locked door is tried, fists swing from the shoulder, his fingers close thumb and middle joint first. New: holding E crushes, shakes or smashes what he has in his hand.
Files: rooms/{people,hand_acts,loose,worker,siege,scopo,scopo_voices,trypano,trypano_deep,f014,f051,f071}.gd, cinema/arm_motion.gd, audio/hands, tools/hand_sound.py, tests/{hand_acts_test,hand_life_test,knob_look,knob_sheet,run_look,stairs_look}.gd, docs/core/Claude-walking-and-hands.md
Tests: [list and results](core/Claude-walking-and-hands.md#tests)
Failed or untested: no human playtest, no headphones, one graphics card.
Needs a decision: whether it looks right, and whether holding E stays.

## 2026-12-22 · Claude · How people turn and run (branch feature/phobias-round-2)

Changed: people turn head first and with their feet after it. Before a run they set one foot back and lean. The run has working arms, turning hips, short quick first steps and a lean that follows the acceleration.
Files: rooms/{people,scopo}.gd, tests/run_look.gd (new), docs/core/Claude-running-notes.md (new)
Tests: [list and results](core/Claude-running-notes.md#tests)
Failed or untested: no human playtest, one graphics card.
Needs a decision: whether it looks right.

## 2026-12-22 · Claude · He sprints as soon as he has turned (branch feature/phobias-round-2)

Changed: the man in the park stands farther away and turns at 12 m. The slow walk before the run is gone: he stands, then sprints. His footsteps are heard when a foot comes down, not every so many metres.
Files: rooms/{scopo,scopo_town}.gd, tests/scopo_play.gd
Tests: [list and results](core/Claude-eaten-and-hospital.md#sixth-pass-same-day-he-sprints)
Failed or untested: no human playtest, no headphones, one graphics card.
Needs a decision: whether the result is approved.

## 2026-12-22 · Claude · Why the man leaves the shed (branch feature/phobias-round-2)

Changed: he leaves because another shed's door bangs in the wind and he thinks the player is in there. He tears at that one, finds it empty, runs back, and hunts again. Before, he simply walked off. When he loses the player in the chase he now searches in a hurry and is heard doing it.
Files: rooms/{scopo,siege}.gd, tests/scopo_play.gd
Tests: [list and results](core/Claude-eaten-and-hospital.md#fifth-pass-same-day-why-he-leaves)
Failed or untested: no human playtest, no headphones, one graphics card.
Needs a decision: whether the result is approved. "He thinks I'm in there." and "He knows." are Proposed.

## 2026-12-22 · Claude · The man at the door goes quiet (branch feature/phobias-round-2)

Changed: in the middle of his attack he stops and listens at the hole. After he has left, his face comes back round the edge once. New quiet sounds. Holding costs no strength while he is silent.
Files: rooms/{siege,scopo,scopo_town}.gd, tools/ear_sound.py (new), audio/shock/ear_*.wav (new), tests/scopo_play.gd
Tests: [list and results](core/Claude-eaten-and-hospital.md#fourth-pass-same-day-creepier)
Failed or untested: no human playtest, no headphones, one graphics card. All sounds are synthesised.
Needs a decision: whether the result is approved.

## 2026-12-22 · Claude · The hand in the archive, and the man at the door (branch feature/phobias-round-2)

Changed: in F071 he looks back at what has his foot, a hand with very long thin fingers, and a second one that climbs his leg. In Scopophobia the man screams while he runs, hammers on the hiding place, tears boards out of the door, reaches in and tries to break it in half. SHIFT holds it shut. Lines that said the obvious are gone. Notes on how fingers move.
Files: rooms/{long_hand,held,siege}.gd (new), rooms/{f071,scopo,scopo_town,hands}.gd, tools/{long_hand,rage_sound}.py (new), assets/night/long_hand.glb, audio/scopo, tests/{held_sheet (new),scopo_play}.gd, docs/core/Claude-hand-notes.md (new)
Tests: [list and results](core/Claude-eaten-and-hospital.md#third-pass-same-day)
Failed or untested: no human playtest, no headphones, one graphics card. All sounds are synthesised.
Needs a decision: whether the result is approved. The new words are Proposed.

## 2026-12-22 · Claude · Real eyes, readable hiding, looser hands (branch feature/phobias-round-2)

Changed: no leaning black edge and about an eighth of the blur in all 3D rooms. Realistic eyes on the way into Scopophobia. Hiding shows where, when to hold the breath and when to come out, and the man always comes once the door is shut. Fingers and wrists move one after another. Arms swing when he runs. Longer notes on how body cameras behave.
Files: hall_camera.gdshader, rooms/{seen,chest,guide,room,scopo,scopo_town,ui_in,worker}.gd, rooms/real_eye.gdshader (new), cinema/arm_motion.gd, tests/{scopo_play,m032_clip,m032_sheet,hand_life_test (new)}.gd, docs/core/Claude-camera-notes.md (new)
Tests: [list and results](core/Claude-eaten-and-hospital.md#second-pass-same-day)
Failed or untested: no human playtest, no headphones, one graphics card.
Needs a decision: whether the result is approved. The new words are Proposed.

## 2026-12-22 · Claude · Eaten, hidden, and a real hospital (branch feature/phobias-round-2)

Changed: the man in the street has a mouth and eats him, hiding in sheds and wardrobes, a bigger map, a locked front door. A furnished hospital with 17 more people. The last needle comes straight at his eye, he grabs it and loses. Needles crack the dice. Archive shelves close over the table before F071. The 3D camera moves like a body camera. New content warning lines.
Files: rooms/{maw,chest,trypano_things}.gd (new), rooms/{maw_lining,maw_flesh}.gdshader and maw_shape.gdshaderinc (new), rooms/{scopo*,trypano*,room,seen,ui_in}.gd, rooms/people_skin.gdshader, hall_camera.gdshader, menus.gd, tools/bite_sound.py, audio/{scopo,shock}
Tests: [list and results](core/Claude-eaten-and-hospital.md)
Failed or untested: no human playtest, no headphones, one graphics card. All sounds are synthesised.
Needs a decision: whether the result is approved. The new spoken lines are Proposed.

## 2026-12-22 · Claude · The user's second round on the phobias (branch feature/phobias-round-2)

Changed: hospital corridor wider with flickering lights and a ward behind it, where he asks the way (`trypano_deep.gd`). Shelves collapse and he crawls out. Street with 53 people, each with a voice and steps, blinds shut until he lifts one. Camera: blur when he turns, muffled sound, handheld shake. Sounds of a place in every room, footsteps lower. Random frights. Chase sound fixed. Eyelids no longer hide the filter. Doors swing away from him. Pip's grab steadied, the cursor is thrown and falls. Content warning checked line by line. Five new charms. Something of the room follows him to the table (`follows.gd`). Mask straps fit the head, the passage behind the ward has its ceiling. Collision of everything that stands at an angle fixed (only two corners were counted).
Files: rooms/{room,scopo*,trypano*,f002,f051,f065,f071,f094,f095,marco,arcade,house,worker,shock}.gd, rooms/{fright,doors,eyelids,seen,scopo_voices,trypano_deep}.gd (new), hall.gd, hall_camera.gdshader, menus.gd, rules.gd, main.gd, uneasy.gd (new), cursor_grab.gd, pip_touch.gd, tools/place_sound.py, audio/place
Tests: `parse_all`, `escape_test` on all ten rooms (hospital 5,004 places, street 23,967 in two halves), which now also looks for missing ceilings, `masks_look` (pictures of every mask), `layers_test`, `doors_test` SCOPO and TRYPANO, `eyes_test` F095, SCOPO, TRYPANO, `fright_test` six rooms and gentle, `follows_test`, `scopo_play` caught / gentle / odd, `trypano_play` from=dark normal / gentle / odd, `hall_fears_play` F002 normal / gentle / pause and F065, `hall_safe_play` F071 and F094 normal / gentle, `alpha_test` F051 normal / gentle, `house_play` normal / gentle, `marco_room_test`, `hall_test`, `way_in_look` eight rooms, `phobia_menu`, `cursor_grab_test`, `warning_test`, `table_new_test -- items` pass. `charm_balance` ran without errors. `dive_test` passes all 45. `room_speed` 1920x1080, Radeon RX 9060 XT: hospital from 128 fps, street 87 to 129 with 53 people (it was 60 before people were asked for their place only once per frame).
Failed or untested: no human playtest, no headphones, one graphics card. All sounds are synthesised.
Needs a decision: the ward's spoken lines and the charms with their lines are Proposed. Needles in people's faces were asked for by the user and go past the director's "no injury" line: clean steel, no blood, no wounds, fewer in the gentle version.

## 2026-12-21 · Claude · Ways in from the table, and the hits (branch feature/phobias-round-2)

Changed: nine new ways into the 3D rooms, all made of the dice table's own interface. Needles hold him still instead of blocking him, loom by blur and distance, and have a new ending. Hits in F002, F051, F071 and F094. Theatre rows slam. F9 only, except the boat's flood, which belongs to its own intro.
Files: rooms/ui_in.gd (new), rooms/{room,trypano,f002,f051,f065,f071,f094,f095,scopo}.gd, cinema/boat_take.gd, core/room_prep.gd, tests/{way_in_look (new),trypano_play,alpha_test,hall_fears_play,hall_safe_play,tour_film}.gd, tools/slam_sound.py (new), audio/shock/{needle,lamp_out,shelves}.wav, audio/theatre/slam0-2.wav
Tests: [list and results](core/Claude-ways-in-and-hits.md)
Failed or untested: no human playtest, no headphones, one graphics card.
Needs a decision: whether any of it is approved.

## 2026-12-21 · Claude · Every phobia, second pass (branch feature/phobias-round-2)

Changed: about 27,800 needles in Trypanophobia. Marco's arcade built in place of the boxes. The stairs rebuilt around someone ahead of him. A new moment in F001, F002, F065, F071, F094, F095, M008 and Scopophobia. F014 left alone. F9 only.
Files: rooms/arcade* (new), rooms/trypano*, rooms/{marco,f002,f051,f065,f071,f094,f095,scopo,scopo_town}.gd, rooms/house_glass.gdshader, rooms/dive/out_of_reach.gd, hall.gd, tests/{arcade_look,moments_look,tour_film}.gd (new)
Tests: [list and results](core/Claude-every-phobia.md)
Failed or untested: no human playtest, no headphones, one graphics card. Hands still clip at times.
Needs a decision: whether any of it is approved.

## 2026-12-21 · Claude · Save safety and Bo's roll (branch fix/save-safety)

Changed: found by an outside code review, all three reproduced first. (1) Closing on the content warning overwrote File 1 with an empty game: nothing is saved now until a file has been opened. (2) A damaged save showed as New File: saves and Pip's memory are now written beside the old file, checked and swapped, with one backup that opens by itself. If both are unreadable the title says "Can't be read", and only Erase clears it. (3) The one-roll dare counted what was left instead of rolls made, so Bo's or Biscuit's extra roll broke it. Resting costs a roll but no longer counts as rolling.
Files: save_file.gd (new), main.gd, menus.gd, meta.gd, tests/save_safety_test.gd (new), tests/table_new_test.gd
Tests: save_safety_test (warning, damaged, broken, rolls), wipe_test, onboarding_test (6 steps), continuity_test, table_new_test, campaign_state, campaign_sprint pass. shop_power_test ran without errors.
Failed or untested: slot_motion_test fails at line 52 (idle lift and bounce) on the old code too, its save checks pass. No real power cut or exported build tried. settings.json has no backup.

## 2026-12-21 · Claude · Two new fears, desktop Pip's black fringe, voice list

Changed: Scopophobia and Trypanophobia play from start to end from F9. Desktop Pip has no black fringe. People turn with their feet first.
Files: rooms/scopo*, rooms/trypano*, rooms/people.gd, fears/registry.gd, outside.gd, desk_pip.gd, pixel_cut.gd, tools/neighbour_sound.py, tools/hospital_sound.py, audio/scopo, audio/trypano, docs/voice-recording-list.md
Tests: scopo_play, trypano_play, room_speed, edge_shape_test and people_turn pass. [Details](core/Claude-needles-and-neighbours.md)
Failed or untested: no human playtest, no headphones, one graphics card. Sounds are synthesised.
Needs a decision: F004 already uses the name Scopophobia, the ending lines, campaign entry, licensed recordings.

## 2026-12-21 · Astra · Local source repository and second trailer cut

- **Tested locally** · Initialized main with no existing project history. Added .gitignore, .gitattributes and docs/collaboration including the large-file list, source evidence register, check.py and branch workflow. Source checkpoint a53f0b6 packed to 430.92 MiB. All 19 oversized local files ignored. No Git LFS tracking, remote or publication. Local-only author Astra. No gameplay edits.
- **Tested** · Godot 4.8 --import on a clean filtered checkout, then two disposable test_save.json main-scene checks. Pip and five dice loaded both times. Shutdown reported UI resource leaks including one CanvasItem and 13 instances. No speech helper, fresh hardware, GitHub Desktop or live remote test. Source rights remain incomplete. The local check.py pattern scan passed after correcting a false match inside a screenshot name.
- **Tested** · promo/trailer capture.gd pull and paper jobs, score.py, voice.py take list, edit.py and review.py. V2 uses the existing Pip action, paper effects and the actual synthetic shaft call twice. Full 90-second decode passed with 5,400 video frames, 4,320,000 stereo frames, four silence checks and −4.96 dBFS sample peak. Sampled the changed shots and listened to the new sections. Supplemental ZIP integrity passed. Opening voices reused, synthesis not rerun. Master and earlier export both local. Creative review pending.

## 2026-12-21 · Astra · Targeted corrections and trailer

- **Tested** rooms/room, f095, marco, looking_glass, core/room_prep and campaign. stage_perf fresh profiles across all five openings and campaign_sprint rooms passed. Long preparation, Marco impact and setting-change spikes remain. [Detailed report](core/Corrections.md).
- **Tested** tapes, menus, meta, core/collapse, core/pantry and main. discovery_test initially lacked an archive in its fixture. Corrected to open the real panel. Passed with restore, collapse_test, campaign_sprint, dice_alpha and dice_study offers (1,200 seeded runs). Long wins still run out of unlock opportunities. No standard price changes.
- **Tested** music_switch_test with drain, stage_checks with native resizes, staged Windows release build and two isolated launches. Forced quit still warns. No live speaker, OS composite or wrist art sign-off.
- **Tested trailer** [promo/trailer](../promo/trailer/README.md) with separate Godot capture, synthetic voices, original cello cue, edit and archive. Retook interrupted reroll. Fixed review script audio loading and reran. Checked all 5,400 timestamps, half-second visual samples, complete soundtrack and ZIP integrity. No publication, no player saves, no Git repository.

```text
## YYYY-MM-DD · Agent · Short title
Changed:
Files:
Tests: name, pass or fail, and how it was run
Failed or untested:
Needs a decision:
```

---

## 2026-12-21 · Astra · Stability and trigger audit

**Tested components, partial art review.** game/scripts/{pip_touch,pip_alive,pip_morph,desk_pip,rooms/marco}.gd, tests/{stage_checks,stage_perf,dice_study}.gd. Fixed four gesture cases, synchronized normal gaze, hardened desktop lifecycle, cached synthetic effects and compared nine shop conditions. docs/core/{StageAudit,AlphaReadiness}.md, code-map, TODO and handoff updated. No Git repository. No new switches enabled.

Disposable Godot passes · stage_checks (ten), itch_test, pip_touch_test, alive_test, first_memory, campaign_state, campaign_sprint (logic, rooms, rooms cancel), smoke_test, friendship_test live, collapse_test live, voice_test, cat_story_test first and again, music_switch_test, farewell_test click, marco_test, marco_room_test, stage_perf fresh and restored, dice_study isolate. See [audit](core/StageAudit.md) for fixture failures, restored baseline correction, initial probe leaks and audio warnings. Cold stalls and Windows compositor issue remain open. No full-motion, hardware mic, public build or complete natural-play sign-off.

## 2026-12-20 · Claude · The piano farewell is in the true ending
Changed: the user approved the cat's milestone and said to add both. The piano plays in "Put the Dice Down", from Pip's first line until it ends or the player clicks. Made from the M4A, as an MP3, because Godot can't play M4A.
Files: scripts/{audio,endings,friends}.gd, audio/farewell/piano.mp3, tools/farewell_piano.py, tests/{farewell,endings_two,endings}_test.gd
Tests: farewell_test (click, whole), endings_test, endings_two_test, cat_story_test (first, again), cat_music_test, smoke_test passed
Fixed: the clicker in endings_test never got through the 2021 memory. The game itself was fine.
Failed or untested: nobody has listened yet. No packaged build or slower computer.

## 2026-12-20 · Claude · Piano farewell, and the cat in the original loops
Changed: a solo piano arrangement of the title theme as a recording for review. The smooth cat now sings part of the original table and shop tunes, less as the story goes on, and leaves for good after the first friend's goodbye (proposed milestone, saved in the slot). The two cat demo tunes are gone from the code, their recordings stay.
Files: tools/farewell_piano.py, scripts/{audio,music_gen,cat_voice,friends,main,menus}.gd, tests/{cat_story,cat_music,cat_voice,friend_music,collapse}_test.gd, docs/core/{Farewell-music,Cat-instrument}.md, docs/core/farewell, docs/core/cats/original_loops
Tests: all passed on the final code, headless or on a hidden desktop: cat_story_test (first, again), cat_music_test, cat_voice_test, friend_music_test, collapse_test music, music_dark_test, music_switch_test, voice_test, f9_test, menu_look, smoke_test
Failed or untested: nobody has listened to either. No packaged build or slower computer.
Needs a decision: the cat's milestone. Whether the piano is right, and its open ending.

## 2026-12-20 · Astra · Standalone dice and internal alpha

**Tested prototype** · game/scripts/main.gd, rules.gd, core/builds.gd and pantry.gd. Added 18 experimental items, guided offers and income limits, faster rolls, score details and a release guard. game/export_presets.cfg and tools/alpha_build.ps1 produced builds/DiceAlpha. docs/core contains the [study](core/DiceAlpha.md), two dice-results JSON runs, [proposed lore review](core/Continuity.md) and [alpha report](core/AlphaReadiness.md). Updated map, TODO and handoff. No Git repository.

Disposable profile passes · dice_study (two passes of 24 × 80), core_sim, friendship_test baseline, rendered dice_alpha, alpha_probe legacy save, benchmark and notices, Windows release smoke 1,200 frames. Fixed initial shop text clipping and benchmark input timing. A transient cat_voice parse failure cleared following Claude's fix. Later cat mix postdates export. Trial still trails baseline. Licensing, human campaign, mic, listening and 3D performance remain open. No publication or lore edits.

## 2026-12-20 · Claude · The cat, softer, 8-bit, and out of the horror

Changed after the user's feedback: a soft synth voice after descriptions of MeowSynth, in an 8-bit and a smooth version. The cat is about 8 dB further back and sings less than half the time. Cats only in the table and shop tunes, never in late rounds, distorted music or from story stage 5. The horror cat tune was removed.

Files: `cat_voice.gd`, `music_gen.gd`, `audio.gd`, `menus.gd`, `cat_voice_test`, `cat_music_test`, `docs/core/Cat-instrument.md`, `docs/core/cats/`.

Tests, disposable profiles, passed on the final code: `cat_voice_test`, `cat_music_test`, `friend_music_test`, `collapse_test -- music`, `voice_test`, `f9_test`, `menu_look`, `smoke_test`. Existing tunes identical to before. `cat_music_test` failed once because the test did not set the game's phase.

Failed or untested: nobody has listened. MeowSynth itself was not heard. No packaged build.

Needs a decision: 8-bit or smooth, the level, and whether it replaces the current tunes.

## 2026-12-20 · Claude · A cat that sings, and three demos

Changed: a cat instrument measured from the user's Pixabay meow, three 30-second tunes for it, and an F9 preview, off by default. Nothing replaced.

Files: new `tools/cat_voice.py`, `tools/cat_src/`, `scripts/cat_voice.gd`, `audio/cat/voice.json`, tests `cat_voice_test` and `cat_music_test`, `docs/core/Cat-instrument.md`, `docs/core/cats/`. Edited `music_gen.gd`, `audio.gd`, `menus.gd`, `docs/audio-sources.md`.

Tests, disposable profiles, all passed: `cat_voice_test` (notes and three tunes), `cat_music_test`, `voice_test`, `f9_test`, `smoke_test` on the final code. `friend_music_test`, `menu_look` and `collapse_test -- music` before a last change to the cat's tone. The five existing tunes were compared with the code from before and are identical. The first version clicked faintly when the mouth moved and jumped in pitch after the slide in. Both fixed.

Failed or untested: nobody has listened. No packaged build. MeowSynth and Nyasynth were not heard, only read about.

Needs a decision: whether it sounds right, and where it may play.

## 2026-12-20 · Claude · Pip at every stage, three last designs, five goodbyes, friends' instruments

Changed: Pip's muscles, breathing and posture now cover the drawn Pip and every later stage, with contradictions from stage 4 and full stillness from stage 5. Three proposed last designs and eight new later events. The four goodbye films gained the other friends, new sounds and aftermaths, Tilly's gained a replacement, and Nib has a fifth film. The friends who are left act out Astra's signals. Each friend has an instrument while the Collapse preview is on.

Files: `scripts/{pip_alive,pip_touch,pip_faces,anim,audio,menus,main,friend_acts}.gd`, `scripts/pip_{drawn,head,still,alive}.gdshader`, `pip_pose.gdshaderinc`, `scripts/events/goodbye*.gd`, `catalogue.gd`, one-line hooks in `core/{friendship,collapse}.gd`, `tools/{goodbye_sound,friend_music}.py`, `audio/{goodbye,friends}`, tests `alive_{heads,drawn,last,films,speed}`, `friend_music_test`, `friends_play`, and updates to `alive_test` and `goodbye_play`.

Tests, disposable profiles: passed on the final code: `alive_test` (every form, every later event with all three designs), `pip_touch_test`, `friend_music_test`, `collapse_test` live and music, `friendship_test`, `smoke_test`, `goodbye_play board`. Passed earlier the same evening, before a last change to when Pip goes still and a switch for the drawn Pip: `collapse_test` default and read, `friendship_memory` write and read, `friends_play`, `goodbye_play` for the other four, all five again with gentle and rest, `voice_test` (tape 032, no regression left), `others_play`, `events_play` (happier, count, closer, turns), `email_play`, `itch_test`, `campaign_state`, `slip_test`, `morph_test`, `menu_look`.

Failed on the way, fixed: `alive_test` expected the old still drawn Pip, `friends_play` waited too short, and a full stillness could start in the middle of a blink (fixed in the game). `collapse_test read` and `friendship_memory` fail when run without their first half.

Speed at 1080p on the user's computer: see core/Pip-alive.md. Films in `docs/core/films`.

Failed or untested: nobody has played or listened. No packaged build, no slower computer, no natural campaign with real losses. No single reference with both the smile and the dark eyes was found.

Needs a decision: the last design, the goodbye assignments and whether they replace those in the story, who is at Biscuit's door, the instruments, and the drawn Pip that now moves in normal play.

## 2026-12-20 · Astra · The Collapse of Friendship

Tested prototype, off by default. Added core/collapse.gd and tests/collapse_test.gd. Connected core/friendship, main, friends, props, menus, audio and music_gen. Updated Collapse, code map, approvals, TODO and handoff. No Git. No real saves used.

Godot 4.8 disposable tests passed. collapse_test write/read rehearsed eight stages, five simulated departures, three imitations, pause, interruption, photograph, restoration and restart. Live mode reached the opening via scoring. Music mode played and restored jazz, shop and intense using dummy audio. Initial live test hit the intended power tip and the first shop audio test stayed in play. Corrected fixtures to mark the tip seen and use normal phase selection, then both passed. friendship_memory write/read, friendship_test default/baseline/live/tip, first_memory and rendered f9_test passed. Seeded results matched 240 points, charges and next random draw.

Director decisions in core/Collapse.md. No actual film handoff or activation, human listening, complete natural campaign or final departure test. Late gates were staged. No claim of ordinary-play reachability.

## 2026-12-20 · Astra · Friendship memory and silent replies

Tested prototype. Changed scripts/core/friendship.gd, added tests/friendship_memory.gd and updated Friendship, approvals, map, TODO and handoff. No Git. Godot headless disposable profiles only. friendship_memory write/read passed across processes, all 20 simulated survivor directions, competing pairs, file isolation, interrupted opener and reduced effects. friendship_test baseline, live, tip and default passed with identical seeded results. first_memory passed. No failed checks. Actual goodbye films, rendered gesture quality and human timing untested. Remaining dialogue awaits review.

## 2026-12-20 · Astra · Friendship preview

Tested prototype, creative approval pending. Added scripts/core/friendship.gd, hooks in main, menus and friends, tests/friendship_test.gd and docs/core/Friendship.md with screenshot. Updated map, approvals, TODO and handoff. No Git. No progression threshold, save schema, ability or dice edits.

Disposable Godot runs passed friendship_test baseline, live, tip and rendered capture, first_memory and rendered f9_test. Same seeded 240 points, charges [1,0,1,1,1] and next RNG draw 0.726995766162872. Initial test assumed held dice survived new_hand. Corrected fixture. Live test exposed the power prompt interrupting a conversation. Reserved that hand for the prompt and fixed a type error before rerunning. Tested departure payload directly, not the unapproved films. Long-session appeal, human timing and Claude's art review remain open.

## 2026-12-20 · Claude · Pip's living face, four goodbyes, tape 032

Changed: tape 032 waits for the theme instead of staying silent. Realistic forms of Pip have independent eyes, lids, brows, mouth and jaw. Prototypes, F9 only: the final form, ten impossibilities after it, four friend disappearances. "Like the Others" is still F9 only.
Files: game/scripts/{voice,pip_alive,pip_touch,main,menus}.gd, pip_alive.gdshader, events/{pip_face.gdshader,catalogue,goodbye,goodbye_door,goodbye_mirror,goodbye_error,goodbye_window}, tests/{alive_test,goodbye_play,pip_sheet,voice_test,menu_look}, docs/core/{Pip-alive,Goodbyes}.md.
Tests: PASS after the last script edit: alive_test, goodbye_play (door and window normal; mirror and error normal after their fixes; all four gentle), voice_test, pip_touch_test, others_play, events_play (happier, count, closer, turns), email_play, itch_test, campaign_state, menu_look. slip_test, morph_test and smoke_test finish without errors and print no PASS.
Failed or untested: events_play without arguments fails because it cannot drive email and others, which have their own tests. Nobody has played or listened. No packaged build, no speed measurement.
Needs a decision: see the ends of the two notes.

## 2026-12-20 · Astra · First memory scheduling

**Tested prototype.** [Measurements and limitations](core/FirstMemory.md). Changed game/scripts/core/{campaign,story_clock,pacing_probe}, tests/{campaign_sprint,campaign_route,pacing_trial,pacing_probe,first_memory} and docs/{core/FirstMemory,APPROVED_FEATURES,AI_HANDOFF,TODO,code-map,DEVELOPMENT_LOG}. No Git. No Claude gameplay edits. Normal Round 10 preserved.

Passed isolated Godot first_memory, pacing_trial, pacing_probe, campaign_state, campaign_sprint and rendered rooms and rooms cancel, including all five reload markers. Three accelerated campaign_route intro trials entered at arc 2 and passed board restoration. The first fast test starved until the settled-roll change. Corrected the later-room test to advance a hand after the skip. No full objective rerun or human playtest. Review character recall, timing and comfort before enabling.

## 2026-12-20 · Claude · Clicking Pip, silences, "Like the Others"

**Tested, sequence is a prototype** [Notes](core/Pip-touch.md). Files in game/scripts/{main,meta,menus,anim,pip_touch,pip_faces,beats}, events/{others,event,catalogue}, tools/descent_sound.py, audio/pip, tests/{pip_touch_test,others_play,menu_look}. Also the graphics buttons in Settings, volume in the pause box of sequences, and a fix in anim.gd: Pip's eyes following the mouse no longer show the drawn face at stage 10.

Passed: pip_touch_test, others_play (plain, touch, gentle), itch_test, campaign_state, questions_test, email_play, events_play (happier, count, closer, turns). slip_test, morph_test and smoke_test finished without errors but print no PASS. voice_test FAILS at line 87 (tape 032), in files not changed here. No human has played or listened. No packaged build.

Needs a decision: who the others are, the wording, and whether the sequence enters the story.

## 2026-12-19 · Claude · Footsteps, speed, Pip's own change, Spectrophobia rebuilt

**Tested** [Everything, with tests](core/Claude-session.md). [Performance](core/Performance.md), [Spectrophobia](core/Spectrophobia.md), [sound sources](audio-sources.md). Not judged by a person yet.

## 2026-12-20 · Astra · Experimental pacing correction

**Tested prototype** [Timing, limits and decisions](core/PacingTrial.md). Files in game/scripts/{flashes,props,friends,arc,core/campaign,core/story_clock,core/pacing_probe}, tests/{pacing_trial,campaign_route}, docs/{core/PacingTrial,AI_HANDOFF,TODO,code-map,DEVELOPMENT_LOG}. F9 Campaign test only. Separate atmospheric recovery, story priority and major cooldown. No Git.

Passed Godot pacing_trial, pacing_probe, campaign_state and campaign_sprint plus four accelerated campaign_route trial comparisons. Early harness playback errors and one abnormal exit. All final route comparisons clean after awaiting the rendered workshop snapshot. No human tests, full Warning Email playback or new campaign approval. Review 90 seconds and early invitation timing.

## 2026-12-20 · Astra · Read-only pacing diagnosis

**Tested** game/scripts/{flashes,core/pacing_probe}, game/tests/pacing_probe and shared docs. Godot headless pacing_probe and campaign_sprint passed on disposable profiles. Reproduced 281/80 with 6s quiet and 43m cooldown. Verified actual F7 input, stage gates, calm, bandages, timer independence, recovery, caller labels and unchanged answers. Initial campaign probe failed read-only assertion because candidate() initialized preferences. Replaced with pure limit inspection and retested. No rendered UI inspection or access to live player data. No pacing changes. No Git.

## 2026-12-19 · Astra · Campaign integration sprint 002

**Tested prototype.** [Evidence and proposals](core/Sprint002.md). Fixed unattached title controls in rooms/room, applied the motion setting to shared walking effects and extended core/{campaign,playtest} and menus with local timing, memory, event history and optional ratings. Tests changed in campaign_route, campaign_sprint, campaign_soak, house_play and objectives. Updated docs/core/Sprint002, code-map, APPROVED_FEATURES, TODO and AI_HANDOFF. No Git. No changes to Claude's encounter files or the live schedule.

**Passed** on isolated Godot 4.8 profiles: campaign_state, campaign_sprint (including feedback, 100 opportunity draws and four synthetic skill paths), campaign_sprint rooms and rooms cancel retry, campaign_route study extended with three windowed strategies, objectives full keep fresh and resume, campaign_soak 50 mix and 5 profile. Five actual objectives in 38:45 accelerated game time with manual requests and the boat intro skipped. No final departure.

**Limits.** First cancel attempt stopped after Marco without a summary, headless focus measurements were zero, early pilots failed or timed out before corrections. Full boat intro, cold Marco stall, sustained 60 FPS, human comfort, narrative effectiveness and multi-deadline campaign duration remain open. Seek approval for story bridges and earlier voluntary invitations.

## 2026-12-19 · Astra · Developer campaign and local diagnostics

**Tested prototype.** [Results and caveats](core/Sprint.md). Changed game/scripts/core/{campaign,story_clock}, main, menus, meta, flashes and fears/director, tests/{campaign_route,campaign_sprint}, docs/{core/Sprint,code-map,AI_HANDOFF,TODO,DEVELOPMENT_LOG}. No Git. No live schedule approval or room edits.

Disposable Godot 4.8 tests passed campaign_state, campaign_sprint, campaign_route keep, study and study keep extended, campaign_sprint rooms and rooms cancel. Four synthetic profiles reached credit 38. Real scripted route reached archive in 93 hands. Raised harness wait for long transformation and allowed decimal round-trip error in test. Rendered exits leaked resources. No full room solves, live microphone checks, human comfort tests, unaccelerated benchmarks or approved final ending. Director to review credit, schedule and story evidence.

## 2026-12-19 · Claude · Quieter boots, slower zoom, screeching fall
Changed, all asked for by the user: boot steps 15 dB quieter in every 3D room (metal tread in the shaft 10 dB), F014 shows "Fear of depths" instead of "Sounding Line", slower zooms, the tinkling debris is gone and steel screeches instead.
Files: rooms/{room, shaft, f014, phone_home}.gd, fears/registry.gd, phobias/catalogue.gd, tools/{metal_sound, shaft_sound, listen_reel}.py, audio/shaft/{screech0, screech1, whip}.wav, tests/{shaft_aim, shaft_play}.gd (longer waits for the slower zoom).
Tests: shaft_aim, shaft_play odd, shaft_ways, phobia_menu passed.
Failed or untested: nobody has listened to it. Films not re-recorded.

## 2026-12-19 · Claude · Phobia buttons in F9
Changed: six labelled buttons at the top of the F9 panel. Each plays its encounter from the first second as a preview.
Files: menus.gd, fears/registry.gd (`PHOBIAS`), new tests/phobia_menu.gd.
Tests: phobia_menu, alpha_menu, f9_test, events_menu passed after the last game edit.
Failed or untested: each encounter was opened, paused and left, not played through.

## 2026-12-19 · Claude · Rising dark instead of hands
Changed: the user had the child hands removed. The darkness in the pit now rises over him before the phone.
Files: rooms/phone_home.gd, new rooms/pit_dark.gdshader and audio/shaft/rise.wav, tools/{line_sound, listen_reel}.py. Removed creep.gdshader and creep.wav.
Tests: shaft_ways (out skip) after the edit. Nothing else was re-run, at the user's request.
Failed or untested: the film recording was stopped at the user's request, so the films still show the old ending.

## 2026-12-19 · Claude · The man below trimmed, listening reel
Changed: the man comes later, says less and narrows the view less, so the depth leads. Listening reel and headphone checklist. M041 performance logged in TODO.
Files: rooms/f014.gd, tests/shaft_ways.gd, new tools/listen_reel.py and tests/email_cost.gd, docs/core/bathophobia/.
Tests: shaft_ways (man skip; gentle; all), shaft_aim, shaft_play (gentle hold). The full-run recording was stopped.
Failed or untested: the headphone check needs a person.
Needs a decision: none new. The phone ending is kept for playtesting.

## 2026-12-19 · Claude · Bathophobia transitions, the man below, heavy boots, The Warning Email
Changed: score-to-depth way in, phone way out, conversation with a man on a landing, forced look down on lowering, growing look-down sound, steel instead of ticking, new creature voices, boot steps in all 3D rooms, fear name only in previews. M041 prototype finished.
Files: rooms/{room, shaft, f014, f051, f095}.gd, new rooms/{score_line, phone_home, man_below}.gd and creep.gdshader, fears/director.gd (`preview`), audio/{boots, shaft}, tools/{boot, metal, line, creature, shaft}_sound.py, events/{email, crawler, scare_face}, tests/shaft_*.gd.
Tests: all passed in disposable profiles after the last game edit: shaft_ways (normal, gentle, skip), shaft_play (odd none toolate; gentle hold), shaft_brake, shaft_aim, mirror_play F095, hall_test, hall_audio_test, marco_room_test, alpha_test F051, alpha_menu, events_menu, email_play leave, campaign_state. shaft_cost at 3840x2160: means 9.5 to 11.5 ms, 99th percentile 11.9 at most.
Failed or untested: nobody has listened to the new sounds or played it. M041 runs at about 17 ms a frame while Pip is out (email_cost), slightly under 60 fps.
Needs a decision: the man's words and identity, the phone ending, M041 on the real desktop or not.

## 2026-12-19 · Astra · Release 004 campaign integration

**Tested** main.gd and core/story_clock.gd separate narrative credit and unlocked stage. arc.gd aligns admission eligibility, meta.gd defers completion through interrupted preludes. fears/registry.gd, fears/director.gd and marco_offer.gd separate installed rooms from campaign permission. Developer routes remain independent. Updated test callers marco_room_test and promo_shots, comparison and campaign_state, code map, TODO and handoff. No content added.

Godot 4.8 disposable profiles passed pace_compare, campaign_route default and keep, campaign_state, core_sim, core_live play/later/calm/entry and rendered marco_room_test. Last registration adjustment rechecked with campaign_state and marco_room_test. Entry simulated completion callbacks. Promo capture, full campaign, whole dive and release export untested. No failed final checks. [Results and limitations](core/Campaign.md). No Git repository.

## 2026-12-19 · Astra · Natural discovery stall, M039 comparison and M042 isolation

- **Tested** Rapid play repeatedly restarted the photo and admission's one-second wait. Before the fix, 136 hands reached credit 33 while still in stage 4. In a control, a 24-second pause in input let both events occur. arc.gd keeps eligibility, queues them per run and uses the next free empty hand after seven extra seconds. Calm runs, the workshop and the separate M013 switch take priority. endings.gd now chooses its existing fallback directly when headless, avoiding a dummy texture error seen in the first credits test.
- Godot 4.8 campaign_route.gd passed on disposable data. No F9, onboarding skipped, automated ordinary actions. Fast play reached both by run 5 hand 68 and advanced to stage 6. With keep, Round 10 qualified in 12 hands on run 1. No 3D crossing or final ending tested here.
- **Simulation only** pace_compare.gd passed. 60 paired three-hour histories per group and method. All four M039 opportunities at 45 min versus 20–30 min occurred in 60/60 versus 60/60 short, 54/60 versus 60/60 typical, 0/60 versus 58/60 long histories using legacy progression. Optimistic experimental credit ceiling gave 60 versus 60, 59 versus 60, 57 versus 60. Model assumes prompt discoveries, continuous time, no competing big events and no scene playback. It excludes calm and workshop windows. Results measure opportunity, not quality. Retest after pacing decisions. No live changes to M039.
- **Tested isolated preview** title_portrait.gd and title_preview.gd passed new, intermediate and late portraits, hover exit, JUN label and save integrity. Candidate full-face gate uses six completed changes and rip stage 10. Claude owns menus.gd. Integration, Story Tour move and full campaign regression pending. No Git.

## 2026-12-19 · Astra · M044 interaction study and M042 title preview

- **Approved standards** recorded in AGENTS.md, APPROVED_FEATURES.md and quality-review.md. Final 3D and 2D quality criteria do not gate early prototypes.
- **Tested prototype** Extended rooms/hands.gd without changing fold callers. rooms/hand_contact.gd uses the original arm skeleton and IK for independent finger curls, blending and moving object markers. Godot 4.8 hand_study.gd passed default and gentle side recordings, including pause under load on the side run. Reviewed the press, lever and two-hand lift in [Contact](core/hands/Contact.mp4) and [Side](core/hands/Side.mp4). Earlier button intersected fingers. Revised pad, wrist, support and finger opening. Maximum palm-marker position error below 0.001 mm. This does not measure mesh penetration. Temporary poses need Claude's review for thumbs, fingers and sleeves. No production rollout, sound or full-body test. Keyboard quit not exercised.
- **Tested overlay fix and separate preview** pip_morph.gd now excludes the title from gameplay FX. title_portrait.gd previews the completed changes in the hovered file. title_preview.gd passed on disposable data with the real menu after correcting a hover overlap with Erase. Checked three empty slots, the first and fifth changes, fresh slot after advanced, long name fallback, card bounds, JUN text and unchanged fixture files. [Four states](core/title/review.jpg). menus.gd stays with Claude per user. Story Tour was hidden only in the preview. Propose moving it to F9 home because tour.gd uses a debug-only simulated run and memory. Live layout, portrait and tour edits are pending.
- **Previous test notes** R004 results are in [the alpha review](core/Release004.md). The earlier mid-step test sampled a second stride and the first balance harness leaked a detached room. Both were corrected before passing. Real microphone feedback remains unverified. All experiments used isolated profiles. No Git repository.

## 2026-12-19 · Claude · M039 major horror sequences, real eyes, M038 gap list
User and director: document M038's gaps and stop there, build three to five major sequences, then put the pixel-art Pip with real eyes first.
Changed:
- **M038 frozen.** [Spectrophobia-gaps](core/Spectrophobia-gaps.md) compares it with the original design and prices the missing mechanics. No code changed.
- **Real eyes:** the drawn Pip's eyes slowly turn real during normal play and go back in one blink. The sprite itself is untouched.
- **Four sequences:** One More, Happier; Closer; He Turns Around; The Count. Each has a gentle version, pause and "Leave this".
- **Interface:** `main.events` plays them and reports how they ended. It has no timer and writes no saves. Scheduling is Astra's.
- **F9:** a new M039 block with six buttons and a gentle switch.
Files: game/scripts/events/ (new), main.gd (`events`, one line in `scene()`), menus.gd (F9 block), tests events_{play, live, menu, cost, face}.gd, docs/core/{Horror-sequences, Spectrophobia-gaps}.md, docs/core/horror/*.mp4
Tests, after the last code edit: events_play for all four, gentle, "That's enough" and no answer PASS; events_live normal, gentle and unseen PASS; events_menu and alpha_menu PASS; smoke_test finished without errors; events_cost 6.25 ms everywhere (the screen's limit) at 1080p.
Failed or untested: no human player, no listening, no other computer, no packaged build.
Needs a decision: the five points at the end of docs/core/Horror-sequences.md, and 20 to 30 minutes versus the existing 45 minute rule.

## 2026-12-19 · Claude · M038 Spectrophobia, a full encounter
Changed:
- **Mirror (F095)** rebuilt from three drawer pulls into a complete scene: lamps, locked drawer, a key seen only in the glass, June's backwards drawing, a chair that exists only in the glass, small Bo, the slip, the reflection leaving, then the real door. The old lines that explained each oddity are gone. Hints appear only after a long wait.
- **Honest mirror** is now its own reusable part, `looking_glass.gd`. Supernatural changes live in `f095.gd`.
- **Room** modelled in Blender with worn paint, wood and clutter. Lamps can be lit separately on each side of the glass.
- **Tape** has a new `clean` setting in `hall_camera.gdshader`, zero everywhere except this room.
- **Tests:** `mirror_play.gd` replaces `play_F095` in `alpha_test.gd`. `maker_look.gd` was deleted because it drove the old scene. `maker_cost.gd` now compares facing the glass with facing away.
Files: game/scripts/rooms/{f095, dressing, looking_glass, maker}.gd, {looking_glass, joinery}.gdshader, game/scripts/hall_camera.gdshader, game/assets/dressing/, tools/{build_dressing, june_chair}.py, tests {mirror_play, alpha_test, maker_cost}, docs/core/Spectrophobia.md
Tests, after the last edit: mirror_play F095 look, F095 odd, F095_gentle and F095 film PASS. hall_test classic, marco_room_test and alpha_test MARCO PASS. Before the last door fix: alpha_test F014 and F051, alpha_menu PASS; smoke_test finished without errors; maker_cost 8.9 ms facing the glass, 7.2 ms away.
Failed or untested: no human player, no listening, no other computer, no packaged build.
Needs a decision: the drawing, the second chair, the reflection leaving with Bo, the 11:58 clock and the new lines. All listed in docs/core/Spectrophobia.md.

## 2026-12-19 · Claude · R004 continued: people who move like people, shorter dive
User: "start from where astra left", then "detail and humanizing matters above all thing animation and actions must be realistic".
Changed:
- **Mirror (F095), the man.** The old figure was one rigid model that slid and turned. New rigged father, `tools/build_maker.py` → `assets/night/maker.glb`, driven by `rooms/maker.gd`. Feet stay planted between steps, hips ride the standing leg, the head leads the shoulders, arms swing against their own leg, he breathes, blinks and glances, and his hand points at the drawer. Then he looks back at you.
- **Mirror, the player.** He now walks to the drawer, folds down and pulls it open with his own hand. A refused drawer gets two tugs. The slip is picked up and held by its corner. Drawers have insides. Eye height in this room went from 1.38 to 1.60 m so the glass shows a grown man.
- **Mannequin.** `clown.pose` rewritten. The standing foot no longer slides, the hips drop onto each step, the heel peels, arms and head are loose weights that arrive late. A step takes .56 s (wander) or .31 s (chase), from .34 and .22. Time between steps and metres per step are unchanged.
- **Shorter dive, for comparison.** F9 → Core Tests → "Dive: shorter swim (tide)", off by default. A tide carries a diver who swims with it through four empty stretches. No landmark moves.
Files: game/scripts/rooms/{f095, clown, seeker, marco}.gd, {maker.gd, maker_skin.gdshader, maker_eye.gdshader} (new), rooms/dive/out_of_reach.gd, menus.gd, assets/night/maker.glb (new), tools/build_maker.py (new), tests/{alpha_test, swim_tour_test}.gd, tests/{maker_look, maker_cost, clown_look} (new)
Tests (after the last game edit, disposable profiles):
- alpha_test F095, F095_gentle and MARCO PASS. marco_room_test and marco_test PASS. alpha_menu PASS.
- dive_test, bodycam_test and smoke_test PASS. m032_checks 0 issues.
- clown_look PASS: the standing ankle moves at most 1.4 cm in a frame.
- swim_tour_test, whole descent: 9.1 min original, 6.5 min with the tide. Both reach the mitten.
- alpha_balance: 22 of 24 caught in all three trials and 30.6 m a minute (30.7 before), so the new walk did not change the difficulty.
- maker_cost, run alone, 4K 3D view: 3.21 ms a frame with the man, 2.93 ms without. Worst 3.46 ms.
Before these edits Astra's route tests were rerun and passed (F014 and F051 with gentle variants, hall_test classic and peripheral, fear_test).
Failed or untested: not played by a person and not listened to. Motion was judged from frame sequences. No one has judged whether the tide can be felt as a push.
Evidence: docs/core/{Mirror-man.mp4, Mirror-man.png, Mannequin-walk.mp4, Mannequin-steps.png}
Needs a decision: the father's face, the tide or the original dive, Marco's objective.

## 2026-12-18 · Astra · R004: Mirror, Shaft, Stairs, peripheral workshop, Marco echo relays
Logged by Claude on 2026-12-19, because Astra's session ended before its entry. Details, tests and limits are in [core/Release004.md](core/Release004.md).
Changed: three F9 studies (F095, F014, F051), the M036 peripheral variant in `hall.gd`, independent Marco patrols, sight freeze, close-range replies and the second Marco objective. Nothing new enters the campaign.
Tests: Astra reported all passing. Claude reran the route tests on 2026-12-19 and they passed.

## 2026-12-18 · Claude · Out of Reach: one thing at a time, silhouettes, statue, shark, eye, real whales
Changed (status **Tested**; user approval of the result still open):
- One thing in view at a time; each leaves with a cave-like sound, and the next begins with a deep reverberant boom.
- Things arrive as a silhouette, then partly lit, then whole.
- Statue 1.7 km tall, 175 m ahead, wholly behind the mitten, mouth and hands. The flashlight reaches it.
- The red flare and the flashlight both lie inside the closed fist.
- Shark resculpted: pointed snout, underslung jaw on a real hinge, broad teeth, gums, longer gills, one continuous body. Smooth wet skin instead of stone.
- Real humpback calls made from a NOAA recording the user allowed (source, terms and credit line in `tools/sound_sources/README.md`).
- Fast white particles. Rust, algae, stone and barnacles on the big things.
- N switches to near-black water, T the flashlight, F a flare, G drops it.
- Textures with mipmaps and a shared noise block: the statue view went from 38 ms to 8.6 ms a frame.
Files: `game/scripts/rooms/dive/*` (new: `acts.gd`, `eye.gd`, `crust.gd`, `crust.gdshaderinc`, `eye_hide.gdshader`),
`game/assets/dive/*`, `game/audio/dive/*`, `tools/build_{monk,grin,relics}.py`, `tools/make_dive_audio.py`,
`game/tests/{dive_test,bodycam_test,swim_tour_test,dive_sheet,dive_cost,dive_film}.gd`.
Tests, all after the last code edit: `dive_test` pass (45 checks), `bodycam_test` pass (10), `smoke_test` pass, `m032_checks` 0 issues.
Speed, `swim_tour_test`, 1080p window with a 4K 3D view, RX 9060 XT:

| Part | Mean | 99th percentile | Worst frame |
|---|---|---|---|
| Leg 1 | 8.73 ms (115 fps) | 10.29 ms | 145 ms |
| Leg 2 | 7.93 ms (126 fps) | 10.63 ms | 144 ms |

Each leg is 6.1 min of game time in normal water. The full swim was timed before the new shark head. With it, the shark's stretch (470 to 560 m) averages 151 fps. Near-black water was not timed over a full swim.
Recording: `docs/dive/out-of-reach-deep.mp4` (1080p, with sound; a scripted swim past the shark, statue and eye, then a cut to the face on the way up).
Failed or untested: nobody has listened to the sounds, which are synthesised except the humpbacks. One hitch of about 0.15 s at the start of each leg.
Needs a decision: teal water (now) or near-black as the default.

## 2026-12-18 · Claude · M032: June's acting, gale sea, looser father, bigger boat, stronger tape
Changed:
- **June's acting.** The previous session's untested acting layer did not compile and would have broken the whole intro. Fixed. Her brows also turned the wrong way, so worry read as anger. Fixed, and a soft lamp now shows her face in the cabin. The Quaternius clip scene is freed on exit.
- **Gale sea** (user: "more violent ... screeching ... cannot see anything but violent water and rain"). The sea is now displaced waves about 3 m high with foam, spray and a short view distance. `storm.gd height()` and the shader use the same wave sum, so the boat rides the waves that are drawn. Seas break on the hull with a thud and a jolt. The shader holds the water below deck level near the hull.
- **Father** (user: "stiff ... less brick"). New `body_motion.gd`: head lag and settle, steps from distance walked, breathing, leaning with the roll. New `arm_motion.gd`: sprung arms, trailing wrists, staggered fingers. New hand actions: pushing off the berth, the door frame, three small talking gestures, balance on the jump.
- **Bigger boat with more items** (user request). Half-beam 2.0 to 2.8 m, stern 2.6 m further aft. Cabin: galley, stove and kettle, shelf, oilskins, boots, chart table, radio, barometer, life ring, rug, crate, duffel and a lantern that swings with the roll. Deck: dive cylinders, crab pots, fish crates, net, winch, gantry with the deck light, buoys, fenders, cans, drum, hose. June's and the father's deck routes, sounds and lamps moved with it. June's run back to the door takes 1.3 s longer. Dialogue text and timing are unchanged.
- **VHS** (user request). The filter was already active here at the default setting. The boat scenes now use a stronger level (Tape 1.0, Worn tape 1.7). The dive keeps its approved level. Clean still turns it off.
- **Mask.** The frame had visible breaks. It is now one closed tube.
- **Sounds** made from scratch by `tools/make_gale_audio.py`: `gale.wav`, `hull_slam.wav`, `sea_screech.wav`.
Files: game/scripts/cinema/{boat_take, june_actor, clip_layer, storm, out_of_reach_intro, body_motion (new), arm_motion (new)}.gd, {surface, rain, spray (new)}.gdshader, tools/{m032_stage.py, make_gale_audio.py (new)}, game/assets/m032/{Set, Goggles, Lantern (new)}.glb and three WAVs, game/tests/{m032_clip, m032_perf (new)}.gd
Tests (after the last game edit, disposable profiles):
- m032_checks PASS, 0 issues. m032_preview base PASS. dive_test PASS, 32 checks. smoke_test DONE.
- m032_clip PASS, 0 spans. The probe now ignores the sea mesh, which is flat until its shader shapes it.
- m032_preview skip PASS 3 of 3 after one launch failure (see below).
- m032_perf, 1920 x 1080, RX 9060 XT, worn tape, run alone: 6.3 to 7.0 ms average, worst frame 7.9 ms.
Failed or untested:
- One m032_preview skip run stopped with "M032 launch failure" before the room opened. Cause not found. It did not recur in three runs.
- Nobody has listened to the new sounds. Motion was judged from stills, not video. Reduced-motion mode, 4K and slower graphics cards were not tested. flare_strike_shots, bodycam_test and f9_test were not rerun.
- `docs/m032/Out-of-Reach.mp4` and the older JPGs show the previous boat.
Needs a decision: gale strength, tape strength on the boat, the father's hand gestures.

## 2026-12-18 · Claude · M032 continued from Astra: clipping, June's run, rocking boat, storm, flare lighting
Changed:
- Took over M032 from Astra at the user's request (Astra hit its usage limit). Verified the mask fitting and water entry in the full take. The skip test was failing only because the return check gave the 1.5 s exit static too few frames (120 → 400). Fixed in `m032_preview.gd`; nothing in the game changed for it.
- **Clipping.** The father's route from the berth to the mirror cut diagonally through the corner of the berth and brushed the basin. He now gets up on the aisle side, walks down the aisle past the foot of the berth, turns into the gap for the mirror, then goes out to the door. The jump now steps up onto the gunwale and pushes off, instead of passing through it. New probe `tests/m032_clip.gd` plays the real take against triangle colliders of the set, door and deck. Result: 0 contacts (it found 4 before the fix).
- **June's run** (`june_actor.gd`). Stride now lengthens with speed: about 3.1–3.4 steps a second at a run, not 6–7. There is a flight phase, the heel kicks up early in the swing, she bounces lowest in mid-stance, leans forward more and bends her elbows. Her arm swing was about a quarter-cycle out of phase with her legs; each hand is now furthest back as its own heel lands. Planted feet stay exactly where they landed. When running she faces where she runs (`boat_take.gd`).
- **Rocking boat and rain** (new `cinema/storm.gd`, `cinema/rain.gdshader`). The boat rolls (about 4–5°), pitches and heaves on a swell. This works by moving the outside world by the inverse of the boat's motion, and the father's head partly steadies itself. Reduced motion uses 35%. There is one sea plane to the horizon (5 km), with rain rings, pitting and faint whitecaps in `surface.gdshader`. Rain is 18,000 lit streaks around the camera, never inside the cabin, under the deck or below the sea. The fog is thicker. Sound: roof drumming in the cabin and the open downpour on deck, crossfaded by where the father stands. The water-entry check follows the moving sea.
- **Flare lighting in the dive** (`rooms/dive/out_of_reach.gd`, `flare.gd`). F now has the father light it by hand. The flare comes up in his left fist, his right hand grips the cap, twists it off, turns it over and strikes. The first stroke only throws sparks with a flash of light; the second catches. The cap is let go to sink and the left arm carries the flare out. In the last nine seconds it coughs and dips, then a final fizz plays. The dead casing is let go and sinks with a cooling ember. G still drops a lit flare. The mitten hand tucks away while the right hand strikes. Pause silences flare sounds.
- **Sounds, made from scratch** by `tools/make_storm_flare_audio.py` (numpy; nothing recorded or downloaded): `assets/m032/rain_outside.wav`, `rain_roof.wav` (9 s seamless loops) and `assets/dive/flare_strike.wav`, `flare_ignite.wav`, `flare_burn.wav` (loop), `flare_out.wav`. The flare sounds are low-passed as if heard underwater.
Files: game/scripts/cinema/{boat_take.gd, june_actor.gd, surface.gdshader, out_of_reach_intro.gd, storm.gd (new), rain.gdshader (new)}, game/scripts/rooms/dive/{out_of_reach.gd, flare.gd}, game/tests/{m032_preview.gd, m032_checks.gd, m032_clip.gd (new), june_gait_shots.gd (new), flare_strike_shots.gd (new)}, tools/make_storm_flare_audio.py (new), the six WAVs above, docs/m032/Claude-{storm,flare-strike,june-gait}.png
Tests (all after the last edit, disposable profiles):
- m032_checks: PASS, 0 issues; foot slide under 0.000001 m/frame at 0.92 and 2.1 m/s
- m032_clip: PASS, 0 clip spans
- m032_preview skip: PASS, 0 failures
- m032_preview base: PASS, 0 failures, automatic water entry
- flare_strike_shots: PASS, 5 checks
- dive_test: PASS, 32 checks, ascent 265 s
- bodycam_test gate: PASS, exit 0, 0 script errors
- smoke_test: DONE, 0 errors
- f9_test: PASS
Failed or untested:
- Nobody has listened to the new sounds. I generated them and checked only length and level. They need a headphone check.
- June's run is checked on a side-view bench and in stills, not against frame-matched footage.
- The storm and flare have no performance measurement yet (18,000 rain particles).
- The movie recording mode was not rerun.
Needs a decision: whether the storm (rocking, downpour) is right for this scene's mood, and whether the two-stroke lighting is the right length for repeated use (about 2.6 s per flare).


## 2026-12-17 · Claude · Release 003 Gate 1: dark ocean, torch, bodycam, scale and materials
Changed: Out of Reach underwater is now night water.
- **Water:** almost black navy, red absorbed before green and blue by distance, distant things fade into the water behind them, faint light from above fading with depth, no sun shafts.
- **Lights:** a hand-held torch with a smooth hot spot and wide spill, a red beacon on the mooring (flashing, slow pulse or steady), soft marine snow drifting on a current.
- **Bodycam:** a reusable kit (`rooms/bodycam.gd`) with four profiles: low light, underwater, handheld, natural. It gives a wide lens with mild barrel distortion, auto exposure, AgX highlights, bloom, sensor noise in the dark, steadied drift and short shutter blur. Player options for shake, distortion, blur and grain are saved in `menus.bodycam`.
- **Scale hierarchy:**
  - Ordinary: buoy, railings, windows, doors.
  - Large: a 220 m container ship with hatch covers, bollards, bilge keels, propeller, rudder, stern name and draft marks, and 12 m containers. The Poly Haven sailing ship lies on its deck.
  - Enormous: platform legs with a machinery deck (Poly Haven pipes and crane), a 160 m stone figure, columns with the second sailing ship on one, and a whale-sized shape.
- **Materials:** scanned Poly Haven steel recoloured to its faded paint. Rust starts at welds, ridges, edges and crevices and runs down. Paint flakes, growth clusters, silt settles on top. Wood, steel and rope age differently.
- **Swim area:** widened from 16 × 57 m to 140 × 210 m, down to 80 m.

Files:
- New: `rooms/bodycam.gd`, `rooms/bodycam.gdshader`, `rooms/dive/{wreck.gd, steel.gdshader, aged.gdshader, water_absorb.gdshader, water_scatter.gdshader, night_sea.gdshader, night_sea.gdshaderinc}`, `tools/build_statue.py`, `assets/dive/statue.glb`, `assets/ph/` (Poly Haven CC0, see CREDITS.md), `tests/bodycam_test.gd`, `tests/material_compare_test.gd`.
- Changed: `rooms/dive/out_of_reach.gd`, `set.gd`, `dive.gdshader`, `menus.gd` (bodycam settings), `tests/dive_test.gd` (the exit wait was 120 frames and failed 3 checks before any change; now 400).

Tests (Godot 4.8):
- `dive_test` windowed: 29 pass, 0 fail.
- `bodycam_test` windowed: pass, makes the gate pictures.
- `material_compare_test` windowed: pictures only.
- `f9_test`: pass.
- `smoke_test` headless: DONE.
- No SCRIPT ERROR in any.

Failed or untested:
- No camera options page yet (the values are saved, there are no sliders).
- Auto exposure is barely visible in the pictures.
- Not tested: performance with the new assets and 4K mode.
- The far statue is still very faint.
- The swim tether, guide arrow and descent pacing belong to Phase 2.
- The cabin scenes are unchanged.

Needs a decision:
- Gate 1 approval.
- The Worn tape default over bodycam footage.
- The invented ship name "MERIDIAN TIDE / MONROVIA".

## 2026-12-17 · Astra · Physical realism standard

**Implemented** documentation in APPROVED_FEATURES, AI_HANDOFF, TODO and this log. Recorded the user's art direction, corrected blanket weathering advice and identified M008 review targets. No runtime edits, tests or asset approvals. No Git repository.
## 2026-12-17 · Astra · First-launch onboarding

**Tested** in isolated Godot 4.8 profiles. Before changes, five questions appeared after new slot selection and True Reset, but no mic setup followed. The stored mic choice was applied before loading settings. Fixed initialization order and connected optional setup in `game/scripts/main.gd`, `menus.gd`, `opening.gd` and `voice_input/mic_test.gd`. No changes to reset deletion, gameplay, story or save format.

`game/tests/onboarding_test.gd` passed seed, return, reset, clean, calibrated and keyboard. The first test harness timed out on a driver argument check. Replaced physical capture with a synthetic mic for opt-in testing. `opening_test.gd` passed. Real microphone, packaged builds and rendered layout untested. Updated handoff, map and TODO. No Git.

## 2026-12-17 · Astra · Release 002, Out of Reach and Pip sound check

**Tested** in Godot 4.8 via `game/tests/dive_test.gd` with isolated APPDATA and `user://test_save.json`. Final run passed 29 checks, including the armed shop, timed dialogue, focus and pause simulation, swimming, five single-play low sound cues, pickup, boarding, unchanged shop, next round, six shortcuts, calibration art and synthetic howl guard. A 120-frame sample during the shark scene averaged 16.52 ms capped at 60, 1280×720 Forward+ RX 9060 XT. Accelerated narrative. Dummy audio only. No live input, listening, 4K or full campaign test.

**Implemented** in `game/scripts/main.gd`, `menus.gd`, `rooms/dive/`, `voice_input/mic_test.gd`, `tools/build_dive.py` and `game/assets/dive/`. Updated handoff, map, TODO, database and log. Original Blender models, tape and rain, dual-world return and optional underwater monitor. No permanent dice or schedule changes. No Git. Initial failures included cropped shop, short swim, an ambiguous Return button, offscreen focus and shutdown leaks. Corrected and reran. Verbose Vulkan diagnostics skipped a broken Overwolf layer. Final regular run had empty stderr.

**Provisional** character meshes, animation, subtitle-only family performances including crying, and staging of the cabin return. Review photorealism, comfort and headphone mix before release. Campaign and character sign-off pending.

## 2026-12-17 · Astra · Source lookup and handoff

**Implemented** documentation only. Traced the questionnaire, F001 entry and return, save flags, dice preview and scoring, shared room functions and MARCO entry. Corrected stale ownership and next steps in `docs/code-map.md`, `docs/AI_HANDOFF.md` and `docs/TODO.md`. Recorded this review in `docs/DEVELOPMENT_LOG.md`.

**Tested** with the Fast lookup symbol check. All 31 references matched their GDScript files. No Godot tests, microphone checks or player save access. No approval changes or Git repository.

## 2026-12-17 · Claude · Realistic hands, laptop held, microphone foundation

**Hands (user asked):** The father's arms are now a real sculpted hand from Blender's Human Base Meshes (CC0), with finger bones, painted creases and nails, and a knitted sleeve. `tools/build_hands.py` makes `assets/night/father_arm.glb`. `rooms/hands.gd` bends the elbow so the arm reaches back to his shoulder. The stool is gone: he stands with the laptop in both hands, fingers underneath and thumbs over the edge. He shuts it with his right hand and throws it with both.

**Microphone foundation (director's brief):** Release 001's microphone was extended. The microphone stays off until the player turns it on.
- `calibration.gd`: four stages (silence, whisper, speech, comfortable loud). Every stage after silence can be skipped. Thresholds are set from the player's own voice compared with their room, so no fixed volume is needed.
- `microphone.gd` adds: Automatic, Low, Normal, High and Custom sensitivity, input gain, a hand-set noise threshold, input and output device choice with fallback when a device is unplugged, quiet/whisper/speech/loud detection, a threshold that rises if the room gets noisier, settings saved through `to_book()` and `from_book()`, and the signals `device_error`, `voice_changed`, `calibration_stage`, `calibration_progress` and `calibration_done`.
- `voice_effects.gd`: plays the voice back clean, muffled, underwater or in a hall. It has a limiter and a volume control, cuts playback if the speakers start feeding back, and ignores a word that comes back through the speakers.
- `words.gd`: tries Vosk first (`bin/vosk`, offline) and falls back to the Windows recogniser. It handles phrases and per-phrase aliases.
- `mic_test.gd`: a temporary test page, reached from Settings → Microphone → Set up and test, and from F9.

**Bug fixed:** The Windows word helper could stay running after the game stopped listening. The game now ends it when it stops listening, and both helpers exit if the game goes away.

**Files:** New: `tools/build_hands.py`, `assets/night/father_arm.glb`, `rooms/skin.gdshader`, `rooms/wool.gdshader`, `voice_input/calibration.gd`, `voice_effects.gd`, `mic_test.gd`, `bin/VoskListener.cs`, `bin/vosk/` (about 120 MB), `tests/mic_test_page.gd`. Changed: `rooms/hands.gd`, `laptop_intro.gd`, `marco.gd`, `microphone.gd`, `words.gd`, `bin/WordListener.cs/.exe`, `menus.gd`, `main.gd`, `dev_panel.gd`, `marco_room_test.gd`.

**Tests:** All passed with no SCRIPT ERROR: `mic_test_page`, `marco_test`, `marco_room_test`, `opening_test`, `smoke_test` (prints DONE) and `f9_test` (two runs). One earlier `f9_test` run failed its Escape check once and did not fail again. Phrase recognition, with two computer voices and 7 phrases (3 must not match): Vosk got 14/14 at normal volume, 14/14 quiet and 14/14 noisy. The Windows recogniser got 14, 12 and 8. Vosk answers 0 to 0.7 s after the phrase ends. Playback delay is about 90 to 150 ms with the test audio driver.

**Untested:** A real microphone and voice. Real speakers and headphones, and real feedback. Device switching with more than one device: this computer has one input and one output. The exported build. How the hands look in motion to a person.

## 2026-12-17 · Claude · Marco Polo: laptop scene and bloodier mannequin

**Changed, at the user's request:** The dice game now turns out to be running on the creator's laptop, in one continuous shot. He looks around, slams it shut and throws it at a wall. It breaks with sparks, electricity and smoke, and he says "Where am I?". The wreck keeps smoking during play. E skips the scene. The mannequin is covered in dirt and old blood.

**Files:** New `rooms/laptop_intro.gd`, `rooms/hands.gd`, `clown_blood.gdshaderinc`, `clown_worn.gdshader`. Changed `room.gd` (`static_in`, `_skip()`), `marco.gd`, `clown.gd` and its shaders, `marco_room_test.gd`.

**Tests:** Passed: `marco_room_test`, `marco_test`, `kit_test`, `hall_test`.

**Untested:** how the sounds sound, and play by a person.

## 2026-12-17 · Claude · Mechanics Release 001: microphone and Marco Polo

**Status:** Prototype. Off in normal play. Reach it from F9, FEARS: `Marco: room`, `Marco: Pip asks`, `Marco in play`.

**Built:** opt-in microphone with device, sensitivity, noise measurement, test page and on-screen sign. Offline "Marco" recognition. A reusable hunting creature and task list. A playable room with stand-in scenery and sounds. Pip's dialogue, false choice and both triggers. Saving before the encounter and returning to the same dice round.

**User's directions:** the mannequin is based on notes from the user's picture, not copied. When it is within 5.5 m it does not answer "Marco".

**Speech engine:** the recogniser built into Windows. It needs no download. It only works on Windows with an English speech pack. An exported game needs `bin/WordListener.exe` beside the game's program.

**Tests:** Passed with no script errors: `marco_test`, `marco_room_test`, `fear_test`, `opening_test`, `questions_test`, `smoke_test`, `continuity_test`, `pip_lab_test`, `kit_test`, `hall_test`, `f9_test`.

**Test warning:** a failed assert does not stop a test from printing PASS. Always count `SCRIPT ERROR` lines as well.

**Untested:** a real microphone and a real person's voice, speakers feeding back into the microphone, an exported build, fairness, how the sounds sound.

## 2026-12-17 · Claude · Opening questions and fear filter

**Changed, at the user's request:** New files open with five questions. The player can then start, or answer 24 more. Twenty answers unlock the stronger version. Each of 16 topics can be on, gentler or left out, and the pause menu can change them. F001 has a gentler and a stronger version. If F001 is left out, the story continues with the door question at Round 10.

**Wording:** Four prototype lines no longer mention June or "she", because June only leaks through slips.

**Limits:** The topics filter the 100 fears, not Pip's main story. The five interest answers are saved but do nothing yet, because only one fear exists.

**Files:** New `opening.gd`, `opening_test.gd`. Changed `main.gd`, `menus.gd`, `meta.gd`, `hall.gd`, `rooms/`, `fears/`, `phobias/questions.gd`, `kit_test.gd`.

**Tests:** Passed: `opening_test`, `kit_test`, `hall_test`, `fear_test`, `f9_test`, `questions_test`, `continuity_test`, `smoke_test`, `pip_lab_test`.

**Failed or untested:** Nobody has played it by hand.

## 2026-12-17 · Claude · 3D room kit

**Changed:** Moved the shared room code out of `hall.gd` into `scripts/rooms/room.gd`. New rooms leave through TV static as well. The workshop keeps its own monitor zoom.

**Files:** New `rooms/room.gd`, `rooms/lurker.gd` (was `workshop_lurker.gd`), `tests/kit_room.gd`, `tests/kit_test.gd`. Changed `hall.gd`, `workshop_tasks.gd`, `hall_test.gd`.

**Tests:** Passed: `kit_test`, `hall_test`, `hall_audio_test`, `f9_test`, `fear_test`.

**Failed or untested:** No real second fear uses the kit yet. Nobody has played through it by hand.

## 2026-12-17 · Claude · Workshop: jobs, hidden Listener, footsteps, title

**Changed, at the user's request:**
- The title is now worn dark-red serif lettering. Captions use a matching serif.
- The Listener is only a silhouette, and peeks are shorter.
- Footsteps walk behind or beside Dad, never where he looks, and stop if he turns. They are silent during the cricket cue.
- The dice game breaks up into TV static, with a soft hiss, before the room appears. Reduced flashes makes it faint and slow. Fixed the frozen game picture showing at double size during the cut.
- No cursor in the room. It takes focus back from the game's other windows.
- Dad turns on the work light, picks up a drawing, resets the breaker and pins the drawing up before the water. On the way back the light is off and the drawing is on the floor again, with its door open.

**Proposed, needs the user's approval:** Dad's new short lines and June's drawing of a door. June has no new lines.

**Files:** `hall.gd`, `hall_test.gd`, new `workshop_tasks.gd`, `workshop_lurker.gd`, `hall_title.gdshader`, `hall_static.gdshader`, Droid Serif fonts (Apache 2.0, licence file included).

**Tests:** Passed: `hall_test` (`--fixed-fps 24`), `hall_audio_test`, `fear_test`.

**Failed or untested:** Nobody has listened to the footsteps in the room yet. 4K not checked.

## 2026-12-17 · Claude · 3D captions and phobia title

**Changed:** At the user's request, the phobia title now uses tall, thin letters that appear one by one, and stays up longer. It fades early if June peeks. Captions are slimmer, sit in a box at the bottom, fade between lines, and tint June's line. No wording changed. The room takes the mouse back if something releases it, so looking no longer falls back to the arrow keys. Dice tooltips no longer stay open over the room.

**Files:** `game/scripts/hall.gd`, `game/tests/hall_test.gd`.

**Tests:** `hall_test` passed with graphics at `--fixed-fps 24`. A temporary script confirmed that real Windows mouse movement turns the camera after capture was lost.

**Failed or untested:** Not checked at 4K. Waiting for the user's review.

## 2026-12-17 · Claude · Fear system and the F001 dark round

**Changed:** Built a reusable fear system, the F001 dark round, configurable Steady, saved discovery and completion, the 3D result interface and F9 fear tools. The door question after the workshop now waits until the dark round ends.

**Files:** New `game/scripts/fears/` and `game/tests/fear_test.gd`. Hooks in `main.gd`, `meta.gd`, `menus.gd`, `notebook.gd`, `smack.gd`, `powers.gd`, `anim.gd` and `flashes.gd`. The ending of `hall_test.gd` now checks the handover.

**Tests:** Passed: `fear_test`, `smoke_test`, `notebook_test`, `seat_test`, `continuity_test`, `questions_test`, and with graphics `hall_test` (`--fixed-fps 24`) and `f9_test`. `shop_power_test` and `smack_test` ran without errors.

**Failed or untested:** `hall_test` fails without a fixed frame rate, because one 3D step counts frames. `hall_audio_test`, long sessions and exported builds were not run. No person has played it yet.

**Needs a decision:** Whether the dark round feels right, and Steady's final design.

## 2026-12-17 · Claude · Development Direction 001

**Changed:** Recorded GPT's direction, keeping approved, recommended and suggested items apart. Wrote the F001 proposal and a review pack for GPT. No game code changed.

**Files:** Created `docs/F001-proposal.md` and `docs/director-pack-001.md`. Updated `AGENTS.md` and the shared documents.

**Tests:** None run. Nothing in the game changed.

**Found:**
- Steady nearly duplicates the notebook move "Rewind free".
- Saves are written straight over the old file, with no backup or version number.
- The score preview, move tooltips and other places would reveal hidden dice unless they are changed.

**Needs a decision:** See [TODO.md](TODO.md).

## 2026-12-17 · Claude · Shared documentation

**Changed:** Set up the documents both coders share, and recorded the roles: GPT directs, Astra and Claude code. No game code, assets or existing design documents were changed.

**Files:** Updated `AGENTS.md`. Created `docs/MASTER_PLAN.md`, `docs/AI_HANDOFF.md`, `docs/DEVELOPMENT_LOG.md`, `docs/APPROVED_FEATURES.md`, `docs/PHOBIA_DATABASE.md` and `docs/TODO.md`.

**Tests:** `smoke_test.gd` passed headlessly in a disposable profile.

**Found:**
- `hall_test.gd` in 4K mode overwrote `dad-desk.png`, `dad-seated.png` and `fear-title.png` in `docs` with plain grey images.
- The game gives two different reasons for June leaving the house.
- Several documents still name the old renderer.

**Untested:** The 3D scene was not run by Claude.

**Needs a decision:** See "Waiting for the user" in [TODO.md](TODO.md).

## 2026-12-17 · Astra · F001 workshop

*Written by Claude from Astra's handoff message, file dates and test logs. Astra should correct anything wrong.*

**Changed:** Expanded the father's workshop, with new lighting, curtains, camera settings, a nine-bone Listener, reactive footsteps and room sound. Fixed F9 console and settings problems. Extended the fear catalogue and scare directions.

**Files:** `hall.gd`, `workshop.gd`, `workshop_audio.gd`, three shaders, parts of `main.gd`, `menus.gd` and `spiral.gd`, `tools/workshop.py`, `tools/room_sound.py`, workshop assets, and the hall and F9 tests.

**Tests:** Logs from 14:22 to 14:23 show passes for `f9_test.gd`, `hall_audio_test.gd`, `hall_test.gd` and the 4K render, on an RX 9060 XT with Forward+.

**Untested:** Long-session performance, human play and an exported build.

## 2026-12-16 · Work before this log

*Pieced together from file dates and documents. The agent responsible was not recorded.*

- First version of the 3D hall, its models and its audio
- Notebook moves, shop album, sixth chair, Archive console and cleaning scene
- Questionnaire and "Steady" prototype in `game/phobias`
- First version of the 100-fear catalogue

## 2026-12-13 to 2026-12-14 · Work before this log

- Core dice game, shop, charms, stickers, saves and music
- Horror systems, the eleven-stage arc, tapes, memories and seven endings
- Pip's face cycle and the loss spiral
- Sound and dice-feel improvements, described in [quality-review.md](quality-review.md)
