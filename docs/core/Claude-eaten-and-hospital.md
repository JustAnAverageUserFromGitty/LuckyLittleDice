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
- **Hiding, changed after the user's test ("I would have never figured that out"):**
  1. As soon as the man runs, one hiding place is marked: "Hide  17 m", corner by corner, and its door bangs in the wind. It is the nearest one whose way does not lead past him. The line at the top says what to do.
  2. E shuts the door. Only then he comes, always to this one, running and screaming.
  3. **The door (`rooms/siege.gd`), about 15 seconds.** He throws himself at it, hammers, shakes it, tears out three boards, screams through the hole, reaches in to the shoulder, and bends the door in half. SHIFT holds it shut, a bar shows his strength. Holding all the way through is enough. Letting go for 1.9 seconds in all while he is at it, and he is in.
     **In the middle he goes quiet for 3.4 seconds.** He puts his face to the hole, tips his head in small jerks like a bird, sniffs, clicks in his throat, lays one finger after another round the board, and taps twice. Then all of him hits the door. This costs no strength.
  4. **Why he leaves: another shed's door bangs in the wind, and he thinks somebody is in there.** He stops from one moment to the next, his head goes round to it, and he walks off that way.
     **He doesn't quite believe it.** The birds come back, "...Is he gone?", and his head comes round the edge of the hole, on its side. Then the other door bangs again, his head flies round, and he runs there screaming. The face comes only the first time, and only where there is room beside the door.
     At the wrong shed he hammers, pulls the door open, steps out of its way and looks into both corners. All of that can be heard from far off, and it is the time the player has to get out. When he finds nobody he screeches, runs back to the first shed, finds that empty too, and then searches the street. If he sees the player on the way he comes at once. Whoever stays in the shed gets him again.
  5. "Not yet." until it is safe, then "Now. Get out." and the way home is marked. For six seconds his back is turned.
  A second time in the same place there are no boards left, so it is shorter. In a wardrobe he tears out the slats. Gentle version: he tries the door once and listens, then walks over to the other door and opens it, without screaming.
- **He screams (`tools/rage_sound.py`):** three screeches, two screams, three shouts, every three to five seconds while he runs. At a shut front door he throws himself against it too.
- New words, **Proposed**: "Hide.", "Hold the door", "Hold it!", "Don't make a sound.", "Not yet.", "Now. Get out.", "No. No, no, no!", "Please. Please don't.", "What are you doing? MOVE!", "...Is he gone?", "He thinks I'm in there.", "He knows." They replace the lines that said what one can see.
- **He stands farther away (the user: "when he walks just looks and sounds weird").** He turns when the player is 12 m away, not 6, stands still while the mouth opens (1.5 seconds), sets one foot back and then sprints from the first step ([how he moves](Claude-running-notes.md)). He no longer walks up. On the open grass he is at his fastest, near by no faster than somebody who runs, and slows down when he loses sight of the player. He no longer strolls away: when he has lost him he sniffs or screams, hurries from place to place, and goes on. On the last metres he can't close in on somebody who runs or stands at the lock.
- His own front door is locked. The key takes time.

## The hospital (`rooms/trypano_things.gd`)

- Signs, coloured floor lines, reception with screens and files, vending machine, water, leaflets, evacuation plan, hand gel, gloves, sharps boxes, extinguishers, linen cages, oxygen, bed-head rails, monitors, lockers, whiteboard.
- Twelve people in the waiting room and corridor, five more in the ward. Nobody looks up. When he has gone past, they do. They are gone after the lights fail.
- New lines, **Proposed**: "Hello? ...Can anybody hear me?", "Why won't anybody look at me?", "Take a seat, please. We'll call your number.", "There they are. Thank God."

## The last needle (`trypano._s_lamp`)

The point comes to his eye, the rest of it runs off at an angle. On one line with the eye it was only a dot. The point is large and blurred, the glass behind it sharp. The nurse leans in with both hands on it, he holds it with both of his, and his left hand slips.

## The camera (`rooms/chest.gd`, every room that uses `room.gd` walking)

Measured from the user's body camera footage: it rolls more than it nods, is knocked by each step, leans into turns, and never stands still. Exposure and white drift a little. The leaning edge and the black corners are gone, and a turn blurs about an eighth as much (both asked for by the user). [Detailed notes](Claude-camera-notes.md). All of it follows the camera movement setting and is off with reduced motion.

## The way in (`ui_in._eyes`, `real_eye.gdshader`)

Every pip opens as a human eye: lids, lashes, veins, an iris of fibres, a window reflected in it. They look about, find the player, and the nearest comes closer until he goes in through the pupil. Somebody stands in the reflection. With reduced motion it only comes a little nearer and fades.

## Hands (`cinema/arm_motion.gd`, all rooms on `worker.gd` and the boat)

Measured, all fingers used to close within a twentieth of a second. Now the little finger goes first and the thumb last, knuckle before fingertip, over a quarter of a second. The wrist swings a little past and settles, fingers lag behind a moving hand, a holding hand shifts its grip every few seconds, and the elbow never stands still. Running in the street, his own arms swing into view.

## Among the shelves: what has his foot (F071, `rooms/held.gd`, `rooms/long_hand.gd`)

