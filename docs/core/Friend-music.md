# One instrument for each friend

Status 2026-12-20: **Tested prototype.** Plays only while F9 → Collapse preview is on. The ordinary music is unchanged. Nobody has listened to it in play yet.

| Friend | Plays |
|---|---|
| Bo | Upright bass |
| Tilly | Vibraphone, answering the melody |
| Mags | Piano chords |
| Biscuit | Brushes, soft taps, a small kick |
| Nib | A muffled music box, low, now and then |
| Pip | The melody, whistled |

The table, shop and hard-round tunes keep their chords, melody, tempo and length. They are read from `music_gen.gd`, so they cannot drift apart. In the hard round Pip also has the melody in the first half, an octave lower, so the tune is never empty when only Pip is left.

Six recordings run together (`AudioStreamSynchronized`). When a friend is gone their recording fades over about five seconds and nothing else moves. Pip never stops.

- `audio.set_absences(n, mask)`: with a mask it uses the friends' instruments. Without one it keeps Astra's arrangements by number of losses.
- The slowed end-of-music piece still wins over both.
- Overall loudness is the same as the ordinary tunes (-17.4 dB on average, peaks below -2 dB). The high end is rounded off, so nothing tinkles.
- About 19 MB of source sound in `audio/friends`, compressed on import.

Made by `tools/friend_music.py`. Test: `friend_music_test.gd`. Comparison: `films/friend-music.mp4`, 3 minutes 25: everybody, then without Biscuit, Tilly and Mags, then only Pip, and the shop and hard round.

**To decide:** whether each friend has the right instrument, and whether this replaces the arrangements by number.
