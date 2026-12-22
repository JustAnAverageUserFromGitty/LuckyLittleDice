# How a body camera behaves · notes from the user's footage

**Status:** measured 22 December 2026 (Claude). Source: the bodycam video the user sent (13:48 long, 1080p, 60 frames a second), measured frame by frame by comparing neighbouring frames. It shows a game that imitates a body camera, so these are its values, not those of a certified police camera. Numbers in "% of the picture" mean its width. Lines marked *(known)* are general knowledge about cameras or bodies, not measured here; *(seen)* was judged by eye.

## 1. Blur: far less than one thinks

| What | In the footage | In our rooms before | Now |
|---|---|---|---|
| How long the shutter is open | between .001 and .008 s, depending on the light | .056 s | .008 s |
| Longest smear in a fast turn | about 1 to 2 % | 10.5 % | 1.2 % |

- Detail left in the picture while turning: 93 % standing, 92 % at a slow look, 79 % at a normal turn, 62 % in the fastest one. Even then trees and door frames can be read.
- **What smears is what is near and fast:** his own hand crossing the picture is a grey streak while the forest behind it is sharp. Blurring everything alike looks like a fault, not like speed.
- *(known)* Dark rooms smear more than daylight, because the shutter stays open longer.

## 2. Turning

- A turn is a hump, never a constant speed. A small one (9 to 20 %) peaks at 65 % a second and takes .47 s; a middle one (20 to 45 %) peaks at 85 % a second and takes .64 s.
- It takes a little longer to slow down (.23 to .37 s) than to get going (.18 to .33 s).
- Swinging back after the stop is small: under 3 % of the turn in the middle case.
- No turn is level. The up-and-down part is about a quarter of the sideways part: people turn along an arc.
- People rarely turn far at once. Of 90 turns only one was longer than 45 %. A long look is several short ones with rests.
- The view hardly moves for about 60 % of the time (under 15 % a second), and moves fast (over 50) for only 7 %.

## 3. Walking

- The strongest rhythm is a slow one, .8 to 1.4 beats a second: the body going over one foot and then the other. The bounce of each step is smaller and lies on top.
- **Roll is the largest part.** Walking, the horizon tips 3 to 10 degrees from side to side in all; in the trench 16.
- **No two steps weigh the same.** Neighbouring beats differ by a factor of two to four (.42, .81, 1.53, 1.83). Even steps give a machine away at once.
- A foot landing is a jolt: the hardest are 8 to 40 times the typical movement, and gone within a fifth of a second.
- *(known)* Coming to a stop, the chest goes on over the feet, tips forward and comes back once.

## 4. Standing still

- It is never still: 3 to 7 % of drift with breath and weight, slow, with small jolts when he shifts.
- Handling something (loading, reaching) shakes the whole picture more than walking slowly does, because the camera hangs on the same chest as the arms.

## 5. Light and colour

- From dark to bright the picture is far too bright first, then settles in .5 to 2.5 s. From bright to dark it stays black just as long.
- It hunts: a small overshoot, then the final value.
- *(known)* The white balance lags behind as well, so a new room has the wrong tint for a moment.
- *(seen)* Highlights in windows burn out completely; shadows keep a little noise.

## 6. Lens

- *(seen)* Very wide. Straight lines bend near the edge, and what is near the edge is stretched.
- *(seen)* Sharpest in the middle; the edges are soft, with thin red and blue fringes.
- The footage has round black corners. **We do not:** the user found black at the edge of the picture wrong (22 December). Ours is a soft darkening that never moves.
- *(known)* Wide lenses keep nearly everything in focus. Only what is within a hand's width of the lens goes soft.

## 7. Hands

- *(seen)* They enter from the lower corners, large, dark and cut off by the edge.
- *(seen)* They are hardly ever still. The free hand opens before it arrives and closes finger by finger.
- *(known)* The wrist arrives late, and the fingers after the wrist.

## Used in the game

`seen.gd` shutter, longest smear, exposure after a turn · `chest.gd` uneven steps, tipping when he sets off and stops · `hall_camera.gdshader` no lean, no black corners · `arm_motion.gd` wrist and fingers that follow late, grip that shifts · `worker.gd` arms that swing when he runs.

**Not built:** exposure that reacts to the real brightness of a room (doorways), and blur on near things only. Both cost speed in every room and would change how approved rooms look, so they need a decision first.
