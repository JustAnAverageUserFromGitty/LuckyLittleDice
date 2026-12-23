# Human moments, his breath and new sounds

Claude, 2026-12-22, branch feature/phobias-round-2. Status: **Tested prototype**, F9 rooms only. Asked for by the user ("better human momments and better auiod using mine or yours or even a mix"). Nobody has watched or listened in play yet.

## What is new

| What | Where | How it behaves |
|---|---|---|
| People fidget | `rooms/fidgets.gd`, used by `scopo_folk.gd` and `trypano_staff.gd` | A hand to the back of the neck, a hold on their own arm, a look at the wrist, a bouncing knee, a long breath out. Each in their own time. People who wait for a needle do it more often |
| They stop | the same | When they notice him, whatever they were at stops where it is, for most of a second. Then the hand sinks |
| One hears it | `worker._people_heard` | Cloth, and the breath out, from the person who does it, within 7 m |
| His hand on the wall | `rooms/wall_hand.gd` | Close beside a wall his free hand trails along it on its fingertips, and lies flat when he stands. Not every time. It comes off before a frame or a shelf. Where: the house in Scopophobia, the waiting room in Trypanophobia. Never where there are needles in the wall |
| His breath | `rooms/lungs.gd` | Twenty single breaths of the user's (ten in, ten out) instead of twelve seconds that went round. The more afraid, the quicker: 20 to 41 a minute. His chest and head move with what is heard |
| Through walls | `worker._muffle` | A sound behind a wall loses its top and keeps its bottom, slowly as he comes round the corner. Before, it was only quieter |
| A real park | `scopo/park` | Under the birds in Scopophobia. Stops when they do |
| A hospital with other rooms | `place/nextdoor`, `place/chair0-4` | People talk behind the corridor wall, chairs are pushed back. When the lights go out they stop in the middle of a word |
| Waiting people wear their own clothes | `trypano._front` | All six had the same blue before |
| Real fists and knuckles | `scopo/bang0-7`, `shock/knuckle`, `shock/answer` | The user's own hand |
| Three new screams | `scopo/scream2`, `scream3`, `screech3` | The user's own scream in front, a CC0 one behind it |

A room allows the wall hand with `feels_walls()`.

## Was there already

The director's and Gemini's lists also name arms that reach by inverse kinematics, grips made on the real surface, things fixed to the hand, breathing, a wrist that drags behind the arm, and eyes that go to a thing before the hand does. All of these were in the game (`arm_motion.gd`, `touch.gd`, `worker.gd`, `people.gd`) and were left alone.

## Why these

- People touch themselves more when they are uneasy ([Journal of Nonverbal Behavior, 2022](https://link.springer.com/article/10.1007/s10919-022-00402-9)).
- Idle movement is a quiet base with single gestures now and then on top ([Relaxed characters, GDC](https://gdcvault.com/play/1022230/Remember-to-Relax-Realizing-Relaxed)).
- What is muffled but keeps its low end seems nearer than it is ([Audiokinetic](https://audiokinetic.com/en/blog/aporia-making-sounds-for-a-ghost)).

## Tests

Run 2026-12-22 on one PC, all PASS:

- After the last change: `scopo_play` (HITS 0, CLIPS []), `house_play`, `hall_fears_play` F065 and F002, `alpha_test` F051, `shaft_play`, `real_takes_test` (eleven sounds round the player's room), `all_scripts` (212 scripts load).
- Before the knocks went in: `trypano_play` (CLIPS []), `wall_hand_test` TRYPANO (no clips) and SCOPO (two fingers touch something for one frame each), `hand_acts_test` F071 can, `hand_life_test`, `fidget_look`, `fidget_room` (up to six people at once, fastest hand 1.4 m/s), `lungs_test` (20 breaths a minute calm, 41 afraid, never the same twice running), `hall_safe_play` F071 and F094.
- `all_scripts` is new: `house_play` had found a name used twice (`_slow` in `room.gd` and `f095.gd`), which kept the bedroom from opening.

## Open

- Judging by eye and ear, by a person.
- The wrist look has no watch on the wrist.
- Sounds: [sources](../audio-sources.md). Two whale clips wait for the page they came from.
