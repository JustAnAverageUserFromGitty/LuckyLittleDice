# F001 proposal · The dark comes back with you

**Status: The dark round and Steady are built and tested, but not yet approved by the user.** The keepsake slot, the light carrying across the transition and the skip option are not built.
Written by Claude on 2026-12-17 from GPT's Development Direction 001. Astra has not reviewed it yet.

## The idea in one line

In the workshop you learn that light is limited and that moving during the silence is dangerous. Then you go back to the dice, and the same two rules are waiting on the table.

## What exists now

- **3D:** the workshop works. You walk to the water with a lamp, drink, and return to the desk. Bracing the lamp steadies it but slows you down. When the crickets stop, you must stop too, or the Listener comes.
- **Dice:** nothing changes when you return.
- **Steady:** a separate prototype. You mark a die, reroll, and may put its old face back once.

### A problem with Steady as it is

The game already has a notebook move, **Rewind free**, that returns *every* unkept die to its previous face, once per round when that move is offered. Steady restores one die. On its own it would feel like a weaker copy, and it says nothing about darkness. This supports GPT's concern.

## Proposed gameplay loop

1. **Before.** Round 10 begins. The board shrinks into the monitor on Dad's desk, as it does now.
2. **3D.** Walk to the water and back with the lamp. Learn to stop in the silence.
3. **Return.** Sit down. The lamp's circle of light moves onto the monitor and stays on the dice table as the board fills the screen. The crickets keep playing.
4. **The dark round.** Round 10 is played by lamplight, using the rules below.
5. **After.** The lights come back and Steady is unlocked for good. Pip's existing question, "There's a door on the board. I didn't draw it.", moves to the end of the round so that it does not interrupt.

## Rules for the dark round

| Rule | On the table | Same idea in 3D |
|---|---|---|
| **Darkness** | After each roll, two of the dice you just rolled land in the dark. You can see whose dice they are, but not their numbers. | You cannot see what is in the room |
| **Lamp** | After each roll you may light one dark die for free. The other stays unknown. | The lamp only covers one place |
| **Keeping** | Dice you keep stay lit. You can also keep a dark die without knowing what it is. | Bracing the lamp |
| **Silence** | Once in the round, the crickets stop. Wait about three seconds and they return. Roll during the silence and three dice land in the dark instead of two. | Stop in the silence |
| **Scoring** | Every die is revealed as it is counted. | Reaching the light |

- The game never lies about a die. The number is decided when it lands, and only hidden.
- The score preview counts lit dice only, and says how many are still dark.
- Darkness never takes points, coins or friends away.
- The Round 10 goal should be lower to make up for the missing information. Simulation should decide how much.

## Proposed Steady

**Once per hand, if equipped: choose a die before you roll. It cannot land in the dark. If you do not like its new face, you may put the old one back.**

- In the dark round, it is the one thing you can be sure of.
- In normal rounds, it is a small safety net for one die.
- It differs from Rewind free because you must choose the die first, it affects only that die, and it returns every hand.
- It is unlocked permanently by finishing the workshop, even if the player then loses the round.
- Steady is already available during the first dark round, so the player learns it there.

### Avoiding 100 stacked abilities

Add **one keepsake slot**, separate from charms. Every fear may unlock a keepsake, but the player carries only one per run. This keeps balance and the screen manageable however many fears are added.

## What the player should feel

1. Relief at being back at the cute table.
2. Unease when the light comes back with them.
3. Recognition when the crickets stop: "I know what this means."
4. A choice between trusting a die they cannot see and giving up something safe.
5. Attachment to Steady, because it is the one certain thing.

## Story link

Pip must not explain any of this. A slip would fit the approved lore rule. For example: "You can put one thing back. Just one. He never g- ...Roll!"

## Comfort and access

- A "keep the lights on" option shows every die and gives the same story and the same unlock.
- The silence also has a visible sign, so it does not depend on hearing.
- No flashing. Dark dice use a clear outline, not only a darker colour.
- Skipping the 3D room gives equal progress.

## How it would be built

Build order, with one coder per file at a time:

| Step | Work | Files | Suggested coder |
|---|---|---|---|
| 1 | The room reports completed, skipped, cancelled or preview | `hall.gd`, small part of `meta.gd` | Astra |
| 2 | A small shared rule system that can hide dice and change a round | new `modifiers.gd`, with hooks in `main.gd` | Claude |
| 3 | Dark round, lamp and silence | new `dark_round.gd` | Claude |
| 4 | Steady and the keepsake slot | new `keepsakes.gd`, `main.gd`, `menus.gd` | Claude |
| 5 | Light and crickets carry across the return | `hall.gd`, `workshop_audio.gd` | Astra |
| 6 | Saving the unlock safely | `main.gd` save code | Claude |
| 7 | Balance simulation, tests and a play session by the user | `game/tests` | Both, then the user |

### Places that would reveal a hidden die

All of these must respect the darkness, or the round is broken:

- the die picture and its sticker label
- the score preview
- the sixth chair's reward preview
- the notebook move tooltips, which list every resulting face
- the rolling animation, which ends on the real face
- Pip's help after bad rolls, which reacts to low numbers

### Save limits to respect

- The game does not save a run in progress. Reopening it restarts the table. So the dark round belongs to the current run, and only the **unlock** is saved.
- The unlock must be saved when the room is completed, once, and never by an F9 preview.
- The save is written straight over the old file, with no backup. A safer write should be added with this work.

## Tests needed before calling F001 complete

- Enter, complete, skip and cancel the room, and preview it from F9.
- The dark round starts once, only after completion, and ends with the round.
- No hidden number can be seen anywhere before scoring.
- The preview for lit dice and the final score are both correct.
- Steady works once per hand, and works with notebook moves, sleepy friends, charms and Mags' double.
- Lose, quit, restart and change save file. The unlock stays, and nothing is given twice.
- Old saves still open.
- Frame rate, reduced flashing, captions and "keep the lights on".
- The user has played it and approved it.

## Decisions for the user

| # | Question | Recommendation |
|---|---|---|
| 1 | Should the dark come back to the dice table? | Yes |
| 2 | Two dark dice per roll, with one free look? | Yes, then adjust after testing |
| 3 | Should the silence happen at the table too? | Yes. It is the strongest link between the two worlds |
| 4 | Is the new Steady right? | Yes, instead of the prototype version |
| 5 | One keepsake carried per run? | Yes |
| 6 | Does the dark round happen once per save, or can it return later? | Once at first. Decide on repeats after playtesting |
