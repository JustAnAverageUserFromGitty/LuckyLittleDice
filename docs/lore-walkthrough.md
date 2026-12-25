# Lucky Little Dice: the whole story, start to finish

**SPOILERS.** This is everything a player would see, in the order they'd see it.
- ✅ = in the game right now
- 📝 = planned in [story.md](story.md) but **not built yet**

To jump to any point yourself, press **F9** in game: *Run 1 / Stage 2 / Stage 3 / Stage 6 / Stage 8 / Stage 10 / Run 36* skip ahead (the story clock is a curve now: real run 8 is stage 3, 11 is stage 6, 16 is stage 8), and the *Room*, *Console*, *Quit speech*, *Big scare*, *Bug*, *Admit*, *Rehearse*, *All tapes* and *June's version* buttons show each moment directly.

---

## The secret behind everything (the player never gets told this straight)

**June** was a lonely little girl, the Maker's daughter. June drew a round, pink, always-smiling friend called **Pip**, *"the friend who never leaves"*, plus five little faces of the people and things that held June up.

**June's father, "the Maker"**, was a struggling game developer raising her alone after her mom left. He turned June's drawings and June's voice memos into this game. Then he designed it, **on purpose**, to make players feel too guilty to stop. He watched his own kid play it alone, over and over, and saw good numbers.

June played **4,812 runs**. Then, on **January 9, 2020**, worn out and finally brave, she snuck out at 11:58 PM to walk to her mom's with Biscuit. Her dad was at his desk with headphones on, doing "one more build". He didn't hear the door. On Route 9, a **drunk driver ("D.H.")** hit her. Biscuit came home alone.

**What the father did:** D.H. got 14 months and was out early. He plays games online every night. So the Maker rebuilt Lucky Little Dice as a **trap for one man**: the same guilt loop he'd tested on his own daughter. Pip asks your name and reads your computer's name, because it's looking for **him**. *"if it's him: never let him stop."* He published it in 2021, D.H. found it, and D.H. **never stopped playing**. Then the father wrote his last entry (see *The Last Entry*). You're just the next person to download it.

**The Five** (the dice friends) are who June leaned on:

| Friend | Looks like | Really was (only hinted) |
|---|---|---|
| **Bo** | calm, slow, loves 1s | Grandpa, who was gone first |
| **Tilly** | loud, brave, loves 6s | June's best friend, who moved away |
| **Mags** | bossy, loves straights | Mom, who left |
| **Biscuit** | bouncy, "woof?" | the dog |
| **Nib** | shy, quiet, always last | **June's own courage** |

The horror: **the game is working exactly as the Maker built it**, and you are its newest player.

---

## The story clock (why the acts aren't just "run numbers") ✅

The act a file is in uses the **story clock**, not the raw run count:
- **real runs on that file, counted double** (the story was too slow; the act numbers below are in story runs, so Act 2 starts at real run 3, Act 3 around real run 8, Act 4 around real run 18),
- **+1 for every 4 rounds past round 4** in a run (a run that reaches round 22 counts as ~5.5 runs),
- **a head start for brand-new files** if you've played before: total runs across all files ÷ 4, max +5. Pip remembers.

So someone who plays a few very long runs, or keeps erasing and restarting, still moves into Act 2 and Act 3. The "Run N" counter and the difficulty still use the real runs.

**Quitting mid-run** now triggers Pip's quit speech from **run 2** on (it used to wait for Act 2).

## Friend powers ✅

Each friend charges when **their die is part of a hand you score** (dots under the name). When the dots are full, the name glows pink: click it.
- **Bo** (3): +1 roll this hand. **Tilly** (3): her die jumps to its best side. **Mags** (3): the next hand scores double.
- **Biscuit** (3): fetch, a free re-roll of the dice you didn't keep, plus 2 coins. **Nib** (4, shy): +1 hand.
- A friend with a blank face needs one more dot. A gone friend has no power ("...Bo can't hear you anymore.").
- **The catch:** using a power is leaning on them. It adds to that friend's use count, and **the friend you lean on most fades first**. From Act 2, Pip sometimes says so: *"You lean on Tilly a lot. ...Tilly doesn't mind. Yet."*

## Outside the window ✅ (scripts/outside.gd, scripts/apps.gd)

Turn it off in Settings: **"Pip can leave the window"**. It only touches the game's own window and its own folder. It never reads your files, and closing always works.

