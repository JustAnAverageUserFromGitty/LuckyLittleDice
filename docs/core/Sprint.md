# Release 004 · Campaign playtest · 19 December 2026

**Prototype.** Test authorization only. No campaign order, new ending, automatic study, permanent reward or dialogue approved. Default players retain existing progression, Round 10 workshop and the 45-minute wall clock. Claude's rooms, animations and sound are untouched.

## Proposed map

In a debug build choose **F9 → Campaign test** before selecting a disposable file. The switch lasts for this process. It enables the existing story clock, suspends competing automatic offers and restores the prior clock selection when disabled. Use a separate playtest slot. Discoveries made in this mode really do save. Re-enable after restarting.

| Memory | Earliest proposed evidence | Boundary and return |
|---|---|---|
| Nyctophobia F001 | Group photo or ordinary Round 10 | Workshop at an empty hand. Its existing dark dice follow-up remains owed on completion. |
| Automatonophobia MARCO | Photo and admission | Arcade laptop from the board. Being caught is recorded separately and permits another attempt. |
| Megalophobia M008 | Photo and admission | Boat from a settled shop, back to the same stock. No purchase required. |
| Spectrophobia F095 | Previous evidence and false credits | Mirror from the board, back to the hand. |
| Bathophobia F014 | Previous evidence and Maker log | Shaft from the board, back to the hand. |

Evidence accumulates independently of rooms. Declining a room cannot lock another. At a safe boundary the first unresolved, allowed route for that location is offered. **Visit** launches the original transition, **Later** defers, **Skip** records a waiver without a completion reward. **Pause → Next memory** requests an eligible visit without waiting for the random window. This is available between hands or in the shop during ordinary non-calm play. Avoided content is filtered before selection. A player who never reaches any shop can miss the boat, but none of the four discoveries depend on it.

M013 keeps loss, hand and clear credit. The experiment adds a floor of 1 + 0.32 per scored hand up to story credit 38. Credit never proves knowledge. The photo, admission, false credits and log still cap visible deterioration. Existing recovery, wrap and calm gates remain. The floor is a test value. Compare [prior matched pacing simulations](Campaign.md) with actual observations before tuning.

M039 samples an active-board deadline 1,200–1,800 seconds ahead. It opens eligibility only. Story work has priority. Pauses, title, onboarding, blocked scenes, lost focus and rooms do not advance this clock. Round 10, explicit requests and core story beats do not require waiting twenty minutes. In the absence of a suitable room the experiment may try the existing gentle eye change once after admission. Other studies remain manual. Ambient scares and authored sequences outside the shared clock are not globally rate limited.

## Pip arc audit · Proposed editorial review

| Beat | What the player can encounter | Timing issue |
|---|---|---|
| Innocence | arc.gd on_scored, on_hold and group_photo celebrate friends and small successes. | Fast players can miss optional individual exchanges before the photo. |
| Confusion | arc._bug and again show a failed image and a repeated anomaly. | A random bug is not proof the player saw one before admission. |
| Denial | arc.admit notices the error and asks the player to look away. | Good pivot. Keep the visual change after acknowledgement. |
| Conflict | endings._fake shows 4,812 tests and reveals the removed stop control. | The opening line assumes many attempts even on a first-run success. |
| Discovery | meta.run_event devlog exposes the Maker's record. | It counts at archive open. Reading and understanding are unverified. The credits already explain some of his intent. |
| Recognition | arc.thank and endings._kind link kindness to retention. | The clearest line requires restored friends, returns and memories on an alternate path. It can be missed. |
| Acceptance | endings._away gives explicit permission to leave. | meta._ending_check requires three breaks. The stay prompt and quit pressure can contradict acceptance if replayed later. |
| Departure | Existing false credits reverse the farewell. | No approved central goodbye or empty-board resolution. Do not treat an alternate ending or score of 38 as completion. |

**Proposed decision.** Make recognition and permission to leave reachable from recovered evidence in one session. Keep break-specific rewards optional. Decide whether log opening is sufficient evidence and where the central goodbye belongs before authoring or moving dialogue.

## Diagnostics and accessibility

