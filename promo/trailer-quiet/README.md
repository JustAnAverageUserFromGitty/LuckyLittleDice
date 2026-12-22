# One more roll v4 · Claude · 21 December 2026

**Proposed, for the user's review.** [Lucky Little Dice - One more roll v4.mp4](<Lucky Little Dice - One more roll v4.mp4>), 129.65 seconds, 1080p60. Not published. The user asked for all of these:

- **Wave (0:00).** The game's paw art shows the back of the hand, with nails and the thumb outside. `palm.py` repaints it from the front and `capture.ps1 wave` films it. Only the trailer take is changed. The game's own wave still shows the back of the hand.
- **Shaft (1:07).** In `bathophobia.mp4` the man vanishes at 52.4 s and returns at 54 s. That gap is cut out, with a dip through darkness.
- **The great eye (1:16).** The added zoom, shake and boom are gone. It fades up and looks at you. The blink and patchy reveal before it are cut too.
- **New: Pip tears its face (1:34).** The current game's own tearing scene, filmed with `capture.ps1 tear`, with the game's generated scream (`scream.gd`) muffled. Hard cut at 1:39 to the torn face filling the screen, running with blood, and IT'S ALL YOUR FAULT one word at a time. Then "There! All clean!"

**Needs the user's yes.** "It's all your fault" is the user's line for the trailer. It is not in the game. Pip says it as text with low voice blips, because the user records the voices. The two lights in the empty eyes are Claude's addition.

**Checked.** 7,779 consecutive frames. Sample peak 0.98. Planned silences are empty. Rough flash check: at most three brightness reversals in any second. Not a certified photosensitivity test. The trailer now shows strong gore, which may limit where it can be posted. Nobody has listened to it or watched it straight through yet.

`party.py` now builds v4. Takes are in `takes/`, filmed with a throwaway profile, never the real saves.

---

# Earlier version: One more roll v3 · Claude · 21 December 2026

**Proposed, for the user's review.** [Lucky Little Dice - One more roll v3.mp4](<Lucky Little Dice - One more roll v3.mp4>), 120.9 seconds. Same cut and sound as v2 with new lettering for the name and PULL THE LINE. [Still of the title](title-still.png).

The user found the v2 title too long and its ends too thick, and sent the 2017 *IT* poster as the direction, slightly longer. The letters are drawn from scratch in `party.py` (`STROKES`): painted strokes that taper to points, red glow and spray. No font and nothing copied from the poster. Not published.

**Checked.** 7,254 consecutive frames, sound levels unchanged from v2, at most three brightness reversals in any second. Nobody has listened to it or watched it straight through yet.

---

# Earlier version: One more roll v2 · Claude · 21 December 2026

**Proposed, for the user's review.** [Lucky Little Dice - One more roll v2.mp4](<Lucky Little Dice - One more roll v2.mp4>), 120.9 seconds, 1080p60. Not published. Changes the user asked for after v1:

- The "There's glass." scene is out. "You moved." takes its place at 0:59.
- The mirror's reaching hand looked wrong, so the shot now stops before the hand appears and slams into his face (1:32). The hand itself is unchanged in the game. Montage shots with odd hands were swapped too.
- New ending. "All clean! Where were we?", PULL THE LINE twice (1:39), the Bathophobia dark rises and takes the whole screen (1:42), silence, then the name with Pip's laugh far away and echoing (1:49).
- The name uses the recipe of the game's phobia titles (`room.gd`, `_fear_title`): narrow worn Droid Serif, dark red, uneven, middle letters first. Here it is stretched very tall and thin and keeps growing. The cute title and "Biscuit's place is empty" ending are gone.

**Checked.** 7,254 consecutive frames. Sample peak 0.93. Planned silences are empty. Rough flash check: at most three brightness reversals in any second. Not a certified photosensitivity test. Nobody has listened to it or watched it straight through yet. The laugh is the game's own generated laugh, from Astra's `laugh.wav`.

The v1 video is kept, and the approvals listed under v1 are still open.

---

# Earlier version: One more roll v1 · Claude · 21 December 2026

**Proposed, for the user's review.** [Lucky Little Dice - One more roll.mp4](<Lucky Little Dice - One more roll.mp4>), 112.6 seconds, 1080p60. The user found the quiet cut below too bare next to Astra's, then asked for more emotion, one connected story and stronger twists. Not published. Astra's files are only read, never changed.

