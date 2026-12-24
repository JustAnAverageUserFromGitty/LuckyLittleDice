# How fingers move and hold things · Claude · 2026-12-22

Notes for every hand in the 3D rooms. **(study)** comes from published measurements, read as search summaries and not as full papers. **(own)** is our own choice. Sources at the end.

## Reaching

- The hand opens on the way, wider than the thing, widest at about 70% of the way. The quicker the reach, the wider. **(study)**
- It starts to close at a certain distance from the thing, not at a certain time. **(study)**
- Moving the arm and shaping the hand run side by side. Neither waits for the other. **(study)**

## Closing

- The middle joint starts, before the knuckle and the last joint. Opening starts at the other two. **(study)**
- The last joint follows the middle one at about 0.7 of its angle. Nobody bends it alone. **(study)**
- The thumb starts first and stops last. **(study)**
- A bone that touches stays where it is, and the bones beyond it go on round. That is why a grip fits any shape. **(own, from how a grip has to work)**

## No finger goes alone

- Move one finger and its neighbours come along. The first finger is the most independent, the ring finger the least. **(study)**
- Measured independence, 1 would be alone: first 0.81, middle 0.53, ring 0.48, little 0.61. **(study)**

## Holding

- Skin feels a slip coming, and the grip tightens about a tenth of a second later. **(study)**
- Nobody holds with even force for long. One finger eases and comes back, then another. **(own)**

## Every grip has two sides · 2026-12-23

What makes a hand look as if it means it: something is pressed between two sides, and one of them is always the thumb or the palm. **(study)** The other rules follow from that.

| Grip | Used for | Two sides | In `rooms/grips.gd` |
|---|---|---|---|
| Fist | Rail, rung, rope, handle, flashlight | Fingers and palm, the thumb over them | `wrap(radius)` |
| Fingertips | Lid, bulb, round knob, cuff of a mitten | Thumb and first two fingers, straight across | `pads(width)` |
| Key | Key, ticket, hem of a coat | Thumb and the side of the bent first finger | `side(width)` |
| Box | A box between two hands | Flat fingertips on the side, thumb on top | `edge(height)` |
| Pen | A pencil while writing | First finger on it, thumb beside it, middle finger under it | `pen` |
| Press | Button plate, bed, wall | The whole hand and what is behind it | `press` |

- **The wrist stays nearly straight.** Up to 35° back, 15° forward, 20° towards the little finger, 10° towards the thumb. Past that it looks broken before anyone can say why. **(study for the strongest posture, the exact limits are own)**
- **The forearm says where the hand comes from.** The shoulder belongs to the body, not to the camera: it stays where it is when he looks up or down. **(own)**
- **He turns with the forearm, not with the fingers.** At a knob the wrist sits out from the door, a little to the side and above, so the whole forearm can roll. **(own, found by trying every direction)**
- **What he holds has to move with the hand, and the hand with it.** A locked handle gives a little. A lid takes his fingers up with it. A door takes the knob, and he lets go once it swings. **(own)**
- **His right is where his right is.** In a room where he faces the other way, "right" is where x is smaller. This was wrong at the chest and in the crawl space: his arms were crossed.
- **Writing.** The edge of his hand lies on the paper and the back of the pencil in the hollow of his thumb. He takes it from above and turns it in his hand on the way up. **(own, solved finger by finger, then looked at)**
- **From above or from the side.** Something small on the ground is taken from above, thumb nearest to him. Held up, it is taken from the side. **(own)**

### How to build one

`{"hold":["pads",.05],"aim":middle,"x":from thumb to fingers,"y":towards his wrist}`. The rest is in the comment above `_two_sided` in `rooms/worker.gd`. Leave `y` out and the hand comes from where his forearm is. `round` or `either` lets him choose the side himself.

### How to look at one

| Tool | What it does |
|---|---|
| `tests/hand_gauge.gd`, word `gauge` in a play test | One line for each grip: wrist, forearm, elbow, gaps to the thing, crossed arms. With `frames`, pictures |
| `tests/grip_bench.gd` | Every grip on plain things, from three sides |
| `tools/hand_fit.py` | Finds the finger angles. Only needed for a new kind of grip |

The gauge cannot measure ropes, cords and moving things, so "holds nothing" is not always a fault. Look at the pictures.

## Where it is used

| Rule | In the game |
|---|---|
| Middle joint first, last joint at 0.7, neighbours come along, bone by bone contact | `rooms/long_hand.gd`, the hand in the archive |
| Walking on fingertips: each fingertip stays on its spot while the palm moves on | `rooms/held.gd`, the second hand |
| Fingers past the edge and hooked from behind, palm and thumb outside | `rooms/siege.gd`, the man at the door |
| Thumb and middle joint first, wrist late, grip shifts | `cinema/arm_motion.gd`, his own hands. Changed on 2026-12-22 |

Until 2026-12-22 his own hands closed the little finger first and every joint knuckle first. Now they follow the studies: [Claude-walking-and-hands](Claude-walking-and-hands.md).

## Sources

- https://pmc.ncbi.nlm.nih.gov/articles/PMC6757566
- https://pmc.ncbi.nlm.nih.gov/articles/PMC4524355
- https://www.ece.uvic.ca/~bctill/papers/mocap/Santello_2002.pdf
- https://www.ece.uvic.ca/~bctill/papers/mocap/Kamper_etal_2003.pdf
- https://pmc.ncbi.nlm.nih.gov/articles/PMC6339738
- https://pmc.ncbi.nlm.nih.gov/articles/PMC7500380
- https://pmc.ncbi.nlm.nih.gov/articles/PMC5167409
- https://pmc.ncbi.nlm.nih.gov/articles/PMC2648126
- https://www.nature.com/articles/s41598-023-38870-8
- https://pubmed.ncbi.nlm.nih.gov/1769391/
- https://pmc.ncbi.nlm.nih.gov/articles/PMC2077906
- https://jneuroengrehab.biomedcentral.com/articles/10.1186/s12984-019-0525-9/tables/2
- https://ieeexplore.ieee.org/document/7243327
- https://www.eng.yale.edu/grablab/pubs/Feix_THMS2016.pdf
- https://www.hse.gov.uk/msd/uld/art/posture.htm
- https://arxiv.org/html/2409.05871v1
