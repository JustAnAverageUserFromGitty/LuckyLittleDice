# M039: major horror sequences and real eyes

**Tested prototypes · Claude, 2026-12-19 · not approved, not scheduled, F9 only.**
Play them: F9 → M039 MAJOR SEQUENCES. The switch under the buttons plays the gentle version. Esc pauses and offers "Leave this". F9 stops a scene at once.

| Piece | Film | Length | Plays over | One line |
|---|---|---|---|---|
| **Real eyes** (priority) | [real-eyes](horror/real-eyes.mp4) | About 1 min | Normal play. Nothing stops | The drawn Pip's eyes slowly become real. Look straight at them and, one blink later, they never were |
| One More, Happier | [happier](horror/happier.mp4) | 60 to 80 s | Any quiet moment | Pip records cheering, and directs it in the Maker's words without noticing |
| Closer | [closer](horror/closer.mp4) | 60 s | Any quiet moment | Pip can't see you well, so Pip comes nearer, up to the glass |
| He Turns Around | [turns](horror/turns.mp4) | 81 s | Any quiet moment | Pip tells tape 031 with a better ending, and can't finish it |
| The Count | [count](horror/count.mp4) | 52 s | Right after scoring | The score keeps adding. After a while it isn't points |

## Real eyes: how the hybrid works

- The game's own Pip sprite is never touched. Only the eyes are laid over it, so bobbing, cheering, worrying and talking all carry on.
- The change starts inside one of Pip's normal blinks. At that moment **0 of 11,232 pixels** differ from the sprite.
- First an iris appears inside the black. Then the eye gains resolution. Last, the black draws back and leaves the white. It takes 26 seconds.
- Each eye moves on its own. When the dice roll, one eye follows them and the other stays on you. Some blinks have one lid arriving late.
- Expressions still follow the game: smiling eyes when Pip is happy, raised brows when Pip is worried.
- Keep the pointer on Pip for half a second and both eyes meet you, the music drops, Pip blinks, and it is over. If you never look, it ends by itself.
- It only runs on the Pip everyone knows. It refuses to start on a torn, sewn or late-story face.

The realistic face was rebuilt so it stops looking like a rubber ball: softer light, no plastic shine, a small nose, cheeks, lips with an uneven edge, lids with lashes. It has seven feelings (calm, happy, curious, worried, sad, shy, blank). Most are not frightening.

## The four sequences

### One More, Happier (candidate B, reworked)
**Why it belongs.** In voice memo 014 June is directed: "one more. happier... perfect. that's the one." Pip is made of those takes. Here one mouth plays both parts.
**The disturbing part is you.** From the third take Pip asks if it was good. "One more" makes the next take harder and the face more real. "That's enough" is kind, and Pip doesn't quite believe it. After 14 seconds without an answer, Pip carries on alone.
**Gives the director:** `takes`, `stopped`.

### Closer (candidate A, reworked)
**Why it belongs.** Pip was always simple because Pip was far away. The last line, "I thought you'd be smaller," is the only hint of who was expected.
**Not a scare.** It is slow, curious and almost polite. Breath on the glass stays for a while after the game returns. If the pointer moves, Pip says so. After 23:00 the line about being tired becomes "It's late where you are."
**Gives the director:** `moved`.

### He Turns Around (candidates C and E combined)
**Why it belongs.** The screen goes dark and becomes June's. You sit where she sat, and her father is behind you with his back turned. Tape 031 says he never turned. Pip makes him turn, walk over and kneel. Then Pip needs his words, and the only ones Pip has are "one more build."
**Canon is kept.** One blink later he has never moved, the chair is empty, the coat is gone and the door is open. The scene shows no accident and no face for June.

### The Count (candidates D and E)
**Why it belongs.** It counts from January 9, 2020 to the player's own date. Sun crosses the table, dust settles on the dice, and Pip keeps smiling. "Don't touch anything. She's only gone to get her mittens."
**No flicker.** Fast days become one steady light on purpose.
**Gives the director:** `days`.

## What I challenged

- **A fixed event every 20 to 30 minutes.** I advise against a clock. Predictable danger gives short fear, and unpredictable danger gives lasting unease. Four big scenes at that rate are also used up in about two hours. Better: Real eyes and existing small events fill the gaps, and big scenes wait for a story reason.
- **It conflicts with a rule already in the game.** `flashes.gd` allows one big moment per 45 minutes. The director and Astra should choose which rule wins. I changed nothing there.
- **D as "an interaction that breaks".** The game already has a sixth die, a seven, autoplay and a puppet hand. A fifth trick would repeat them. The Count breaks the score instead, which the player trusts most.
- **A as a realistic Pip that simply appears.** The game already has realistic stares. A slow approach gives the change a reason.
- **C and E as two scenes.** They needed the same room, so one stronger scene costs less.

## Research, and what it changed

Read as articles, abstracts and search summaries, not as full papers.

