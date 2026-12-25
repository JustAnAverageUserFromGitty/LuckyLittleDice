# Shared footsteps and foley: where every recording comes from

Except the cat below, all of these are **CC0 1.0** (public domain dedication): commercial use is allowed and no credit is required. Each Freesound page was opened and its licence read on 2026-12-19. The rest of the game's sounds are listed in [fear-resources](fear-resources.md).

Original files: `tools/foley_src/`. `tools/foley.py` cuts them into the game's files: single hits found by loudness, trimmed, faded, levelled, mono, 16 bit. Nothing is synthesised.

| Recording | Author | Used for |
|---|---|---|
| [Metal Footsteps](https://freesound.org/people/SoftDistortionFX/sounds/398937/) | SoftDistortionFX | `steps/steel` |
| [Footsteps_Boots_Gritty_Ground_(Gravel)](https://freesound.org/people/Nox_Sound/sounds/530589/) | Nox_Sound | `steps/gravel` |
| [Footsteps](https://opengameart.org/content/footsteps-0) (already in the game) | GboxMikeFozzy | `steps/concrete`, with Kenney's |
| [Impact Sounds](https://kenney.nl/assets/impact-sounds) | Kenney | `steps/{concrete,wood,carpet,grass,snow}`. Licence text beside the files |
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

## Found by the user, 2026-12-22

Licences read on their own pages on that day. The first four are CC0 1.0. Cut by `tools/found_sounds.py`. The originals are not in Git.

| Recording | Now |
|---|---|
| [2023-09-23-greenwich-park-003](https://freesound.org/people/ilmari_freesound/sounds/703427/) by ilmari_freesound | `scopo/park`: the air of Scopophobia's street and park, under the birds. Goes quiet when they do |
| [monster scream 1](https://freesound.org/people/nincamindza07/sounds/844763/) by nincamindza07 | `scopo/scream2`, `scream3`, `screech3`: behind the user's own scream, for the man who runs |
| [Foley_Natural_Wood_Bed_Creaks_Mono](https://freesound.org/people/Nox_Sound/sounds/570599/) by Nox_Sound | `foley/bed6-13`, next to the six that were there: beds in Scopophobia and F095 |
| [Chair scrape](https://freesound.org/people/deleted_user_2104797/sounds/325278/) by deleted_user_2104797 | `place/chair0-4`: other rooms of the hospital. `ambience/real_scrape`: the player's own room |
| ~~People talking from Distant~~ (Pixabay, not CC0) | Taken out on 23 December, see below |

Not in the game and not in the repository: two whale clips the user sent as CC0 (a killer whale, AWI / Van Opzeeland, and a humpback, NOAA). No page that says so was found. They wait for their source.

## Everything CC0 or the user's own, 2026-12-23

The user's rule since this day. [Every file and its source](collaboration/asset-review.csv), written by `tools/asset_register.py`. Three sounds were changed for it:

| Sound | Was | Is now |
|---|---|---|
| `knock/own0-2`, somebody at the player's own door | A recording nobody could trace | The user's own knuckles, three takes, never the same one twice (`tools/clean_sounds.py`) |
| `place/nextdoor`, people in the next room in Trypanophobia | Pixabay Content License | [hospital_hallway_waiting_room](https://freesound.org/people/rthijs/sounds/614805/) by rthijs, CC0, with the user's own vent |
| `dive/hump_1-3`, the whales of the deep dive | NOAA, free but not CC0 | [Diving with whales](https://freesound.org/people/KEVOY/sounds/82325/) by KEVOY, CC0, slower and deeper |

Music on the same day: "Since 2 A.M." by TAD and "Covert Action" by congusbongus, both CC0 ([credits](../game/audio/action/CREDITS.txt)), in place of two songs by Luis Zuno.

The cat is an instrument of our own. How it is tuned was measured from one Pixabay meow. No piece of that recording is in the game.

## The one exception: the old camera, 2026-12-23

`audio/camera/hiss` and `slip0-3` are heard in every 3D room, because the player looks through a cheap old camera. `tools/camera_static.py` mixes them from three things: **TV Static** by DRAGON-STUDIO (Pixabay no. 323620), a tape hiss and a small motor. The last two are computed.

The static is under the [Pixabay Content License](https://pixabay.com/service/license-summary/), **not CC0**. The user sent it and asked for it. It may be used in a game, also one that is sold, and nobody has to be named. It may not be handed on by itself, so the MP3 is not in Git (`tools/sources/not_in_git/`).

## The greenhouse, the attic and January 9, 2026-12-23

Nothing downloaded. `tools/greenhouse_sound.py` makes `audio/web` and `tools/attic_sound.py` makes `audio/attic` and `shock/china`: computed, partly from the user's own knocks and creaks. Nobody has listened to them yet.

## The sign over Route 9 and the shop at night, 2026-12-23

Twenty-seven CC0 1.0 recordings from Freesound. Each page was opened and its licence read that day. [Every recording, its maker, its page and what was cut out of it](../tools/sources/cc0_freesound/SOURCES.md). `tools/gantry_sounds.py` cuts `audio/gantry`, `tools/shop_sounds.py` cuts `audio/shop`. Nothing in them is computed. The scream of the shop's clerk is a roll of packing tape at a third of its speed.

## Cut out of sounds the game already had, 2026-12-24

Nothing from outside. `tools/small_cuts.py` makes `shop/topple` and `shop/hand_drops` (the CC0 plastic joints of the shop above, under them our own `theatre/trunk` and `theatre/slam1`) and `place/bark` (one bark out of our own `place/dog0`).

## The harder hits, 2026-12-23

Sixteen CC0 1.0 recordings from OpenGameArt, by Darsycho, Venn Stone, Nocturnal_Vanguard, pauliuw, CaveboyTup, WuxiaScrub, AntumDeluge, Zane Little Music, qubodup, NenadSimic and Independent.nu. Each page was opened and its licence read that day. [Every file, its page and where it is heard](../tools/sources/cc0_scares/SOURCES.md). Cut by `tools/scare_sound.py` and, since 24 December one hit for every room, `tools/scare_sound_rooms.py`, mixed with sounds the project already had.

## Metal that gives way, 2026-12-24

[100 CC0 metal and wood SFX](https://opengameart.org/content/100-cc0-metal-and-wood-sfx) by rubberduck, CC0 1.0. Eight of them are in `tools/sources/cc0_metal`. `tools/heights_sounds.py` makes the railing that tears out (`shock/gives`), the step that hangs, comes off and lands (`gantry/plate_*`), a nut and the loose rope.

## The user's own recordings

Recorded and given by the user, 2026-12-22. All rights are theirs. List: [real recordings](core/Claude-real-recordings.md). Combinations of them: `tools/real_combos.py`.
