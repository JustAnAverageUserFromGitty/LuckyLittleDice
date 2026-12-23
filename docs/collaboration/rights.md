# Source-sharing review · 21 December 2026

**The user's rule, 23 December 2026: every sound effect and every picture is CC0 or the user's own.** The [register](asset-review.csv) lists every sound, picture and model with its kind and source. `python -I tools/asset_register.py` writes it and fails when a file has no source. This is a record of sources, not legal advice.

| Kind | Files | What it means |
|---|---|---|
| CC0 | 583 | Public domain, with the page or the credits file |
| OWN | 778 | The user's recordings and pictures, and what the project's own tools make from nothing, from those or from CC0 files |
| AI | 3 | Pip's flat hands: `pip_gestures.png` and `pip_hands.png` came out of Astra's picture tool on 16 December 2026, `pip_palms.png` is painted from the first. itch.io's AI disclosure has to say so |
| TERMS | 16 | Free, but not CC0: two songs by Luis Zuno (not sound effects, the user decides) and the 14 files of the speech model (Apache 2.0) |

## Held locally

| Material | Evidence and action |
|---|---|
| BT Shark, the untraceable knock, the Pixabay people and the NOAA humpbacks | Out of the game since 23 December 2026. Kept in `.local/not_cc0`, never in Git. The shark model and the knock were never in the public folder. The other two are still in its history |
| tools/cat_src MP3 and audio previews | [Instrument history](../core/Cat-instrument.md). The [Pixabay terms](https://pixabay.com/service/license-summary/) restrict standalone redistribution. The game uses measured parameters in voice.json. Review that derived work separately. |
| Executable helpers and Windows DLLs | Helper source remains in game/bin. Confirm the Vosk build and the separate libgcc, libstdc++ and winpthread runtime licences and notices before redistributing binaries. Do not infer their licensing from the model. |
| Personal takes, exports, captures, trailer source archives | Keep local. Obtain explicit permission before transferring performances and unfinished media. Trailer-only sources have [separate notes](../../promo/trailer/README.md). |

## Evidence checked

- [Poly Haven](https://polyhaven.com/license), [Kenney Impact Sounds](https://kenney.nl/assets/impact-sounds) and [Quaternius UAL](https://quaternius.com/packs/universalanimationlibrary.html) publish assets under [CC0](https://creativecommons.org/publicdomain/zero/1.0/). Match the actual downloads to [ship and industrial credits](../../game/assets/ph/CREDITS.md), [night sources](../night-assets.md), [foley sources](../audio-sources.md) and the included UAL licence. Website previews and third-party branding require separate checks.
- [Whisper credits](../../game/assets/sounds/whispers/CREDITS.txt), [kit dedication](../../game/audio/kit/LICENSE-CC0-Game_Jam_Audio_Kit.txt) and [ambience notice](../../game/audio/ambience/LICENSE-CC0-kit_files.txt) identify CC0 material. [Project records](../fear-resources.md) identify Blender Studio base meshes as CC0. Check the downloaded bundle and derivatives including tools/build_people.py before sign-off.
- `art/real/hand_point.png`, `pip_mouth.png` and `pip_eye.png` (23 December): the user says they made them. How (own photo, drawn, an AI tool, or cut out of another picture) is not recorded. A picture cut out of somebody else's photo still needs that photo's licence.
- Hairstyles (23 December): [MakeHuman system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html), CC0. Changes and authors in [the people credits](../../game/assets/people/CREDITS.md). The cars are made by `tools/build_cars.py` from nothing else.
- Scare sounds (23 December): thirteen CC0 recordings from OpenGameArt, [file by file with their pages](../../tools/sources/cc0_scares/SOURCES.md). They are in `tools/sources/cc0_scares`, the game has only what `tools/scare_sound.py` makes of them.
- Luis Zuno's local [Action Pack 1](../../game/audio/action/license-pack-1.txt) and [pack 2](../../game/audio/action/license-pack-2.txt) notices expressly permit redistribution and modification. Confirm the two tracks correspond to the packs and retain both notices.
- [Droid Serif](../../game/assets/fonts/LICENSE-DroidSerif.txt) and the [Vosk model listing](https://alphacephei.com/vosk/models) indicate [Apache 2.0](https://www.apache.org/licenses/LICENSE-2.0). Preserve the licence, applicable notices and change information. Match the actual model to small-en-us-0.15. [DotGothic16](../../game/assets/fonts/OFL-DotGothic16.txt) can be bundled with its copyright and [OFL](https://openfontlicense.org/open-font-license-official-text/). Keep font files unchanged.
- NOAA: the only recording left is [the M032 blue whale](../m032/README.md), whose Wikimedia page gives it CC0 (read again 23 December 2026).
- Still open: the runtime licences of the helper programs above, and the creator records of the user's own pictures. No blanket open-source licence has been applied to this game.
