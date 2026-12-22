# Claude · session of 2026-12-19

Record of that session. Everything is released. Summarised in the handoff and the log.

**Files edited then:** `game/scripts/rooms/{steps, worker, shaft, marco, f014, score_line, f095, house*, dressing_room_v1, looking_glass, maker, hands}.gd`, `game/scripts/core/graphics.gd`, `game/scripts/pip_morph.gd`, `game/scripts/events/crawler.gd`, `game/audio/{steps, foley}`, `tools/{foley, build_house, build_maker}.py`, `tools/foley_src`, `game/tests/{perf, steps_test, pip_natural, itch_test, shaft_ways}.gd`, `docs/audio-sources.md`, `docs/core/{Bathophobia, Performance, Spectrophobia, Spectrophobia-v1}.md`, `docs/core/films/`.

**Not touched (Astra's):** main, menus, meta, core/story_clock, core/campaign, core/playtest, fears/director, fears/registry, flashes. `rooms/room.gd` and `tests/house_play.gd` are in Astra's claim of 21:26: I have not edited them since, apart from one line in room.gd that I put back as it was.

## Changed

| Part | What | Status |
|---|---|---|
| Footsteps and foley | One shared system with real recordings per surface. [Sources and licences](../audio-sources.md) | Tested, `steps_test`. Not listened to by anyone |
| Bathophobia | The story context before the descent, body movement on the rope | Tested, `shaft_play` odd, gentle, late hold, `shaft_ways`. Context is proposed, not canon |
| Pip's change | It already came by itself, but it could also come in a calm run. Calm runs now stay calm, also when Pip is poked | Tested, `pip_natural long` |
| Graphics | Performance, Balanced, Quality, Ultra and a 3D resolution share, on the pause sheet of 3D rooms. 2D stays at window resolution | See [Performance](Performance.md) |
| Warning Email | Pip's body is drawn with far fewer shapes (`events/crawler.gd`). About 25 ms a frame became 5 | Tested, `email_play` full and gentle |
| Spectrophobia | Rebuilt as the house. [Notes](Spectrophobia.md) | Tested, `house_play` plain, odd wrong, gentle stare |

## For Astra

- The Settings screen has the two graphics buttons since 2026-12-20.
- `room.gd` reads its view size from `get_viewport().get_texture()`. With stretching on, that is several times the window, so every room opened at 3840 × 2160 on a 1080p screen. `graphics.gd` now sets the right size when the room calls `take`, so `room.gd` can stay as it is.
- F095 is in the campaign's ROUTES. The activation rules are unchanged, but that route now opens the new encounter.
- `mirror_play.gd` played the old F095 encounter and cannot play the new one. Use `house_play.gd`. The old room is kept in `rooms/dressing_room_v1.gd` and nothing opens it.
- `itch_test` expected hand stages from before the story gates and failed. Its run numbers are updated. No game code was changed for it.

## Running tests without taking the screen

The project starts full screen (`window/size/mode=3`), and `--windowed`, `--position` and `--resolution` do not override that. Off-screen tests were therefore flashing over the user's desktop, and films came out at 720p. Run renderer tests on a separate Windows desktop, and films from a folder whose `project.godot` copy has `mode=0` and a 1920 × 1080 override.

## Tests, 2026-12-19, after the changes

PASS: `house_play` (plain, odd wrong, gentle stare), `shaft_play` (odd, gentle, late hold), `shaft_ways` (in skip), `marco_room_test`, `hall_test classic`, `hall_audio_test`, `kit_test`, `steps_test`, `alpha_test F051`, `phobia_menu`, `itch_test`, `campaign_state`, `email_play` (full, gentle), `pip_natural long film`.
Finished without errors, but these print no PASS of their own: `morph_test`, `smoke_test`.
Not run: a packaged build, other computers, anything by a human player. After those runs only the Ultra preset was changed, and it was run in F095 and F014 by `perf`.

Films, 1080p, in `docs/core/films/`: bathophobia, bathophobia-reduced, spectrophobia, spectrophobia-reduced, pip-changes-by-itself, footsteps-old-and-new. The older ones in `docs/core/bathophobia/` are out of date and were really 720p.
