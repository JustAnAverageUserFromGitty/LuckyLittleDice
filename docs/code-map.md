# Lucky Little Dice

## Corrections and trailer · 21 December

rooms/room.gd → core/room_prep.gd loads on confirmed entry. marco and f095 sample the opening optics before _begin. looking_glass waits for step. core/campaign excludes hidden preparation. tapes.presented owns per-slot presented_records, menus handles last-page text and meta handles archive delivery. core/collapse checks the evidence. core/pantry.deal and main._item own the trial partner offer. tests/discovery_test (then restore), stage_perf, stage_checks and dice_study offers cover these paths. See [measurements](core/Corrections.md). [Trailer unit](../promo/trailer/README.md) is outside game, including captures, score, edit and review.

## Stability · 21 December

See [trigger map, measurements and test limits](core/StageAudit.md). pip_touch.gd owns gesture_length, contact and release. pip_morph.gd arbitrates scratching and resets touch. pip_alive.gd shares ordinary fixation. desk_pip.gd owns pending native visits and borrowed fullscreen. rooms/marco.gd caches synthetic effects. tests/stage_checks.gd exercises interruption, contact, gaze and native alpha. tests/stage_perf.gd extends campaign_soak. Use fixed FPS 30 and arguments 5 profile, optionally contact for grip frames or settle for restored profiles. tests/dice_study.gd -- isolate prints comparisons without writing the previous JSON. Use disposable .wipe-check/core profiles.

## Dice alpha · 20 December

main.gd owns roll speed, impact, score display, F9 debug guard and shop context. rules.gd feeds scoring. core/builds.gd owns trial prices, flags and charges. core/pantry.gd owns expansion offers, synergy labels and scoring. See [item study](core/DiceAlpha.md) for tests/dice_study.gd and dice_alpha.gd. tests/alpha_probe.gd covers synthetic save, benchmark and notices. Use tools/alpha_build.ps1 with game/export_presets.cfg for [isolated release](core/AlphaReadiness.md).

## Collapse of Friendship · 20 December

F9 menus._experiments → Collapse preview enables friendship. main.do_score offers a cue after generic scoring. main.say / say_more cancel pending cues. friends._process ticks core/collapse.gd after friendship. friends.die calls begin / finish around the existing visual. In the experiment only, friendship.response yields Pip's lines and choose_ritual retires resolved pairs. collapse_v1 in hz.answers stores stage, copies, left_N and rest_i:j, separately from friendship_v1. Mask is derived from actual gone + died seats. props.group_tex caches by mask. audio.set_absences / _arrangement render through music_gen.render on a worker. No new audio cache files. [Review and hooks](core/Collapse.md). tests/collapse_test write then read with one disposable profile, live and music separately.

## Friendship · 20 December

Tested prototype behind menus._experiments → Friendship preview. main.do_score observes the result before held dice clear and queues only after generic commentary. main.say and say_more preempt. friends._process ticks core/friendship.gd, friends.die emits departure via leaving. remember/reset use hz.answers.friendship_v1 with sorted seat keys and Pip line IDs. Keep PIP indices stable. choose_ritual uses completed goodbyes and shared scores. No scoring or progression credit. [Review and Claude hooks](core/Friendship.md). Isolated tests/friendship_test modes baseline, live, tip and capture. Run tests/friendship_memory write then read in separate processes sharing a new disposable profile.

## First memory · 20 December

Debug Campaign test only. core/campaign.opening, introductions, intro_wait and introduce read the slot's photo, existing arc._love and friends.talk markers, and cumulative scored hands. story_clock.present preserves unspent credit during the introduction. settled_opening covers rapid rerolls, opportunity/decide handle Later and Skip. First visit no longer uses meta._hall_due. The actual workshop launcher still uses campaign.launching. Later rooms use the normal variable reserve. [Results and controls](core/FirstMemory.md). Run tests/first_memory and campaign_route trial study intro with fast keep, average or slow on disposable slots.

## Experimental director · 20 December

[Pacing trial](core/PacingTrial.md). F9 Campaign test binds flashes.trial_begin / trial_end. flashes.beat caps the atmosphere budget and _dread_tick counts focused relief. arc and props use incidental. friends and arc use story_beat. story_clock.essential protects upcoming discoveries. campaign.window and opportunity govern major access, with cooldown_blocked_boundaries in the report. Test pacing_trial plus campaign_route trial [study] [keep] on disposable data.

## Pacing diagnostics · 20 December

Debug F7 in play toggles flashes._input → core/pacing_probe.describe every 200 ms. Shows shared gates, autoplay, puppet, campaign candidates and separate Pip routes. Beat caller and last major caller are session-only stack labels. Keep the read-only limits check aligned with fears/director and campaign.candidate. Avoid prefs() in inspection because it repairs saves. Verify with tests/pacing_probe.gd on disposable profiles.

## Campaign stability and playtest metrics · 19 December

- [Sprint 002](core/Sprint002.md) records the stress test, character bridges and scope of automated coverage. rooms/room._fear_title creates title nodes only when a title is requested. Keep the F014 story path in leak regressions because its F9 preview has a title. Graphics.take owns viewport scaling. _walk_motion controls shared camera sway, bob and lens lag.
- core/campaign owns the scheduler and exports the report. core/playtest measures frame gaps and transitions, records delayed milestones and owns the opt-in feedback panel. menus._experiments exposes it to F9. A new slot resets pending measurements, and comments only enter the slot on explicit submission.
- tests/campaign_soak runs rendered lifecycle or viewport timing samples. tests/objectives inherits house_play for the current Spectrophobia flow. Its full mode runs campaign_route.drive with an objective driver for the five rooms. It accepts available memories manually through the test campaign. Use the separate campaign_sprint test for opportunity timing, interruption, feedback and skip coverage. Never run fixtures on player profiles.

## R004 campaign maintenance · 19 December

