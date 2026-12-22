# Pip's farewell, for solo piano

Status 2026-12-20: **Tested, in the game.** The user said to add it, made from the M4A. Nobody has reported listening to it yet.

**Listen:** `docs/core/farewell/farewell.wav` (3:08, full quality) or `farewell.m4a` (small). `farewell.mid` is the same performance for a real piano or a better piano sound.

## In the game

It plays in the true ending, **Put the Dice Down**, where Pip thanks the player and falls asleep. That scene was silent before. It starts with Pip's first line. When Pip is asleep it plays on to its end, and a click leaves earlier. Then the ending card, with a slow fade. It follows the music slider, is not slowed or muffled by the late game, and with the music off nobody has to wait for it. No other ending has it.

Hear it there: F9 → the ending buttons → away. The game file is `game/audio/farewell/piano.mp3` (6 MB), made from `farewell.m4a` by `tools/farewell_piano.py --game`, because Godot can't play M4A. Test: `farewell_test` (also `-- whole`).

Not built: a separate last goodbye for Pip's final form. That scene is still a prototype behind F9 and is not approved.

## What it does with the theme

The tune is the title song's own notes at their own pitches. The first two times through all 26 are there, checked against `music_gen.gd`. Everything under them is new.

| From | Part | |
|---|---|---|
| 0:00 | Alone | Three notes. Silence. The fourth, late. Silence |
| 0:12 | As it was | The whole tune, quiet, one or two notes in the left hand |
| 0:48 | Warmer | The whole tune again, the left hand walks. The fullest part, still soft |
| 1:21 | Two voices | A new melody asks and a lower one answers. At the end nobody asks and the lower voice is alone |
| 2:00 | Letting go | The tune once more with notes missing. One last warm phrase, then a single B by itself, and the C it was waiting for |
| 2:51 | Open | The first three notes again and one low C. The fourth note never comes |

The one dark chord (F minor, 1:44) is the only borrowed colour. No big chords and no climax.

## The playing

Tempo leans forward inside a phrase and gives way at the end. The tune speaks a little before the left hand and stays 3 to 7 dB above it. No two notes are equally loud or exactly on time. The pedal changes just after each new bass note and lifts before the long silences.

## The sound

Computed by `tools/farewell_piano.py`: three slightly different strings per key, felt hammers, a wooden box, dampers, a pedal with the other strings humming very quietly, and a small room. No samples, strings, drums, cat, drones or effects. A computed piano is not a recorded grand. If it sounds artificial, the MIDI can be played on a sampled or real piano. Any download needs the user's yes.

## Originality

OMORI's Final Duet was a reference for mood only: small, slow, with room around the notes. It was not opened, transcribed or listened to. Melody, harmony and form come from our own title song.

## For the user to decide

1. Does it sound like a person at a piano?
2. The ending stays open. Should it resolve instead?
3. Length: 3:08, or shorter for the scene?
