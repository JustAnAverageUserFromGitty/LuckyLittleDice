# The boat: June, her mitten, and what happens after the jump · Claude, 23 December 2026

**Status:** tested prototype on branch `feature/phobias-round-2`. Asked for by the user on 23 December: "fix boat human actions how june looks and the mitten she has a mitten and after the father goes in the ocean what happens and make the entire thing more realistic". No person has played it yet.


> **24 December 2026, after the user saw her ("this human ain;t it").** New heads for everybody: `blank(…, form)` in `tools/build_people.py` lets the bones of a real face show through the skin (brow, sockets, nose, cheeks, lips, chin), with no eyes and no mouth. A child is softer (`soft`, `deep`). June: pulled-back hair (`ponytail01`) with the braid of `braid01` laid over her shoulder on top of the jumper, wet strands at the temples (`wisps`), wet hair that shines along the strands (`hair_wet`), deeper face shadows because the tape loses them (`bone`), slimmer build, a jumper that hangs. Hair of all long styles frays at the edge that frames the face. The catcher's mouth cuts a smaller hole now, because the face around it has a shape. Checked: `m032_checks`, `m032_clip`, `ending_sheet`, `maw_look`, and pictures of all fourteen people.

## What is different

| Before | Now |
|---|---|
| June was a doll with a fixed pose | A child of about eight, built like everybody else in the game: brown hair in a braid, a knitted yellow jumper, checked pyjama trousers tucked into red rubber boots. She has no face, like all people in the game |
| The mitten was a smooth pink shape | Knitted: stitches, a ribbed cuff, a white stripe and a heart. She wears one. The lost one on the sea floor is its pair |
| She stood and spoke | She shakes him awake, shivers, holds up the mitten and the bare hand, points at the water, wipes her nose on her sleeve, strokes the mitten, runs ahead of him in her boots, carries his mask to him, stands still for the hand on her head, leans over the stern |
| He jumped, and the dive began | He goes in with one hand on his mask. White water, then the hull and the deck lamp from below. He comes up gasping, breathing fast from the cold, slaps the water, sees her at the stern in the rain. Four short lines. Then down the rope hand under hand, until the dive begins in the same water |
| The ending played in a small old cabin | The ending is on the same boat at 08:47: she cries on his bunk, runs to him, he kneels, and he lays the mitten in her hand |
| Plain brown planks | Grain, seams, wet deck, peeling paint |

The spoken lines of the boat and of the ending are unchanged. **Four new lines after the jump are Proposed:** June "Dad?!", June "Is it cold?", Dad "...No.", Dad "Inside, June. Now."

The dark shape at his bed when he wakes is June herself now. The separate shadow figure is gone.

## Everybody who runs

June's boots showed it first: a runner's standing foot slid back with every step, up to 80 mm a picture for a man at full speed. The game measured how fast a run carries somebody from moments when both feet are in the air. Now only the foot that stands counts (`people.gd pace()`). It slides less than 7 mm. This changes every running person in every fear, and in the demo.

## No more waiting

| | Before | Now |
|---|---|---|
| Going in, in the story | 3.8 s of "Loading…", 2.3 s of it frozen | 0.2 s. The boat is made while he plays the round before (`core/campaign.gd make_next`) |
| Longest stop at the table while it is made | was not made ahead | 0.12 s |
| Going in from F9 | the same 3.8 s | about 4 s, in small steps |
| Splash, dive, ending | not measured | no picture over 0.1 s |

One PC (RX 9060 XT), while another game was running. The old small cabin is only built when `story/m032_intro` is off.

## Files

`cinema/june.gd` (everything she does), `overboard.gd` (after the splash), `morning.gd` (the ending), `boat_take.gd`, `out_of_reach_intro.gd`, `wood.gd`, shaders `hull`, `fizz`, `froth`, `boat_wood`, `rooms/knit.gdshader`. Models: `tools/build_people.py` (june, dad, mitten), `tools/boat_wood.py`. **Run `boat_wood.py` only on the original boat models**, it adds its data every time.

## Tests, 23 December, after the last change

`m032_checks` (skin, feet at 0, 1.15 and 2.7 m/s), `m032_clip` (nothing goes through anything, 0 places), `dive_test`, `ending_sheet`, `m032_sheet`, `run_feet` (new), `boat_wait` (new, times), `story_rooms` F002 M008, `campaign_state`, `fear_test` 931 checks, `scopo_play`, `objectives M008`, `skin_check` with June and Dad, `all_scripts`: PASS.

`story_rooms story M008` on its own, as the very first fear of a new file, fails: Pip's face is still busy then. The story never does that.

## Open

- Nobody has listened to the sounds after the jump. They are all from the project (his real breath, the kit's water).
- Hair and jumper do not get visibly wetter in the rain.
- Idea, not built, a story decision: when he looks up at the stern for the last time, somebody stands beside June. Nobody mentions it.

## Research

[Cold shock](https://www.wikipedia.org/wiki/Cold_shock), [1-10-1 principle](https://csbc.ca/1-10-1-principle/), [The 1-10-1 had it right](https://www.siriusmedx.com/en_CA/blog/instructor-s-blog-5/the-1-10-1-had-it-right-52), [PADI on the giant stride](https://blog.padi.com/one-small-step-choosing-correct-entry-method/), [Scuba Diving on the giant stride](https://www.scubadiving.com/how-make-perfect-scuba-diving-giant-stride), [children's mittens on Ravelry](https://ravelry.com/patterns/library/childrens-mittens-5), [Mayo Clinic on hypothermia](https://www.mayoclinic.org/print/hypothermia/DS00333/DSECTION=all&).
