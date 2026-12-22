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
