# Pip's hands, the deaths, the messages, the PowerShell window and the demo

Claude, 2026-12-22, branch feature/phobias-round-2. All asked for by the user. Status: **Tested prototypes**. No human has played or heard any of it yet. All new lines, people and numbers are **Proposed**.

## Pip's hands and the wiping

- `paw_arm.gd` draws the project's own 3D hand (`assets/pip/arm.glb`, made by `tools/long_hand.py . pip`) onto the flat table. It stops at the wrist: the user finds it more natural without an arm. Five looks, from pixels to a person.
- The fingertip that draws a face sits exactly on the line it draws (0 pixels off over 51 frames, `wipe_ways -- fog`).
- Wiping (`round_wipe.gd`) plans different strokes every time: arcs, back and forth, scrubs, small loops, pauses. The tissue (`wipe_smudge.gd`, `tissue.gdshader`) is soft, is held between fingers, soaks things up and smears them (`smear_film.gdshader`). The dark line at the bottom is gone.
- The cups game uses the same hands. They now grip the cups, also when a cup leans.
- `edge_pip.gd` still uses the old flat hand.

## How Pip kills a friend (`friend_end.gd`)

By hand, about 25 seconds, no jumpscare. Since 23 December each one begins as a children's game, in bright light and with the music on, and turns while it is being played (`_turns`). Only then does the table darken. All lines **Proposed**. Titles of the games only, no rhyme is quoted.

| Friend | Game | How it turns |
|---|---|---|
| Bo | Sleeping Lions | "Shh. No moving." The hand stays over his face. "There. You win." |
| Tilly | Pat-a-cake | The claps get faster and harder with her in between. "One more." |
| Mags | Duck, Duck, Goose | She is the only player. Every "Duck" cracks her. "Goose." is the whole hand |
| Biscuit | Peekaboo | The third time the hands stay shut. "...There he is." |
| Nib | Itsy Bitsy Spider | The hand walks to her on its fingers. "The spider doesn't let go when it rains." |

- The words are in speech bubbles in front of the dark (`speech.gd`), Pip's over its usual one, the friend's right under them.
- Afterwards the friend **stays on the table, lifeless**, where they fell, in every later run (`friend_body.gd`). Of Nib there are crumbs. Before, the body was gone until the next run.
- A friend Pip has killed never comes back: `horror.killed(i)` is left out of `return_one` and `latest_lost`. Friends who only faded can still be bought back.
- What stays on the table is `friend_end.picture(…, "killed")`: grey, cracked, eyes half open. Of Nib only crumbs stay.
- The user spoke of a "killed png". No file with that name exists, so this picture is drawn from the friend's own face. **Ask the user if they meant another one.**
- This replaces the earlier deaths (nap, photo smile, count, open door, eaten). Sounds: `tools/killed_sounds.py`.

## Messages (`archive.gd`, `texts.gd`)

Takes the place of the Pip Archive, as the user asked. It is the father's old phone: what people wrote to him in 2019 and 2020 is still in it, with his answers. A number typed in "To" opens a talk. Always two replies. Choices are saved as digits.

| Number | Who | Where it is written |
|---|---|---|
| 555-0110 | Sal's, the pizza place | Tape 006 |
| 555-0142 | Ray, from work | Tape M01, and an old note in the shop |
| 555-0126 | Maya's mom (June called Maya Tilly) | Tape 012 |
| 555-0177 | Whitlock, his boss | Tape M04 |
| 555-0163 | Mrs O across the road, who has Biscuit | Tape 029 |
| 555-0198 | June's mom. In his phone: "do not answer" | Tape 027 |

- New story facts to approve: all six people and what they say, the real Biscuit living across the road, a delivery slip signed in crayon the day after June died, somebody small and round at the window.
- The console for the Maker's log is still there, under Records. The old Search answers are now Pip's answers.
- Nothing is sent anywhere.

## The PowerShell window (`pip_shell.gd`)

Size, corners, shadow, tab and buttons of a real Windows Terminal. It can be dragged, hidden, made big and closed. Real commands, real layouts, a person's typing with mistakes. It is a drawing: nothing is run, no file is opened, it never takes the keyboard. Esc, the ×, streamer mode and closing the game work as before. It shows the Windows account name and computer name, unless streamer mode is on, and keeps neither.

## The demo (`demo.gd`, `demo_door.gd`, `tools/demo_build.ps1`)

