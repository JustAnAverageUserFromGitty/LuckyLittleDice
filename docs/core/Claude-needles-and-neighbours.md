# Trypanophobia and Scopophobia · Claude · 2026-12-21

**Tested prototypes, F9 only.** F9 → Phobias → *Scopophobia* or *Trypanophobia*. Neither is in the campaign. Nothing here is approved except where it says so.

## Decided by the user

- **People have no faces** (2026-12-21: "maybe just make them faceless? just focus on body behaviour"). This changes the director's Scopophobia brief, which asked for ordinary faces, eye contact and blinking. A stare is now a head, a pair of shoulders and two feet that have turned.
- More people who are only there to be there. The street and park have 32 residents, a cyclist and the man who runs.

## Scopophobia (`rooms/scopo.gd`)

Wakes in the afternoon → house → street, residents notice one after another → playground stops → a man facing away turns and runs → home by the street, through the empty houses or behind them → everybody at the window → cut to black → table, dice unchanged.

- Doors can be shut on him. He searches when he loses sight, slows when tired and starts further back after each catch. Being reached is a stare, not a blow, and returns the player to the last quiet place. The gentle version never catches.
- The microphone is optional and measures loudness only. Nothing is stored.
- The test walks it in about 3.5 minutes without exploring. The brief's 7–10 minutes needs human playtests.

## Trypanophobia (`rooms/trypano.gd`)

Empty waiting room → corridor → dark corner, flashlight → narrow corridor of needles → occupied ward → everyone stops, one nurse turns → past the moving beds → examination room, locked exit → lamp and needle, cut before contact.

- The looming effect is geometry only. Since the [second pass](Claude-every-phobia.md) there are about 27,800 needles that make way for him. The mounted ones find one of his eyes, come out, wait and let him by. Tips stop 7 cm away or more. There is no injury and no fullscreen picture.
- Focus moves between the tip and the background. His head moves aside by itself.
- **Reduced motion or flashes off:** no focus shifts, no flicker, no head tilt, needles stay in, and tips stop 16 cm away or more.

## Tests

These are the first version's. Newer ones are in the [second pass](Claude-every-phobia.md).

| Test | Result, 21 December |
|---|---|
| `scopo_play` normal / caught + pauses / gentle + pauses | Pass, dice state unchanged |
| `trypano_play` normal / gentle + pauses / last room + pauses | Pass, dice state unchanged |
| `room_speed` at 1920×1080, Radeon RX 9060 XT | Scopophobia 96–136 fps, slowest 1% 12.8 ms. Trypanophobia 151–382 fps, slowest 1% 8.4 ms |
| `people_turn` | Pass, a standing foot moves 1 mm a frame at most |

Not tested: another graphics card, a real microphone, headphones, a person who hasn't seen it.
Films: `docs/core/films/scopophobia-prototype.mp4`, `trypanophobia-prototype.mp4` (not in Git).

## Sounds

All made by `tools/neighbour_sound.py` and `tools/hospital_sound.py`. **They are synthesised, not the licensed recordings the briefs ask for.** Children, talk and breathing are stand-ins for [the voice list](../voice-recording-list.md).

## Open, for the user and the director

1. F004 *Audience of One* in the phobia database is already called Scopophobia. Keep both, or let this one replace it?
2. Scopophobia's ending: "What do you want from me?" and Pip's "They were just looking."
3. Whether either fear enters the campaign.
4. Licensed recordings: which sources.
5. For Astra: `hall_camera.gdshader` ignores `edge` when the tape filter is off (fixed at .79), so daylight still has dark corners there. `.9*edge` keeps today's look for every other room that doesn't set it. I have not changed it.

Rebuild people: `blender -b <human_base_meshes_bundle.blend> --factory-startup --disable-autoexec --python tools/build_people.py -- <project> [names]`, then import. Sources are in `.wipe-check/core/people-sources/`.
