# Lucky Little Dice · Master plan

The short version of what the game is and where it is going. Details live in the linked files. What the user has approved is tracked in [APPROVED_FEATURES.md](APPROVED_FEATURES.md), and where this page disagrees with it, that file wins.

**Contains full story spoilers.**

## Vision

A cute, endless dice roguelike that slowly becomes psychological horror. It begins as pastel pixel art with a cheerful host called Pip, and the player gradually suspects that their enjoyment is causing harm and that they cannot stop.

- **Core fear:** "My enjoyment is causing harm and I can't stop."
- **Core rule:** every ending, and the play itself, should leave the player scared of leaving, or paranoid.
- **Tone:** earned dread. No cheap or expected scares.
- **Release:** itch.io demo first, then consider Steam depending on reception. Desktop, not browser.
- **Engine:** Godot 4.8, Forward+ renderer on desktop.

## The game today

Roll five dice, keep some, score combinations, beat a rising target, visit the shop, repeat. The dice are five friends with their own powers. Horror systems sit on top: friends fade, Pip changes, questions appear, and the game reaches slightly outside its own window. There are eight endings. At Round 10 the player can be pulled into the father's workshop in first-person 3D.

## Established lore

Sources: [story.md](story.md), [lore-walkthrough.md](lore-walkthrough.md), and the in-game text in `june.gd`, `tapes.gd` and `lore.gd`.

- **June**, 8, drew Pip ("the friend who never leaves") and the five friends. She played 4,812 runs. Those runs are hers, not the player's.
- **The Maker**, her father, turned her drawings and voice memos into the game. His purpose moved through three stages:
  1. friends for June,
  2. optimising attachment so players would not stop,
  3. revenge on D.H.
- **January 9, 2020:** June went out alone at night while her father had his headphones on, doing "one more build". A drunk driver, **D.H.**, killed her on Route 9. It was never illness, and it is never shown graphically.
- **After:** the Maker rebuilt the game as a trap for D.H., who found it in 2021. The current player is simply the next person to download it.
- **The Five:** Bo (Grandpa), Tilly (best friend who moved away), Mags (Mom, who left), Biscuit (the dog), Nib (June's own courage, always last to fade).
- **Pip** is made from June's drawings and voice but is not June. Whether Pip understands anything stays ambiguous.

### How lore may be revealed

Pip never explains the father, June or the house to the player. It leaks when Pip slips, cuts off and covers with something cheerful. Found items such as tapes, the diary, the console and the memories can be direct.

### Unresolved

- **Why June left the house.** The game currently gives two reasons. See question 1 in [AI_HANDOFF.md](AI_HANDOFF.md#9-questions).

## Emotional arc

Eleven stages: cute → love them → bug? → again? → not a bug → what's going on → my fault? → uncomfortable → can't stop → scared → (after closing) did that happen?

Intensity and the speed of change rise over time. How often scares happen within a stage does not.

## Direction: 100 fear experiences

The target is 100 distinct fears. The 3D world shows them as corrupted reconstructions of the father's experiences. Each fear has

1. a unique 3D interactive experience, and
2. a matching change to the 2D dice game.

**Where it stands:** one 3D experience is built (F001). Its dice change exists only in a separate prototype. The other 99 are design proposals. Status is in [PHOBIA_DATABASE.md](PHOBIA_DATABASE.md), and the full designs are in [phobia-design-bible.md](phobia-design-bible.md).

**What GPT, Astra and Claude recommend:** finish five very different fears before building the rest. The user has not decided this yet. GPT's proposed build order, which is not the story order:

| Order | Fear | What it proves |
|---|---|---|
| 1 | F001 Nyctophobia | The complete loop between 3D and dice |
| 2 | F015 Kenophobia | Horror from empty space, without monsters |
| 3 | F031 Automatonophobia | Artificial characters that imitate life |
| 4 | F051 Apeirophobia | Impossible spaces and progress you cannot trust |
| 5 | F021 Submechanophobia | Water, machinery, scale and underwater sound |

**Current focus:** F001 as a complete example of the final game. See [F001-proposal.md](F001-proposal.md).

**Story order of the built fears (the user's decision, 23 December 2026: all of them, in story order).** Which one stands where is Claude's proposal: the hall, shadows, being looked at, the boat, Marco Polo, sounds, dolls, mirrors, needles, spiders, tight spaces, the stairs, the depth, the theatre, then January 9 and the goodbye. [Times](core/Claude-story-and-new-fears.md).

### Proposed chapter structure (not approved)

1. One More Build
2. A Better Father
3. The Reservoir
4. Something Underneath
5. Almost There
6. Route 9
7. The Last Entry
8. Undecided

### What every fear needs before it counts as finished

1. Its 3D environment is playable.
2. Its own interactive mechanic works.
3. Its matching 2D mechanic works.
4. Both worlds transition correctly.
5. Its connection to the story is established.
6. Progress saves and loads correctly.
7. Its tests pass, including gentler options, captions, skipping and performance.
8. The user has reviewed the experience.

## Other documents

| File | Use |
|---|---|
| [code-map.md](code-map.md) | Where each system lives |
| [blueprint.md](blueprint.md) | Original design. Some of it is superseded |
| [scare-direction.md](scare-direction.md) | Scare and sound direction for each fear |
| [fear-review.md](fear-review.md) | Integration plan for 3D rewards |
| [pip-onboarding.md](pip-onboarding.md) | Questionnaire prototype |
| [night-assets.md](night-assets.md), [fear-resources.md](fear-resources.md) | Asset sources and licences |
| [horror-notes.md](horror-notes.md) | Long research notes. Search it, do not read it whole |