- Going public: [the itch.io steps](../../promo/itch-page/UPLOAD-STEPS.md), with a page text and pictures of the demo only.
- Seven charms, three stickers, three treats. No box and no workshop. Mic off.
- Scopophobia at round 5, Trypanophobia at round 10, once per file. Fears the player has switched off stay off.
- Goals grow by 1.28 a round (round 15: 3170). `demo_sim`: a simple player with five charms nearly always gets past 15, with two charms most do not.
- The end (since 23 December, asked for by the user instead of the hand on Next): the last shop looks like any other while the music thins out. Next does nothing, the sound is gone, and the picture closes in on Pip for half a minute while Pip talks calmly ("You rolled 212 times. I counted every one."). The light goes out: "Demo finishes here", Main menu, Quit, and long after that, underneath: "I don't." Esc and the menu work all the way. No jumpscare. Lines **Proposed**.
- Opening that file again (`demo.gd comes_back`): Pip's "You're a bad friend." bit from the full game, cut to the title, and that file is as new. Other files and the settings stay. Leaving in the middle of it erases nothing. If it was the only file, Pip's memory of earlier files goes too.
- No archive in the demo: Messages, Tapes and the Maker's log belong to the full game. No Story Tour either, and none of Pip's questions at the start (both asked for by the user, 23 December): the demo always has the same two fears.
- **No children's game can be seen in the demo.** Friends only start to fade after about eight runs (`horror.gd due`). Whether the demo should get one is the user's decision.
- `demo_through.gd` plays the whole demo with real clicks, from the content warning to the end card.
- The next 3D room is made while he plays (`demo.gd _process`, `room.start(m, true)`, `room_prep.warm_slowly`).
- Its own save folder, `LuckyLittleDice-Demo`. The full game never makes the demo node.
- Output: `builds/Demo` (not in Git, 373 MB). Built from a clean checkout, so files under a rights hold are not in it. Read [rights](../collaboration/rights.md) before giving it to anybody.
- While developing: start the game with `-- demo`.

## The demo shows how to play, and a logo (asked for by the user, 22 December, **Tested**)

- `demo_guide.gd`, demo only: a small pink hand points at what to press, a ring glows round it, a few words say why. File, ROLL, the dice that belong together, ROLL again, SCORE, the bar, a charm, a sticker, Next. Each step goes away for good once it is done. After nine quiet seconds the hand comes back. Since 23 December all of it is over with round 1, and a file that has been played never sees it again. It never presses anything and stays away during scenes, menus and Pip's door. In the two fears: W A S D, Mouse, E, Esc for nine seconds, once you can move.
- Its words are **Proposed**.
- `tools/logo.py` draws a die with Pip's face: `icon.png`, `icon.ico`, `assets/logo.png`, and `assets/start.png` while the game starts, in both the full game and the demo. `tools/demo_hand.py` draws the hand. The game's own title screen is unchanged.
- PASS: `demo_guide_test` (whole way, and `room SCOPO`, `room TRYPANO`), `demo_test`.

## After the user played the demo (22 December, evening)

| What the user said | What changed |
|---|---|
| "why do I look like that change it" (his shadow in the street) | `own_body.gd`: the jumper ends at the hips instead of mid-thigh, round shoulders, arms that hang (`will.hang` in `maker.gd`), and the shadow has the outline of his real head, ears and hair (`assets/night/head_shade.res`, made by `tools/head_shade.gd`). The man in the mirrors is unchanged. Every room with `own_body` gets it |
| (found while checking that) | Three faults of the player's own legs in every 3D room, in `maker.gd` and `own_body.gd`: the very first step threw a foot to the middle of the map (`NOT_YET`), a quick turn counted as running and threw a leg out in front (`walks`), and after a cut he reached back for where he had been |
| The way into the fear of being watched "was weird and didn't make sense" | The demo faded to black first, so the dice whose dots open as eyes were never seen. No fade any more: Pip speaks, and it begins on the lit table after a throw. `ui_in.gd` `eyes`: one eye opens and looks about, the others wake, all find him, he blinks, his own lids close, and he opens them in bed. Nobody flies into an eye any more. Same in the full game (F9) |
| Pip should say "yeet" in 8 bits when throwing the cursor | `audio/wipe/yeet.wav`, computed by `tools/yeet_sound.py`, and the line "Yeet!" ("Yeet.", lower, in the last stage) |
| The cursor should fly the way Pip throws | `pip_touch.gd`: a throw over the shoulder. The cursor leaves in the direction the hand has at that moment, and the hand goes on by itself |
| "pip scratches his face with a fist, that is werid" (the first grab may stay) | Fingertips do it, in three places: being shy (`pip_touch.gd`), the itch and the scratching before Pip tears (`pip_morph.gd`). New pose `scratch` in `paw_pose.gd` and `flex`, which works the fingers. The fist is left for taking hold: the tear itself, and the gauze |
| "all pip's face in the demo is all animated" (picture of a face that stood still) | His picture came from the demo's files being replaced while it was open: Pip's paintings could not be read any more, and a small still face took their place. **Never replace `builds/Demo` while it runs.** Real gaps found on the way: `pip_alive.gd` now also moves that small face, the three "too real" faces of `uncanny_art.gd` (form `wrong`; `main.pip_level`), a bandaged Pip (breathes), and the Pip of the start screen and the opening questions (`rect()`: the same muscles go to whichever Pip is on screen) |