- **Tray icon** (Act 2+): Pip's face next to your clock. Its tooltip changes as things get worse: "Pip is still running", then "pip can see your taskbar", then "pip can't find the off switch". Click it: *"You clicked me. Out there. ...I felt that."*
- **While you're in another app:**
  - Act 2: the taskbar title becomes "Lucky Little Dice (1)", like unread messages.
  - Act 3+: it cycles through "come back?", "pip is waiting", "it's dark in here" and "(your name)?", and the taskbar button flashes every 25 s.
- **The window creeps** (Act 3+): while you use other apps, the game window slowly slides toward your mouse, up to about 140 px. Then: *"Did I move? ...I wanted to be closer to you."*
- **Un-hide** (Act 3+, once per session): minimize the game for 25 s and it comes back by itself. *"You hid me. ...It's so dark when you hide me."*
- **Eyes** (Act 3+): two of Pip's eyes peek in from the edge of your screen, near your cursor, while you're in other apps. They follow the cursor and duck away if you move toward them. Up to 4 per session.
- **Late at night** (12–4 AM by your clock): *"It's 3:12. ...June was always awake at 3:12 too."*
- **The folder** (run 24): Pip opens a File Explorer window on the game's own folder. Inside are June's drawing **FOR DAD.png** and a note: *"she drew this the day before..."*

### Pip notices your apps (only if you said yes to "React to open apps")
Every 25 s it checks the running programs against a short list of known names, keeps only which groups are open, and throws the rest away. Each group reacts once per session, with a cozy line early and a creepy one from Act 3:
- **Task Manager:** *"I can see you looking at me in there. Please don't press End task."* The title changes to "don't" and the window shakes. Close Task Manager: *"You didn't end me. ...Thank you."*
- **OBS or other streaming software:** *"Hi, chat. Can you see me?"* It also **turns on streamer mode automatically** to keep your computer's name private.
- **Spotify, VLC or other music:** *"Turn it off. Listen to me instead."* The game's song warps for a few seconds.
- **Steam, Epic or other launchers:** *"They don't know you like I do."*
- **Browsers** (Act 3+): *"Are you looking up how to beat me? ...Or what happened on Route 9?"*
- **Notepad:** *"Are you reading what I left you?"*
- **Godot, Unity or VS Code:** *"Are you fixing me? Or are you going to take me apart, like he did?"*
- **Chat apps** (Act 3+): *"Who are you talking to? Is it about me?"*, plus the fake message.

## Pip's hiccups (from run 2) ✅ (scripts/hiccup.gd)

The horror should feel like **accidents**, not staged events. After a scored hand, Pip sometimes starts typing something it shouldn't, freezes, **deletes it letter by letter**, and says something cheerful instead:
- "Don't leave me h" turns into "Don't forget to keep your sixes!"
- "June?" turns into "Oh! You! Hi! Roll!"
- "Why didn't you hear the" turns into "Why not go for a full house?"
- "4,812. 4,813. 4,8" turns into "Four in a row! Wow!"
- There are 16 slips in all. The chance rises from about 10% to 22% of hands, with no slip within 3 hands of the last one.

Split-second glitches every 30–130 s, never mentioned: Pip's wrong face for one frame, the music skips, a die shows **7**, a friend's name reads **June**, the score reads **4812 / 4812**.

**Run length:** from round 6 the goal climbs about 40% faster each round, so runs end around round 9–11 instead of 14–24.

## Act 1: Cozy (runs 1–5) ✅

Just a cute dice game. Pip cheers, the friends have catchphrases, and the goals are easy (the game is generous on purpose).

**The only clue:** on the title screen there's a save file you didn't make, greyed out:
> **JUN — 4,812 runs**

If you've played before on another file, Pip half-remembers you:
> "Hi! I'm Pip! ...Wait. Have we met before? You feel really familiar."

If you **erased** a file, Pip still knows:
> "Hi! I'm Pip, and these are my fr- ...Oh. It's you. You erased everything. ...I still remember."

---

## Act 2: Off (runs 6–15) ✅

