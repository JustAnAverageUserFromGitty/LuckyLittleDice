# How people walk, jog and use their hands

Asked for on 2026-12-22: give the new run to everybody else, and study how hands grab, twist, shake, crunch and smash, and how people normally walk and run. The sprint and the turn are in [Claude-running-notes](Claude-running-notes.md).

## Who has it

Everybody built on `rooms/people.gd`: the man, the walkers, the jogger, the boys and the neighbours in Scopophobia, the nurse and patients in Trypanophobia, the man in F051. The player's own hands in every 3D room are `worker.gd` and `loose.gd`.

Not changed: the player's own legs when looking down, the clown, June's film, 2D Pip. They are not on this rig.

## Walking

| | Before | Studies | Now |
|---|---|---|---|
| Foot in the air | Ankle lifted 25 cm | Toes clear the floor by a little | Low |
| Hips | Turned 1 degree | About 5 degrees forward and back, 5 cm up and down | Turn, dip and sway |
| Arms | The clip's, held out in front | Shoulder swings 25 to 30 degrees, elbow 14 to 17, with the opposite leg | Same |
| Speed | One stride length for every speed | Steps get longer and quicker together | Both follow the speed |
| Hands | Flat | Half open, hanging | Half open, wrist straight |

Jogging: the jogger floated at 2.3 steps a second. Now about 2.6 to 2.9, with lower feet and smaller arms. Anybody who starts to run from standing sets a foot back first. Footsteps are heard when a foot comes down.

Stairs: the man who goes down ahead of the player in F051 puts each foot on a step of its own (`ground` in `people.gd`). His back foot used to go through the step behind him.

## Hands

All timing is in one file, `rooms/hand_acts.gd`, so his hands and other people's move alike.

- **Grab.** The hand is widest at about two thirds of the way. The thumb shuts first, and in each finger the middle joint leads. Once a thing is off the floor he takes it properly once.
- **Twist.** The forearm is wound the other way first, the knob sticks, gives, goes a little too far and comes back. The door moves only after that. At a locked door he tries it several times.
- **Shake.** Trunk first, hands after it, head last. A little over three times a second, never two alike.
- **Crush.** Nothing gives, then it buckles all at once, holds, and buckles again. The fingers are felt out on the crushed shape, so they follow it in.
- **Smash.** Drawn back, trunk first, wrist last. The fists at the shed door do the same.

## Hands that never touched anything

Checking the twist by eye showed an older fault. `knob_sheet.gd` now measures every reach: how far the palm ends from the thing, and how many fingers are on it.

| What | Was | Now |
|---|---|---|
| Door knobs, Scopophobia and Trypanophobia | Hand turned in the air below the knob | Cupped from the front, about 6 cm from palm to middle |
| Light switch, F071 | Hand hung under it | Thumb and first finger take the bar and turn it |
| Drawer with needles | Pulled 10 cm below its handle | Fingers over the bar and up behind it |
| Exit door lever | Closed beside it | Closed on it |
| Television, winch button in F014 | Knuckles, 5 cm short | Tip of the first finger on the button |

For a new thing use `_cup` for a knob, `POKE` for a button, `pinch` for something small. All in `worker.gd`.

## New control, Proposed

Holding E with something in the hand does something with it. A short press still lets go. The prompt says so.

| Thing | Held E |
|---|---|
| Can, paper | Crushed, stays crushed |
| Carton | Shaken, something slides about in it |
| Bucket, block, book, tile, ball | Swung up and smashed down |

## Set by eye

No study was found on how people time a deliberate shake or how a hand crushes a can. The time between the two buckles, the shake's order and the small tremble are judgement.

## Sources

- Walking: https://ouhsc.edu/bserdac/dthompso/web/gait/KNMATICS/gait.htm, https://mdpi.com/2076-3417/15/12/6593, https://en.wikipedia.org/wiki/Arm_swing_in_human_locomotion
- Reaching: https://jneuroengrehab.biomedcentral.com/articles/10.1186/s12984-019-0525-9/tables/2, https://pmc.ncbi.nlm.nih.gov/articles/PMC2077906
- Closing and wrist: https://pmc.ncbi.nlm.nih.gov/articles/PMC10296280, https://sites.pitt.edu/~msrc/publications/2002/li_69.html
- Turning: https://www.thieme-connect.de/products/ejournals/abstract/10.1055/s-0035-1545648, https://researchspace.auckland.ac.nz/handle/2292/41669
- Striking: https://zendy.io/title/10.1002/ajpa.21302, https://vivo.weill.cornell.edu/display/pubid20610055
- Shaking (elbow 3 to 4 times a second): https://pmc.ncbi.nlm.nih.gov/articles/PMC3424765

## Tests

2026-12-22, after the last change, all passed:

- People: `scopo_play` (start, caught, gentle, heard, fool, stays, robe, odd), `trypano_play`, `people_turn`, `scopo_people`, `stairs_look`, `parse_all`
- Hands: `hand_acts_test` F002 (new: crush, shake, smash, and a short E still lets go), `hand_life_test`, `knob_look`, `hall_loose` F002, F014, F051, F065
- Rooms that share the hands: `hall_fears_play` F002, F065. `hall_safe_play` F071, F094. `house_play`. `shaft_play`, also with grips. `shaft_ways`. `steps_test` F051

`hand_life_test` was changed: it demanded the little finger first and the knuckle first. It now demands the first finger before the little one and the middle joint before the knuckle, with the same limit of 0.08 s.

To measure the hands add `knobs every` to a room's play test. Looked at in picture strips: walk, jog and sprint from the side and the front, stairs, can, paper, carton, block, the shed door, knobs, switch, drawer, lever, buttons. No human playtest, no headphones.