On purpose, Pip still holds still: while staring at you, and while being torn, sewn or wrapped, where the scene moves the picture itself.

`tests/still_pip.gd` goes through 15 states of the story with five feelings each and the start screen, and fails if any face is a still picture. `tests/scratch_look.gd` fails if the itch uses a fist or the fingers don't work. `tests/own_street_look.gd` takes pictures of the player's own shadow in the street, and fails if a foot is ever more than 60 cm away from him (now 19 cm at most, with jumps and half turns).

Tested after the last change: `scopo_play`, `trypano_play`, `house_play`, `shaft_play`, `hall_safe_play` F071, `hall_fears_play` F065, `alive_test`, `demo_test` with both rooms, `cursor_grab_test`, `pip_touch_test`, `itch_test`, `title_preview`, `still_pip`, `scratch_look`, `own_street_look`, `own_shadow_look`, `all_scripts`.

`continuity_test` fails at line 26 (a friend's icon), and did so before these changes: it is older than the rule that friends stay dead. Not repaired.

## 23 December, after the user played it again (**Tested**)

| What the user said | What changed |
|---|---|
| The friend should lie lifeless on the board | `friend_body.gd`, see above |
| Take the archive out of the demo | see above |
| The way into 3D is laggy | Pip's table stood still for about 5 seconds with one freeze of 2.3. Now .1 seconds, and the way in runs at 160 pictures a second on this PC. The price: 17 to 29 small hitches while the room is made, mostly 40 to 120 ms, the worst about .3 s, in the first ten seconds of a file and again after the first fear. The 2 seconds came from the first person's skin (light that goes into it makes the card redo all its programs): `core/first_light.gd` has that done behind the logo |
| The bar does not match the score | It was measured against a wrong width. Now it is as full as the score (`main.meter_wide`) |
| "ahhh almost almost" | Four of a kind, a goal missed by less than 12 %, and a run lost that close (`main.LINES.nearly`, `nearly_five`) |
| Tutorial over by the first round, the ending, the bad friend | see the demo above |

Also repaired: Pip could show the same reaction again too soon (`pip_touch.REST`, `grab`). `pip_touch_test` failed three times out of four before this round too. Now it passed six times out of six.

Tested after the last change: `killed_test` 0 to 4, plain and `leave` (pause menu and title in the middle of a death), `dead_board`, `nearly_test` (also the bar), `demo_test` whole way, `back`, both rooms, and without the demo, `demo_guide_test`, `way_in_film`, `way_in_time`, `scopo_play`, `trypano_play`, `house_play`, `shaft_play`, `hall_safe_play` F071, `itch_test`, `pip_touch_test`, `alive_test`, `still_pip`, `title_preview`, `collapse_test`, `scratch_look`, `all_scripts`.

## Tests

After the last edit of the code they cover, all passed: `killed_test` (rules, and each friend 0 to 4), `messages_test` (6 people, every answer, saved and reopened), `shell_test`, `demo_test` (full way, door, both rooms, full game untouched), also the way, every script and both rooms from an exported pack, `table_new_test cups` and `items`, `cat_story_test` first and again, `cat_music_test`, `friendship_memory` write and read, `friendship_test`, `collapse_test`, `friends_play`, `goodbye_play` (five), `seat_test`, `discovery_test`, `campaign_state`, `wipe_test`, `wipe_ways` fog and odds, `pip_touch_test`, `cursor_grab_test`, `voice_test`, `f9_test`, `alpha_menu`, `events_menu`, `phobia_menu`.

- `alpha_menu` pressed Esc before the room had loaded. It now waits.
- `cat_story_test` did not know the new cat songs, also not in its check that the cat is gone. It does now.
- Frame times on this PC with a death running are the same as at the still table (under 1.5 ms).

Not tested: a person playing the demo from start to end, another PC, headphones, the speed of the wipe on its own.