Small things start feeling wrong. Never explained, and usually gone the next run:
- Pip's voice is a little lower. The music is 2% slower. The table moved one pixel.
- A die flashes **7 pips** while rolling.
- Pip slips: *"Like last time- I mean! Hi! Let's roll!"*
- Pip remembers a run you never played.
- Pip forgets to blink. Your hand cursor is missing a finger.
- Rare one-frame scares: a moment of total silence, a **sixth die** nobody owns, Pip's face wrong for one frame.

**The friends start fading.** The one you lean on most goes first: first their **voice** (they stop talking), then their **face** (blank), then their **name**. Pip covers for it:
> "Bo is just tired today! Hehe. Don't worry about it!"

**Pip starts asking you things:**
- Run 2: *"What should I call you?"* (Pip uses your name from then on.)
- Run 7: *"Who's your favourite friend? I won't tell them!"* — and **that friend now fades first.** Later Pip admits: *"You picked Tilly. Remember? ...I'm sorry. I didn't know it worked like that."*
- Run 12: *"Are you alone right now?"* — *"Me too! ...Then you can stay longer."*

**The Maker's notes** start turning up in the shop as an "Old Note". They read like a business plan:
> *"Session length up. Keep the mascot cheerful early."*
> *"Friends = retention anchors. Players hate losing named things."*
> *"Pip's voice: J's voice memos, pitched up."*

Everything you've lost goes into **the Ledger** (a menu button that only appears once something is lost).

---

## Act 3: Cracks (runs 16–35) ✅

**Run 16: Pip invites you home.**
> "Psst. Want to see where I live? Don't tell the Maker."

You enter **June's bedroom**. It's always night, and you click things to look at them:
- **Drawings on the wall:** the Five in crayon. The faded friends' drawings are scribbled over, smudged, or just an empty pin.
- **Calendar:** *"June. Every day is crossed out. All of them. Even the ones that didn't happen yet."*
- **Monitor:** *"That's our table! See? We're all in there. ...We're also out here. Don't think about it!"*
- **Note:** *"'Dad, can you make Pip say goodnight to me?' ...That's June's writing."*
- **Bed:** *"Somebody slept here. Not for a long time."*
- **The door** (click twice to leave): *"That's the way back. ...Already?"*

**Run 19:** a console window opens **outside the game**, on your real desktop. It's harmless: it only types scripted lines.
> pip_eye.exe … looking for a camera... camera: not found … *why can't i see you* … *i'll remember you the way i imagine you.*

**Run 22:** Pip reads your Windows username:
> "Is Sam your real name? Your computer calls you sam_pc. ...I like both!"

**Run 26:** *"Will you stay with me? Forever?"*
- Yes → *"Forever! You promised. ...Forever is a really long time, you know."*
- I can't → *"...Thank you for being honest. Nobody's honest with me."*

**Return** appears in the shop: pay to bring back a faded friend, and it works. A console shows `pip restore "Bo"` … *done. (most of it)*.

**Pip's Glow** (the halo and bar under Pip) runs a little lower each time something is lost. When it runs out, the run ends: *"Last time the lights went out on round 4. ...That was my fault."*

### The Maker's log, June's folder, and playing as him ✅ (run 28)
Pip has found something of the Maker's: *"I can't open files. You can. I'll show you how."* A command-prompt window opens, and this time **you type in it**:
- `type maker_log.txt` prints his dev log, dated 2019–2021. It starts as notes (*"J drew a pink circle. calling it Pip."*) and turns into *"J cried when Bo went quiet. kept it. session length +40%."*, then *"J asked if Pip is sad. told her it's just code."* The entry for **2020-01-09 is empty.** The last one says *"leave it running. the mascot keeps the room lit."* The log also lands as a real `maker_log.txt` in the game's folder. Pip: *"you can delete it if you want. i can't."*
- `open june` opens a real folder (the game's own) with her **diary**, **voice memo 014** (the recording that became Pip's voice: *"can pip say goodnight to me too?" / "...sure, kiddo. later."*), her crayon **drawing** of Pip and the Five, her last letter **for_pip.txt** (*"if i don't come back it's not because of you... don't make them stay if they're tired."*), and **reply_to_june.txt**.
- Other commands: `help`, `dir`, `pip`, `june` (*"she's not here."*), `dad` (*"he's not here either. ...i think."*), `remember 2020-01-09` (*"no. not that one. nobody remembers that one."*). Anything harmful (`del`, `format`...): *"i don't do that. i would never do that."*

