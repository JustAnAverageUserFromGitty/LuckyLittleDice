# Spectrophobia · the house

Status: **Prototype**, awaiting the user's judgement. F095. F9 > Phobias > Spectrophobia. The campaign's activation rules are unchanged.
The earlier encounter, "Next in the Mirror", is kept whole in `rooms/dressing_room_v1.gd`. Nothing opens it. Its notes and research: [version 1](Spectrophobia-v1.md).
Version 1 was frozen until playtesting. The user's rebuild brief of 2026-12-19 replaces that freeze.

## What happens

1. **Waking.** He lies in bed. His eyes open, shut, and open again, blurred at first. He folds the bedclothes back, sits up, turns on the bedside lamp and stands. An ordinary house at night. The title appears over his eyelids.
2. **The wash.** Light cord, tap, cupped hands, water on his face. The mirror is right about everything. He leans close. It is only him. He washes again, looks up, and the room is there without him. "What the hell?" The hand mirror on the cabinet doesn't show him either, and in the big mirror it hangs in the air with nobody holding it.
3. **The smooth face.** Somebody is back, in his jumper, with no features at all. He touches his own face and it copies him, finger for finger. "What is happening?"
4. **The house.** Each glass does one thing, once:

| Glass | What it does |
|---|---|
| Framed photographs | Nothing. They are honest |
| Cracked mirror, end of the hall | Each fragment has a slightly different expression |
| Television | He is half a second late |
| Living room window | Somebody stands behind him. Turn round: nobody, and it never comes back |
| Hand mirror, now on the coffee table | He looks past you |
| Standing mirror, bedroom | Stop walking, and he takes the rest of the step before he notices |

5. **One of them isn't me.** Five mirrors that weren't there appear in the bedroom, each while he looks elsewhere. One of them, a different one each time, keeps its own place, meets his eyes and sometimes looks at something behind him. It comes nearer and knows more as time passes. Touch an honest one and the hand in it meets his. After two wrong ones the others empty for a few seconds, and only it is left.
6. **"You finally looked."** Its first words, about three seconds to take them in. It lays its hand on the glass and the hand goes on. His own hands come up. Black before it arrives. The table is exactly as he left it.

There is no way to lose and nothing to be timed out of. Looking at it long enough has the same end as touching it.

**Reduced version:** the lamps dim slowly instead of cutting, and the reach is slower, shorter and quieter, and cuts earlier. Escape and P pause everything, including the climax.

## How it is made

- `tools/build_house.py` models the house. `tools/build_maker.py ... blank` makes the head without a face.
- `rooms/house.gd`: rooms, light, water, bedclothes, every glass, and his double in each. All honest.
- `rooms/f095.gd`: what happens, and what each glass does wrong (`act_in`).
- `rooms/looking_glass.gd` is now an honest mirror at any angle, or in a hand. Each has its own layer, so a double exists in one glass only. The test checks that the player's own camera can never draw one.
- `rooms/maker.gd` copies the player's real hands: same place, same finger curls.
- A mirror that can't be seen, or is behind a wall, isn't drawn.

## Checks

`tests/house_play.gd` plays it from bed to table. `odd` pauses in the middle of things, `wrong` touches honest mirrors first, `stare` never touches one, `gentle` is the reduced version, `later` starts at part 4. It compares the dice, score, hands, rolls and coins before and after.

## Not finished

- Nobody has judged the pictures, the hands or the sound. That needs people, with headphones and with speakers.
- The voices are text. The user records them.
- He has no visible wet hair or drops on his face after washing.
