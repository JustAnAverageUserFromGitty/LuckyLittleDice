# Lucky Little Dice · gameplay trailer

**Tested second cut, 21 December 2026.** [Watch v2](Lucky%20Little%20Dice%20-%20Trailer%20v2.mp4). The first cut stays available locally. [Play the 90-second MP4](Lucky%20Little%20Dice%20-%20Official%20Gameplay%20Trailer.mp4). No publication or store upload. The narration, friend lines, bark and game loudspeaker are synthetic performances. Director approval of the voices and of footage from prototype encounters remains open.

## Edit

- The first 20 seconds introduce Pip and five friends. The animated character cards use the game's icons. The board, wave and gestures come from the game.
- At 20 seconds the cut follows the 132 BPM table music. Separate gameplay takes show Mags doubling a straight, purchases, a sticker and one real reroll into five sixes. The capture rig stages the initial hands, coins and charges. This is a montage, not a continuous run or a promise of those exact offers.
- At 38.636 seconds the band cuts out. Only cello and effects follow. At 43 seconds the cut enters the workshop, then passes the wreck's stern, the submerged sculpture, a mirror and a moving mannequin. The cuts avoid the trial shark.
- At 55 seconds the wave returns without the music. Pip pulls at his face from 58.87 to 60.45. The grip, glitch, release and three paper sounds are captured from the game. Cut to silence on the snap. Nib looks for Biscuit. The shaft takes over at 66. The calls at 74.55 and 77.70 use the game's shaft/shout.wav and original spacing. The second has a lower, offset return. No extra speech or text cue. Only the hand-drawn title and the processed laugh follow.
- Project footage was captured at 60 fps for the table, workshop and wreck. Other in-game films are native 30 fps, held for two output frames, with no generated intermediate action. Reframing and deliberate playback changes are in edit.py. No external game assets or promotional footage.

## Reproduce

Run at the repository root. Unpack [Trailer sources.zip](Trailer%20sources.zip) and [the v2 supplement](Trailer%20v2%20additions.zip) **at the root**, preserving its .wipe-check/core/trailer paths. It contains the selected rendered takes, five sprites, the voice takes, laugh, cello samples and mix. Keep the project's game and docs folders available. No model download is needed to reproduce the master. Use Python with Pillow, NumPy and PyAV 19 with libx264 and AAC.

The archives and in-game films are local review material and excluded from Git. Request authorised copies to reproduce the edit. The original archive contains the old mix and unused takes. The supplement supplies pull frames, paper sounds and mix-v2.wav. Jobs pull and paper can recapture those elements.

1. Optionally run `python promo/trailer/score.py` to rebuild mix-v2.wav from the stems.
2. Run `python promo/trailer/edit.py` to encode the MP4. This replaces the existing export.
3. Run `python promo/trailer/review.py` to check timestamps and audio, and produce three review sheets and six listening segments. The delivered master decoded to 5,400 consecutive 1080p60 H.264 frames and 4,320,000 stereo sample frames at 48 kHz. AAC sample peak was −4.96 dBFS. Decoded silence checks at 38.70–40.00, 60.50–60.85, 80.08–81.00 and 89.84–89.99 passed. The second cut received a sampled picture and sound check of the changed sections.

Optional recapture uses capture.ps1 with Godot 4.8 and a new disposable profile per job. Retain the archived frames for exact timing. The original films are in docs under dive, core and core/films. Source names are out-of-reach-deep, Mannequin-walk, spectrophobia, happier, pip-three-designs, like-the-others-touch, friends-left-behind, goodbyes and bathophobia. No audio from those movies is mixed in.

## Rights and provenance

- The project supplies the table arrangement from docs/core/cats/original_loops/table_with_cat.wav. [Instrument notes](../../docs/core/Cat-instrument.md) trace the measured timbre to [Cat Meow 8 FX by SOUND_GARAGE](https://pixabay.com/sound-effects/nature-cat-meow-8-fx-306184/) under the [Pixabay Content License](https://pixabay.com/service/license-summary/). No standalone cat sample distributed.
- Original cue arranged in score.py using six [VSCO 2 Community Edition](https://github.com/sgossner/VSCO-2-CE/tree/440300901dfe9275fd84e0b7763af1f8443ae62e) Cello Section samples by Versilian Studios under [CC0](https://github.com/sgossner/VSCO-2-CE/blob/master/LICENSE). Sustained C1, B1, D2, A2 and tremolo G1, F2. Pitched, layered and enveloped for this edit.
- The voice takes were rendered locally with Piper 1.3.0, the [LJ Speech medium model card](https://huggingface.co/rhasspy/piper-voices/blob/main/en/en_US/ljspeech/medium/MODEL_CARD) and [public domain recording provenance](https://keithito.com/LJ-Speech-Dataset/). No engine or voice model distributed. voice.py takes lj.onnx and lj.onnx.json in the work directory. The mix pitches individual performances for the opening only. Biscuit's yips are synthesized in score.py.
- Original Pip laugh from game/scripts/scream.gd, pitched and echoed. Original shaft effects from tools/shaft_sound.py. Button, achievement, unlock, pickup, tick and victory from [Game Jam Audio Kit CC0 notice](../../game/audio/kit/LICENSE-CC0-Game_Jam_Audio_Kit.txt).
- Droid Serif regular and bold under [Apache 2.0](../../game/assets/fonts/LICENSE-DroidSerif.txt), in-game DotGothic16 under [SIL OFL 1.1](../../game/assets/fonts/OFL-DotGothic16.txt). The end title is original vector lettering. No font files distributed in the master.
- This check covers the edit's sound and lettering. The full in-game art and asset audit remains open in [Alpha readiness](../../docs/core/AlphaReadiness.md). Review before public distribution.