He is pulled back, looks over his shoulder, and sees it. A hand with fingers 20 to 26 cm long is closed round his ankle. It takes a better hold, one finger after the other. A second hand comes up his leg on its fingertips, stops at his knee, and lifts one finger towards him. Then it pulls again, he kicks three times, and the fingers come off one by one. Only hands and arms are shown, the rest stays dark. The model is his own hand with the same bones, drawn out (`tools/long_hand.py`). [How fingers move](Claude-hand-notes.md). Afterwards he says "Don't turn round. Don't turn round." (**Proposed**). In the gentle version his foot is only caught, as before.

## Tests

All run on 22 December, after the last change to what they check, unless it says otherwise.

| Test | Result |
|---|---|
| `scopo_play` chase breathes (found, eaten, hides again, key, home), chase robe | Passed |
| `scopo_play` chase caught / odd, walk | Passed. Walk: before three small collision fixes |
| `scopo_play` chase gentle | Passed. No mouth, nobody eaten |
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

### Second pass, same day

Real eyes, readable hiding, looser hands, less blur.

| Test | Result |
|---|---|
| `scopo_play` chase odd / robe / caught breathes / gentle. The player follows the mark and is not told anything else | Passed, after the last edit |
| `hand_life_test` (new): order of the fingers, wrist, grip | Passed |
| `way_in_look` SCOPO normal and gentle | Passed, pictures looked at |
| `shaft_play` grips, `house_play`, `hall_fears_play` F002 and F065, `hall_safe_play` F071 and F094, `trypano_play` from=deep | Passed. They share the camera and the hands |
| `parse_all`, `escape_test` SCOPO, `doors_test` SCOPO | Passed. `escape_test` and `doors_test` ran before small edits to the marker, the top line and the E key at a door |
| `layers_test` SCOPO | The same one overlap on a far roof, left |
| `mirror_play` F095 | Fails at once: it asks for a value (`DARK`) that room no longer has. The test is older than the room, `house_play` replaced it. Left alone |
| `room_speed` SCOPO, 1920x1080 | 99 to 161 fps in the middle, on an RX 9060 XT |
| `m032_checks`, `m032_clip` (the boat uses the same arms) | Passed, nothing clips. `m032_clip` and `m032_sheet` could not start since rooms are prepared out of sight, now they wait for it |

Found on the way: at the edge of facing a door the prompt could show while E did nothing. Fixed in the street. The rooms other than the street ran before the blur was lowered a last time (two numbers in `seen.gd`).

## Not done

No human playtest, no headphones, one graphics card.

### Third pass, same day

| Test | Result |
|---|---|
| `held_sheet` F071 | Passed. No finger in his leg, none that holds him further than 1.5 cm from it |
| `hall_safe_play` F071, normal | Passed after the last change to the hand |
| `hall_safe_play` F071 gentle | Passed. No look back |
| `scopo_play` chase odd, chase robe | Passed. Holding on throughout leaves about 30% strength |
| `scopo_play` chase heard (new: a sound in the microphone after he stops) | Passed. First run failed: the scene that followed was silent. Fixed |
| `scopo_play` chase caught breathes, chase gentle | Passed, before two last sound fixes for being caught |
| `escape_test` SCOPO | 37,356 places, no gap |
| `doors_test` SCOPO | 590 tries, none bad |
| `layers_test` SCOPO | **Fails** on the known 0.04 m2 on a far roof. Nothing new |
| `hand_life_test`, `shaft_play` grips, `parse_all` | Passed |
| Speed at 1080p on one PC | Street 94 to 139 frames a second, the look back 465 |

Not tested: by a person, with headphones, on another graphics card.

### Fourth pass, same day: creepier

| Test | Result |
|---|---|
| `scopo_play` chase odd | Passed after the last change. 38% strength left |
| `scopo_play` chase caught breathes, robe, gentle, heard, and `parse_all` | Passed. Only the level of five sounds changed afterwards |
| Loudness in the film | Attack -20 dB, listening about -30, then half a second at -50, then the blow |

Not tested: by a person, with headphones, on another graphics card.

### Fifth pass, same day: why he leaves

| Test | Result |
|---|---|
| `scopo_play` chase odd, robe, gentle, heard, caught breathes, and `parse_all` | Passed after the last change |
| `scopo_play` chase fool (new) | Passed. From leaving to finding it empty: 22 seconds when the other shed is 50 m away. The player can get out after 4 |
| `scopo_play` chase stays (new) | Passed. Whoever stays in the shed is attacked again and can hold the door once more |
| Distance when the key goes in | 16 to 29 m in four runs home |
| Loudness in the film | The other door bangs at about -20 dB, with near silence after it |

Not tested: by a person, with headphones, on another graphics card.

### Sixth pass, same day: he sprints

| Test | Result |
|---|---|
| `scopo_play` chase start (new) | Passed. He turns at 12 m, stands for 1.5 seconds, is at 5.4 m/s 0.8 seconds later, one step sound per foot |
| `scopo_play` chase odd, robe, gentle, heard, caught breathes, fool, stays, and `parse_all` | Passed after the last change |

Not tested: by a person, with headphones, on another graphics card.
