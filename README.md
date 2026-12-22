# Lucky Little Dice

A cute dice roguelike that slowly turns into psychological horror. Made in Godot 4.8.

- **Difficulty:** goals start gentle (run 1: 100 points, growing x1.36 per round) and that help fades over runs 1-15 into the full climb (120, x1.5). See `R.help()` / `R.target()` in rules.gd. Check with `tests/balance_sim.gd`.

## Play
- Double-click **Play Lucky Little Dice.bat** to play.
- Double-click **Open in Godot editor.bat** to open the project in Godot. Press **F5** to play from there.

## Folders
- `game/`: the Godot project
  - `scripts/main.gd`: the screen, Pip, and the game flow
  - `scripts/rules.gd`: the dice rules (combos, charms, stickers)
  - `scripts/art.gd`: placeholder pixel art drawn in code
  - `scripts/audio.gd`: chiptune music and sound effects made in code
  - `assets/fonts/`: Pixelify Sans (SIL Open Font License, see OFL.txt)
  - `tests/`: automated checks (`smoke_test.gd`, `screenshot.gd`)
- `docs/`: blueprint, story, horror research notes, and the old HTML rules test

## Version 1 (2026-12-13)
Core loop: roll, keep, score 9 combos, beat rising targets in 4 hands, shop with 9 charms and 4 stickers.
Pip guides the first run. It has chiptune music and sounds. There's one secret.

## Shop, charms and powers

- **19 charms**, including the new Even Steven, Cozy Home, Little Steps, Piggy Bank, All In, Third Wheel and Jackpot.
- **6 stickers**, including the new Mult (a 5, +3 mult) and Pal (a 2, +1 mult per charm).
- **Treats** (one use, for the next round): Snack (+1 hand), Juice Box (+1 roll every hand), Practice Book (best combo +2 levels) and Lucky Penny (goal 15% smaller).
- **Selling charms:** click a charm to select it, then press **Sell** to get half its price back.
- **Friend powers:** click a friend's name when their dots are full (see docs/lore-walkthrough.md).

## Music

There are four tracks, all made in code by little synth instruments (scripts/music_gen.gd):
- **title:** music box and piano;
- **rounds:** swing jazz with vibraphone, e-piano, walking bass, ride and brushes;
- **shop:** bossa nova with flute;
- **intense** (round 6+ or your last hand): minor key, driving bass, drums and arpeggios.

The tracks are built on a background thread the first time the game starts, then cached in user://music/. To hear a change after editing music_gen.gd, raise its VERSION.

## Controls
- **Space** roll, **1-5** keep a die, **Enter** score
- **Esc** (or the Menu button) pause: settings, quit to main menu
- **F11** fullscreen on/off
- **F9** developer panel: jump to later runs (phases), force any uncanny effect, +50 coins, win the round. Jumps change the open save file, so use a spare file (File 2 or 3) for testing.
  The HORROR buttons: distort the art up or down, flash the "real" face, fade the next friend, Return, drain Glow, put a friend to sleep, find a Maker note, the three small scares, the big JUN scare, and Heal all.