| Finding | Used in |
|---|---|
| Mismatched realism is eerie, mostly when it makes something familiar feel less familiar ([review](https://pmc.ncbi.nlm.nih.gov/articles/PMC4392592), [Chattopadhyay and MacDorman](https://scholarworks.indianapolis.iu.edu/items/787ef91d-e635-4a3e-960e-c8678f1e1e00)) | Real eyes in an otherwise unchanged Pip |
| Unpredictable threat gives lasting anxiety, predictable threat gives brief fear ([NPU test](https://pmc.ncbi.nlm.nih.gov/articles/PMC3446242)) | No clock. Real eyes can end two ways |
| DDLC aimed at discomfort rather than scary pictures ([Kotaku](https://kotaku.com/doki-doki-literature-clubs-horror-was-born-from-a-love-1819724999)) | One More, Happier |
| Frictional leaves gaps for the player and avoids repeating sections ([Game Developer](https://gamedeveloper.com/design/four-ways-to-design-for-horror-from-i-amnesia-i-dev-frictional-games)) | No scene explains itself |
| Silent Hill 2's composer aimed for loneliness and sadness, and valued silence ([MusicRadar](https://www.musicradar.com/artists/rather-than-simply-writing-scary-music-i-wanted-to-express-loneliness-sadness-anxiety-and-the-psychological-aspects-of-fear-we-speak-to-video-game-horror-soundtrack-godfather-akira-yamaoka-about-the-legacy-of-silent-hill)) | Music leaves before every scene. The Count is sad, not scary |
| P.T. changes an ordinary place a little each pass ([Press Start](https://press-start.gla.ac.uk/press-start/article/view/121)) | He Turns Around shows the same room twice |
| Build and release belong together ([Game Developer](https://www.gamedeveloper.com/design/the-balancing-act-of-tension-in-horror-game-design)) | Every scene ends with a cheerful line and the same board |

## For Astra: the interface

No timers, no saves. `main.events` plays one thing at a time, and `main.scene()` is true while it does, so ambient lines stay off.

```gdscript
if main.events.ready_for("closer"): main.events.play("closer")
main.events.finished.connect(func(id, outcome, data): ...)  # completed, left, cancelled
main.events.cancel()
main.events.info("closer")  # title, seconds, moment, weight, suggest (arc stage), knows

if main.events.live.ready_for(): main.events.live.start()   # {"arrive": 26, "stay": 45, "gentle": false}
main.events.live.left.connect(func(how): ...)               # noticed, unnoticed, cancelled
```

- `ready_for` is technical only. Whether it **should** play is yours: cooldowns, eligibility, seen flags, progression.
- `knows` names what the player should have found first. `suggest` is my suggestion, not a rule.
- "Left" means the player chose to leave. I suggest treating it as seen.
- The board, score, dice and bubble are put back. A completed scene ends with one Pip line.
- Starting a sequence stops the live eyes cleanly.

## Accessibility

- Turning flashes off in Settings picks the gentle versions automatically.
- Gentle: no extreme close-up, no skin, no tears, the father stays by his desk, and the live eyes get detail but never turn white. The Count is the same in both, since it never flickers.
- Text speed and sound volume follow Settings. Both choices in One More, Happier have keys 1 and 2.

## Test results

| Test, after the last code edit | Result |
|---|---|
| `events_play` for all four, the gentle set, "That's enough" and no answer | PASS. Pause stops everything, leaving is clean, the board returns exactly |
| `events_live` normal, gentle, never looked at | PASS |
| `events_menu`, `alpha_menu` | PASS |
| `smoke_test` | Finished without errors |
| `events_cost`, 1920 × 1080, this PC only | 6.25 ms on the plain table and in every scene, worst frame 6.7 ms. That is this screen's limit of 160 frames a second, so the spare room was not measured |
| Sound in the recordings | Peaks from −7.4 to −6.5 dB in the sequences. −3.9 dB in the Real eyes film, from the normal game |

## Known weaknesses

- Nobody has played or listened to these yet. Recordings used a simulated player.
- Pip's real face is drawn by code. Up close the skin is good, but the brows and lashes are simple.
- Pip's mouth follows the letters on screen. It will need work once real voice lines exist.
- The father's face is kept in shadow because it is still the weakest model.
- Real eyes are small. On a small laptop screen some players may never notice them.
- He Turns Around and One More, Happier lose most of their meaning on a second viewing.
- The room in He Turns Around is simple shapes at low resolution. It suits a dim reflection and nothing closer.

## Playtest questions

1. When did you first notice Pip's eyes? What did you do?
2. After they changed back, were you sure you had seen it?
3. In One More, Happier, why did you pick what you picked? How did it feel?
4. Who was speaking when Pip said "sure, kiddo. later"?
5. Who did you think you were in He Turns Around?
6. What was The Count counting?
7. Which scene would you describe to a friend? Which would you cut?
8. Did you like Pip less afterwards? (The answer we want is no.)

## Waiting for Max

Nothing here is canon until you say so:
1. All new lines, especially "I thought you'd be smaller" and "She's only gone to get her mittens".
2. The father turning around, as Pip's wish.
3. Showing June as a dark outline.
4. Counting days from January 9, 2020.
5. Pip speaking the Maker's and June's lines.
