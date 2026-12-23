# Compatibility and third-party register

**Desktop workshop update** · Forward+ is now the default desktop renderer. The hall uses screen-space indirect light, reflections and volumetric fog. The standalone lab review below predates that change.

## Reactive room recordings

All 18 outputs are in game/audio/night. The linked source pages identify CC0 1.0. The offline Blender script tools/room_sound.py converts the verified sources to mono 44.1 kHz PCM with fades, peak adjustment and the listed cuts. Filenames in parentheses are local source cache names under .wipe-check. Unused audition files stay outside game.

| Author and source | Outputs | Changes and purpose |
|---|---|---|
| FrostyFrost · [Wooden Door Knock](https://freesound.org/people/FrostyFrost/sounds/348371/) | timber.wav | HQ preview (timber.mp3), isolated triple knock for first door |
| HunteR4708 · [Knock on the door](https://freesound.org/people/HunteR4708/sounds/256513/) | reply.wav, insistent.wav | HQ preview (hollow.mp3), two different bursts for second threshold and return |
| qubodup · [Door Knock](https://freesound.org/people/qubodup/sounds/442878/) | wood_tap.wav | HQ preview (panel.mp3), quieter playback for the heavy return knock |
| kmckinney7 · [Basement with fridge](https://freesound.org/people/kmckinney7/sounds/277240/) | fridge.wav | HQ preview (basement.mp3), crossfaded interior hum loop |
| Oiboo · [Door Open SFX](https://opengameart.org/content/door-open-sfx) | weight.wav | door_open.wav (hinge.wav), pitched mechanical strain near the industrial window |
| BMacZero · [Mechanical Sounds](https://opengameart.org/content/mechanical-sounds) | loose.wav, catch.wav | rattle1 and lightclunk1 (loose.wav and catch.wav), pipe valve and metal catch |
| laleksic · [Various Sound Effects](https://opengameart.org/content/various-sound-effects) | pipes.wav, switch_off.wav, switch_on.wav, door_creak_open.wav, turn_page.wav, drawer_close.wav, drawer_open.wav, clang_glass.wav, cant_open.wav, pickup_keys.wav | sounds_8.zip (field.zip), tap_water excerpt and object-specific foley |

No external dependency or asset was imported for the lab. The verified baseline is the installed Godot 4.8 stable executable, GL Compatibility, existing art and rules. The hall already provides a viewport host. The [viewport manual](https://docs.godotengine.org/en/stable/tutorials/rendering/viewports.html) describes input forwarding. A texture on a mesh needs explicit interaction mapping. Use the frozen monitor until seating and focus tests justify that work.

External plugins remain unverified on this exact build. Before adopting any, pin a release, inspect its license and dependencies, check platform binaries, import into an isolated copy and test both editor and exported builds with the Compatibility renderer. Record frame time, memory and save migration. For media, retain the item page, creator, license copy, original hash, modification record and export rights. Unavailable means the initial web review could not verify the page.

## Existing room and music credits

Based on [project provenance](night-assets.md) and [code map](code-map.md). Paths relative to game. These are existing records, not a commercial release clearance.

| Source and creator | License on record | Files and changes | Use |
|---|---|---|---|
| Poly Haven [desk](https://polyhaven.com/a/metal_office_desk) and [crate](https://polyhaven.com/a/wooden_crate_01) | [CC0](https://polyhaven.com/license) | assets/night/metal_office_desk* and wooden_crate_01*, resized Blender GLB and 1K maps | Workstation and cover |
| Poly Haven [brick](https://polyhaven.com/a/worn_brick_wall), [planks](https://polyhaven.com/a/wooden_planks), [floor](https://polyhaven.com/a/concrete_floor) | CC0 | assets/worn_brick_wall* and wooden_planks* diffuse and normal maps. Concrete is `hall_diff.jpg` and `hall_nor_gl.jpg`. All six are identical to the files Poly Haven publishes, checked 23 December 2026 | Room surfaces |
| [Kinoton](https://freesound.org/people/Kinoton/sounds/656033/) | CC0 | audio/night/lean.wav, sit.wav, stand.wav, trimmed and leveled | Chair |
| [laleksic](https://opengameart.org/content/various-sound-effects) | CC0 | audio/night/boards1–3.wav, trimmed and leveled | Footsteps |
| [qubodup](https://opengameart.org/content/liquid-bottle-drink-set) | CC0 | audio/night/sloshing.wav and swallow.wav, excerpts | Water break |
| [syncopika](https://opengameart.org/content/cricket-sounds) | CC0 | audio/night/crickets.mp3, direct loop | Exterior ambience |
| [Footsteps by GboxMikeFozzy](https://opengameart.org/content/footsteps-0) | CC0 1.0 | audio/night/01-footstep_0.ogg and 02-footstep.ogg through 06-footstep.ogg. Original files, pitch and spatial mix at playback | Concrete footsteps and the answering gait |
| [Metal Impact Sounds by BMacZero / Brian MacIntosh](https://opengameart.org/content/metal-impact-sounds) | CC0 1.0 | audio/night/clink1_0.wav, clink2.wav, thud2.wav, thud3.wav. Original files pitched during playback | Curtain track, listening cue, Listener impact |
| [Since 2 A.M.](https://opengameart.org/content/since-2-am) by TAD and [Covert Action](https://opengameart.org/content/covert-action) by congusbongus | CC0 1.0 | audio/action/since_2_am.ogg, cut to loop, and covert_action.ogg, unchanged. Since 23 December 2026 | Shop from round 4, rounds 8 and 9 |
| The user | The user's own recording | audio/knock/own0-2.wav, made by tools/clean_sounds.py | Somebody at the player's own door |

The knock was replaced on 23 December 2026. Audit remaining legacy assets separately.

## Release 003 ocean

| Source | License | Files | Use |
|---|---|---|---|
| Poly Haven: Dutch Ship Large 01 and 02, Modular Industrial Pipes 01, Overhead Crane, Ocean Buoy, Container Side, Rusty Painted Metal, Blue Metal Plate, Rust Coarse 01 | CC0 1.0 | `game/assets/ph/` (see its CREDITS.md for pages and authors) | Wrecks, machinery, buoy, steel materials |
| Blender Studio Human Base Meshes v1.4.1, realistic male body | CC0 | `game/assets/dive/statue.glb` via `tools/build_statue.py` | Colossal stone figure |

## Hands and speech

| Source | License | Files | Use |
|---|---|---|---|
| [Blender Studio, Human Base Meshes v1.4.1](https://www.blender.org/download/demo-files/), realistic male body by the Blender community | CC0 (README in the bundle) | Left forearm and hand cut out, rigged and painted by `tools/build_hands.py` into `assets/night/father_arm.glb` | Father's arms |
| [Vosk](https://github.com/alphacep/vosk-api) 0.3.45, Alpha Cephei | Apache 2.0, `bin/vosk/LICENSE.txt` | `bin/vosk/*.dll` unchanged | Offline words |
| [vosk-model-small-en-us-0.15](https://alphacephei.com/vosk/models) | Apache 2.0 | `bin/vosk/model` unchanged | Offline words |

## Research shortlist

| Resource | Decision |
|---|---|
| [Asset Library](https://godotengine.org/asset-library/asset) | Filter by engine branch and check each package license. |
| [Official demos](https://github.com/godotengine/godot-demo-projects) | Use the matching branch for viewport examples. Check asset exceptions. |
| [Godot](https://github.com/godotengine/godot) | Use local 4.8 binary and built-in nodes. |
| [Awesome Godot](https://github.com/godotengine/awesome-godot) | Discovery index only. |
| [Phantom Camera](https://github.com/ramokz/phantom-camera) | Existing camera suffices. Test transitions and input ownership before adding a rig. |
| [Terrain3D](https://github.com/TokisanGames/Terrain3D) | Defer terrain streaming until an outdoor level needs it. |
| [Godot Jolt](https://github.com/godot-jolt/godot-jolt) | Avoid a physics backend change for the room. |
| [LimboAI](https://github.com/limbonaut/limboai) | Revisit native build and target binaries when agents require trees. |
| [Dialogue Manager](https://github.com/nathanhoad/godot_dialogue_manager) | Consider for localization later. Existing chat scheduler already owns timing. |
| [Qodot](https://github.com/QodotPlugin/qodot-plugin) | Unavailable. Consider only with a map import pipeline. |
| [Godot Shaders](https://godotshaders.com) | Check per-shader rights and Compatibility compilation. |
| [Horror projects](https://github.com/topics/godot-horror) | Unavailable. Study interaction patterns only. |
| [FPS projects](https://github.com/topics/godot-fps) | Unavailable. Keep current movement for the first room. |
| [Procedural projects](https://github.com/topics/procedural-generation?l=gdscript) | Consider deterministic seeds for stair fixtures. |
| [Itch Godot horror](https://itch.io/game-assets/tag-godot/tag-horror) | Evaluate individual packs. |
| [Itch free horror](https://itch.io/game-assets/free/tag-horror) | Check redistribution terms per asset. |
| [PSX starter](https://leckie1989.itch.io/psx-horror-starter-kit-free) | Unavailable. Visual style conflicts with the reference. |
| [SubViewport](https://docs.godotengine.org/en/stable/classes/class_subviewport.html) | Already in hall. Check nonzero size and render updates. |
| [ViewportTexture](https://docs.godotengine.org/en/stable/classes/class_viewporttexture.html) | Use after scene readiness and isolate the display surface. |
| [Spatial shaders](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html) | Profile low-light material cost on Compatibility. |
| [Navigation](https://docs.godotengine.org/en/stable/tutorials/navigation/index.html) | Revisit for navigable multi-floor spaces. |
| [Blender Python](https://docs.blender.org/api/current/) | Unavailable. Pin script to installed Blender version. |
| [Poly Haven](https://polyhaven.com/license) | Existing room assets. Keep source records. |
| [ambientCG](https://ambientcg.com) | Check each model or texture license and export scale. |
| [Kenney](https://kenney.nl/assets) | Check each model or texture license and export scale. |
| [Quaternius](https://quaternius.com) | Check each model or texture license and export scale. |
| [OpenGameArt](https://opengameart.org) | Unavailable. Check each model or texture license and export scale. |
| [Sketchfab](https://sketchfab.com) | Unavailable. Check each model or texture license and export scale. |
| [CGTrader](https://www.cgtrader.com/free-3d-models) | Check each model or texture license and export scale. |
| [ShareTextures](https://www.sharetextures.com) | Check each model or texture license and export scale. |
| [TextureCan](https://www.texturecan.com) | Check each model or texture license and export scale. |
| [Mixamo](https://www.mixamo.com) | Check each model or texture license and export scale. |
| [BlenderKit](https://www.blenderkit.com) | Check each model or texture license and export scale. |
| [Freesound](https://freesound.org) | Check individual recording terms and edit rights. |
| [Pixabay FX](https://pixabay.com/sound-effects/) | Check individual recording terms and edit rights. |
| [Pixabay music](https://pixabay.com/music/) | Check individual recording terms and edit rights. |
| [Mixkit](https://mixkit.co) | Check individual recording terms and edit rights. |
| [Sonniss](https://sonniss.com) | Check individual recording terms and edit rights. |
| [Audacity](https://www.audacityteam.org) | Offline authoring candidate. Verify exported asset rights separately. |
| [LMMS](https://lmms.io) | Unavailable. Offline authoring candidate. Verify exported asset rights separately. |
| [Bfxr](https://www.bfxr.net) | Offline authoring candidate. Verify exported asset rights separately. |
| [Blender](https://www.blender.org) | Unavailable. Offline authoring candidate. Verify exported asset rights separately. |
| [Material Maker](https://github.com/RodZill4/material-maker) | Offline authoring candidate. Verify exported asset rights separately. |
| [Pixelorama](https://github.com/Orama-Interactive/Pixelorama) | Offline authoring candidate. Verify exported asset rights separately. |
| [Krita](https://krita.org) | Offline authoring candidate. Verify exported asset rights separately. |
| [TrenchBroom](https://trenchbroom.github.io) | Offline authoring candidate. Verify exported asset rights separately. |
| [Blockbench](https://www.blockbench.net) | Offline authoring candidate. Verify exported asset rights separately. |
| [GIMP](https://www.gimp.org) | Offline authoring candidate. Verify exported asset rights separately. |
| [GDQuest](https://www.gdquest.com) | Reference only. Validate examples in local 4.8. |
| [Forum](https://forum.godotengine.org) | Reference only. Validate examples in local 4.8. |
