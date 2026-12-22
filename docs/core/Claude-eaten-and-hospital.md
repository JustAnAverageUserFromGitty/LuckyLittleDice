# Eaten, hidden, and a real hospital · Claude · 2026-12-22

**The user's feedback, 22 December:** study how a body camera moves; the man in the street needs a bloody, sharp mouth and eats him; a better chase, more buildings, somewhere to hide; needles in the dice must hit harder; no blinking, only the needle blurred; a pointing finger; the nurse must not vanish; he grabs the last needle, fails, and it goes into his eye, then a cut; the closing walls must have to do with the fear; more people and a hospital that looks like one; the last needle straight at him, and later: not dead centre, so that its depth and blur can be seen; the mouth must look natural.

Status: **Tested prototypes. F9 only.** Asked for by the user, but the result is not approved yet. Campaign rules unchanged. All sounds are synthesised (`tools/bite_sound.py`).

## Goes past two of the director's briefs, by the user's own wish

| Brief | Said | Now |
|---|---|---|
| Trypanophobia | Cut away before contact | The needle reaches his eye, then black. No wound is shown |
| Scopophobia | Nobody touches him | He is caught, held and bitten, then black. No wound is shown |

In the gentle version neither happens: the needle stops well short, the man only stands close.

## The mouth (`rooms/maw.gd`, `maw_shape.gdshaderinc`, `maw_lining.gdshader`, `maw_flesh.gdshader`)

The jaw turns about a hinge in front of the ears, and the skin of the cheeks is pulled with it. Lips with thickness, gums, palate, a tongue that moves, twelve teeth in each row in the shapes of real ones but longer and pointed, one broken. It is a face without a mouth until the chase begins.

## The street

- More houses, two of them open, lanes behind both rows, seven sheds. Neighbours stand across the road, so running straight ahead no longer works.
- **Hiding:** seven sheds and the wardrobes in five homes. E to hide, Shift to hold his breath for up to nine seconds. The man looks into the places nearby and listens. Seen going in, or breathing while he stands there: found.
- He stands still while the mouth opens, then runs, and slows down when he loses sight of the player.
- His own front door is locked. The key takes time.

## The hospital (`rooms/trypano_things.gd`)

- Signs, coloured floor lines, reception with screens and files, vending machine, water, leaflets, evacuation plan, hand gel, gloves, sharps boxes, extinguishers, linen cages, oxygen, bed-head rails, monitors, lockers, whiteboard.
- Twelve people in the waiting room and corridor, five more in the ward. Nobody looks up. When he has gone past, they do. They are gone after the lights fail.
- New lines, **Proposed**: "Hello? ...Can anybody hear me?", "Why won't anybody look at me?", "Take a seat, please. We'll call your number.", "There they are. Thank God."

## The last needle (`trypano._s_lamp`)

The point comes to his eye, the rest of it runs off at an angle. On one line with the eye it was only a dot. The point is large and blurred, the glass behind it sharp. The nurse leans in with both hands on it, he holds it with both of his, and his left hand slips.

## The camera (`rooms/chest.gd`, every room that uses `room.gd` walking)

Measured from the user's body camera footage: it rolls more than it nods, is knocked by each step, leans into turns, and never stands still. A rounder lens with dark corners, more blur in a turn, upright things lean in a fast turn, exposure and white drift a little. All of it follows the camera movement setting and is off with reduced motion.

## Tests

All run on 22 December, after the last change to what they check, unless it says otherwise.

| Test | Result |
|---|---|
| `scopo_play` chase breathes (found, eaten, hides again, key, home), chase robe | Passed |
| `scopo_play` chase caught / odd, walk | Passed, before three small collision fixes and a shorter search |
| `scopo_play` chase gentle | Passed, before those changes. No mouth, nobody eaten |
| `trypano_play` only (waiting room, corridor, needles) | Passed |
| `trypano_play` from=ward, from=deep gentle | Passed, before the last needle was turned |
| `trypano_play` from=deep odd (pauses in the middle) | Passed |
| `final_look` normal and gentle, `point_look`, `maw_look` | Passed, pictures looked at |
| `escape_test` | Street 37,356 places, hospital 4,892, no gap |
| `layers_test` | Hospital clean. Street: one overlap of 0.04 m2 on a far roof, left |
| `doors_test`, `eyes_test` both rooms, `warning_test`, `parse_all` | Passed |
| `house_play`, `hall_fears_play` F002, `hall_safe_play` F071 (shared camera) | Passed |
| `room_speed`, 1920x1080, RX 9060 XT | Street 90 to 154 fps, hospital 106 to 269 fps |

Bugs the tests found and that are fixed: all sound in the street stayed off after he was eaten, the man's and the nurse's arms crossed, the nurse's body wound up during the last needle, he could walk through the washing.

## Not done

No human playtest, no headphones, one graphics card.
