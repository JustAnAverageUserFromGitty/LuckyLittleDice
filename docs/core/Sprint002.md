# Campaign integration sprint 002 · 19 December 2026

**Prototype, provisionally approved for testing.** Keep Campaign test off in normal play. No new fear, campaign ordering, ending or permanent dialogue. All results below are automated. The two 9/10 overall ratings, the 8/10 dive rating and the discomfort report came from earlier human sessions.

## Tested · Room shutdown

The five preview rooms closed cleanly, but the original rendered campaign test leaked three CanvasItems. Verbose output identified Control, ColorRect and Label. The Bathophobia campaign variant returns an empty title. The base room created those three children even when it would never attach them. Rooms now construct them only inside _fear_title and skip title updates when absent. This preserves the F9 title.

campaign_soak 50 mix exercised 45 Marco Polo previews and five untitled Bathophobia campaign entries in one process. Each entry built the room and viewport, paused, resumed and exited via cancellation. This is a lifecycle test, separate from objective completion. Every exit returned to zero orphan nodes and ten audio buses. No shutdown leak diagnostics. The harness samples rendering memory, resources, active nodes and frame time and waits for the room to be freed. These checks can detect accumulation but cannot prove every timer, shader or signal is leak-free on all branches.

| At rest | Engine RAM MiB | Godot video MiB | Nodes | Resources | Median frame ms |
|---|---:|---:|---:|---:|---:|
| Cold | 116.7 | 215.6 | 727 | 182 | 0.59 |
| Exit 5 | 190.6 | 282.0 | 727 | 243 | 6.25 |
| Exit 25 | 190.7 | 282.0 | 727 | 243 | 6.56 |
| Exit 50 | 191.0 | 282.0 | 727 | 243 | 4.92 |

The retained warm resources did not grow with visit count. This sample showed no progressive slowdown. Static allocator memory is narrower than process working set, and video memory is the renderer's counter. Do not infer sustained gameplay FPS from the 19-frame table samples. The soak predates feedback UI integration.

**Final repeat** · campaign_soak 50 mix final, 1920×1080 with reporting installed. Passed all 50 exits in 109 s. No shutdown warnings. Cold / exit 5 / 25 / 50 static MiB 116.4 / 190.3 / 190.5 / 190.8, video MiB 215.6 / 282 / 282 / 282, nodes 729 throughout, resources 183 / 244 / 244 / 244. Zero orphans and ten buses after each exit. Board median wall ms 0.76 / 0.60 / 6.56 / 6.52. A timing step between exits 20 and 25 persisted without further slowdown. Board renderer CPU/GPU medians at exit 5 were 0.11/0.14 ms and at exit 50 were 0.12/0.14 ms. The cause of the wall time change remains open.

## Tested · Rendering

campaign_soak 5 profile, Godot 4.8 Forward+ Vulkan, Radeon RX 9060 XT, offscreen 1920×1080 window, vsync off, dummy audio. The existing graphics selector kept the viewport at 1920×1080 and changed internal 3D scale from 1 to ⅔. Native UI layout was not visually inspected. Each cell shows median / 95th percentile milliseconds across 120 frames after 30 warmup frames. CPU and GPU measure viewport rendering only. Wall measures successive process frames.

| Room | 1080 CPU | 1080 GPU | 1080 wall | 720 CPU | 720 GPU | 720 wall |
|---|---|---|---|---|---|---|
| Workshop | .20/.29 | 1.68/1.73 | 6.41/6.70 | .29/.38 | .91/1.05 | 6.48/7.04 |
| Marco | .18/.35 | .81/.94 | 6.55/10.46 | .30/.40 | .69/.75 | 6.56/6.81 |
| Boat | .16/.25 | 1.27/1.43 | 6.57/6.87 | .18/.30 | .76/.92 | 6.57/6.85 |
| Mirror | .37/.59 | 2.21/2.56 | 3.86/7.07 | .57/.74 | 1.31/1.41 | 6.43/7.09 |
| Shaft | .19/.26 | 2.81/2.92 | 6.25/6.83 | .31/.38 | 1.63/1.73 | 6.58/6.86 |

