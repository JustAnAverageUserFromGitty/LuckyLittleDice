# Pip's living face and body

Status 2026-12-20: every stage of Pip, from the drawn one to the healed one, is **Tested** and moves in normal play. The three last designs and everything that comes after them are **Prototypes for review**, F9 only. Nobody has played any of it yet.

## How it works

`scripts/pip_alive.gd` (`main.alive`) keeps one set of numbers for eyes, lids, brows, mouth, jaw, head and body, and gives them to whichever face Pip has:

| Pip | Drawn by |
|---|---|
| The drawn Pip | `pip_drawn.gdshader`, on the same 34 pixels and colours as before |
| Wounded forms 1 to 6, healed | `pip_alive.gdshader`, over the story's own portraits |
| Three designs for the last form | `pip_head.gdshader`, one solid 3D head at pixel size, F9 only |
| Tape 032 final form | `events/pip_face.gdshader`, F9 only, kept for comparison |
| Any other picture | `pip_still.gdshader`: only breathing and posture |

The body moves inside those shaders (`pip_pose.gdshaderinc`), so it adds to what `main`, `anim` and `pip_touch` already do with the node. `const DRAWN := true` turns the drawn Pip's muscles off again in one place.

## What Pip does now

- Each eye, lid and brow has its own value. Eyes arrive first, then brows, then mouth. The head follows the eyes late.
- The mouth and jaw follow the letters, and close in the silences.
- Breathing in quicker than out, faster when worried. Each of 18 feelings has its own posture, and the body swings a little past it before settling.
- Blinks: ordinary, double. From stage 4 also slow, stopped halfway, one eye late, and from stage 7 from below.
- From stage 4, once every 80 to 170 seconds at most, one line is said with half a face that disagrees.
- From stage 5, every one or two minutes, 3 to 6 seconds of nothing moving at all. Any click, roll or line ends it.
- Pip copies a missing friend's gesture three times and gets it wrong three ways: too slow, too eager, given up. It follows `collapse.imitation`.

## Three designs for the last form · Prototype

- **A · The Kept Smile.** Pip's pink as thin, matte skin with real sockets, cheeks and a jaw. Black eyes with three small lights. The eyes feel everything, the mouth almost only smiles.
- **B · The Hollow.** The Pip everybody knows, as a worn glazed shell. The eyes and mouth are openings. Something inside looks out, and the shell never blinks, but the thing inside does.
- **C · The Portrait.** Somebody painted Pip from memory: greys, dark sockets, pale ringed eyes, pink only in the cheeks. Its face changes only when it is repainted, five times a second.

No single reference picture with both the smile and the dark eyes was found among the user's earlier images. These use the two that were: the black eye with small lights and the painted face with pale eyes. Neither was copied.

## After the last form · Prototype

Eighteen small events, one at a time, 90 to 180 seconds apart, never in a calm run, a scene or a roll. No sound, no jumpscare. New in this sprint: a smile kept through three lines, one line as the innocent Pip, missing moments, reading its own words, watching the Menu button until you go near it, counting your goal, hands and rolls, looking where your hand will be, and finding the corners of the window. It only looks at the game's own window and controls none of it.

## Try it

F9 → PIP'S FACE. "After" buttons bring an event every 10 to 16 seconds. A preview is never saved and ends with the run.

Films: `films/pip-face.mp4`, `pip-three-designs.mp4`, `pip-beyond.mp4`. Pictures: `films/pip-three-designs.png`. Tests: `alive_test`, `alive_drawn` and `alive_last` (pictures), `alive_speed`.

## Speed

1080p on the user's AMD RX 9060 XT, measured alone in real time. Graphics time per frame: 0.11 ms without a moving face, 0.11 drawn, 0.11 stage 10, 0.61 design A, 0.45 B and C. A whole frame stays near 1.2 ms. No slower computer was measured.

## For the user to decide

1. Which design, A, B or C, or a mix. None is in the story: `FINAL := false`.
2. Whether it replaces the healed Pip or comes later.
3. Whether the drawn Pip is still the Pip you like, now that it moves.
