# Every phobia, second pass · Claude · 2026-12-21

**Request, 2026-12-21:** "improve on all phobia but with Trypanophobia add more mroe more more needles". Tested prototypes. **F9 only, campaign rules unchanged, nothing here is approved.** All new sounds are synthesised or already in the project.

| Fear | What is new | Gentle version |
|---|---|---|
| **Trypanophobia** | About 27,800 needles instead of a few hundred. They cover the walls and ceiling, draw back from his head, body and hand, and close behind him. Halfway in, the torch fails and all of them have turned to his eyes. The ward ceiling grows them once the lights go. A swarm around the last lamp | No turning, no blackout, shorter and further away |
| **Apeirophobia (F051)** | The stairs go down eleven flights. Chalk tallies cover more of the walls each time round. A man goes down ahead, stops when he stops. Behind door 04 are the same stairs, and somebody in his clothes | No man, no hit |
| **Automatonophobia (Marco)** | A real arcade instead of coloured boxes: 76 cabinets, prize counter, carpet, ceiling, stools and tickets. The three machines now run once started. When it answers "Polo!", every working screen shows two eyes looking at him. Figures under dust sheets turn when he looks away | Screens flicker less |
| **Sciophobia (F002)** | "Just the five of us." Then up to eight more shadows walk in, with nobody to throw them | Three shadows |
| **Phonophobia (F065)** | Pictures on that wall swing with every knock, plaster dust falls, and one picture drops when the wall knocks first | Smaller swing, no dust |
| **Phobophobia (F094)** | Someone works the follow spot. It finds the seats that went down, shows the way, and ends up looking at him. The house is a little lighter | Dimmer |
| **Claustrophobia (F071)** | While he is stuck, a torch and footsteps come along the next aisle, stop beside him and go on | Off |
| **Spectrophobia (F095)** | Glass he has looked into and left has a handprint on it, from the other side | Fainter |
| **Scopophobia** | Eight more people at the windows of the big houses. They are never seen arriving | Same |
| **Nyctophobia (F001)** | Two small lights at eye height at the end of the torch's reach. Point at them and they shut, and steps go away. Four times at most | Off |
| **Megalophobia (M008)** | After the whale passes, something larger blocks the light from above for eleven seconds. Only heard | Weaker and quieter |
| **Bathophobia (F014)** | **Not changed.** The user asked for no large overhaul unless testers find problems | |

## For Astra

- `marco.gd` `_hall()` now builds `arcade.gd`. `BLOCKS`, collision and the sight-line boxes are the same, only hidden. The handoff once listed the amusement centre as yours and later as mine. Please tell the user if you had started one.
- `hall.gd` gained `_eyeshine` only.

## Tests, 21 December

| Test | Result |
|---|---|
| `trypano_play` normal / gentle + pauses | Pass |
| `alpha_test` F051 / F051_gentle / MARCO, `marco_room_test` | Pass |
| `hall_fears_play` F002, F065 normal / gentle | Pass |
| `hall_safe_play` F071, F094 normal / gentle | Pass |
| `house_play` normal / gentle (F095) | Pass |
| `scopo_play` normal | Pass |
| `hall_test`, `dive_test` (45 checks) | Pass |
| `phobia_menu` | Pass |
| `room_speed`, 1920×1080, Radeon RX 9060 XT | Marco 537–633 fps, stairs 746–760, theatre 333–370, Trypanophobia 143–295, Scopophobia 109–134. Slowest 1% 12.2 ms |

Tests run at a fixed step with a script playing. They show the rooms finish and leave the dice alone, not that they are frightening.

New: `arcade_look`, `moments_look` (pictures only), `tour_film` (plays F051 and Marco at a person's pace). `room_speed` also takes MARCO, F051 and F094.

Not tested: a person playing any of this, headphones, another graphics card. The dive's new shadow was only run by `dive_test`, nobody has looked at it. Known and not fixed: his hands still pass through things now and then, most in F095 ([counts](Claude-hands.md)).