These entry snapshots met 16.67 ms at p95. Worst wall frames included Marco 3,167.51 ms, mirror 39.94 ms and 720p workshop 37.67 ms. Investigate cold loads and main-thread stalls separately. No causal attribution yet. Stable 60 FPS throughout play is unverified. Board p95 before / after was 6.73 / 6.76 ms.

## Implemented · Local reporting

In a debug build, choose a disposable slot and enable **F9 → Campaign test**. **Ask after encounters** is independently opt-in for this session. After a successful or caught outcome, each of the four ratings can be left blank. Escape or Skip discards all entries. Save feedback explicitly stores the selected scores and up to 320 characters of optional notes with the local test slot. Do not type identifying information. **Export playtest report** replaces user://campaign_report.json locally. Review the notes before sharing. No recordings or network transport.

The report separates campaign simulation seconds, focused wall time, board-only opportunity time and per-room time. Counts start when instrumentation is enabled. Focus loss, pause, menus and large discontinuities are filtered. Wall intervals above two seconds are excluded from the focused counter, including long loads. Use process elapsed time for end-to-end benchmarking. The last 128 major records include discovery, wound count changes and reserved starts, with seconds since the preceding record. Existing evidence on initial binding is a baseline. Delay counters count blocked frames while a named discovery is pending. Gaps and prerequisites can also defer eligibility. Memory is sampled at entry, exit and eight active frames later. The last 64 wall-frame spikes above 33.34 ms and the peak are recorded. Events can be trimmed by the bounded buffers.

## Proposed · Pip's emotional bridges

Keep the four evidence gates. Make the meaning of each accessible on the main route without requiring the player to read an optional file, choose a particular ending, use the microphone or spend real time away.

| Beat | Existing support or contradiction | Proposed bridge |
|---|---|---|
| Innocence | arc.on_hold and on_scored give the friends personalities. A quick win can miss them. | Before the photo, let one friend save a place for June's dad. Pip thinks keeping a seat is how you show love. |
| Confusion | arc._bug can be missed before admit. | Let the photo reveal June looking offscreen toward the spare chair. Pip checks who she's looking at. |
| Denial | arc.admit looks away from an error. | Pip straightens the picture and resumes the score celebration. He still trusts the numbers. |
| Conflict | endings._fake exposes the removed stop button. Its opening assumes repeated attempts. | Pair the 4,812 tester count with a single unfinished turn. Pip tries to honour both June's pause and the Maker's instruction to keep going. Use attempt-neutral staging. |
| Discovery | The Maker log currently counts at opening. | Show two interpretations of one entry on return to the board. June waited for her father to sit down while he counted another engaged session. Preserve the clue even if the archive is closed immediately. |
| Recognition | The strongest retention insight is in the optional kindness ending. | Pip notices his own return counter increment when a player comes back just to check on a friend. He catches himself celebrating it. |
| Acceptance | The existing away ending requires breaks. Quit pressure can contradict growth. | On the next ordinary stopping point, let Pip leave the choice untouched. Respect either choice and suppress later pressure after this milestone. No forced quit or wait. |
| Departure | False credits revoke permission to stop. | Reserve a voluntary farewell for approval. The saved seat now belongs to someone free to leave. No implementation in this sprint. |

The 2D emotional test is whether players notice a change in what Pip does when they stop playing. Additional shock effects would not establish that change.

## Tested · Three board strategies

campaign_route.gd with study extended and optional average or keep, fixed 15 fps, seed 42644. These active game times use a windowed process with rendering disabled. Headless counters returned zero focused time, so they were excluded. Each strategy reached the photo, admission, false credits and archive with three face changes. These are single samples using the same pilot cadence. Frame scheduling and other random behaviour can vary. No human reading time is modelled.

| Strategy | Hands | Retries | Best round | Active game | Focused wall |
|---|---:|---:|---:|---:|---:|
| Novice, score first roll | 99 | 5 | 8 | 9:35 | 26.58 s |
| Average, limited reroll | 90 | 5 | 7 | 11:14 | 27.50 s |
| Skilled proxy, retain high faces and shop | 87 | 2 | 16 | 12:47 | 33.39 s |