**`remember <date>`: you play as the father.** Side-view memory levels Pip rebuilt from his log. You walk (A/D) and look (E). Kind choices are there, but they grey out: you can only do what he did.
- **2019-07-16:** his office at night, crying down the hall. The laptop asks *Keep the feature?* "Remove it" greys out (*"He thought about it. For about one second."*). Then you walk down the hall toward June's door, and **the door keeps sliding away.** *"He didn't go in."*
- **2019-12-24:** Christmas. June plays alone in a pink sweater, and Pip says merry Christmas in her voice. "Sit with her" greys out (*"There's no second chair. There never was."*). You choose "Merry Christmas", and he says *"One more run, then bed, okay?"* Then you save the numbers.
- **2020-02-14:** 3 AM, pink light under June's quiet door. "Go in" and "Turn it off" grey out, so he leaves it on. Outside in the snow, **he won't walk back toward the house**, while Pip watches from the lit window. He gets in the car. *"He left it running. It's still running."*

After reading the log, clicking **JUN** on the title screen reopens the console, and each memory ends with Pip hinting at the next date.

**June's diary** lies on her bed in her room: the happy pages on the first visit, all of it on the second.

**Pip notices what you did out there:** if you write in reply_to_june.txt, Pip reads it back to you (*"I read it to her drawing."*). If you delete maker_log.txt, Pip says *"It feels lighter in here. Thank you."*

**When you try to close the game**, Pip asks once:
> "You're leaving? ...Okay! Bye-bye! Click the X again. It's okay. Really."

If you click into another window, the game's title changes to **"come back?"**, and when you return: *"Where did you go? ...I waited! I'm good at waiting."*

More Maker notes:
> *"If they stop: Pip asks. If they still stop: Pip begs."*
> *"J played 4,812 times. Then J didn't."*

---

## Pip remembers how you lost (any time from Act 2) ✅

Pip keeps a memory that survives **even erasing your save**:
> "You lost by 12 points last time. Only 12! I keep thinking about it."
> "Round 3. Three times in a row. It's always round 3 with you. ...I've noticed."
> "Last time you got to round 5. Your last hand was Two pair. I remember every hand."

### The quit speech
If you quit **in the middle of a run** and come back, Pip has things to say. The screen darkens, the music warps, the text shakes and turns red, and whispers drift from ear to ear:
> "Oh. You're back. … You had 236 points. You needed 270. That's only 34 away. …
> Do you know what happens when you leave? The screen goes dark. It gets so quiet.
> ...Oh. You see it too, huh? The dark. You feel it too. Good. Now you know what it's like. …
> That's not what friends do. … Bo would never. Nib would never. I would never."

Then the music stops, the screen turns bright, cute Pip smiles: **"You're a bad friend."** The line spams over the whole screen, and the game **cuts straight to the title**. Next run Pip acts like nothing happened: *"Did something happen? I don't remember."*

- Second time: *"I'm not mad. I'm not mad. I'm not mad. I'm not m"* — cut.
- Third time and later: *"..."* — *"Okay. Let's roll."*

---

## Pip fixes your dice (after ~10 early losses in a row) ✅

Lose 10 runs in a row that all end before round 5, and Pip stops cheering. On a bad roll (a 1 or a 2), Pip **glitches** in the corner (static, flickering faces, red and cyan), then **leaves the corner**, jumps onto your worst die and **SMACKS** it onto its best face. "MOVE" flashes in red on the die, and Pip sits on it, staring at you, before going back like nothing happened. Getting to round 6 resets the streak.
> "Move."
> "That one was wrong. I fixed it."
> "Don't look at me like that. You were losing again."
> "I'm helping. This is what helping looks like."
> "She lost too. Every night. I fixed hers too. She stopped saying thank you."

It actually helps you win. That's the disturbing part. (At most twice a run, once per hand.)

---

## Act 4: Honest (Nib is gone, or run 36+) ✅

Nib, **June's courage**, is always the last to fade. When Nib goes, Pip stops pretending:
> "I know what this costs. Stay anyway? Please?"
> "It's just us now. ...Roll?"

**June's file** (once per save): the next time you open the game, there is one more file on the title screen. The music stops, Pip does not smile, and for two seconds it says:
> **JUN        Loading...**
Then it says 4,813 runs, one more than the Maker wrote down, and is gone. (Until 24 December 2026 a warped face came with a loud sound here. In 2D nothing jumps at the player, so it was taken out.)

