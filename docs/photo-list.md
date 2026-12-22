# Photo list: the "too real" late game

Late in the game, Lucky Little Dice stops being pixel art. From **stage 9**, the hearts (hands), the roll dice, the coin and your cursor turn into real things. From **stage 10**, Pip has real eyes and a real mouth. Real photos are scarier than anything drawn, and they keep the game human-made.

Until a photo exists, the game uses its own drawn "too real" versions, so nothing breaks.

Drop the photos into **`game/art/real/`** with these exact names (`.png`, `.jpg` or `.webp`).

| File | What to photograph | Tips |
|---|---|---|
| `pip_eye.png` | **One real eye**, open, looking straight into the lens. | Crop tight: just the eye and a little skin around it. The game uses it twice (mirrored for the other side), so the two eyes never quite match. Wide open and slightly wet is worse. |
| `pip_mouth.png` | **A real mouth in a big, closed-lip or toothy smile.** | Crop to just the lips and teeth. A smile held a little too long looks best: hold it for 10 seconds before you take the shot. |
| `hand_point.png` | **A hand, pointing up with the index finger** (like a cursor). | On a plain background, then cut it out to a transparent PNG (remove.bg or Photoshop's "remove background" both work). The fingertip should be at the top-left. Kept small in game. |
| `heart.png` | **A real heart.** | A lamb or pig heart from a butcher costs a few dollars. On a plate, overhead, wet, under one lamp. Crop square. (Or a CC0 photo; ask Claude to find one first.) |
| `heart_used.png` | *(optional)* the same heart, dried, grey or wrapped in plastic. | If you skip it, the game greys the first one. |
| `die.png` | **An old die**, close up, showing 2. | Bone or yellowed plastic is best. Hard side light so the pips look deep. |
| `coin.png` | **A worn coin**, straight on. | The older and more scratched, the better. Crop square. |

**How they're used:**
- Each photo is cropped to a square, scaled down and given soft round edges and grain, so it sits with the rest.
- On Pip, the eye and mouth are pasted into Pip's face with soft edges. The whole face then gets a skin pass: blotches, pores, an oily shine.

**Shooting tips:** use a phone in daylight from a window, with no flash. Keep the background plain, and send the full-size originals.

**To preview:** F9 → *Stage 10* jumps to the late game.
