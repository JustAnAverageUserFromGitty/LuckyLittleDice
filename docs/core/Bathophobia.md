# Bathophobia · F014 Fear of depths · M045 Pull the Line

**Prototype · Claude, 2026-12-19 · F9 only, not scheduled, not approved.** Open it: F9 → PHOBIAS → Bathophobia.

| Film | What it shows |
|---|---|
| [Full run](bathophobia/pull-the-line.mp4) | Dice table to dice table, with sound: score to depth, the man below, Pull the Line, the phone. Its ending still shows the removed hands, until it is recorded again |
| [Both transitions, reduced](bathophobia/ways-reduced.mp4) | The way in, the man and the way out with reduced motion. Same note |
| [Looking down](bathophobia/looking-down.mp4) | The downward look and its growing sound |

Two older films, made before the new opening, ending and sounds: [only holding](bathophobia/only-holding.mp4) and [looking down, reduced](bathophobia/looking-down-reduced.mp4).

## The way in: the score becomes a depth
About 10 seconds. `rooms/score_line.gd`. E skips it, Escape pauses it.

1. The first frame is the dice table exactly as it was. The score starts counting by itself.
2. A radio opens: "Top? Anyone on this line?" The bar changes from "points" to "metres" and the table goes dark.
3. The number leaves the bar, grows and settles on **038.0**, the last depth already written in his log. "Read me your counter."
4. Match cut: the same number, in the same place and size, is the painted counter on the winch. He lifts his head from it while the weight comes up.

It uses Astra's `director.open_room`, the room's existing own-way-in switch (`static_in`) and the room's existing picture of the table. There is no second transition system, and nothing in `main.gd` changed.

**Title:** "Bathophobia" shows only in F9 previews. `director.open_room` now tells a room whether it is a preview.
**Campaign trigger:** still off. `open_room("F014", false)` is refused, and a test checks that.

## The man below
After about five seconds of looking down, once the depth has had its effect, a man in a lit landing 20 m down calls up. The player answers twice with E. He says somebody is under him with a light, the landing goes dark, and his lamp climbs down while the view opens from 46° to about 84°. Much later, at 262 m, his voice says "It's only a little further."

He uses the father's body rig with other clothes, and his hands and feet stay on the rungs. **His words are placeholders, and who he is has not been decided.** His voice is a wordless stand-in until a recording exists.

**He must not compete with the depth.** On 2026-12-19 one exchange was cut, he was moved to after the first long look, the view narrows less while he talks, and the depth sound stays up under him. He talks for about 23 seconds, plus 14 for his exit. Whether it works is a playtest question.

## The way out: the dark, the phone, the dice
About 25 seconds. `rooms/phone_home.gd` and `pit_dark.gdshader`. It can be reused by any room with arms.

The darkness at the bottom of the pit rises: row after row of lamps, the landings, the rail, then over his eyes. In the dark he takes out his phone and dials for help. Pip answers: "I'm somebody! It's your turn." He turns the phone over, the game starts up on it, and the camera moves in until the screen is the dice table. Reduced motion is slower and quieter. This replaces the earlier hard cut, at the user's request. **Kept for playtesting.**

## The encounter
He measures a shaft with a weight on a rope, and each time it is deeper. 61 m, then 214 m, then no bottom. The counter and dial always tell the truth. During the third drop, things move and call below. The rope goes taut, a voice shouts "PULL THE LINE!", and the player can grab it. The rope burns through his hands and is gone. The sounds below stop dead. He looks at his shaking, burned palms. Then an impact, distant screams, and the way out above.

- **The rope is always lost.** The four responses (pulled, held, did nothing, grabbed too late) have different movement. There is no fail message, penalty or score.
- **Nothing below is ever shown.**
- **The supervisor's shout is a caption placeholder.** Who that person is has not been decided.

## Looking down
- Only a steep look that lands past the edge of the deck counts. The floor, rail, gauge and page do nothing.
- The longer he looks, the wider the view gets (63° to about 107°). The walls run outwards and the middle falls away. There is no closing black edge.
- Light is strongest at the rail and gone by about 92 m.
- Looking away ends it quickly. Echoes follow him for a moment.
- Reduced motion: no widening, stretch or drift. R steadies the view in the normal version.

