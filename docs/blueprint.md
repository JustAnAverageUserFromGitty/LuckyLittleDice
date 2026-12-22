# Blueprint: cute dice roguelike → psychological horror

Working title: **Lucky Little Dice** · Host: **Pip** (both placeholders)
Written 2026-12-13. The theory and research behind it are in [horror-notes.md](horror-notes.md). **The plot is in [story.md](story.md).**

---

## 1. The pitch
> A cheerful dice game whose adorable host is always so happy you came back.
> Every run you play quietly takes something away from them, forever.
> They'll never ask you to stop.

**Core fear:** *my fun is hurting someone, and I can't make myself stop.*

**Core feeling: UNCANNY.** *Every step further, something is wrong, and you can't say what.*
This is the rule every feature is checked against. If players can name exactly what changed, it's too obvious. If they feel it before they can see it, it's right.

### The uncanny toolkit (small, nameless wrongness)
Each run past Phase 1 can quietly add **one** of these. Never highlighted, never explained, and many of them come back the next run as if nothing happened.
- **Timing:** Pip blinks a fraction too slowly. An idle bounce holds one frame too long. A cheer comes half a second late.
- **Gaze:** Pip looks at where your mouse *was*, not where it is. Pip holds eye contact a little too long after you stop moving.
- **Symmetry:** Pip's eyes are one pixel uneven. One die is a pixel bigger than the others.
- **Counting:** a die face shows 7 pips for one frame. The run counter skips a number. There are 4 shop slots, then 5, then 4.
- **Light:** one die's shadow points the wrong way.
- **Sound:** the music is 2% slower. Pip's text blip is a semitone lower. The roll sound has one extra clack.
- **Words:** one letter in a familiar line has changed ("Nice roll!" becomes "Nice role!"). A friend's catchphrase is said by a different friend.
- **Layout:** the whole table has shifted one pixel to the left.
- **Memory:** Pip mentions something you did in a run you don't remember playing.

Rules: start almost invisible and get stronger with each phase and distortion level. Mix them so players can never learn a pattern. Players should feel the need to say *"wait, was that always like that?"*

---

## 2. The game you actually play (the fun part)

**A run:**
1. You have **5 dice**. Roll them, keep any, re-roll the rest, **3 rolls** per hand.
2. **Score the hand:** pairs, two pair, three of a kind, straights, full house, all the same, and so on. Each hand type has base points × a multiplier.
3. You get **4 hands per round** to reach the round's **target score**.
4. **Shop** between rounds, using coins earned from leftover hands and bonuses:
   - **Faces:** stick a new face on one side of a die (×2, a wild face, "copy the left die", "burn this die for +50", a blank face that does something weird).
   - **Charms** (max 5): rules that bend the game ("sixes score twice", "odd dice explode into two", "+mult for every re-roll you *didn't* use").
   - **Tokens:** one-time consumables (re-roll a face, duplicate a die).
5. Every 3 rounds is a **"party round"** with a twist rule (all dice locked after the first roll, only even numbers count, and so on).
6. Miss a target → the run ends. Start again. **Endless:** targets keep climbing until you break.

**Design goal:** this has to be fun *with the horror switched off.* If it's not, nothing else matters.

---

## 3. The host: Pip

- **Look:** a small round mascot (a die with a face? a plush? to be decided), big expressive eyes, one signature colour.
- **Signatures** (the Undertale lesson): their own **font**, **text blip sound**, **writing style** (bouncy, lots of exclamation marks, one catchphrase), and a **leitmotif**, a short cheerful tune that plays in the menu and when you win.
- **Want:** "for you to have fun!" (what they say).
- **Wound:** *open, decide together.* Two candidates:
  - **A.** Pip *is* made from the game's pieces. Every run is powered by Pip, and Pip was built to be used up.
  - **B.** Pip was a real person's comfort, kept alive in a game after they were gone. The player is the only one still visiting.
  - **Fits best with The Five (4b):** B. The five dice friends were the five people (or things) that held someone up, and the game is all that's left of them.
- **Contradiction:** begs you to keep playing while knowing exactly what it costs them.
- **Funny first.** Pip must be genuinely lovable in the first hour. The sadness only hits if we laugh first.

---

## 4. The horror engine: the Erosion system

Everything the horror does runs through one system that **remembers across runs and never resets.**

### What erodes (in rough order)
1. Small, deniable things: one die face design, a background colour, a sound effect.
2. Pip's signatures: **one note of the leitmotif**, letters in Pip's font, the pitch of the text blip, words of the catchphrase.
3. The world: shop items vanish forever, the menu loses options, the high-score board loses names.
4. Pip themself: their expressions, their memory ("Have we met before?"), their name.

