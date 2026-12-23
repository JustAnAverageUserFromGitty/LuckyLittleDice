# The cat instrument

Status 2026-12-20, third version: **Tested prototype, on in the early game.** The user chose whichever voice is closer to MeowSynth and asked for it inside the original loops. That is the smooth one: MeowSynth is described as a plain wave with a moving filter and chorus, not a stepped one. Nobody has listened to this version yet.

## Listen

In `docs/core/cats/original_loops/`: `table_with_cat.wav`, `shop_with_cat.wav`, and `table_from_start_to_after_the_first_goodbye.wav`, the table loop four times: early game, later, just before the end of it, and after. Older comparisons stay in `docs/core/cats/`.

In the game: a new save has it. F9 → Core Tests → **Cat music** plays any amount and saves nothing.

## The cat and the story

The cat is the innocent part of the game. It sings some of the original melody. The band, the length and the loop are the original ones, so the tune is whole with or without it.

| Story | How much the cat sings |
|---|---|
| Stages 1 to 4, including the first oddities | Half of the tune |
| Stage 5 | A quarter |
| Stage 6 | Its last notes only (an eighth in the table tune) |
| Stage 7 on | Nothing |
| **After the first friend's goodbye, at any stage** | **Gone for good** |

**Milestone, approved by the user on 2026-12-20: the first friend's goodbye has been played to the end. Then the cat is permanently gone.** `CAT_LEAVES_AFTER := 1` in `friends.gd`. Why: it is the first loss that can't be laughed off, the player sees it happen, and the same tune then carries on with an empty place in it.

- Saved in the slot as `cat_gone_1`, written before the save at the end of the goodbye. The number is in the name, so a different milestone judges every save again.
- Not brought back by losing, restarting, relaunching, the shop, healing Pip, a returned friend or the false normal day. A fresh save starts with the cat.
- Astra's instrument removal is unchanged. While it removes anything, or the music is distorted, there is no cat. `collapse_test.gd` got one line that turns the cat off, because it compares against the plain tunes.
- Late rounds and the title song never had one.

## The voice

A plain soft wave goes through a filter that opens and closes on every note: "mi-a-ow". How the filter moves was measured from the user's real meow by `tools/cat_voice.py` (`audio/cat/voice.json`). No recording is in the game. `scripts/cat_voice.gd` has three settings:

- `BITS`: 32 steps in a wave, 16 heights, pitch and loudness change 60 times a second, the mouth about 20.
- `SOFT`: the same without steps, with a little chorus and breath.
- `HOW`: the first version, close to the real cat. No tune uses it now.

All have several notes at once, glides, vibrato, envelopes and tuning by themselves. Nothing loops in a held note.

In `music_gen.gd`: `note(..., "cat")` or `meow([[start, seconds, midi], ...], vol)`, and `CAT_LEVEL` for how loud.

## In the music

`cat_jazz` and `cat_shop` are `_jazz()` and `_shop()` with `cats` set: 3 half, 2 a quarter, 1 the last notes. While the cat sings, the vibraphone or flute plays the same notes at 45%. The cat stays about 12 dB under the band.

## Checked

`cat_story_test` (amounts by stage, the goodbye, shop, healing, returned friend, false normal, next run, then a second launch, a fresh save and the old save again), `cat_music_test`, `cat_voice_test`, `friend_music_test`, `collapse_test -- music`, `music_dark_test`, `music_switch_test`, `voice_test`, `f9_test`, `menu_look`, `smoke_test`. The five original tunes are byte for byte unchanged.

Not checked: how it sounds to a person, a packaged build, a slower computer.

## Source and licence

| | |
|---|---|
| Recording | [Cat Meow 8 FX](https://pixabay.com/sound-effects/nature-cat-meow-8-fx-306184/) by [SOUND_GARAGE](https://pixabay.com/users/sound_garage-47313534/), Pixabay number 306184 |
| File | `tools/cat_src/sound_garage-cat-meow-8-fx-306184.mp3`, supplied by the user, outside the game folder so it is never shipped |
| SHA-256 | `a274714673a5327107f0a8c8b267366005b58fb81b5a2f47e2a3a385409b0e60` |
| Licence | [Pixabay Content License](https://pixabay.com/service/terms/), terms last updated 20 October 2026, read 2026-12-20 |

Commercial use and changes are allowed and credit is not required. The recording may not be sold or given away on its own, in nearly its original form, and nobody may claim to have made it. So keep the MP3 out of public downloads. `first_version/from_meow_to_instrument.wav` opens with it and is for review only.

**References:** MeowSynth (knobster) is the target sound. It was used only through public descriptions: one oscillator, a filter that opens and closes on every note, envelope, vibrato, chorus. Nyasynth (a2aaron) likewise. Neither was opened, installed or listened to, and no code or sound comes from them. Somebody who knows MeowSynth has to compare.

## Five songs, 2026-12-22

Asked for by the user ("more music using that cat sound"). Here the cat carries the whole tune over a small band. Own melodies, chords and playing. The two songs the user named were read about (tempo, key, style), not copied or sampled.

| Song | | Where |
|---|---|---|
| Windowsill `sill` | bossa nova, 118, D | shop |
| Soft Paws `paws` | slow swing, 92, G | table |
| Sunday Nap `nap` | waltz, 88, F | shop |
| Two Cats on a Fence `fence` | sneaky swing, 126, D minor, a duet | table |
| Waiting Up `wait` | rainy night, straight and slow, 76, A minor | table, round 4 in a first game |

**Waiting Up** was asked for later the same day: "create a new music entirely using meowsyth, a new one, new melody, new instruments, everything, another kind of mood instead of bossa nova". Plain chords instead of jazz. It shares no instrument with the others: thumb piano, warm pad, deep bass, a small 8-bit lead, a slow beat. The rain is the user's own tap (`foley/tap_run`). A cat sits up and waits for someone. Nothing in the game says who.

They take turns with the original tunes, one step each round (`audio.CAT_SONGS`). They only play while the cat is still whole (`cat_here()` is 3), so they are the first to go when the story darkens. That is **Proposed**. After the first friend's goodbye they never return. Made by `tools/cat_songs.py` and `tests/cat_stem.gd`, played from `game/audio/meow`. Tests: `cat_story_test` first and again, `cat_music_test`. Nobody has listened to them yet.

## For the user to decide

Is the cat close enough to MeowSynth, and is the level right?
