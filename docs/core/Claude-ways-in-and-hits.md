# Ways in from the table, and the hits · Claude · 2026-12-21

**The user's feedback, 21 December:** more jumpscares; needles must not block the way, freeze him instead, and loom through blur and distance, close to the eye but never there; one ending that makes sense; shadows that stand still and then leap; more in the infinity stairs; theatre seats that slam "WHAM WHAM WHAM"; every phobia comes in through the dice table's own interface, each in a different way ("don't bet on the same horse").

Status: **Tested prototypes. Not approved.** F9 only, except the boat's flood: it is part of the boat's own intro, so it also shows wherever the boat already opens. Campaign rules unchanged. New sounds are made from recordings already in the project (`tools/slam_sound.py`).

## Ways in (`rooms/ui_in.gd`)

Cut out of the picture of the player's own table, so the first frame is what was on the screen. A room answers `_way_in()` with a name. No white flashes. Escape holds it. With reduced motion there is no shaking and the sounds are softer.

| Fear | What the table does |
|---|---|
| Needles | The dots on the dice grow points towards him |
| Theatre | Panels, dice and buttons fold up and slam like seats. One light is left, on ROLL |
| Stairs | The table is inside the table, and he falls through it |
| Shadows | Low light. Five dice, six shadows. The dice go, the shadows stand up |
| Sounds | Three knocks from behind crack the board. The score panel hangs crooked, then drops |
| Shelves | The sides come in until only a slit is left. It opens on the real shelves |
| Mirror | The right half is a reflection, and it is late |
| Being watched | The dots are eyes. They look about, then all at him |
| Boat | The table fills with water while June calls. The dice float off |
| Workshop, Marco, Depths | Already came from the table: the monitor, the laptop, the 60. Unchanged |

## In the rooms

| Fear | New | Gentle |
|---|---|---|
| **Trypanophobia** | Nothing stands in his way any more. Three needles are meant for him: he is held still, the needle comes, slower the nearer it is. His eye cannot focus closer than 21 cm: it hunts, gives up, and the tip only gets bigger and softer. The third comes all at once. **New ending:** locked door, lights out, four steps behind him, the lamp comes on, one nurse, one syringe, straight to the eye, cut before contact. No tip came nearer than 8.6 cm in the test | No sudden one, no hit, stops much further away |
| **Sciophobia (F002)** | Nobody raises a hand. The shadows walk in and stand. More than two seconds of nothing. Then one is off the wall and in his face, in a quarter of a second | Light fades, soft note |
| **Apeirophobia (F051)** | First time down, the lamps go out from far below up to him, and one comes back on with somebody under it. Second, somebody runs up behind him and is not there. Third, the man ahead is gone, and stands behind him when he turns. Then twelve of him on the stairs, lights out, and they are there. The one behind the door comes for him | Lamps only, nobody close, no hits |
| **Phobophobia (F094)** | Whole rows slam. In the dark, three, nearer each time. At the end all six behind him, faster and faster. "Nothing happened." Then the seat beside him, and somebody in front of the light. It never came at the bell | The quiet version, as before |
| **Claustrophobia (F071)** | Four hits (22 December): the shelves come down on the aisle, something takes his foot in the crawl under them, somebody looks back through the gap, and at the end the shelves stand in the doorway. Words are pencilled on the shelves: small, dim, easy to miss | None |

F071 and F094 had been built without a single hit, as false security. That changed at the user's request, and the waiting before it is still there.

## Tests, 21 December

| Test | Result |
|---|---|
| `way_in_look` for all nine (table still sharp on the first frame, gone at the end), F094 also gentle | Pass |
| `trypano_play` normal / gentle / pauses (he is held in place and let go every time, nothing blocks the way) | Pass. 4 stops, 2 in gentle |
| `alpha_test` F051 / F051_gentle, `hall_fears_play` F002 normal / gentle / pause and F065, `hall_safe_play` F071 and F094 normal / gentle | Pass |
| `house_play` F095 normal / gentle, `scopo_play`, `marco_room_test`, `hall_test`, `dive_test` (45 checks), `phobia_menu` | Pass |
| `room_speed`, 1920×1080, Radeon RX 9060 XT | Needles from 144 fps, stairs from 685, theatre from 304. Slowest 1% 10.1 ms |

`mirror_play` no longer matches the mirror room and fails on old code too: `house_play` is its test now.
Not tested: a person playing any of it, headphones, another graphics card.

## Four more ways in (Prototype, 2026-12-23, Claude)

| Fear | Kind | What happens to the dice table |
|---|---|---|
| Spiders (F042) | `web` | A thread comes down on every die and lifts it away, then the button. Something sits above the table, and its legs come down round it |
| Dolls (F032) | `dolls` | New since 24 December, night (before: two huge fingers, which have nothing to do with dolls). The lamp dips, and every time more of his friends are June's dolls with their eyes shut. They open them one after the other, and stand nearer. Pictures: `tests/doll_cards.gd` |
| Heights (F013) | `drop` | The table tips, the dice slide off its edge, and he hears how long they fall. Then he looks down after them |
| Mannequins (F031) | `copy` | Everything loses its face: spots, words, Pip. Then the lights go out in halves |

Test: `way_in_look F0xx [shots|gentle] x`. The gentler version has no tilting and no falling.
