## M044 · Final encounter review · Approved 2026-12-19

Apply [the permanent standards](APPROVED_FEATURES.md) at final review. For each 3D encounter, name the intended memorable beat and check what players actually remember. Judge the effect in context, including reduced intensity. In 2D review how behaviour or narrative creates unease without conventional jump scares.

Before wider use, review several real in-engine interactions at full speed and frame by frame. Check the reach from both sides, every finger, changing load, planted feet, independent gaze and torso motion, transitions, contact under motion, release and recovery. Verify both hand anchors throughout two-handed travel. Test pause and quit under load, input alternatives, reduced motion and audio peaks. A solved wrist position alone cannot demonstrate skin contact.

Claude reviews anatomy, body language, asset quality and grip poses. Astra verifies rig integration, IK, attachment transforms and interruption handling. Record unresolved issues separately from approvals. Early studies may use temporary props and poses.

# Why the game felt lacklustre, and what was done (2026-12-14)

## What was wrong

**Sound**
- Every sound the game made itself, the dice clack included, was generated at 16 kHz. That's phone-call quality, so everything sounded dull. The music is 22 kHz.
- The synth used raw square waves, which give the harsh 8-bit buzz, and straight-line fades. Nothing decayed the way real sounds do.
- The most-heard sound in the game, a die landing, was a noise burst plus a beep. It was the same every time.
- Nothing sat on the master output, so loud moments could pile up and clip.
- The paper-tear sounds were very quiet (about -27 dB at peak).

**Feel (the core loop)**
- A roll had all five dice swap faces 6 times in 0.36 s while wiggling, then snap still, all at the same moment. Nothing moved, landed or bounced.
- Keeping a die gave no physical response.
- Scoring showed only the total.

## What was changed

**Sound**
- Everything built after the music is now made at 44.1 kHz.
- Six new dice-hit sounds are modelled on a real die striking wood: a low table thump, five inharmonic ringing partials with natural exponential decay, a sharp corner click, and often a small bounce. Each play also gets a random pitch.
- The master output has a gentle compressor and a hard limiter (ceiling -0.6 dB).
- The paper sounds were brought up to a proper level.
- The pool of sound players went from 8 to 16, so overlapping hits don't cut each other off.

**Feel**
- **Throw:** each die hops up and spins. Its faces flicker fast, then slow as it falls. It lands on its own beat (staggered), with a squash and settle, a puff of dust and its own hit sound. The hand continues once the last die is down.
- **Keep and release:** keeping a die makes it pop up and settle. Letting go drops it back with a soft knock.
- **Score:** each scoring die calls out "+value" in turn, with a tick that rises in pitch. The points bar flashes as it fills.

To hear the new sounds, play tests/listen_dice_hits.wav, listen_paper_peel.wav and listen_paper_snap.wav (made by tests/audio_export.gd).

## Next, in order of impact
1. **Music:** generate it at 44.1 kHz with softer waveforms (band-limited or filtered squares, sine pads) and a little stereo width. It's the biggest remaining source of the "cheap" sound.
2. **Pip's voice blips:** keep the 8-bit voice, because it's her character, but add a soft low-pass so it isn't harsh.
3. **Ambient room tone:** a quiet, slowly changing bed under everything, so silence feels like a room and not an empty buffer. Horror needs this.
4. **Lighting:** a soft vignette and a warm light from above on the table, so the board isn't flat. This also makes the later darkening read better.
5. **Dice shadows:** a small soft shadow under each die that shrinks as it hops. That anchors them to the table.
6. **Screen transitions:** fade or wipe between title, run and shop instead of cuts.