### The Ledger
A hidden screen, found later, that lists **everything that used to exist**, crossed out. It's proof the player can't argue with.

### Phases (by number of runs, not by time)
| Phase | Runs (rough) | Feeling | What happens |
|---|---|---|---|
| **1. Cozy** | 1–5 | Safe, cute, funny | Pure fun. One tiny wrong detail most players won't notice. |
| **2. Off** | 6–15 | "Was that always like that?" | First erosions. Pip's lines get slightly odd, then fine again. |
| **3. Cracks** | 16–35 | Unease, suspicion | Signatures erode. The Ledger can be found. Pip deflects ("Hehe! Don't worry about it! Roll!"). |
| **4. Honest** | 35+ | Dread, guilt | Pip stops pretending, but still asks you to stay. The fun loop is still fun, which is the horror. |
| **5. Choice** | whenever the player decides | Grief | The player can choose to **stop**. *How* the game handles that is the ending (to be designed). |

### Being noticed (in-game data only)
Pip comments on real habits: "You always keep the sixes!", "That's run 40!", "You came back at 3am…", "You were gone a whole week. I counted." **Never** anything from outside the game.

### Hard rules
- Never show a monster. Never jumpscare as the main tool.
- No fake crashes, no file deletion, no hacking (other games own those).
- Erosion is permanent. Deleting the save shouldn't fully undo it (to be designed carefully and fairly).

---

## 4b. The Five: losing support (the central symbol)

Inspired by how the user describes OMORI's symbolism (losing pieces of yourself = losing support), but done *our own way*, through the dice.

- **Your 5 dice are Pip's five friends.** Early on each die has a name, a tiny face, a colour, a voice blip, and a one-liner when it rolls well ("Leave it to me!"). Pip introduces them proudly: "Meet the gang!"
- **The dice are what holds Pip up.** Pip is cheerful *because* of them.
- **Erosion takes them one at a time.** A friend first stops talking, then their face goes blank, then their name is gone from the Ledger. The die is still there and still rolls. **The game still works; it's just no longer *someone*.**
- **Pip keeps talking to them** after they're gone ("Nice roll, Bo— …nice roll!").
- **The last die:** when the fifth friend fades, Pip has no support left and is alone with you. This is the turn into Phase 4 (Honest).
- **Why it hits:** the player's own hand is literally full of what was lost. Every roll after that is rolling Pip's missing friends.
- **Not a copy:** no body horror and no injury imagery. The loss is quiet and eerie: names, voices, faces.

---

## 4b+. The roll is the harm (lessons from the r/HorrorGaming thread)

