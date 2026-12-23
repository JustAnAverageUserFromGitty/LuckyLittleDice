# Shared footsteps and foley: where every recording comes from

Except the cat below, all of these are **CC0 1.0** (public domain dedication): commercial use is allowed and no credit is required. Each Freesound page was opened and its licence read on 2026-12-19. The rest of the game's sounds are listed in [fear-resources](fear-resources.md).

Original files: `tools/foley_src/`. `tools/foley.py` cuts them into the game's files: single hits found by loudness, trimmed, faded, levelled, mono, 16 bit. Nothing is synthesised.

| Recording | Author | Used for |
|---|---|---|
| [Metal Footsteps](https://freesound.org/people/SoftDistortionFX/sounds/398937/) | SoftDistortionFX | `steps/steel` |
| [Footsteps_Boots_Gritty_Ground_(Gravel)](https://freesound.org/people/Nox_Sound/sounds/530589/) | Nox_Sound | `steps/gravel` |
| [Footsteps](https://opengameart.org/content/footsteps-0) (already in the game) | GboxMikeFozzy | `steps/concrete`, with Kenney's |
| [Impact Sounds](https://kenney.nl/assets/impact-sounds) | Kenney | `steps/{concrete,wood,carpet,grass}`. Licence text beside the files |
| [Noisy Creaky Floor](https://freesound.org/people/ID_23/sounds/680639/) | ID_23 | `foley/creak`, under wood now and then |
| [Clothes movements (walking foley)](https://freesound.org/people/xkeril/sounds/788342/) | xkeril | `foley/cloth`, between steps and with large movements |
| [Clothes rustling when running](https://freesound.org/people/xkeril/sounds/611276/) | xkeril | `foley/rustle`, bedclothes and effort on the rope |
| [Rope under tension](https://freesound.org/people/gear_clinkz/sounds/547862/) | gear_clinkz | `foley/rope_strain` |
| [Creaky Playground Swing - Rope Friction 1](https://freesound.org/people/Valerie-Vivegnis/sounds/862995/) | Valerie-Vivegnis | `foley/rope_creak` |
| [Tap running](https://freesound.org/people/peridactyloptrix/sounds/202529/) | peridactyloptrix | `foley/tap` |
| [Bathroom sink, porcelain, running, washing hands](https://freesound.org/people/SpliceSound/sounds/338108/) | SpliceSound | `foley/wash` |
| [FOL_Bed_Creak_Wooden-Bed-Frame](https://freesound.org/people/roisin.gleeson/sounds/783802/) | roisin.gleeson | `foley/bed` |

The Freesound files are the site's preview encodings (OGG), which carry the page's licence. The full-quality originals need a Freesound login.

## The cat · a different licence

[Cat Meow 8 FX](https://pixabay.com/sound-effects/nature-cat-meow-8-fx-306184/) by SOUND_GARAGE, under the **Pixabay Content License**, not CC0. Only measurements of it are in the game. Do not publish the MP3 itself. Details: [Cat instrument](core/Cat-instrument.md#source-and-licence).

## How they are played

`game/scripts/rooms/steps.gd` is the only place that decides what a step sounds like. Every 3D room uses it through `room.gd`.

- A step is heard when the foot lands, not on a timer. If he stops with a foot in the air, it is put down quietly.
- The recordings are dealt like cards: none repeats until the others have been heard. Pitch moves by a few percent at most.
- Faster is louder and closer together, careful is quieter.
- Distance takes off the top end. A wall takes nearly all of it (`walls`, `behind_wall`).
- Steel, concrete, tile, wood, carpet, gravel and grass are ready. Tile uses the concrete recordings. Barefoot softens any of them.

## Not judged yet

Nobody has listened to these in the game. They need headphones and speakers before anyone calls them finished.

## The user's own recordings

Recorded and given by the user, 2026-12-22. All rights are theirs. List: [real recordings](core/Claude-real-recordings.md). Combinations of them: `tools/real_combos.py`.