All three finished the tested clues before the earliest 20-minute automatic window. Rerolls and shopping can add time even when fewer hands are needed. **Proposed** for review: offer a visible, dismissible first memory at a safe boundary after the photo. Keep later opportunities variable. Test against automatic-only and voluntary routes across multiple deadlines with humans before changing defaults.

campaign_sprint passed the protected boundary, delay reason, feedback submit/discard, pause, skip, export and reload checks. Its rendered rooms mode checked controlled completion signals, reduced motion flags, stopped clocks and board restoration across all five. The first rooms cancel process ended after Marco without a final marker despite returning zero. The retry passed all five leave → offer again → skip paths and reloaded all outcomes. Require the final PASS marker. These tests do not rate comfort, input feel, sound or scare quality.

## Tested · Objective route

Godot 4.8, disposable test_save.json, experimental campaign on, microphone off. Run tests/objectives.gd with arguments `full keep fresh`, fixed 15 fps and automatic rendering disabled. The pilot uses game actions, reads targets directly and requests each eligible memory through the voluntary route. It does not set completion flags in full mode. Onboarding and the dive introduction were skipped. This tests objectives and restoration, not blind navigation or cinematic duration.

**38m45s active game time** (2,324.79 s), **2m19s process time** accelerated, including loads. Five attempts, 48 rounds completed, 123 hands, best round 19. All five returns checked against the dice state including the workshop's intended goal adjustment. All four discoveries and three face changes happened without clicking Pip. Only 661.39 seconds counted toward automatic board opportunities.

All five settled samples recorded zero orphan nodes. Between first and fifth distinct room, settled engine memory rose from 161 to 277 MiB, video memory from 246 to 412 MiB and active nodes from 770 to 804. The board also changed and loaded new resources during this run. The repeated-room soak isolates a narrower path. Check a second complete campaign in the same process before calling the entire content set memory-stable.

| Encounter | Active seconds | What the pilot did |
|---|---:|---|
| Workshop | 43.00 | Completed the jobs, fetched water and returned to the desk |
| Out of Reach | 854.73 | Swam the line with movement inputs, retrieved the mitten and returned via the winch |
| Marco Polo | 45.27 | Visited three machines and exited |
| Spectrophobia | 152.53 | Completed the household tasks and glass interaction using known targets |
| Bathophobia | 249.33 | Followed the descent, brake, note and phone prompts |

In a separate trial a catch exposed a stale room reference in the pilot. After correcting the harness, reopening the same disposable slot in a new process retained the first two outcomes without crediting Marco. The retry and remaining objectives finished at 36m25s cumulative game time. Earlier harness failures included assuming an unchanged workshop target, overlooking the optional door prompt and using obsolete mirror objectives. The full unskipped dive route timed out and remains unverified.

**Pacing risk.** Photo 1:01, admission 3:38, first change 19:57, false credits 21:30, second change 25:28, third change 33:22, archive 34:33. The archive is the last tested core clue. Recognition and acceptance still need accessible bridges. The dive alone occupied 37% of this route even with its introduction skipped. A voluntary Marco start followed the dive by about three seconds. Test a recovery beat and a shorter swim with humans before deciding on changes. The remaining board time was under 20 minutes, so this path cannot establish automatic campaign duration. Repeated roll and dialogue deferrals are visible in the export. No final farewell was added.

**Discovery clock.** campaign_state passed fresh data, interruption, five losses, duplicate callback, reload, retry, gating and switch checks. Synthetic runs capped at 2, 6, 26 and 999 rounds reached story credit 38 in 104, 114, 112 and 116 hands respectively (14, 7, 3 and 1 attempts). The uninterrupted win is a simulation. The actual dice pilot retried. A seeded sample of 100 opportunity draws produced 1,203 / 1,540 / 1,796 seconds minimum, median and maximum. These are eligibility deadlines, not promises of an event at that instant.
