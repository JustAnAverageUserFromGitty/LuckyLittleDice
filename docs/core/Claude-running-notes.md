# How people turn round and run

For `rooms/people.gd`. Asked for on 2026-12-22: the man in Scopophobia turned and ran in a way that did not look real.

## What was wrong

| | He did | People do |
|---|---|---|
| Turning right round | 0.6 s, body first, the head trailing by 50 degrees, both feet round in one step each | Head first, then chest, hips, feet. About three steps of 80 degrees, 1.5 to 2 s |
| Before running | Stood straight, then a running pose within 0.1 s | One foot back, down, weight forward |
| First steps | The run clip in slow motion | Short and quick, feet behind the hips |
| Arms | Never in front of the body, 25 to 40 degrees out to the sides, fists clenched | From the shoulder, against the legs, close to the body |
| Hips | 15 cm up and down, never turning | Less bounce, each hip goes forward with its leg |
| Lean | 34 degrees at any speed | Deep while speeding up, nearly upright at full speed |

## Numbers from studies

- Turning 180 degrees, fast, young adults ([Khobkhun and others 2021](https://mdpi.com/1424-8220/21/8/2827)): after the head the chest starts 30 ms later, the hips 50 ms, the first foot 170 ms, the second 370 ms. 2.95 steps of 79 degrees. The head turns at up to 270 degrees a second and is about 22 degrees ahead of the hips.
- First step of a sprint, world-class men ([Walker and others 2021](https://eprints.leedsbeckett.ac.uk/id/eprint/7810/)): trunk 39 to 43 degrees above the horizontal, foot on the ground for 0.175 s, thighs 102 degrees apart when it leaves, foot 0.87 m behind the body then. He is no sprinter, so he leans less.
- Arm swing balances the turning of the legs ([overview](https://en.wikipedia.org/wiki/Biomechanics_of_sprint_running)).

The arm angles, the hip turn, the bounce and the lean of the ordinary run are set by eye and by general knowledge. Three pages with numbers for them could not be opened.

## What he does now

- `face()`: the head goes ahead and the same way round as the body. The feet wait, then take three steps and a small one. 1.4 s for him.
- `ready_()` and `brace`: one foot goes back, hips down and forward, the arm on that side comes forward. Half a second.
- `_walk()`: he gains up to 7.6 m/s2 in the first steps and less and less after them. Never fewer than three steps a second. The length of the step follows the speed.
- `_run()`: lean from the acceleration, half the bounce, hips and shoulders against each other, the carrying foot goes back as fast as the ground does.
- `_arms()`: driven by the opposite leg.

It applies to everybody who jogs or sprints. Walking, jogging and hands: [Claude-walking-and-hands](Claude-walking-and-hands.md). To look at it: `run_look -- side shots x`, `-- front shots x`, `-- film`.

## Tests

2026-12-22, after the last change to turning and running, all passed: `scopo_play` (start, caught, gentle, heard, fool, stays, robe, odd), `trypano_play`, `people_turn`, `parse_all`. `run_look` was compared by eye, side and front. No human playtest.