## Save files
Three save files on the title screen, kept in `%APPDATA%\Godot\app_userdata\Lucky Little Dice\` (slot1.json, slot2.json, slot3.json, settings.json). The game's lore lives in `game/scripts/lore.gd`.

## The horror (spoilers)
- **Distortion** (`scripts/uncanny_art.gd`): Pip and the friends get more "real" (levels 0-3, with level 4 flashes). Using every last roll, re-rolling the same friend, ignoring sleepy friends and long sessions raise it. Waking friends, Return, letting a run end and taking real breaks lower it.
- **Erosion** (`scripts/horror.gd`): from run 8, one step every 2 runs. A friend loses their voice, then their face, then their name. The friend you re-roll the most fades first, and Nib always fades last, around run 36.
- **Pip's Glow**: the bar under Pip. Re-rolls, scoring and waking friends cost Glow, and from run 6 it drains slowly. At 0 the run ends. Its maximum shrinks as things fade.
- **Return** (shop): bring the last lost thing back. It gets pricier each time.
- **Old Note** (shop): the Maker's notes. Found notes and lost things are listed in the **Ledger** (pause menu).
- **Scares**: from run 6, at most one small one per run (silence, a sixth die, a one-frame wrong face). The one loud scare plays once per file: the first time the game opens after Nib fades.
- **Outside the game** (`scripts/meta.gd`): Pip asks questions over the runs (your name at run 2, favourite friend at 7 (that friend then fades first), alone at 12, "want to see where I live" at 16, "can I see you" at 19, "stay forever" at 26). **June's room** is a hidden place behind the game: click things to look at them, and the door takes you back. After Nib fades: a second visit, Pip asks to come out and then walks along the bottom of your desktop, and leaves a letter (`for_you.txt` in the save folder) opened in Notepad. Pip's console windows (`pip_helper.exe`, `glow.exe`, `pip_eye.exe`) are drawn by the game and only type scripted lines. Nothing reads your files, uses a camera, deletes or sends anything. From run 16 the window title reacts when you look away, and Pip asks once when you close the game (clicking the X again always closes it).
- Tests: `tests/horror_test.gd` (rules), `tests/horror_shots.gd` (windowed screenshots).
- **Pip remembers you** (`pip_memory.json`, separate from the save files, so erasing a file does not erase it): every death (round, how, by how many points, last hand), total runs, names and erases. A new file after an erase starts with "Oh. It's you. You erased everything. ...I still remember." From run 6, Pip brings up how you lost ("Round 6. Three times in a row.").
- **The quit speech**: quit in the middle of a run (or force-close the game) and come back from run 6 on, and Pip gives a long speech built from where you left ("You were only 34 points away... and you still had 2 hands left"). Pip's face gets more real, the music stops, and it hard-cuts to the title mid-word on "You're a bad fr". Open the file again: "Did something happen? I don't remember." The second time it's shorter ("I'm not mad. I'm not m"), after that just "...". Delete `pip_memory.json` (or F9, Forget me) to make Pip forget you.
- **The Maker's log and memories (run 28):** Pip's console lets the player TYPE commands (`help`, `type maker_log.txt`, `open june`, `remember 2019-07-16` ...). Everything is scripted make-believe; the only real actions are writing/opening the game's own files in its user folder (`maker_log.txt`, `june/`). `remember <date>` plays one of three side-view levels as June's father (`scripts/memory.gd`). Lore text lives in `scripts/june.gd`. After reading the log, clicking JUN on the title screen reopens the console.

- **Pip comes apart (scripts/meta.gd `slur`, `loss`):** the more friends have faded, the more Pip's lines get typos, wrong words ("your"/"you're", "die" for "dice"), flat punctuation, a deeper voice and a more realistic face.
- **Repetition photos (`repeat`, scripts/photos.gd):** doing the same thing over and over (re-rolling everything 6x, the same hand 4x, toggling one die 9x, clicking Pip 7x) flashes an old uncanny photo with an ominous line. Every 4th photo is "of you", dated today. 45 s cooldown.
- **Dice / die:** the "die" uncanny effect, losing lines in phase 3+, the title flickering to "Lucky Little Die", gone friends' tags blinking "R.I.P" (Pip / R.I.P).

- **Endings (scripts/endings.gd):** 7 endings (fake, Retained, Brought Back, Put the Dice Down, The Last Entry, Erased, and a secret one). How to reach each is in docs/lore-walkthrough.md. F9 has a button for each. Put your name in `DEV_NAME` at the top of endings.gd for the real credits.
- **Content warning + privacy (scripts/menus.gd):** every launch starts with a content warning. The first launch also asks about Streamer mode (hides the Windows username everywhere) and "React to open apps" (off unless the player says yes). Both are in Settings.
- **Fake message (meta.gd `messenger_open`, `fake_message`):** with apps allowed, from run 21 the game checks once whether a chat app is running (only names in `MESSENGERS`, nothing stored). If so, a fake "new message" notification from "june" appears in the desktop corner, with an original ping (not any real app's sound), then a real voice says "Don't respond to that." Put the recording at `assets/sounds/voice/dont_respond.ogg`.

- **Whispers** in the quit speech come from real recordings in `game/assets/sounds/whispers/` (any .ogg/.wav/.mp3 there). Currently: "Four Voices Whispering - No Reverb" by geoneo0 (freesound.org, CC0), see CREDITS.txt in that folder.
- `tests/memory_shots.gd` plays the memory greeting and the whole speech (it uses test-only memory files).
- `tests/meta_shots.gd` takes screenshots of the questions, the room, the dev panel and the console (it briefly opens real windows, but never Notepad).