- [Test results, reproduction and limitations](core/Campaign.md). Default progression runs from main._end_run → legacy_story → srun → arc_stage → core/story_clock.unlocked_stage. Raw credit offers discoveries, the gated stage controls deterioration. Never use the capped stage as the eligibility test for the prerequisite that lifts its cap.
- arc.group_photo stores answers.group_photo, arc.admit stores meta admitted. meta.run_event owns fakeend and devlog prelude cancellation via run_token. Credits commit after return and Maker log at archive open. The two clocks read the same discovery flags. Experimental data stays at horror.answers.m013. Saves go through main._save/_load and horror.to_dict/from_dict.
- fears/registry.CAMPAIGN and campaign_rule explicitly authorize launch routes and dice follow-ups. fears/director.campaign_entry checks the channel and switches. meta._hall_due owns workshop readiness, main._dive_shop checks shop conditions and marco_offer.due handles the offer. Generic open_room uses preview for unscheduled studies. director.room_result, book, owed and resume handle outcomes and the unpaid dice round.
- [Campaign test and arc audit](core/Sprint.md) · menus._campaign_check enables core/campaign.configure for this debug session. main.new_run binds the slot, do_score calls scored, core/story_clock.tick spends credit safely. campaign.sync reads evidence independently of hand credit. campaign.data lives in horror.answers.campaign_test_v1. Keep non-test slots and global preferences separate.
- M039 · Default flashes.big_ok uses big_at in wall seconds. Under the switch, campaign.window and opportunity use a persisted active-board deadline. reserve resamples after a major start. meta._launch_desk delegates only in the experiment. campaign.launch scopes temporary permission to the selected route. director.opened/room_result and main.open_dive connect starts and outcomes. No new registry.CAMPAIGN approvals. For a new study review tags, prerequisites, entry point, return and skip before adding any debug route.
- menus._experiments exports campaign.report locally. Regression scripts are tests/campaign_sprint (also rooms and rooms cancel), campaign_state and campaign_route (study, study keep extended). tests/pace_compare is a separate timing model.

- **Natural progression** `arc.on_new_run` queues the photo and admission only on the normal route. `_discovery_tick` waits for quiet, with an empty-hand fallback. M013 remains separate. `tests/campaign_route.gd` drives fast score or `-- keep` through natural play after onboarding. `tests/pace_compare.gd` compares synthetic M039 opportunities without firing events.

- **M044 · Tested prototype** `rooms/hands.gd` retains fold and reach. articulate takes index through little in a Vector4 and a separate thumb. `rooms/hand_contact.gd` takes one Marker3D per grip. Pose props first, solve once per hand at the same time, freeze the caller's clock during pause. A false return means missing or unreachable contact. Keep the object supported until both hands are ready. See `tests/hand_study.gd` and [footage](core/hands/Contact.mp4).
- **M042 · Tested preview** `pip_morph._shown` suppresses the board overlay on the title. `title_portrait.gd` is exercised only by `tests/title_preview.gd`. After handoff review `menus.show_title`, `_weather`, `_pick_file`, JUN timeout and F9 home together. The current selection reaction uses button rotation. Preserve it if changing styling.

Goal: itch.io demo first, then consider Steam based on reception. Preserve the shift from cute pastel pixel art to psychological horror.

Godot 4.8 per README. Paths below are relative to game/. project.godot launches main.tscn with scripts/main.gd. Script names below omit .gd.

## Fast lookup · 2026-12-18