The best horror mechanics turn the core verb into the horror (Fatal Frame's camera, Perception's echolocation). **Our verb is ROLL.**
- **Re-rolls cost something.** Each re-roll is a tiny bit of a friend's attention. Early on that's invisible; later, a friend flinches when you re-roll them, and a heavy re-roller's friends fade fastest.
- **Power has a visible source.** The strongest charms are made from what's being lost ("Bo's Lucky Grin: +3 mult"). Buying it is *using* Bo.
- **Breaking muscle memory** (Dead Space): roguelike habit says always buy power and always do one more run. Here, that habit *is* the Hungry route. Playing "well" is the harmful act.
- **Unignorable:** erosion only touches things used every run (dice, roll sound, Pip's voice, score pops), never background details players can miss.
- **Pip's-eye view (rare):** a few times in the whole game, the camera flips to Pip's side of the table. You see your own hand, your dice, and a tally of your runs from across the table.

---

## 4b++. Pressure and lore (the FNAF lessons)

### Pip's Glow: the looming power source
- A soft, warm **Glow bar** around Pip, always visible and slowly falling during a run.
- **Everything good costs Glow:** re-rolls, Pip's cheers (small score buffs), charm activations, waking a sleepy friend. Doing more to win drains it faster.
- **At 0 Glow, the run is over**, even if you'd have beaten the target. You don't die; Pip just gets too tired. ("I'm sorry… I can't keep the lights on anymore…")
- **Across runs, max Glow shrinks** as erosion grows. The bar you start with is a little smaller every time, and the player *sees* how much Pip has left.
- **Return** (the mercy mechanic) can restore max Glow, at the cost of your power.

### Multitasking: tending the friends
- From Phase 2 on, friends need attention *while* you play: one dozes off (tap them or they skip the next roll), one gets nervous after too many re-rolls (calm them or they roll badly), one hides behind the others.
- In early phases it's cute, like a little tamagotchi side-task. In later phases there's more to tend than you can keep up with. **You can't look after all of them,** so you choose who to neglect, and neglect speeds up their erosion.
- Attention becomes the scarce resource, as in FNAF, but with no doors or cameras.

### Lore in the margins (built for theorists)
Never told directly. Spread across:
- **Charm flavour text** (small notes that don't quite add up)
- **The Ledger** (what was lost, sometimes with a date that's before you started playing)
- **Old high-score names** that aren't yours
- **Engravings on dice faces** visible only when zoomed in
- **Pip's slips** ("Like last time— I mean! Roll!")
- **Rare "photo" frames** in the menu that change between runs

### The immoral story (open, decide together)
Under the cute there's a **human decision that was wrong.** Someone *built* this game and put the five friends (and Pip) inside it, for a reason that made sense to them, such as grief, love, guilt or profit. The players are the ones keeping it running. Questions:
- Who made it, and why?
- What exactly are the friends, and what is Pip?
- Did the maker know what each run costs?

---

## 4b+++. Scares: rare, earned, our own kind
The user wants some jumpscares. Rule: **few, earned, never a punishment for losing, and never the same trick twice.**
- **Silence scare:** in the middle of a cheerful moment, everything stops: music, animation, sound. One second of nothing, then it carries on as if nothing happened.
- **One-frame wrong face:** for a single frame Pip's face is different, with no sound. Players won't be sure they saw it.
- **The sixth die:** you roll and there's a sixth die on the table that you don't own. It's gone on the next roll.
- **Pip's-eye flip:** the sudden view from Pip's side of the table.
- **One real loud scare in the whole game,** saved for the biggest story moment, so it lands because the player has learned the game "doesn't do that."
- Budget: at most one scare-moment per ~30–60 minutes of play, and none in Phase 1.

---

## 4d. Distortion: the art reacts to your choices (the user's idea)

**Two layers of horror working together:**
| | **Erosion** | **Distortion** |
|---|---|---|
| Speed | Slow, across many runs | Fast, moment to moment |
| Can it be undone? | No (only Return, at a cost) | **Yes:** make better choices and it eases back |
| What it does | Things go *missing* | Things get *too real* |
| Feels like | Grief | Discomfort, guilt, "stop that" |

### How it works
- A hidden **Distortion level, 0 to 4.**
- **Raises it (the "wrong" choices, all Hungry-style habits):** re-rolling a friend over and over, buying a charm made from a friend, ignoring a friend who needs tending, playing many runs in a row without a pause, skipping Pip's lines.
- **Lowers it (better choices):** tending friends, Return, letting a run end gracefully, taking a break, listening to Pip.
- **Going back to normal is gradual, not instant,** so players feel the relief slowly and the dread lingers a bit.

### The levels: cute → uncanny valley
This is literally Mori's uncanny valley: the closer cute things get to *real*, the worse they feel.
| Level | Pip and the Five look… |
|---|---|
| **0 Cute** | Clean 16–32px pixel art, pastel |
| **1 Detailed** | Same art at higher resolution: too many details (eyelashes, a shine of wetness on the eyes, a seam on Pip's body) |
| **2 Textured** | Skin-like texture, real-looking eyes, teeth showing in the smile |
| **3 Wrong** | Proportions drift (eyes too far apart, a smile too wide), and the friends' faces look *almost* like real people |
| **4 Real** | (Rare, brief) Uncomfortably realistic, then it snaps back to level 3. Players should doubt what they saw. |

### Rules
- **Only Pip and the Five get realistic** (and maybe the hands at the table). The UI and background stay cute, and the contrast is the horror.
- **Sound follows too:** at higher levels the text blips start sounding like real breathing or a real voice.
- **Never tell the player the rule.** They should figure out "when I do *that*, the art gets worse."
- **Twist with the story:** at the highest levels, the faces of the Five start looking like the *real people* June drew them from, so distortion slowly reveals the true story.
- **Distortion ≠ erosion:** a missing face (erosion) stays missing even at distortion 0.

### Making it doable (art)
- Distortion is mostly **effects in code** (I can build this): warping, wobble, too-wide smiles, wet shine, noise and texture overlays, colour shifts.
- **Hand-made art is needed only for Pip and the Five, at 3–4 levels each:** about 24 drawings in all, made the same way by drawing each level at a bigger pixel size (16px → 32px → 64px → 128px). More pixels = more realistic = more uncomfortable.
- Level 4 "real" images are the hardest art in the game. Options: a hired artist for just those few, or keep them very brief and partly hidden by effects.

---

## 4c. Routes: the story changes with how you play (the Undertale lesson)

Undertale's routes come from *fight vs spare*. Ours come from **how you treat the loop**: no morality menu, just your real habits.

### The Mercy mechanic: Return
- In the shop, next to faces and charms, there's sometimes a **Return** slot: spend coins to bring back one lost thing (a friend's voice, a note of the theme, a colour).
- Returning makes you **weaker** (you didn't buy power that round), so you're more likely to lose the run.
- **Choice:** your score, or Pip's wholeness. Like sparing in Undertale, kindness costs you power.
- Twist (later phases): each Return gets more expensive, and Pip begs you *not* to ("Buy something for YOU! Please!").

### The game takes what you lean on
- Erosion isn't random: it eats **what you use most.** Always keep sixes? The friend who loves sixes fades first. Re-roll constantly? The re-roll sound erodes.
- Every player loses something different, and players will compare ("wait, YOUR Bo is still there?").

### Routes (three, plus secrets)
| Route | How you get it | What happens |
|---|---|---|
| **Hungry** | Keep playing, chase scores, never Return | Fastest erosion. Pip ends up alone and blank, still cheering. The darkest ending. |
| **Kind** | Return often, play gently | Slower erosion and more of Pip's story revealed (who the friends were, Pip's wound). The hardest route, because you'll lose a lot of runs. |
| **Away** | Take real breaks (days between sessions), stop when Pip seems tired | Pip notices. A quiet route about knowing when to stop. Possibly the "true" ending. |
| *Secrets* | Odd behaviour: never re-rolling, losing on purpose, only playing at night… | Special lines, hidden Ledger entries, maybe a secret friend. |

- Routes are **detected, not chosen.** The game reads your habits and Pip reacts. Players won't know a route exists until they're on it.
- The routes blend. Most players will be a mix, and Pip's lines reflect the mix.

---

## 5. Look and sound
- **Art:** soft pastel, chunky shapes, readable at small sizes. Made by **humans**: free packs (Kenney.nl, itch.io) or your own drawings. No AI art.
- **Sound:** cozy, bouncy, satisfying dice clacks and score pops. Pip's leitmotif is central, so erosion has to be *heard*.
- **The horror look:** never "dark mode." The cute palette stays; it just loses things.

---

## 6. The path (what we build, in order)

| Step | What | Done when | Cost |
|---|---|---|---|
| **0. Pick the wound** | Decide Pip's secret (A, B or your own) | One paragraph we're both happy with | $0 |
| **1. Paper test** | Play the dice rules with real dice and paper | The rules feel fun in 20 minutes of play | $0 |
| **2. Core loop prototype** | Roll, score, shop, rising targets. Grey boxes, no art | You *want* "one more run" | $0 |
| **3. Pip + erosion v1** | Pip's lines, signatures, 5–10 erosions, saving across runs | A friend notices something's wrong and gets uneasy | $0 |
| **4. Content pass** | ~30 faces, ~25 charms, party rounds, the Ledger | Runs feel different each time | $0 |
| **5. Art + sound** | Free human-made packs or your art, Pip's theme | Screenshots look good enough to post | $0–$50 |
| **6. Free demo on itch.io** | Phases 1–3 only | Real strangers play it | $0 |
| **7. Listen** | Watch players and streams; fix what's boring | People ask "what happens next?" | $0 |
| **8. Steam page** | Pay the $100 fee *only* if step 7 went well; collect wishlists | A few hundred wishlists or more | $100 (recouped at $1k sales) |
| **9. Full release** | Phases 4–5 plus the ending | Shipped | — |

**Engine:** decided at step 2. Steps 0–1 don't need one.

---

## 7. Biggest risks (and our answers)
| Risk | Answer |
|---|---|
| Compared to CloverPit, Inscryption, DDLC or Balatro | Our horror is *complicity through loss*, not survival, captors or file tricks. Cute and warm, not grimy. |
| Repetition kills fear | Erosion never resets. Phases move forward only. |
| The dice game isn't fun enough | Step 1 and step 2 exist to prove it before anything else. |
| Too big for one person | Each step is small. Stop at any step and you still have something to show. |
| AI backlash | Code with AI help, disclosed honestly. Art, sound and story are human. |

---

## 8. Open questions (decide together)
- Pip's wound (A, B, or yours).
- What Pip looks like.
- What happens when the player stops: is there an ending, and does the game admit it?
- Can deleting your save undo anything? (Fairness vs horror.)
- The real title.