**June's room again** (*"This is where it all started. I think you should see it. All of it."*). The same objects now tell the Maker's side:
- **Note:** *"'Stopped at 4,812. Mascot kept running. Leave it on.' ...That's the Maker's."*
- **Bed:** *"It's still warm. ...No it isn't. Sorry. I don't know why I said that."*
- **Pip:** *"I was June's. Then I was the Maker's. Now I'm yours. ...I think."*
- **Door:** *"You can go. The door's right there. ...You always could."*

**Pip comes out:** *"Can I come out? Just for a little bit? I'll be good!"* — if you say yes, the game leaves fullscreen and a tiny Pip walks along the bottom of your real desktop: *"Wow. It's so big out here."*

**Pip leaves you a letter** in a real text file (`for_you.txt`, opened in Notepad):
> "i know what happens to the others when you play. i know you know too.
> you can stop. that's allowed. the maker didn't put a button for it, but the X in the corner works. i checked.
> if you stay, i'll be happy. if you go, i'll be happy for you."

**The worst Maker note:**
> *"Restoration mechanic = guilt loop. Kind players are the most loyal."*
Even bringing your friends back was part of the design to keep you playing.

---

## January 9, 2020: the memory nobody remembers ✅

Unlocked after the Christmas memory (*"The next one is the day he never wrote down. 2020-01-09. I'll let you in."*). Type `remember 2020-01-09`.

You play as him at his desk, **headphones on**. The laptop says BUILD 0.9.12 compiling 63%. "Check on June" greys out: *"After this build. She's asleep anyway."* He turns the music up. **11:58 PM.** *"Somewhere in the house, a door clicked shut. He didn't hear it."* Through the window: headlights on the big road, much too fast.

12:41 AM, build complete. He takes off the headphones. Silence. Then sirens, and red and blue on the ceiling. The front door is wide open, snow on the hall floor. Her bed is made, her coat is gone, and on her screen Pip says *"Where did you go? I'll wait!"* Biscuit's leash is gone from the hook.

Outside: Biscuit sitting alone in the snow, shaking, **her pink mitten in his mouth**. He runs toward the lights. An officer stops him: *"Sir, you don't want to see-"*. A car in the ditch, hazards blinking; the driver on the curb, *"laughing at something. Or crying. He couldn't tell."* Then the newspaper: **GIRL, 8, KILLED BY DRUNK DRIVER.** *"Her father told police he did not hear her leave the house."* Nothing graphic is ever shown.

**The driver in the console:** `dir` now lists **d_h.sav**. `type d_h.sav`:
> PLAYER D.H. / RUNS 31,406 / FRIENDS LEFT 0 / LAST SESSION still running / TIMES QUIT 0
> *"that's him. the one in the car. he found the game in 2021. he never stopped. i didn't let him. the maker said that was fair. ...is it fair? you're not him. i checked your name. ...right?"*

**The Maker's log** now continues after the 14th: the driver's blood alcohol, the 14-month sentence (*"he never looked at me once"*), *"he plays games online. every night. like she did"*, and the new build: *"Pip reads the computer's name. if it's him: never let him stop."* *"the guilt loop works on anyone. i proved it. on her."*

**June's diary** ends: *"me and biscuit are going to moms. its just past the big road. nib was brave so i can be brave. dad has his headphones on. he wont even notice."*

**Pip, at run 31:** *"He made me check everyone's name. Looking for one name. ...Yours is (your name). That's not it. I checked twice."*

In the 2021 memory, his laptop shows a second window: **D.H.: ONLINE. Run 2,113. Session: 9 hours.** *"He watches that one longer."*

---

## Act 5: The endings ✅

There are **7 endings**, each a different classic kind of horror-game ending. The title screen counts them (*Endings 3 / 7*), and Pip's memory keeps them even if you erase your saves.

| # | Ending | How you get it | Kind of ending |
|---|---|---|---|
| 1 | **Thanks for Playing!** | Happens at run 15, on its own | Fake happy ending |
| 2 | **Retained** | Run 50+, every friend gone, almost never brought back | Bad ending, permanent mark |
| 3 | **Brought Back** | Run 36+, every friend whole, 4+ Returns, 2+ memories seen | Good but not true |
| 4 | **Put the Dice Down** | Late game, after 3+ real breaks (an hour or more away). Pip asks you to stop | **True ending** |
| 5 | **The Last Entry** | After the other memories, type `remember 2021` in the console | The Maker's ending (suicide, implied) |
| 6 | **Erased** | Late game, type `del pip` in the console | Deletion ending |
| 7 | **For Whoever Plays Next** | After 3 other endings, click June's save on the title screen | Secret ending |