- **He has a neck (24 December 2026, from the playtesters).** Looking down, he can look up and down as before, but only 50 degrees to either side of his chest, and the last bit goes hard. Before, the picture spun like a wheel. At the rail his chest points out over it. To turn round he looks up, or takes a step. Test: `neck_test -- F014`.
- Letting the weight down always takes his head down with it, for 2.5 seconds (3.2 in reduced motion, and slower).
- Looking down has its own sound. It starts at once and keeps growing and rising while he looks.

## Sound
**Boots, in every 3D fear:** each step is a low, heavy thud with a long echo, 15 dB quieter since the user found it far too loud and a small shake, from `room.gd`. Rooms only say what the floor is (concrete, wood or grate). Shift and reduced motion make it lighter.
**Machines:** the winch no longer ticks. Every tooth is a heavy steel clank (`tools/metal_sound.py`).
**Creatures:** throaty growls, howls, screams and wet clicking in runs. These are original sounds, not taken from another game.
**Radio, the man, the looking-down sound, the rising dark and the phone:** `tools/line_sound.py`.
No outside files were downloaded. Creature sounds (`tools/creature_sound.py`) are made from CC0 recordings already in the project: hinges, timber, boards, drawers, pipes, struck metal and a NOAA blue whale. Each exists near and far, with the shaft's echo. Wind, rope, burn and hand sounds are synthesized in `tools/shaft_sound.py`.

## Does the brake matter?
`shaft_brake.gd` works the same 61 m drop four ways.

| Player | Time | Presses |
|---|---|---|
| Brakes as the rope goes slack | 12.4 s | 2 |
| Brakes 1.5 s late | 17.5 s | 3 |
| Never brakes | 18.7 s | 2 |
| Stops every 15 m | 19.3 s | 10 |

Good timing saves about six seconds and nothing else. It gives the hands a job, but it is weak as a challenge. **Recommendation:** keep it as a physical action and watch in playtests whether anyone notices the timing.

## For Astra
- `hall_camera.gdshader` gained one uniform, `edge`. Its default leaves the other rooms unchanged.
- `room.gd` gained `static var leave_mouse`, for tests only. Please set it in tests that open rooms, so they don't take the user's mouse.
- `rooms/worker.gd` holds the pinch, crank, pencil and rope grips. `rooms/burn.gd` lays burns over the existing hand mesh. There is no second rig.

## Known weak points
- Burn rims are still a little sharp up close.
- The sleeve can glint slightly while he heaves.
- The very wide view bends the rail at the bottom of the screen.
- No one has judged fear, sound or comfort by playing it. Levels were measured, not listened to.

## Headphone check · not done yet
A person has to do this. Set the volume where the dice game is comfortable, play [the reel](bathophobia/listen.wav), then the [full run](bathophobia/pull-the-line.mp4) for balance.

| Reel | Sound | Ask yourself |
|---|---|---|
| 0:00 | Boots on concrete, wood, grate | Heavy and echoing? More than half of the concrete thud is under 60 Hz, so small earbuds may lose its weight |
| 0:21 | Winch teeth, drum running on | Heavy steel, or still tinkering? |
| 0:32 | Growls | A throat, or a machine? |
| 0:45 | Throat clicks | Wet and alive, or mechanical? |
| 0:59 | Howl, near then far | Does the far one sound deep in the shaft? |
| 1:16 | Screams, the last rush | Frightening, or painful? Turn it down if it hurts |
| 1:32 | The fall: screeching steel | Painful, or frightening? Any tinkling left? |
| 1:44 | Radio | Believable? The voice has no words yet |
| 1:51 | The man below | Far away and human? |
| 2:02 | Looking down | Does it pull at you, or just hum? |
| 2:12 | The dark rising | Heavy, or just noise? |

## Questions for the playtest
0. What stayed with you more, the man or the hole? If it is the man, shorten or remove him.
1. Did looking down pull you in, or make you feel sick?
2. Did you believe you could save the rope? Did losing it feel like your fault?
3. Did you understand why he looks at his hands?
4. What did you think was down there?
5. Did you ever time the brake on purpose?