**The story.** You meet the friends and Biscuit likes you. You win together and everybody is here. Biscuit hears the door. Pip says stay, and he goes. Pip wants one more roll, and each time another friend is missing.

| Time | What happens |
|---|---|
| 0:00 | Pip waves. Bo, Tilly, Mags, Nib, then Biscuit for twice as long |
| 0:15 | Poke Pip, roll, charms, four sixes, five sixes |
| 0:32 | "Everybody is here!" The tune runs down and the lights go |
| 0:36 | Biscuit's goodbye. The table tune plays muffled through his door and stops when it shuts |
| 0:54 | Silence. "I counted." |
| 0:59 | "There's glass." "more teeth." "I'll just go and see." The eye opens |
| 1:23 | The tune returns over the horror. Friends vanish on the beat until the row is empty |
| 1:34 | "You finally looked." Total silence, then the reach |
| 1:39 | "All clean!" Title with everybody back. The tune stops and Biscuit's place is empty |
| 1:49 | "You moved." |

**Needs the user's yes.** The captions are new promotional text. "HE LIKES YOU." and friends vanishing one by one are trailer ideas, not story facts. Biscuit's goodbye, `closer` and `happier` are unapproved prototypes, and the goodbye gives away a story moment. Spoken lines, if any, should be recorded by the user.

**Sound.** No synthetic voices were added. Sources are the project's table tune, the films' own sound, the CC0 kit and the boots, plus a generated low boom on the three big hits.

**Checked.** `python promo/trailer-quiet/party.py` rebuilds it in about a minute and needs Astra's takes in `.wipe-check/core/trailer` (also in Astra's `Trailer sources.zip`). 6,758 consecutive frames decoded. Sample peak 0.90. Planned silences are empty. Rough flash check on average brightness: at most three reversals in any second, about one and a half flashes. Not a certified photosensitivity test. Nobody has listened to it or watched it straight through yet.

---

# Earlier version: quiet cut · Claude · 21 December 2026

**Proposed, for the user's review.** An 82.5-second alternative to `promo/trailer/`, asked for as "more creepy, better, less AI and more like a person". Not published. Nothing in Astra's trailer folder was changed.

This note is here because Astra has AI_HANDOFF, DEVELOPMENT_LOG and TODO claimed. Move it into the log once they are free.

## What is different

- **No synthetic narrator or friend voices.** APPROVED_FEATURES (2026-12-14) says the user records the voices and agents only process them. The Piper voices in `promo/trailer/` go against that.
- No banners, character cards, cello or closing laugh. The words on screen are the game's own dialogue, prompts and buttons, plus the title.
- Few, long shots that play as they do in the game, with the sound they were recorded with. The only added sound is a die tick under the title.

## Order

| Time | Shot | Source |
|---|---|---|
| 0:01 | Ordinary play | horror/real-eyes 0–9.4 |
| 0:10 | "Hehe, the dice are sleepy." Real eyes, one blink, gone | horror/real-eyes 33.9–38.3, cropped to hide a test score target |
| 0:15 | "I can't see you very well from here." "You're a sort of shape." | horror/closer 4.6–14.7 |
| 0:26 | "They're waving." "I'll just go and see." | films/bathophobia 40–57.6 |
| 0:43 | "There's glass." | horror/closer 19.4–26 |
| 0:50 | The eye | dive/out-of-reach-deep 103.4–109.4 |
| 0:56 | "Marco?" "Polo!" | Mannequin-walk 10.9–13.5 |
| 0:58 | "You moved." "You look tired." Cut as the lid closes | horror/closer 38.2–46 |
| 1:07 | "You finally looked." Three seconds of silence, then the reach | films/spectrophobia 181.6–186.9 |
| 1:12 | "There! All clean! Where were we?" | horror/closer 61–64.7 |
| 1:18 | Title in the game's font | |

## Needs a decision

- `closer` is an unapproved prototype. Using it here does not approve it. "I thought you'd be smaller" was left out on purpose: it is not approved and hints at the story.
- Any spoken line should be recorded by the user.
- The shout in the shaft is the game's own generated effect, still in this cut.

## Checked

`python promo/trailer-quiet/edit.py` from the project root rebuilds it in about a minute. The final file decodes to 2,475 evenly spaced 1080p30 frames. Stills were checked across the whole cut, most of them around the cuts, and sound levels were measured second by second. Nobody has listened to it or watched it straight through yet.