- **R004 · Tested prototypes** F9 → FEARS → Mirror / Shaft / Stairs. `fears/registry.gd` lists STUDIES, `dev_panel.gd` opens previews, `director.open_room` rejects non-preview or avoided entries and `_study_return` holds temporary lines. `rooms/alpha_room.gd` shares materials, lighting and the existing room loop. `f095.gd` reflects the room via an off-axis camera, `f014.gd` keeps cable length separate from the shaft and drives the optional abyss uniform in `hall_camera.gdshader`, `f051.gd` recycles the flight and tracks chalk.
- **M039 · Major sequences** `events/events.gd` (`main.events`: `ready_for`, `play`, `cancel`, `finished`) plays one scene from `events/catalogue.gd`. A scene extends `events/event.gd` (own clock, `wait`, `glide`, `say`, pause, leave): `happier`, `closer` + `breath`, `turns` + `june_room`, `count`. `pip_face.gd/.gdshader` is Pip from drawn to skin, with `eyes` separate from `real`. `pip_live.gd` (`events.live`) lays only the eyes over the sprite during play. Tests `events_play`, `events_live`, `events_menu`, `events_cost`. F9 → M039.
- **Hits and unseen things** `rooms/shock.gd` (silence, then one hit, for any 3D room), `tools/shock_sound.py` → `audio/shock/`. The hits themselves are from `tools/scare_sound.py` (CC0 recordings, `variant()` picks one of three). A face and hands into the lens: `rooms/lunge.gd` (F051, F094, `face`), `marco._seize`, `f071._snatch`; pictures with `lunge_look -- ROOM x`. `rooms/f002.gd` (Sciophobia: bodies that only cast shadows) and `rooms/f065.gd` (Phonophobia: the player's own knocking rhythm) both extend `rooms/house.gd`. Test: `hall_fears_play -- F002|F065 [gentle] [stare] [pause] [film]`. Stills: `hall_rooms_look`.
- **Dares, cups, sealed box** `dares.gd`, `cups.gd`, `sealed_box.gd` (main.dares / cups / box; `main.hush` below 1 takes the music away). New charms, stickers and treats in `rules.gd`, their context in `main._evaluate`. F9 → NEW ON THE TABLE. Tests: `table_new_test`, `table_toys`, `charm_balance`. Film: `film_table`
- **Fears without a hit** `rooms/f071.gd` (Claustrophobia, everything hangs on `gap`) and `rooms/f094.gd` (Phobophobia, `seat()`), shapes in `rooms/forms.gd`, sounds `tools/rooms_sound.py`. Test: `hall_safe_play -- F071|F094 [gentle] [pause] [speed]`. Report: [False security](core/Claude-false-security.md)
- **Walking, body, things, way, transition (every 3D room)** `rooms/gait.gd` (weight, breath, `startle`), `chest.gd` (the camera on his chest), `own_body.gd` (what you see looking down, and his shadow: `tools/head_shade.gd` makes its head), `loose.gd` (physics props; a room fills `_loose_things()`), `guide.gd` (a room answers `goal()`; H asks. `now`, `name`, `via` in a goal: marked at once, corner by corner. `task()`: what to do this moment, at the top), `crossing.gd` (table to room and back). `ui_in.gd` (what the table itself does on the way in: a room answers `_way_in()`; look with `way_in_look -- ID shots x`. Human eye: `real_eye.gdshader`). `../cinema/arm_motion.gd` (his arms and fingers, `hand_life_test`). Tests: `hall_walk_look`, `hall_body_look`, `hall_loose -- ID`
- **Pip's hands** `paw.gdshader` + `paw_pose.gd` (finger joints and poses), `paw_arm.gd` (two bones). Used by `pip_touch._hands`, `pip_morph._limbs`, `round_wipe._arms`, `edge_pip`. Pictures: `alive_hands -- RUNS [wounds sewn]`
- **Pip takes the cursor** `cursor_grab.gd` (`main.cursor_grab`), `pip_touch._grab`. **Open wounds** `pip_wound.gd`. **Wipe routes and sounds** `round_wipe.gd`, `tools/wipe_sound.py`. Tests: `cursor_grab_test`, `wound_look`, `wipe_ways -- ROUTE|odds`, `edge_shape_test`. Report: [Movement and Pip](core/Claude-movement-and-pip.md)
- **Spectrophobia** `rooms/f095.gd` (the story of the scene, by stage) extends `rooms/dressing.gd` (furniture, materials, paired lamps) extends `alpha_room.gd`. `rooms/looking_glass.gd` is the reusable mirror: one-sided objects, late replay, changes made out of sight. Shaders `looking_glass`, `joinery`. Models `tools/build_dressing.py`, drawing `tools/june_chair.py` → `assets/dressing/`. Test: `mirror_play.gd -- F095|F095_gentle [look|film|odd]`.
- **The father from outside** `rooms/maker.gd` (movement), `tools/build_maker.py` → `assets/night/maker.glb`, `maker_skin.gdshader`, `maker_eye.gdshader`. Used by `rooms/f095.gd`, where `reach_for` and `work` run the player's own hands. Tests: `maker_cost` (speed), `clown_look` (mannequin feet).
- **Shorter dive** `menus.short_dive_test` → `out_of_reach.TIDE`, `_drift`. Time it with `swim_tour_test -- leg=all tide`.
- **F9 phobia buttons** `registry.PHOBIAS` (the list), `menus._phobias`, `play_phobia`, `_open_phobia`. Test: `phobia_menu -- shots`
- **F014** `rooms/f014.gd` (play, man below, sound) on `shaft.gd` (the place) on `worker.gd` (hands). In: `score_line.gd`. Out: `phone_home.gd` + `pit_dark.gdshader`. Rope: `rope.gd`, burns: `burn.gd`, the man: `man_below.gd`. Tests: `shaft_ways`, `shaft_play`, `shaft_aim`, `shaft_brake`, `shaft_cost`
- **Footsteps in every 3D room** `room.gd` → `_footfall` → `_boot`, `_boots_on`. A room sets `ground`. `preview` is true when opened from F9
- **Clicking Pip** `pip_touch.gd` (`main.touch`: list, choice, gestures, paws), `pip_faces.gd` (more drawn faces), `beats.gd` (length of every pause in `main.say`). Test: `pip_touch_test`. `events/others.gd` is the "Like the Others" prototype, test `others_play`.
- **Pip's living face** `pip_alive.gd` (`main.alive`: moves whichever Pip is on screen, `rect()`: table, start screen, opening questions; feelings, gaze, blinks, speech, posture, stillness, contradictions, `imitate`, later events in `ODD`). Shaders: `pip_drawn` (drawn), `pip_alive` (wounded, healed), `pip_head` (three last designs), `pip_still` (other pictures), `pip_pose.gdshaderinc` (body), `events/pip_face` (tape 032 final). Tests: `alive_test`, `alive_speed`. Films: `alive_films`.
- **Cat instrument** `cat_voice.gd` (the singer), `music_gen._sing` inside `_jazz` and `_shop`, `audio.set_cat`, `cat_here`, `friends.cat_left` (how much, and the saved milestone), `tools/cat_voice.py` → `audio/cat/voice.json`. Tests: `cat_voice_test -- notes`, `cat_music_test`, `cat_story_test -- first` then `-- again` in the same profile
- **Piano farewell** `tools/farewell_piano.py` → `docs/core/farewell`, then `--game` → `audio/farewell/piano.mp3`. `audio.farewell_start`, `farewell_stop`, used by `endings._away` and `_listen`. Test: `farewell_test`
- **Friends left behind** `friend_acts.gd` (`main.friend_acts`) acts out signals from `core/friendship.gd` and `core/collapse.gd`. Test: `friends_play`.
- **Goodbyes** `events/goodbye.gd` (shared), `goodbye_{door,mirror,error,window,board}.gd`, sounds `tools/goodbye_sound.py` → `audio/goodbye`. Test: `goodbye_play`.
- **Friends' instruments** `audio.set_absences(n, mask)`, `_band_levels`, `tools/friend_music.py` → `audio/friends`. Test: `friend_music_test`.
- **Loading and speed** `room.breathe()`, `scopo_kit.bake_all`, `touch.warm`, `graphics.watch`. Tests: `bake_test`, `load_cost`, `room_cost`, `room_pics`. See core/Performance.md.
- **Graphics presets** `core/graphics.gd`, buttons in Settings and on the pause sheet. Footsteps: `rooms/steps.gd`.
- **M041** `events/email.gd` (scene), `email_pane.gd` (windows), `crawler.gd` (Pip outside), `scare_face.gd` (plays rendered frames). Test: `email_play`
- **A/B** F9 → Core Tests → Workshop peripheral or Marco echo relays. Both off by default. See `hall._periphery`, `_reveal`, `rooms/marco._aligned`, `_direction`. Use `hall_test -- peripheral` vs `classic`, `marco_room_test`, `alpha_menu` and `alpha_test -- F014|F051|F095|MARCO` (append `_gentle` to F IDs for reduced routes). Renderer required. See [R004 evidence](core/Release004.md).

- **Core prototypes** Load a slot, F9 → Core Tests in the right column. Four independent switches start off each session. Use a disposable profile. Turning a switch off does not undo recorded discoveries or purchases.
- **M013/M026** `core/story_clock.gd` owns the experimental per-slot ledger in `hz.answers.m013`, active time, calm window and discovery order. `main.srun` selects it or `legacy_story`. `arc` handles the photo and admission, `pip_morph` commits the stage at the change, `meta` records fake credits and the Maker archive. The base route is still run-led. `spiral.signal_change` and `audio.mix_change` provide M027, with six F9 previews and a distortion slider.
- **M017** `core/builds.gd` has cards, price schedule, first-hand spend, chain and roll carry. `main._evaluate` supplies the same context to previews and scoring. `rules.calc` resolves each candidate. New cards and price steps require the shop switch.
- **Rooms** `rooms/room.gd` handles Esc/P and L for F001 and Marco. `workshop_tasks.gd` owns directional hints (H). M032 has its own input path. `marco_offer.due` and `main._dive_shop` consult `clock.encounter` independently. Neither needs the story clock switch.
- **Tests** Standalone `tests/core_sim.gd` and `tests/core_live.gd -- play|calm|later|shop|entry|fx`. Give each live run a fresh APPDATA and LOCALAPPDATA under `.wipe-check/core/`. Use the renderer for entry and later. [M027 preview](core/Changes.mp4).

- **M032 · Prototype** `main.open_dive` loads `scripts/cinema/out_of_reach_intro.gd` over the original room. Set `story/m032_intro=false` to select the original. No change to campaign timing. `boat_take.gd` owns the shot tracks and `sequence.gd` owns cues, audio, pause and skip. `june.gd` is June in all of it (built on `rooms/people.gd`), `overboard.gd` everything after the splash, `morning.gd` the ending on the boat, `wood.gd` the planks ([notes](core/Claude-boat-June.md)). `june_actor.gd` is the old doll, only for the old room. `ocean_audio.gd` handles swimming and calls. `tools/m032_rig.py` and `tools/m032_stage.py` build `assets/m032`. Use `tests/m032_checks.gd` and `tests/m032_preview.gd -- live|skip|reduced|movie` with disposable profiles only. `cinema/storm.gd` holds the weather. It moves the sea and rain by the inverse of the boat's roll, pitch and heave, and mixes roof and open rain. `rain.gdshader` draws the streaks. `tests/m032_clip.gd` checks that the father and June never pass into the set. `tests/boat_wait.gd` times the way in, `tests/run_feet.gd` checks that running feet hold. `tests/june_gait_shots.gd` renders the old doll's gait. Dive flares: `rooms/dive/flare.gd` (cap, strike, sounds, burn-out) and `out_of_reach.gd` `light_flare`/`_strike`/`_flares` (left hand holds, right hand strikes); `tests/flare_strike_shots.gd`. `tools/make_storm_flare_audio.py` rebuilds the storm and flare WAVs. [Review and source notes](m032/README.md).

- **Bodycam** `rooms/bodycam.gd` + `bodycam.gdshader`: reusable optics. Profiles are low_light, underwater, handheld, natural and clean. `attach(room, profile, menus.bodycam)`, `use(profile)`, `steer(target_angles, velocity, dt)`. Player options are saved in `menus.bodycam` (shake, distortion, blur, grain, beacon).
- **Underwater look** (`rooms/dive/`):
  - Water: `water_absorb` (per-colour absorption by distance) and `water_scatter` (fade into the water colour) are camera quads. `night_sea.gdshaderinc` holds the shared sea colour for the sky and the scatter quad.
  - `wreck.gd` builds the scale hierarchy. Its `landmarks` dictionary holds `ship`, `sailing`, `machinery`, `statue` and `perched`.
  - Materials: `steel.gdshader` is scan-based painted steel. `aged.gdshader` ages imported models; `kind` 0 is wood, 1 steel, 2 rope.
  - `set.gd` has `strobe()`, the snow, dust and sediment fog. `assets/ph/` holds the Poly Haven CC0 assets.
- **M008** `main.gd` → `_dive_shop` (optional integer ProjectSetting `story/m008_shop_round`, default 0, or F9 test gate) → `open_dive` → `rooms/dive/out_of_reach.gd`. F9 jumps live in `menus.gd`. The normal table stays frozen until the shared room kit restores it. A completed story entry records hz.answers.m008_complete. Previews do not. Use `lines.gd` for timings, `set.gd` for models, `shark.gd` for the fixed pass and `sound.gd` for the five single-play cues. Run Blender in background with `--factory-startup --disable-autoexec -P tools/build_dive.py`, then import in Godot. Original models and audio reuse the CC0 materials, hand and foley credited in night-assets.md and fear-resources.md, with geoneo0's CC0 whisper credited in game/assets/sounds/whispers/CREDITS.txt.
- **M008 tests** Run `tests/dive_test.gd` with a renderer and APPDATA isolated under `.wipe-check/m008/`. Use `--fixed-fps 30` for the accelerated route. The test writes disposable screenshots and hull.wav. In the live M032 route Esc/P pauses and Enter is ignored while paused. The original fallback handles Esc as leave.

**Implemented** in the current source. Search these symbols under `game/scripts/` before reading whole files. Runtime status and approvals live in AI_HANDOFF.md.

| Symptom | Follow this path |
|---|---|
| No opening questions | `menus.gd` calls `opening.due()` → `opening.begin(_after_opening)`. In `opening.gd`, check unfinished preferences, either started or played ≤ 1, and tour off. Check `fears/director.gd` → `prefs()` before blaming save deletion. |
| First sound check | `main._ready` loads settings before `use_mic_settings`. `menus._after_opening` checks global `mic.asked` after the per-slot questions. Opt in → `mic_test.open(true)`. Skip, M or Esc keeps the mic off. True wipe removes settings and slots. Run `tests/onboarding_test.gd` under a fresh isolated APPDATA inside `.wipe-check/onboarding/` with separate launches for seed, return, reset, clean and calibrated. Use a separate fresh profile for keyboard. |
| Workshop missing or repeating | `meta.gd` → `desk_transition` checks `resume()` first. Fresh entry via `_hall_due` requires round 10, no tour, no `water_break_seen` and `allows("F001")`. Follow `_start_hall` → `_hall_done` → `room_result`. Preview returns before progress changes. |
| Dark round missing after returning | `fears/director.gd` tracks room and dice separately. Completed or skipped rooms can start an owed rule. `abort()` leaves it owed, `resume()` checks eligibility and `modifier.gd` → `resume_round()` (default 10). `round_over()` records dice completion outside practice and guards the deferred callback against save changes. |
| Hidden die leaks or wrong score | `main.gd` → `shown_face` masks values. Compare `before_roll`, `rolled`, `click`, `on_score` and both `fears.bonus` calls (preview and award). Check `preview_text` for hidden dice. Darkness timing and crickets live in `fears/f001.gd` → `begin_silence`, `_crickets`. |
| Wrong room behavior | Shared `rooms/room.gd` handles `_fear_title`, `_subtitles` and `_footfall`. Its `_skip` is an intro hook, not a whole-room skip. Workshop lighting, monitor and Listener use `hall.gd` → `_side_light`, `_zoom`, `_listen`. For MARCO start at `marco_offer.gd` → `due()` and see the separate prototype notes below. |

## Where to start

- `game/scripts/notebook.gd` selects two moves from round 2 onward. Q and W each work once per round. Moves change face indices, preserving stickers. The third distinct move unlocks tape 014. `main.gd` owns throw cancellation and the per-hand reroll history reset.
- `game/scripts/album.gd` adds an optional four-pair memory puzzle to shops from round 2. Each completed page adds one roll per hand next round. Five pages and the notebook discoveries persist in `hz.answers`.

- main coordinates _ready, _process, _draw. Search by function name with `rtk rg -n "func do_score" game/scripts` from the repository root.
- Run lifecycle in main includes new_run, start_round, do_roll, _roll_anim, _roll_done, do_score, reroll_shop, next_round, _end_run. Persistence entry points are _save and _load.
- `main.weighted_face` applies owned weights before replacement rerolls. Shop rotation features weights on odd rounds and a scaling charm from round four. `rules.gd` supplies the score curve and bonuses.
- `meta.desk_transition` launches Dad's desk only on Round 10. The water_break_seen flag records completion separately from older saves. `hall.gd` snapshots the game viewport onto the monitor, manages the first-person camera, restores input and returns to the table. `hall_surface.gdshader` shades scanned masonry, timber and concrete. F9 → Dad 3D previews without marking the chapter complete. Hold Shift or right click to steady the beam. The listener relocates in darkness and tracks movement.
- Run Blender in background from the project root with `--factory-startup --disable-autoexec --python tools/build_night.py` and again with tools/build_break.py to rebuild the ten GLBs in `game/assets/night`. See `docs/night-assets.md` for sources and `game/tests/hall_audio_test.gd` for the isolated stereo mix test.
- `game/tests/hall_test.gd` requires the disposable .wipe-check profile and a renderer. It exercises the shop, walk, scare, monitor return, room and first Maker memory. The test checks the fear title's appearance and fade.
- Desktop uses Forward+. Run `tools/workshop.py` after the base models for long_structure, workshop, blackout_cloth and rigged shroud. `workshop.gd` provides atmosphere, motes, light projection, June’s drawing and material wear. `hall.gd` owns _zoom, _fabric, _listen, _rush, _tilt (nine-bone animation) and _breach. Bracing reduces footfall noise. Stop in the silence. F9 → Dad 3D previews. E or left click at cup and desk. V toggles the selected tape preset and clean. menus.camera_filter persists Clean, Tape or Worn tape. Reduced flashes starts clean.
- `workshop_audio.gd` owns room-dependent reverb, early reflections, door hysteresis and prop entries. Gate Z values are -6 and -16.2. The workshop arrival limit is -20.03. `tools/room_sound.py` builds the audio cuts. See fear-resources.md for inputs, scare-direction.md for 100 design notes. f9_test.gd checks camera preference, dev input, menu bounds, reduced flashes and preview cancellation in a disposable profile.
- rules covers scoring, charms and stickers. powers handles friend abilities, friends handles their stories, smack handles Pip intervening after losses.
- main._input routes F9 to menus.toggle_dev before focused controls. Title offers file selection and confirmed wipe. Loaded files have full tools. Standalone phobias/pip_lab.gd has its own F9 practice panel. tour previews story events.

## Fears (3D rooms and their dice rules)

- `scripts/fears/director.gd` (`main.fears`) runs the active fear, keeps hidden dice, handles 3D results and saves progress in `hz.answers.fears`. `main.gd` only calls its hooks.
- **Add a dice rule:** create `scripts/fears/f015.gd` extending `modifier.gd`. **Add a 3D room:** create `scripts/rooms/f015.gd` or `.tscn`. `registry.gd` finds both by name. Names and tags come from `phobias/catalogue.gd`.
- **Room interface:** `start(main)` opens it, and `signal done(result)` fires once at the end, after mouse, sound and `main.process_mode` are restored. The result is `true`, `false`, an outcome (`completed`, `skipped`, `cancelled`) or `{"outcome": ..., "data": {...}}`. The data reaches the dice rule as `modifier.data`.
- Only F001 is triggered by normal play, in `meta.desk_transition`. Others open from F9 until a trigger is designed.
- Use `main.shown_face(i)` for anything that shows a die, so hidden dice stay hidden.
- `steady.gd` holds the Steady settings. F9 → FEARS tests any rule, room, result or setting.
- Run `tests/fear_test.gd` headlessly. Run `hall_test.gd` with `--fixed-fps 24`, because part of it counts frames.

- **3D room kit:** `scripts/rooms/room.gd`. A new room extends it and fills in `_title`, `_build`, `_frame` and `_press`; the header shows how. It handles static in and out, title, dialogue boxes, `offer()` prompts, `say()` lines, mouse, walking, footsteps, sound, `shadow_only()` monsters, and giving control back. `tests/kit_room.gd` is the smallest example.
- `rooms/lurker.gd` plays footsteps the player never sees. Call `lurker.update(self, dt)`.
- The workshop (`hall.gd`) is built on the kit. It keeps only its set, the monitor zoom, the Listener and Dad's jobs (`workshop_tasks.gd`).
- Run `tests/kit_test.gd` and `hall_test.gd` after changing the kit, since every room depends on it.
- The Listener is on render layer 2, and every lamp skips that layer, so it stays a silhouette. The kit sets this for lights made in `_build`. Lights added later must do it themselves.

- **Player answers:** `scripts/opening.gd` asks five questions on a new file, then offers 24 more. Answers live in `hz.answers.prefs`. `main.fears.mode(id)` gives `standard`, `gentle` or `avoid`, using the topic tags in the catalogue. `main.fears.deep()` is true after 20 long answers.
- Rooms and dice rules get `mild` and `deep`. A fear needs a listing in `registry.gd` `GENTLE` once it has a gentler version. Until then, "gentler" leaves it out.

- **Microphone** `scripts/voice_input/microphone.gd` is `main.mic`. It is opt-in and only live between `open(words)` and `close()`. Signals include `word`, `sound_started`, `sound_ended`, `rhythm`, `level_changed`, `voice_changed`, `device_error`, `calibration_*`. Settings use `to_book()` and `from_book()`. See `calibration.gd` (four stages), `voice_effects.gd` (presets and howl guard), `mic_test.gd` (Pip sound check). `words.gd` runs `bin/vosk/VoskListener.exe` (Vosk), falling back to `bin/WordListener.exe`. Sources are beside them. M008 requires mic and monitoring opt-in and opens no word recognizer.
- **Long hands (F071):** `rooms/held.gd` (the look back, his leg, both hands), `rooms/long_hand.gd` (grip, fingertip walk), model from `tools/long_hand.py`. Test `held_sheet`.
- **The man at the door (Scopophobia):** `rooms/siege.gd`, times at the top. Why he leaves, the other shed: `_pick_decoy`, `_wind`, `_fooled`, `_not_there` in `rooms/scopo.gd`. Doors in pieces: `h.wreck` in `rooms/scopo_town.gd`. Sounds `tools/rage_sound.py`, quiet ones `tools/ear_sound.py`.
- **Father's arms:** `rooms/hands.gd`, model from `tools/build_hands.py` (run with Blender on the Human Base Meshes bundle), shaders `rooms/skin.gdshader`, `rooms/wool.gdshader`.
- **Voice in a 3D room:** return words from `_words()` and handle `_heard(word, source)`. The M key sends the first word.
- **Marco detection** · `rooms/marco.gd` uses `_in_view` for camera rays against cabinet geometry, `_polo` and `_thud` for spatial sound and mic suppression. `rooms/alpha_listening.gd` classifies level events while waiting for local recognition. `rooms/seeker.gd` handles patrol, gaze freeze, approximate hearing and independent visual pursuit. M calls, N makes noise and K closes a live mic for this visit. `rooms/objectives.gd` holds tasks. Tests include `marco_test` with fixtures, `alpha_balance` and `alpha_watch` with camera.
- **Marco Polo:** `rooms/marco.gd` (room), `rooms/clown.gd` (mannequin), `rooms/laptop_intro.gd` (the way in from the dice game), `rooms/hands.gd` (first-person hands), `marco_offer.gd` (Pip's trigger and false choice). Its id is `MARCO`, in `registry.gd` `EXTRA`, and it is not counted in the 100.
- **Scopophobia:** `rooms/scopo.gd` (stages, doors, `_hunt`), `scopo_town.gd` (map, residents), `scopo_folk.gd` (what one resident does), `scopo_things.gd`, `scopo_kit.gd` (houses, trees). Hiding: `scopo_town.hides`, `scopo._hide`. The mouth: `maw.gd`, with the same numbers in `maw_shape.gdshaderinc`. Tests `scopo_play`, `scopo_town`, `maw_look`.
- **Marco's arcade:** `rooms/arcade.gd` (cabinets, `_prizes`, `_sheet`, `machine`, `stare`), `arcade_cabinet.gdshader`, `arcade_floor.gdshader`. `marco.gd` keeps the sight-line boxes hidden. Small repeated things go through `add`/`_pour`.
- **New moments of 21 December:** `f002._gather`, `f051._ahead`/`_opens`, `f065._pictures`, `f071._next_aisle`, `f094._follow`, `f095._prints`, `hall._eyeshine`, `out_of_reach._above`, `scopo_town.behind`.
- **Random frights (every 3D room that answers):** `rooms/fright.gd`: loud kinds `face slam ear`, quiet kinds `steps rush glimpse far`. Made with the room, `begin()` when it is seen. A room answers `_frights()` with the kinds it allows and when. Set `Fright.off=true` in a test that counts hits. Test `fright_test -- ROOM shots x`. What follows him to the table: `scripts/follows.gd`.
- **How he holds things (every 3D room):** a plan with `hold` in `holds` or in the `shape` of `reach_for`, `rooms/worker.gd` (`_two_sided`, `_way_round`, round knobs `_cup`). Finger angles: tables in `rooms/grips.gd`, found by `tools/hand_fit.py`. Shoulder, wrist limits and easing: `cinema/arm_motion.gd`. Rules and how to look at a grip: [Claude-hand-notes](core/Claude-hand-notes.md). Word `gauge` (and `frames`) in a play test: `tests/hand_gauge.gd`. All grips on plain things: `tests/grip_bench.gd`.
- **Sound of the old camera (every 3D room):** `rooms/old_camera.gd`, made in `room.gd`: hiss, and now and then the tape slips (sound and `fault` of `hall_camera.gdshader`). Follows Settings → Camera. A room with a pause of its own calls `still()`. Files `audio/camera`, made by `tools/camera_static.py`. Test: `old_camera_test F002`.
- **Sounds of a place:** a room answers `_life()` (`room.gd`), files in `audio/place`, made by `tools/place_sound.py`. People in the street: `rooms/scopo_voices.gd`.
- **Doors and eyelids:** `rooms/doors.gd` (which way a door may swing), `rooms/eyelids.gd` (lids over the finished picture).
- **Checks for every 3D room:** `escape_test -- ROOM shots x` (walks everywhere: holes, walls, head in things), `layers_test` (two surfaces in one place), `doors_test`, `eyes_test`, `parse_all` (every script loads). Run them after moving furniture. A room has to call `kit.solid` for what stands in it.
- **Charms that unsettle Pip:** rules in `rules.gd`, lines in `scripts/uneasy.gd`.
- **Trypanophobia:** the ward behind the hospital is `rooms/trypano_deep.gd`. `rooms/trypano.gd` (stages, `_needles`, `_focus`, `_s_lamp`), `trypano_staff.gd` (people at work), `trypano_kit.gd` (furniture, `needle`), `trypano_things.gd` (signs and everything on the walls). Test `trypano_play`. `room_speed` measures either room.
- **Human moments:** `rooms/fidgets.gd` (what waiting people do), `wall_hand.gd` (his hand on a wall, `feels_walls()`), `lungs.gd` (his breath), `worker._muffle` (sound behind walls). Tests: `fidget_look`, `wall_hand_test`, `lungs_test`.
- **People:** `rooms/people.gd`: clips, `watch`, `face`, `sit`, `walk_to`, hand and foot targets, `_stroll` (walk), `_run`. What hands do (take, twist, shake, crush, strike): `rooms/hand_acts.gd`, used by `worker.gd`, `loose.gd`, `siege.gd`, `f071.gd`. Sounds: `tools/hand_sound.py`. Tests: `hand_acts_test`, `people_turn`. Models from `tools/build_people.py`.
- **Save files:** `save_file.gd` reads, writes, backs up and erases every slot and Pip's memory. Never open those files directly. `main.save_path` is empty until `start_file`. `main.rolled` counts rolls made this hand. Test `save_safety_test`.
- **Desktop Pip windows:** `pixel_cut.gd` cuts `desk_pip.gd` and `outside.gd` windows to the visible pixels. Test `edge_shape_test`.

## Presentation

- `round_wipe.gd` starts only on Game Over → New run for stained boards via main.retry_after_loss(). It handles tissue, four pressure passes, missed spots and Whimpdex. It mutes game buses during cleaning and restores them on exit. The 4% smash records `lcd_count` in memory on impact, once per distinct main ending count including zero. `lcd_break.gd` draws the damaged game frame, blackout and simulated sign-out. `pip_morph.gd` clears the fluid simulation and saves residue.

- Pip's hand art resets when the story moves backward. Stages 1–2, 3–5, 6–8, 9 and 10 select the five atlas columns. Old wound counts no longer raise the minimum detail level.

- Ambient itching uses active play time, round and story progress. The shortest regular gap is over 30 seconds. Automatic story events wait for two spells and a quiet interval. `itch_test.gd` simulates 15 minutes of late play.

- Pip's hands use `game/art/real/pip_gestures.png`, a five-column atlas with an open hand above bent fingers. `pip_morph.gd` caches poses and speaks ITCH_LINE once per spell. `audio.gd` generates three scratch and three gauze sounds on the effects bus. The itch test checks pose changes, counts strokes and renders the progression.

- Window scaling is fractional. `main.gd` fills near-16:9 windows and preserves aspect on wider or narrower screens. `tests/window_fit_test.gd` exercises resize transitions. Render `tests/itch_test.gd` at 24 fps for the cheek rub frames.

- `pip_morph.gd` runs silent cheek gestures separately from the story scene. Active play time, rounds, stage and prior wounds shorten the interval. During the wrapped round the paw catches, pauses and retries. `tests/itch_test.gd` checks timing and interruptions.

- `main.gd` projects six textured cube faces during throws. Landing and cancellation remove the shader. During Pip's transfer scene `pip_morph.gd` owns the row via `watching`, with `resisting` reserved for the chosen friend's animation. The continuity test checks movement, overlapping dialogue and persistence.

- `spiral.gd` builds a double-resolution board stain and scratch textures on its worker thread. SCARS sets timing, angle and pressure. `pip_morph.gd` draws moving trails and beads. Run `tests/grime_test.gd` with rendering enabled for docs/grime.png, a staged preview with sample dialogue.

- **Where every sound and picture comes from** `tools/asset_register.py`, list in `docs/collaboration/asset-review.csv`. New files need a line there. `knock.gd` plays the user's own knuckles (`audio/knock/own0-2`, `tools/clean_sounds.py`), test `knock_test`.

- `audio.gd` plays processed vocal effects from recording 47 via `pip_rattle()`. Repeated pokes trigger the short cue with a 45-second cooldown. Stage 10 gets the longer unwind once per run. Both WAVs are original performances separate from the CC0 kit.

- art draws pixel art. uncanny_art handles distortion, real_art handles late-stage visuals, pip_morph changes Pip's face. anim, sidebar, cursor, props and flashes handle visual effects.
- assets/photo contains Pip expressions and stares. art/real contains mouth, eye and hand images. assets/fonts contains the typeface.
- audio handles generated sound and music. music_gen synthesizes music. ambience, knock, scream and voice cover specialized playback or generation. Check audio/kit, audio/ambience, audio/knock and assets/sounds/{whispers,voice} for recordings. At initial inventory no voice line recordings were present under voice.

## Story and desktop interactions

- `meta.gd` schedules routine questions after two scored hands, starting on attempt two with a full attempt between questions. Resetting the UI or starting a run invalidates pending prompts. `tests/questions_test.gd` covers file changes, early taps, optional questions and Pip's favourite-friend prompt.

- `outside.gd` schedules one click-through peek per focus loss after four seconds, with a 38–65 second cooldown. `edge_pip.gd` draws the paws, gaze and retreat inside a transparent window. `tests/edge_test.gd` renders the poses to docs/peek.png and checks offscreen dismissal.

- **PowerShell window** `pip_shell.gd`: a drawing, `scene_for(kind, who)` holds the scripts. `meta.show_shell` starts it. F9 → Console. Test: `shell_test`.

- Read [the sixth chair notes](sixth-chair-research.md) for the demo's connected story, source comparisons and timing. seat.gd manages optional requests and per-file seat history. main.do_score resolves rewards before arc, friends and product dialogue. Tape 006 and M05 unlock after one and three successful requests.
- **Messages** `archive.gd` (the app, and the console under Records) and `texts.gd` (people, numbers, lines). Numbers are written in `tapes.LABEL` and `horror.NOTES`. Test: `messages_test`. meta.gd hosts it in a native window or in the game. outside.gd handles the delayed focus-loss appearance. memory.gd stores the choice to sit with June.

- arc directs eleven stages. horror tracks per-save state. lore, spiral, hiccup and follower handle escalating effects.
- june covers written lore, june_version the alternate game, kid_draw crayon drawings, memory playable memories, photos aged images, tapes voice notes.
- puppet covers the hand sequence, product tracks play time and related scenes, endings handles finales.
- meta covers questions and desktop events, apps handles opt-in app reactions, outside covers desktop effects, desk_pip moves Pip beyond the game window.

## Verification

- F9 → True wipe clean opens the destructive reset confirmation. It removes game progress, story files including June's reply, settings and memory before quitting. `tests/wipe_test.gd` requires a disposable `.wipe-check` profile and a renderer. It exercises reset, cancellation, mistake timing, cleanup and audio restoration.

- `tests/slot_motion_test.gd` needs an isolated `.godot-slot-check` profile and 24 fixed frames per second. It verifies one-time legacy import, erasure, reopening, idle motion and landing. `menus.gd` uses `user://legacy-import.done` to prevent the old single save returning after erase.

- `game/tests/notebook_test.gd` covers move previews, spending, tape unlock, throw cancellation, shop layout, interrupted mismatches and album rewards. With rendering enabled it writes throw, moves, shop, album and page PNGs to docs.

Run tests/seat_test.gd headlessly to check score previews, story unlocks and local chat. tests/seat_frames.gd needs a real renderer, a minimized window and an existing .godot-check folder at project root. It captures the table, chat, terminal and thirty animation samples.

Save JSON uses `runs` for played attempts and `timeline` for story progression. In main.gd use played_runs() for counters. Mid-run reopening restarts the table on the same attempt. props.visit handles temporary door encounters. meta.stare_out controls quiet reactions and the in-game update.

Run tests/continuity_test.gd headlessly to check restored state, face textures, help after losses, the door, healing and Retained. Add `-- --preview` to export pip-preview.png next to game/.

tests/ mixes scripts with captured PNGs and WAVs. Look for relevant scripts such as anim_test.gd, endings_test.gd or music_dark_test.gd. Review desktop interactions before launching tests. Saved previews may reflect older builds.

This is a navigation guide based on file headers, function names and assets. Verify the relevant implementation and callers before making changes.

## Action music

Two CC0 songs ([credits](../game/audio/action/CREDITS.txt)): "Since 2 A.M." by TAD (`since_2_am`, shops from round 4) and "Covert Action" by congusbongus (`covert_action`, rounds 8 and 9). `tools/found_music.py` cuts the first one to loop. See main._pick_music, audio.ACTION_MUSIC and tests/action_music_test.gd. The slowed theme still takes priority.
- **Pip's palms and arms** `pip_palms.png` (tools/pip_palms.py) for wave, press and guard, `paw_arm.gd` for the arm. **"It's all your fault"** `all_your_fault.gd`, called by `pip_morph.tear_next` at `FAULT_AT`, art from tools/all_your_fault.py. Tests: `pip_touch_test -- hands`, `fault_test`, `scene_looks -- man|reach`, `pipeline_watch -- ROOM`. [Notes](core/Claude-hands-and-fault.md)
- **Friends killed** `friend_end.gd` (five children's games that turn, `picture`), started by `friends.die`. The body stays: `friend_body.gd`. Bubbles in front of everything: `speech.gd`. So close: `main.LINES.nearly`, `nearly_test`. `horror.killed(i)` keeps them out of Return. Test: `killed_test`.
- `demo_through.gd` (test): a stranger plays the whole demo with real clicks.
- **Demo** `demo.gd` (limits, rounds, goals), `demo_door.gd` (the end), `demo.comes_back` (the finished file resets), `demo._process` (makes the next 3D room ahead: `room.start(m, true)`, `room_prep.warm_slowly`; measure with `way_in_time`, look with `way_in_film`), `core/first_light.gd`, `demo_guide.gd` (shows what to press, test `demo_guide_test`), `main.demo` is null in the full game. Build: `tools/demo_build.ps1`. Tests: `demo_test`, `demo_sim`.
- **Pip's hands, newest** `paw_arm.gd` draws `assets/pip/arm.glb` in 3D, no arm. `wipe_smudge.gd` is the tissue and the smear.
- **The story's order** `core/memories.gd` (which fear, from which chapter on), `core/campaign.gd` (`make_next` makes the next room while he plays, `candidate`, `room_due`). Tests: `story_route` (headless, when each one comes), `story_rooms` (each one made ahead, entered and left, with the longest standstill at the table).
- **January 9** `rooms/route9.gd`, then the ending `ninth` in `endings.gd`. Test: `route9_play`.
- **Spiders (F042)** `rooms/f042.gd` (what happens, by `phase`), `f042_glasshouse.gd` (place), `f042_silk.gd` (threads), `f042_legs.gd`. Sounds: `tools/greenhouse_sound.py` → `audio/web`. Test: `f042_play`.
- **Dolls (F032)** `rooms/f032.gd` (what happens, and `right()`: is the little house put right?), `f032_attic.gd` (both houses from one plan), `f032_outside.gd` (what lifts the roof). Doll: `tools/build_doll.py`. Sounds: `tools/attic_sound.py` → `audio/attic`. Tests: `f032_play`, `f032_judge`. Pause of both: `room_pause`.
- **Heights (F013)** `rooms/f013.gd` (what happens), `f013_gantry.gd` (sign, ladder, road below), `f013_crew.gd` (the other one on the wire). Sounds: `tools/gantry_sounds.py` → `audio/gantry`. Test: `f013_play`.
- **Mannequins (F031)** `rooms/f031.gd` (what happens; `_ways` is the path of every parcel step for him and the clerk), `f031_shop.gd` (place), `f031_clerk.gd` (clerk, dummies, coats). Sounds: `tools/shop_sounds.py` → `audio/shop`. Test: `f031_play`. Both: [notes](core/Claude-two-more-fears.md).
- **No standstill** `core/card.gd` (`settle()`: the driver finishes all new programs on other cores before a picture needs them), `core/first_light.gd` (at the logo: one lit scene with one whole person; the content warning's button waits for it, `menus._card_first`), `core/ready_programs.gd` (ready-made graphics programs that come with the exported games: `tools/ready_programs.py` gathers them from test profiles into `game/ready/`, which Git ignores), `core/room_files.json` with `room_prep.fetch` (everything a room reads, on other cores; made anew by `room_files` and `tools/room_files.py`), `people.fit_ahead` (movements), `room.breathe` between building steps. Measure: `steps_look` (every step that takes long, by line), `way_cold` (from F9), `way_from_table` (from the story), `way_in_time demo ID x why` (each long picture and its reason), `first_start`. Always with an .exe the graphics driver has never seen, or the numbers are too good. Exports need a renderer or they leave the prepared shaders out: `tools/alpha_build.ps1`.
- **Clean closing** `core/tidy.gd`: `pieces(self)` in a room's PREDELETE frees what it made but never hung in; `job()` and `group()` for work on other processor cores, `settle()` waits for it when the game closes (two seconds at most). Use `job()` and not `WorkerThreadPool.add_task` directly. Test: `half_made all`
- **Hair and cars** `tools/build_people.py` puts MakeHuman hairstyles on the heads and leaves out the body under skirts, `tools/hair_strands.py` paints the strands, `rooms/people_hair.gdshader`. Cars: `tools/build_cars.py`, `rooms/car_paint.gdshader`, `scopo_kit.car`. Looks: `heads_look`, `cars_look`, `skin_check` (is skin seen where there should be cloth?).
- **The user's recordings** `tools/real_takes.py` cuts `audio/voice/raw` into the game's sounds, `tools/real_combos.py` builds computed ones anew from them. Table: core/Claude-real-recordings.md. Test: `real_takes_test`.
- **Luck, order and copies in the shop** `core/lucky.gd` (cards, `effective`, `roll`, `weights`, `deal`), `rules.calc` (one loop over all charms, `fired`), `main.gd` last section, `builds.cost/shop_opens`. Tests: `lucky_test [same OLD]`, `lucky_table [shots]`, `lucky_balance worth|runs`. [Notes](core/Claude-luck-and-copies.md).
- **Astra's trial items in the ordinary shop** `core/builds.gd` `joined`, `join()`; switch in `menus._build_settings` (`more_items` in the settings file). Test: `all_items`. Balance: `lucky_balance runs ALL`
- **Promotion** `promo/social/`: `ideas.py` (26 to 31, the ones to post first), `funny.py` (20 to 25, in the drawer), `more.py` (9 to 15 and the shared pieces), `rooms.py` (16 to 18, films of the real rooms), plan in `POSTING.md`. Not part of the game.
