# Harder scares in every fear · 23 December 2026 · Claude

**Status:** Tested prototype. No person has played or listened to it yet. Asked for by the user: "keep improving and making everything more scary", with research and CC0 recordings before anything of our own.

## What the research says

| Finding | What the game does with it |
|---|---|
| Screams shake in loudness 30 to 150 times a second. Speech does not. The brain hears that as danger ([Max Planck](https://www.mpg.de/9323826/acoustic-signature-screams), [study](https://pmc.ncbi.nlm.nih.gov/articles/PMC4562283)) | Every hit shakes like that. Measured roughness rose from about .23 to about .34 |
| Broken, overdriven animal sounds frighten more than clean ones, also in films ([study](https://pmc.ncbi.nlm.nih.gov/articles/PMC3001365)) | The hits are built from CC0 animal and monster recordings, torn at the end |
| Something that comes nearer is worse than something that is near ([study](https://pmc.ncbi.nlm.nih.gov/articles/PMC7612677), [sound](https://www.cmu.edu/dietrich/psychology/shinn/publications/pdfs/2017/2017pnas_baumgartner.pdf)) | Bare feet run up behind him. Faces travel into the lens, they don't just appear |
| Not knowing when is worse than the thing itself ([study](https://pmc.ncbi.nlm.nih.gov/articles/PMC3439429)) | Two or three things a room, at random moments, never the same kind twice running, most of them quiet |
| Horror makers: silence and small sounds do the work, a loud one must be rare and earned ([Dead Space](https://gameinformer.com/b/features/archive/2009/12/11/feature-noises-in-the-dark-exploring-the-sounds-of-dead-space.aspx), [Alien: Isolation](https://gamedeveloper.com/design/how-creative-assembly-brought-fear-to-i-alien-isolation-i-), [jump scares](https://gamedeveloper.com/design/the-time-and-place-for-jump-scares-according-to-horror-devs)) | At most one or two loud ones a room. Four new quiet kinds |

## What is new

**The hits** (`rooms/shock.gd`, `tools/scare_sound.py`). Three of each kind, never the same twice running. As a laptop speaker plays them, eight of the nine are 0.4 to 4 dB louder than the old ones and one is about the same. After a hit the building rings on, his ears stay shut for three seconds and he hears his heart. [Where the recordings come from](../../tools/sources/cc0_scares/SOURCES.md).

**Quiet things that are in no script** (`rooms/fright.gd`):

| Kind | What happens | Where |
|---|---|---|
| `steps` | He stops walking. Somebody else takes one step more. The next time two, and nearer | F001, F002, F032, F051, F071, F094, F095, needles |
| `rush` | Bare feet run up behind him and stop. If he never turns round, something breathes there | F051, needles |
| `glimpse` | Somebody stands at the edge of what he sees. Not when he looks | F071, F094, F095, arcade, needles |
| `far` | A scream, far away. Then the whole building is silent | F001, F051 |
| `fingers` | Four long fingers lie round a corner or a door frame. When he looks straight at them they let go, one by one. Nobody is behind it | F095, needles |
| `moved` | He walks on. A thing he can no longer see is set down softly, upright, exactly where he just stood | F001, F002, F071, F095, arcade |

**Last moments that were weak:**

- **Arcade:** being caught was only heard, on a black picture. Now the mannequin has him by the head for half a second, and its head goes over further than a neck goes.
- **Archive:** long fingers lie over the edge of the shelf in the doorway and drum once. Then the hand and the shelf come together.
- **Stairs and theatre:** hands had hung like paws and the head was out of the picture. Now the face comes to his eyes and open hands close over the lens (`rooms/lunge.gd`).

**Left alone on purpose:** the boat and the shaft (shaped with the user), January 9, the park, the greenhouse, the masks. Their own moments were strong already. They still have the new hits where they had hits.

**Gentle version, or flashes off:** nobody appears, the arcade goes black at once, every hit is one soft low note.

**No stutter:** figures and scare sounds are read and made together with the room (`core/room_files.json`). Making the figure takes 19 ms.

## Tests, after the last change to the game

`fright_test` F051, F071, F094, MARCO, TRYPANO. `hall_fears_play` F002, F065. `hall_safe_play` F071, F094. `tour_film` F051. `marco_room_test`. `f032_play` play3, `f042_play` play3. `scopo_play`, `trypano_play` (whole). `story_route` (whole story). `hall_test` classic and peripheral. `fear_test` (931 checks). `all_scripts`. `lunge_look` MARCO with the gentle version. All pass.

Before the last change, which only made the sounds load earlier: `fright_test` F001, F002, F032 and gentle F002, F071, F095, TRYPANO. `story_rooms`, all 15. `f032_play` and `f042_play`, other parts. `house_play`. `hall_fears_play` F002 gentle. `hall_safe_play` F071, F094 gentle. All pass.

**Both games built again and tested as built:** all demo tests, `first_start` in both, three starts of each program. All pass. In `through` the test itself once looked for a button one picture too early and printed an error; it finished and passed.

**Found on the way:** on a computer that has never run the demo, the table stood still once for 250 to 300 ms, a few seconds after the start. It was the first window of the first house in Scopophobia, and it was there before this round. Now nothing after the start page is longer than 113 ms (`core/first_light.gd` learns the window's materials, `scopo_kit.home` is built in seven steps). The button on the start page waits up to about 8 s if it is pressed at once, only that first time. `scopo_play` and `story_rooms` SCOPO pass after that change.

## Not known

Whether it is frightening. Only a person can say, with headphones, who has not seen it before. Loudness was measured, not heard. One computer.

## For Astra

`hall.gd`: `_frights()` has two more kinds, and the two hits in `_breach` and `_reveal` choose one of three recordings. Nothing else.
