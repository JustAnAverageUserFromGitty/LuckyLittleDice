# Source-sharing review · 21 December 2026

**Tested inventory · distribution on hold.** The [772-file register](asset-review.csv) lists current game media, the speech model, development media inputs and a MIDI score. It extends the prior 616-file alpha inventory. It excludes code, caches and marketing renders. Byte counts describe this snapshot. A private repository still sends copies to other people. This inventory does not authorise that transfer.

- RECORD (301) points to grouped provenance. Some directories mix authored and third-party work, so check the mapping before sharing.
- NOTICE (20) identifies terms or required attribution to retain. Confirm versions and any missing notices.
- REVIEW (451) includes generated and original work awaiting author confirmation, revised media and files without a sufficiently precise mapping. These are not 451 confirmed licensing violations. For each file record creator, exact source, terms, permission to share editable sources, changes and required credit. Record permission for supplied recordings separately.

## Held locally

| Material | Evidence and action |
|---|---|
| BT Shark GLB and image | [Pending licence](../../game/assets/dive/shark_trial/LICENCE_PENDING.md). The download lacks a verified creator and licence. Obtain the original page and permission or keep the optional trial out. |
| audio/knock/knock_real.mp3 | [Unknown uploader](../fear-resources.md). No redistribution evidence. Leave it local until the creator and terms are verified. |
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
- [NOAA PMEL](https://pmel.noaa.gov/acoustics/multimedia.html) allows reuse of unmarked public material. Credit the NOAA/PMEL Acoustics Program per [the source note](../../tools/sound_sources/README.md). Distinguish this from [the M032 blue whale excerpt](../m032/README.md).
- Remaining priorities include original character art, photographs and hands, recordings and derived sound banks, the new people meshes, boat and diving props, and materials whose source archives are unavailable. Verify contributor ownership and upstream terms rather than relying on filenames. A procedural generator can use third-party inputs. No blanket open-source licence has been applied to this game.