F9 → Export playtest report writes user://campaign_report.json locally, replacing the previous export. Slot state is in horror.answers.campaign_test_v1. Board and encounter seconds, story-clock clear and hand totals, slot runs, evidence, starts, outcomes, delays, last 256 timeline rows and sampled frame statistics are separate. Historical counters may predate enabling diagnostics. Delay counts are transitions between reasons, not seconds. Timing checkpoints occur on normal saves, starts, outcomes and about every 30 active board seconds. Abrupt closure can lose recent timing. On next bind an unfinished visit is marked interrupted. Exact mid-room position is not checkpointed. No profile names, free text, hardware identifiers or mic audio are requested by the report.

Shared rooms use Escape or P and Leave (L). The boat introduction has its own pause panel. Marco supports M and N, with K to disable live capture. The original room mild mode, flashing preference, dive motion reduction and effects-volume controls remain in their respective owners. No new microphone dependency. Hardware, all scares, camera comfort and mix levels need human review.

## Tested · Godot 4.8

Use a different disposable APPDATA and LOCALAPPDATA below .wipe-check/core for each invocation. Run one test at a time with a timeout. Tests require this location and use user://test_save.json. Use --path game --fixed-fps 30 --audio-driver Dummy -s res://tests/NAME.gd with --headless except for rooms. Pass the listed modes after --.

| Test | Observations |
|---|---|
| campaign_sprint | F9 toggle, before and at a synthetic deadline, onboarding, busy, typing and pause blocks, Later, voluntary Skip, pursuit exclusion, interrupted start, local export and name exclusion. Two final passes. |
| campaign_state | Default-off fresh file, interrupted preludes, five losses, duplicate callbacks, restoration, visibility caps, workshop debt, preview and independent switches passed. |
| campaign_route keep | Default skilled play reached the ordinary Round 10 trigger on hand 12 of run 1, story credit 1. |
| campaign_route study | Fast scoring through actual game actions reached admission with the photo after 38 hands, three attempts and a best round of 6. |
| campaign_route study keep extended | Keeping high faces and buying affordable charms reached all four discoveries in a single process after 93 hands, two retries and three transformations, best round 16. It stops at log opening. |
| campaign_sprint rooms cancel | Rendered all five, used Escape and Leave with mic disabled, checked frozen timers, offered again and skipped, checked board equality and five persisted waivers. |
| campaign_sprint rooms | Rendered all five through scheduler invitations on prequalified saves. Tested pause, resume, controlled success via room.leave(true), identical faces, holds, score, hands, rerolls, round, coins, stock, charms and phase, then reloaded all five outcomes. The harness explicitly clears the workshop follow-up between fixtures. |

**Open issue.** Both rendered modes returned code 0 with shutdown errors about 3 CanvasItems, 9 textures, a font and 32 ObjectDB instances. Cause unisolated. Compare one room per process with verbose logging before assigning blame. No completion puzzle or full intro was played to the end. Fixed FPS and dummy audio preclude performance and sound quality conclusions.

The route harness skips onboarding, answers available questions, advances credits and can decline rooms. It uses accelerated frames. Event timing and random choices can vary. Its first extended run stopped inside a long transformation. Increasing the harness wait from 40 to 140 simulated seconds let play continue. The deadline test now tolerates under ten microseconds of JSON rounding after a strict comparison failed.

### Simulated skill comparison

campaign_sprint executes the clock and credit floor with synthetic hands of 7.2 active seconds each. These are deterministic examples, not observed durations. They assume prompt resolution of discoveries, no puzzle or wrap waits and a loss at the end of each modelled run except the uninterrupted control.

| Model | Rounds per attempt | Hands per round | Attempts to credit 38 | Hands |
|---|---:|---:|---:|---:|
| Inexperienced | 2 | 4 | 14 | 104 |
| Average | 6 | 3 | 7 | 114 |
| Skilled | 26 | 2 | 3 | 112 |
| Uninterrupted control | No loss | 2 | 1 | 116 |

Loss credit still helps. Story opportunity no longer requires losing. The remaining bottlenecks are quiet boundaries, recovery between transformations, shop availability and optional endings. A player who never lets dialogue finish can postpone an offer. A real-time human playthrough across several automatic deadlines is still needed.
