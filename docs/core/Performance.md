# Performance

**Newest, 23 December:** [no lag on the way into a fear](Claude-smooth-ways-in.md), with numbers for all 15 rooms.

## 2026-12-22 · Loading and weak graphics (Claude) · Tested on one computer

Measured with `load_cost.gd` (opening times, longest standstill, memory) and `room_speed.gd`, 1080p, Quality, one game at a time. "Weak" is the small graphics part inside this computer's own processor, used as a stand-in. No real weak computer has been tried.

| | Before | Now |
|---|---|---|
| Scopophobia opens, first time / later | 9.9 s, picture frozen for 5.8 s | 4.8 s / 2.2 to 3.0 s, longest standstill later about 0.4 s |
| Trypanophobia opens, first time / later | 8.9 s | 5.5 s / 2.7 to 3.7 s |
| Scopophobia, fast card | 91 to 154 fps | 100 to 164 |
| Trypanophobia, fast card | 113 to 274 fps | 110 to 314 |
| Scopophobia, weak | 7 fps | 18 to 23 |
| Trypanophobia, weak | about 7 fps (152 ms a picture) | 25 to 45 |

The very first opening ever still stands still for about two seconds once, while the graphics driver prepares itself. Memory did not go down.

What changed: meshes are joined on the other processor cores and get simpler far versions (`scopo_kit.bake_all`), the rooms are built over several frames (`room.breathe`), closed walls hide what is behind them, leaves come from a picture instead of being computed for every pixel (`tools/leaf_cards.py`), the hands learn the room without waiting for the graphics card (`touch.warm`), and `core/graphics.gd` `watch()` lowers the sharpness of the 3D picture step by step only when a card needs more than 21 ms. It never acts when the player chose a 3D resolution.

Same look: twelve spots compared before and after, mean difference 0.1 to 3.2 of 255, all of it things that move.

# 2026-12-19

**Tested** with `game/tests/perf.gd` on one computer: AMD RX 9060 XT, vertical sync off, one game at a time. 60 FPS needs 16.7 ms a frame or less. Every number is **mean / 99th percentile in milliseconds**. The computer was in light use during the runs. No other machine has been measured.

The 3D encounters were measured at three spots each. These tables show the slowest one.

## What was wrong

1. **3D rooms ignored the window size.** Every room was drawn at 3840 × 2160, also on a 1080p screen. They now follow the window.
2. **The Warning Email spent its time on Pip's body.** It was drawn each frame as thousands of small circles. It is now tapered shapes with round joints. Four compared pictures differ in at most 0.02% of pixels.

## Before and after

| | Before | Now, Quality (default) |
|---|---|---|
| Dice table, 1080p / 1440p / 4K | not changed | 1.6 / 2.8 · 1.5 / 2.6 · 1.5 / 2.6 |
| Warning Email, 1080p | 28.0 / 33.5 | 5.5 / 7.6 |
| Warning Email, 4K | 24.6 / 31.0 | 5.5 / 8.2 |
| Spectrophobia, 1080p | 21.4 / 23.2 | 12.5 / 20.8 |
| Spectrophobia, 1440p | 20.8 / 23.0 | 14.3 / 16.5 |
| Spectrophobia, 4K | 21.5 / 23.9 | 15.2 / 16.8 |
| Bathophobia, 1080p | 13.6 / 18.9 | 4.3 / 5.6 |
| Bathophobia, 1440p | 13.8 / 17.3 | 5.1 / 6.8 |
| Bathophobia, 4K | 14.8 / 19.7 | 6.3 / 8.6 |
| Megalophobia (M008), 1080p | 5.7 / 9.4 | 2.5 / 3.8 |
| Megalophobia, 1440p | 6.1 / 9.5 | 3.2 / 4.4 |
| Megalophobia, 4K | 7.2 / 11.5 | 3.5 / 4.1 |

"Before" for Spectrophobia is the new encounter at the old fixed 4K setting, not the old mirror room.

## Presets in the heaviest spot (Spectrophobia, the bedroom full of mirrors)

| | 1080p | 1440p | 4K |
|---|---|---|---|
| Performance (720 lines) | 8.1 / 11.0 | 8.2 / 10.9 | 8.9 / 11.3 |
| Balanced (900) | 9.7 / 12.1 | 10.0 / 12.6 | 11.0 / 13.5 |
| **Quality (1080), default** | 12.5 / 20.8 | 14.3 / 16.5 | 15.2 / 16.8 |
| Ultra (window size) | 15.9 / 40.9 | 17.2 / 17.5 | 22.9 / 26.5 |

Ultra was first 28.6, 30.6 and 38.3 ms here. Its ambient shading and shadow filtering were one step too expensive and were lowered. **Ultra still misses 60 FPS in this one spot at 1440p and 4K.** Bathophobia on Ultra at 4K is 12.3 / 15.9.

## Graphics card and processor apart (Quality, 1080p, slowest spot)

| | Card | Processor |
|---|---|---|
| Dice table | 0.1 | 1.1 |
| Warning Email | 0.5 (before: 0.6) | 4.6 (before: 25.3) |
| Spectrophobia | 11.0 | 6.3 |
| Bathophobia | 2.9 | 1.8 |
| Megalophobia | 1.6 | 1.6 |

## Still open

- Occasional single frames are longer than 16.7 ms: 4 in four seconds for Spectrophobia on Quality at 1080p, 5 at 4K. Which work causes them is not known.
- Slower graphics cards are untested. On Performance the heaviest spot has about half the frame time to spare here.
- The presets are on the pause sheet inside 3D rooms. The Settings screen still needs the same two buttons (`menus.gd`, Astra's file).
- 2D text and interface stay at the window's own resolution on every preset.
