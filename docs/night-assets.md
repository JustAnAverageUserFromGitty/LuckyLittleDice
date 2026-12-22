# Dad's desk and the Listener

## Asset provenance

The models and textures below come from [Poly Haven's CC0 library](https://polyhaven.com/license).

- [Metal Office Desk](https://polyhaven.com/a/metal_office_desk) and [Wooden Crate 01](https://polyhaven.com/a/wooden_crate_01) use the 1K textured glTF downloads, resized and exported from Blender. Source meshes and material maps are in `tools/night_sources`.
- [Concrete Floor](https://polyhaven.com/a/concrete_floor), [Worn Brick Wall](https://polyhaven.com/a/worn_brick_wall) and [Wooden Planks](https://polyhaven.com/a/wooden_planks) use 2K color and OpenGL normal maps in `game/assets`.
- The base Blender scripts supply the building, workstation, chair and cup. The old Bo sphere, visible torch housing and original Listener remain unused in this sequence. The monitor displays a captured frame of the game.
- Run Blender in background with `--factory-startup --disable-autoexec --python tools/workshop.py` from the repository root after building the base models. This generates original workshop.glb, blackout_cloth.glb and shroud.glb. June's drawing is the local june_bo.svg. Surface wear samples the existing concrete maps. The flashlight projects an off-centre reflector pattern. The Listener uses the existing processed pip_rattle.wav in spatial audio.
- The workshop uses [new CC0 door takes and foley](fear-resources.md). Door triggers are anchored to the jambs. Each rearms after leaving the area and a cooldown. Early reflections and room reverb follow the listener between bays. The drinking sounds stay close. The old alternating wall knock is no longer scheduled here.

## Water break recordings

These sources are licensed under [CC0](https://creativecommons.org/publicdomain/zero/1.0/).

- [Wooden Chair, Stand Up](https://freesound.org/people/Kinoton/sounds/656033/) by Kinoton. The high-quality MP3 supplied three excerpts for the chair.
- [Various Sound Effects](https://opengameart.org/content/various-sound-effects) by laleksic. The three floorboard creaks play at different strides.
- [Liquid Bottle Drink Set](https://opengameart.org/content/liquid-bottle-drink-set) by qubodup. The cup uses bottle-shake-01 and swallow-02.
- [Cricket sounds](https://opengameart.org/content/cricket-sounds) by syncopika. The field recording loops near the far wall.

Run `tools/cut_night_audio.py` in Blender for source trimming and leveling. Inputs under `.wipe-check` are chair.mp3, floor_creak1.wav through floor_creak3.wav and the extracted qubodup-bottle-and-drink-sounds folder. The cricket recording plays directly.

## Design references

[Darkwood](https://store.steampowered.com/app/274520/Darkwood/) and [Flick](https://store.steampowered.com/app/4450660/Flick/) informed the focus on limited visibility and the cost of light. In this scene the Listener uses the last footfall during a power dip. Standing still lowers its approach level. Holding Shift or the right mouse button slows movement and narrows the beam to prevent new random outages. The accelerated darkness setting follows the existing flashes preference.

## Verification

Settings → 3D camera stores Clean, Tape (704 × 396) or Worn tape (592 × 333 with stronger tracking errors). V compares clean and tape during a walk. Reduced flashes starts clean and keeps manually selected tape noise stationary. The 4K test checks the underlying viewport size only.

The latest workshop script imports structure.glb to build long_structure.glb with an extra 3.2 m in the central bay. It adds a glazed industrial window, rigged shroud and articulated limbs. Regenerate after changing the base geometry. The screen transition uses a captured frame, monitor mesh, a moving camera and a music fade. No external screen capture is involved.

Use a disposable profile under .wipe-check with desktop Forward+. Run hall_test.gd and hall_audio_test.gd separately. The latter reads the game mix before reverb. It does not use a microphone. Pass -- --night-4k to the walkthrough for an offscreen 3840 × 2160 frame. Compatibility skips volumetric lighting, screen-space effects and the projected reflector.
