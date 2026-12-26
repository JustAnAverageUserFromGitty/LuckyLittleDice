# The user's own recordings

Claude, 2026-12-22, branch feature/phobias-round-2. Status: **Tested prototype**. The user recorded 16 sounds and gave them for the game. Nobody has listened to the result in play yet.

The raw files are in `game/audio/voice/raw/`, which Git ignores. `tools/real_takes.py` cuts them: rumble out, hiss lowered, short fades, levels like the sounds they replace. **The cut voice is in the game and in the repository.** Once pushed, the shouts and the scream are public.

| Recording | Now plays as |
|---|---|
| Pull the line 1, Pull the line + scream | The man above in F014: two shouts instead of the synthetic one, and his scream when the line goes |
| Creepy doors | The doors that open in F051 and F071, every far door (`place/door0-2`), a door in the player's own room |
| Light switch | Every lamp switch and cord (`night/switch_on`, `switch_off`, `goodbye/switch`) |
| Typing | Every typed letter (`audio.key_click`, ten keys and two big ones), the window goodbye, June's room, the player's own room |
| Cracking knuckles | Mags's and Tilly's deaths, over the old crack, the long fingers in F071, the man's neck when he turns in Scopophobia |
| Breathing | Cut into twenty single breaths (`breath/in0-9`, `out0-9`): his own in Scopophobia and Trypanophobia ([lungs](Claude-human-moments.md)), and a sigh from people who wait |
| Open breathing | Behind the wall in F065 (slowed), at the ear in the siege and in the player's own room |
| Barefoot walking | Every step without shoes: F065, F095, the bedroom in Scopophobia (`steps/bare`, 11 steps) |
| Blinders | The blind he lifts in Scopophobia |
| Tap | The basin in F095 |
| Toilet grumple | Pipes in the walls in six rooms (`place/pipe0-2`, slowed). The two below, asked for by the user |
| The same, five times slower, with Open breathing as the air in it | Something huge that breathes under the shaft in F014 (`shaft/huge0-2`, `f014._huge`), from the first page on and nearer each time. It holds its breath while he looks down. Nobody mentions it |
| The same, climbing | A rumble under every build-up (`shock/rumble`, `shock.build`) in F002, F051, F065, F071, F094 and Trypanophobia. It stops when the scare comes, and also when nothing comes. Not in the gentle version |
| Vents again, Vent, Vent weak | The hospital's air, the computer's fan in M041, the air of the house in F095 |
| Office chair | Rolls by itself in the player's own room |
| Door knocking (recorded later, 27 hits, only the tips cut off) | The man's fists on the door in Scopophobia (`scopo/bang0-7`), the player's own knuckles and what answers behind the wall in F065 (`shock/knuckle`, `shock/answer`), and somebody who knocks in the player's own room |

"The player's own room" is `ambience.gd`: late in the story, sounds that nothing in the game makes. Nine files `audio/ambience/real_*.wav`. The synthetic steps, chair and door there are out of the list, their code is still in the file.

## Combinations

The user, 22 December: "if there are any soundeffects that you cannot do or sounds really artifical then use the audios that I provided to make a combo of that". `tools/real_combos.py` rebuilds 57 computed sounds out of these recordings. Names, lengths and levels are the old ones, so no script changed. The old makers (`rage`, `neighbour`, `email`, `rooms`, `ear`, `wipe`, `place`, `goodbye`, `hospital`, `shaft`) still contain them: running one again brings the computed version back.

| Sound | Made of |
|---|---|
| The man who runs in Scopophobia: screams, screeches, yells | The scream, once as it is and once an octave down and out of step, a door hinge along with the screeches |
| The screams from below in F014 (`shaft/scream0-2`) | The same, slower, far away |
| Out of breath, gasps, sniffing, breath in F071, sharp breaths in F014, Pip's panting in M041 | Breathing, sped up, the wind on the microphone taken away |
| Pip's effort in M041, the man pulling at the boards | The one moment in Open breathing where the voice slips out |
| Clicks in his throat | Knuckles, slowed |
| Nails on the door, brushing past the shelves | Blinders, office chair, knuckles |
| Heartbeats (three) | A bare heel on the floor, half as fast |
| Relays, a latch, the hospital's stop and breaker | Light switch, slowed, with a heel under it |
| Shelves groaning, creaks, seesaws, the swing | Creepy doors, slowed, with the chair or a heel |
| Hospital bed and trolley, a chair rolling away | Office chair |
| Gusts of wind, the draught in a goodbye | The vents, opening and closing |

Not replaced: other people's voices (children, talk, coughs), birds, dogs, cars, wood and metal that already came from CC0 recordings, and music.

## Quality

- Quiet takes: clean, 20 to 40 dB over the room.
- **The shouts and the scream overloaded the microphone.** The tops of the waves are cut off (crest 6 dB, a shout has about 12). This can't be repaired. The user finds them fine as long as they are echoey and distant, so `far()` in `tools/real_takes.py` puts them high up the shaft: six darker and darker answers from the walls, a long tail, no highs. The scream dies away just before the blast. A deeper, bigger voice was tried on the same day and the user preferred their own. Do not deepen it again. A close shout would need a new take: gain at a quarter, half a metre away.
- Files are 64 kbps AAC. A better setting, or WAV, would keep more.

## Still synthetic, worth recording

A drawer. A real run out of breath and a real sharp breath in would still beat the combinations.

## Tests

After the last edit of what they cover, all passed: `real_takes_test` (95 files, no key twice running, each sound round the room), `shaft_play` (F014: whole, `late`, `breath`), `house_play` (F095), `scopo_play -- shots x nopics`, `trypano_play -- shots x nopics`, `hall_safe_play -- F071`, `stairs_look` (F051), `steps_test`, `killed_test` 1 and 2, `music_dark_test`, `email_play`, `goodbye_play -- all`, `shell_test`. With the combinations in, run again: these except `house_play`, `stairs_look`, `steps_test`, `music_dark_test`, `shell_test` and `killed_test` 2, and also `wipe_test -- shots x`, `table_new_test -- cups` and the exported demo.

Found on the way: the far voices of `ambience.gd` froze the game for up to 0.8 s while they were made. They are made in a thread now, and the picture is held for at most 7 ms.

Not played: F065 (its wall breath and bare steps), M041 and the pipes by ear, the demo from start to end by a person.

**25 December 2026:** the user could not recognise the grumble in F014 and hardly heard the shouts. The grumble now also plays at its own speed (`shaft/grumble0-3`), and the shouts are about 18 dB louder at the ear (calculated, not heard by a person).