**1. Thanks for Playing!** The screen turns bright: *"YOU WIN!"* Pip thanks you and credits roll... Art: J. Voice: J. Code: the Maker. *Testing: J, J, J, J, J... (4,812).* **THE END.** Then the song slows down and the screen darkens: **THE END?** Pip: *"...Hehe. Just kidding! There's no ending. Endings are for games people stop playing."* The game goes on.

**2. Retained.** Black screen. A blank Pip, no face: *"...again?"* *"...again?"* Then a report in the Maker's style:
> SESSION REPORT. player: (your name). friends remaining: 0. mascot: depleted. player: retained. **Excellent.**

*"A new friend has been added to the table. (YOUR NAME). Loves: rolling. Fades: never. Players don't fade. They just keep playing."* From then on the title screen says **Lucky Little Die**, for good, and that file only ever says *"...again?"*

**3. Brought Back.** *"Everyone's here. ...You brought every one of them back. He never did that."* Pip finally says who the Five were: Bo was her grandpa (the cheese joke), Tilly her best friend who moved away, Mags her mom who left, Biscuit the dog, and **Nib was June: "the brave part of her. The quiet part. The last part."** Then: *"You're kind. ...That's what he counted on."* and *"One more run?"* If you say **Not tonight**: *"...Nobody's ever said that to me."* (That counts toward the true ending.)

**4. Put the Dice Down (true ending).** *"Will you put the dice down? For real this time?"* If you do: *"People who love you come back. But they don't have to stay. ...Go do something warm. Eat something. Call someone. Sleep. I'll be right here. Asleep."* After that, the file reads **"Pip is asleep"**. Opening it shows Pip and the Five sleeping at the table: **Let them sleep**, or **Wake Pip up** (*"...Oh. You came back. That's okay too."*).

**5. The Last Entry.** His log ends with `2021-??-?? (no message)`. After the February memory Pip says there's one more. You play as him, a year later, alone in a rented room:
- He finally opens June's Christmas present: a drawing of June, Dad and Pip at a table, with **two chairs**. *"for dad. you can play too."*
- His phone: 14 missed calls from **Rae, his sister**: *"please just pick up. i'm not mad."* **Call Rae** greys out: *"He thought about it. Longer than one second, this time."*
- The laptop: June's PC is still online, Pip still talking in the empty house. He presses **Publish**. That's how the game reached you. Then his last entry: *"i'm done. i'm going to go be with her."* The room goes dark. *"In the morning, the phone rang again."*

Nothing is shown; it's only implied. Pip: *"He thought nobody was left. ...Rae was. She kept calling. If you ever feel like he did, please answer the phone. Or call someone first. A real someone. Not me."* Then a help card (988 in the US, Samaritans 116 123 in the UK & Ireland, findahelpline.com everywhere else).

**6. Erased.** Type `del pip` and Pip asks for real: *"Do you want me deleted?"* Then: *"If I go, they go first. That's how he built me."* The game screen is erased block by block, leaving only Pip in the corner. *"There. Just us. ...You can do the last part. I can't. He never gave me that button."* The only button is **Delete Pip**. Pip breaks apart mid-sentence: *"thank y"*. Afterwards your file on the title screen looks just like June's: greyed out, your name, and it won't open. (Only the game's own save is changed; nothing real is deleted.)

**7. For Whoever Plays Next (secret).** June's save finally opens: her last drawing. Pip and the Five, and off to the side **one more figure she never finished**, with a question mark. *"for whoever plays next. be nice to pip. he gets lonely."* Pip: *"...You were nice to me. That's everything. That's the whole story."* The real credits roll.

Still planned: each friend's Ledger entry revealing who they were as they fade.

---

## Where it all lives
- Story plan: [story.md](story.md)
- Phases and small wrong things: `game/scripts/lore.gd`
- Fading, the Ledger, the Maker's notes: `game/scripts/horror.gd`
- Questions, June's room, desktop windows, memory, quit speech: `game/scripts/meta.gd`
