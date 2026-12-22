# Notes: "What psychological horror methods make players feel scared or agitated?" (r/gamedesign)

Each idea from the thread, checked against what Lucky Little Dice already does. "New" means a way to build it in our game. Specific games named in the thread (DDLC, Buddy Simulator, PT, SCP, Eternal Darkness) are notes on *techniques* only. We don't copy their content.

## 1. Make them feel safe, then abuse that safety (most-agreed point)
**Have:** the whole design: cute dice with friends, which turns. There's also the false normal after a break.
**New:** a "reward" that turns into the scare. After a really good hand (a five-of-a-kind), the celebration starts as usual, then holds one beat too long and goes silent. Good moments stop being safe.

## 2. Build around one core fear per stretch (change, meaninglessness, betrayal, isolation, not good enough, corruption)
**Have:** the 10 spiral fears and the story phases. They're spread out, though, not one per stretch.
**New:** give each story phase one core fear, and make every system in that phase lean on it:
- Change: Pip's face.
- Isolation: friends leaving.
- Betrayal: the sewing, and the signature.
- Not good enough: the loss spiral.
- Meaninglessness: "the game never ends".
- Corruption: Pip becoming real.

This is mostly about which lines and events play when, so it's cheap to do.

## 3. Doubt your own senses and body
**Have:** missing-finger cursor, wrong frames, the Follower at the edge of the screen.
**New, strong fit:** **input doubt.** Very rarely (late game) you click die 2 and die 3 gets kept. Or a die you kept is un-kept on the next roll. Pip says "You clicked that one. I saw you." It isn't a bug; the game insists you did it. It must be rare, readable, and never cost you a run.

## 4. Force them to do something they don't want to, with few alternatives
**Have:** holding the friend still while Pip sews; the signature.
**New:** **you choose who gets it.** Pip holds up the torn piece and the game won't continue until *you* click a friend. Refusing (waiting) picks the one you've kept most. Either way your choice is remembered and brought up later.

## 5. Dread: knowing something is coming
**Have:** knocking, footsteps, the Glow running out.
**New:** **a warning sound that counts down.** A faint scratching starts and gets one step louder each roll. The player learns that after a set number of rolls *something* happens, and has to keep rolling anyway. Sometimes it stops and nothing happens (worse).

## 6. Small things out of place (visual storytelling)
**Have:** props that move, the door, Biscuit chewing pips, the group photo's extra face, the grime and colour shift.
**New:** **between sessions:** when you come back, the cup is empty, the pencil is snapped, the photo has one fewer friend in it. Change only while the game is closed, and never mention it.

## 7. Sound: silence, then abrupt shifts; slowly rising tension
**Have:** silence scares, the soul-stare (all sound off), music distortion.
**New:**
- The ambient room tone from the quality review: silence feels empty without it.
- A very slow rise in the music's pitch or tempo across a long run, so the player feels tense without knowing why.

## 8. Make them listen closely, so they hear what they don't want to
**New, strong fit:** **counting knocks.** Pip says "Knock as many times as you heard." There were 4 knocks, so you roll and keep a 4. Getting it right means you have to listen hard, and while you listen you hear the breathing under it. Wrong answers get "...That's not how many I heard."

## 9. Never let them reach the cap
**Have:** Glow drains over time.
**New:** late game, Glow only refills to 90%, then 80%. Lives refill to 3 of 4, and a hand scores one point short of a round number. Small, constant, never explained.

## 10. Take away what they rely on
**Have:** friends leave; a die loses a pip.
**New:**
- The Combos help page starts to lie: one combo's points are wrong, and it's the one you use most.
- Once, the ROLL button is gone and Pip says "I'll hold onto this for a bit." You have to SCORE with what you have.

## 11. Change the objective in the middle
**New:** mid-round, the round goal jumps just after you pass it, or the scoring rule flips for one hand ("sixes don't count now. They're hers."). Use it once or twice, as a phase-change moment.

## 12. Powerlessness built into a mechanic (forced blinking)
**New, strongest idea for us:** **blinks.** Late game, the screen blinks shut for a split second every 15–25 s. Each time, something has moved: a die face, a friend's eyes, Pip a bit closer to the board. You can blink early (hold B or right-click) to choose *when*, but you can never stop it. The player ends up watching for change between blinks.

## 13. Fake save deletion (sanity effects)
**Have:** the "Erased" ending.
**New, careful:** at the lowest point, a fake "Deleting save data… 97%" bar that stops, then "Hehe. I wouldn't. ...Would you?" It must clearly be in-game and touch no real file, ever (the same rule as the rest of the game). Show it once per save at most, and it's covered by the content warning.

## 14. Outcomes out of your control
**Have:** Pip's autoplay.
**New:** a hand where Pip "helps" and keeps the worst dice for you, cheerfully. You have to watch it happen.

## Not doing
- "Bad UI and lots of bugs": a joke. Unpleasantness that's real and not designed makes people quit, not feel scared.
- Talking to a psychologist: sensible advice, but outside what we can do. Playtesting with a few people does the same job more cheaply.

## Suggested order (impact for the effort)
1. **Blinks** (12): a new mechanic, strong, fits the board perfectly.
2. **Counting knocks** (8): reuses the knock sound we already have.
3. **Input doubt** (3): small code, big unease.
4. **You choose who gets it** (4): extends the sewing scene.
5. **Never the cap** (9) and **the lying help page** (10): tiny changes, constant effect.
6. **Dread countdown** (5), **between-session changes** (6), **safe-then-not jackpot** (1).
7. **Fake deletion** (13): last, used once, with care.
