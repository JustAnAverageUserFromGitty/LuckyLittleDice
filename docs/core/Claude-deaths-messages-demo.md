# Pip's hands, the deaths, the messages, the PowerShell window and the demo

Claude, 2026-12-22, branch feature/phobias-round-2. All asked for by the user. Status: **Tested prototypes**. No human has played or heard any of it yet. All new lines, people and numbers are **Proposed**.

## Pip's hands and the wiping

- `paw_arm.gd` draws the project's own 3D hand (`assets/pip/arm.glb`, made by `tools/long_hand.py . pip`) onto the flat table. It stops at the wrist: the user finds it more natural without an arm. Five looks, from pixels to a person.
- The fingertip that draws a face sits exactly on the line it draws (0 pixels off over 51 frames, `wipe_ways -- fog`).
- Wiping (`round_wipe.gd`) plans different strokes every time: arcs, back and forth, scrubs, small loops, pauses. The tissue (`wipe_smudge.gd`, `tissue.gdshader`) is soft, is held between fingers, soaks things up and smears them (`smear_film.gdshader`). The dark line at the bottom is gone.
- The cups game uses the same hands. They now grip the cups, also when a cup leans.
- `edge_pip.gd` still uses the old flat hand.

## How Pip kills a friend (`friend_end.gd`)

By hand, 22 to 25 seconds, no jumpscare. Pip says one thing.

| Friend | What happens | Pip |
|---|---|---|
| Bo | His head is stroked while he tells the end of his story, then a hand is laid over his face | Don't. |
| Tilly | Posing for a photo. Both hands straighten her chin and do not stop | Don't move. |
| Mags | She counts. A finger taps along with her and cracks her | Don't count. |
| Biscuit | Gets away and runs for the door. He is fetched back | Don't look. |
| Nib | Climbs into an open hand. The other one closes over it | Don't cry. |

- A friend Pip has killed never comes back: `horror.killed(i)` is left out of `return_one` and `latest_lost`. Friends who only faded can still be bought back.
- What stays on the table is `friend_end.picture(…, "killed")`: grey, cracked, eyes half open. Of Nib nothing stays.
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

- Seven charms, three stickers, three treats. No box and no workshop. Mic off.
- Scopophobia at round 5, Trypanophobia at round 10, once per file. Fears the player has switched off stay off.
- Goals grow by 1.28 a round (round 15: 3170). `demo_sim`: a simple player with five charms nearly always gets past 15, with two charms most do not.
- After round 15 Pip's hand lies on Next. Three clicks, then "Demo finishes here", with Main menu and Quit.
- Its own save folder, `LuckyLittleDice-Demo`. The full game never makes the demo node.
- Output: `builds/Demo` (not in Git, 373 MB). Built from a clean checkout, so files under a rights hold are not in it. Read [rights](../collaboration/rights.md) before giving it to anybody.
- While developing: start the game with `-- demo`.

## The demo shows how to play, and a logo (asked for by the user, 22 December, **Tested**)

- `demo_guide.gd`, demo only: a small pink hand points at what to press, a ring glows round it, a few words say why. File, ROLL, the dice that belong together, ROLL again, SCORE, the bar, a charm, a sticker, Next. Each step goes away for good once it is done. After nine quiet seconds the hand comes back. It never presses anything and stays away during scenes, menus and Pip's door. In the two fears: W A S D, Mouse, E, Esc for nine seconds, once you can move.
- Its words are **Proposed**.
- `tools/logo.py` draws a die with Pip's face: `icon.png`, `icon.ico`, `assets/logo.png`, and `assets/start.png` while the game starts, in both the full game and the demo. `tools/demo_hand.py` draws the hand. The game's own title screen is unchanged.
- PASS: `demo_guide_test` (whole way, and `room SCOPO`, `room TRYPANO`), `demo_test`.

## Tests

After the last edit of the code they cover, all passed: `killed_test` (rules, and each friend 0 to 4), `messages_test` (6 people, every answer, saved and reopened), `shell_test`, `demo_test` (full way, door, both rooms, full game untouched), also the way, every script and both rooms from an exported pack, `table_new_test cups` and `items`, `cat_story_test` first and again, `cat_music_test`, `friendship_memory` write and read, `friendship_test`, `collapse_test`, `friends_play`, `goodbye_play` (five), `seat_test`, `discovery_test`, `campaign_state`, `wipe_test`, `wipe_ways` fog and odds, `pip_touch_test`, `cursor_grab_test`, `voice_test`, `f9_test`, `alpha_menu`, `events_menu`, `phobia_menu`.

- `alpha_menu` pressed Esc before the room had loaded. It now waits.
- `cat_story_test` did not know the new cat songs, also not in its check that the cat is gone. It does now.
- Frame times on this PC with a death running are the same as at the still table (under 1.5 ms).

Not tested: a person playing the demo from start to end, another PC, headphones, the speed of the wipe on its own.
