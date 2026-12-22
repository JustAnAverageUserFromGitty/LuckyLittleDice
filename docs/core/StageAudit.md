# Stability audit · 21 December 2026

**Tested components, partial visual review.** No change to progression, lore, difficulty, music approvals or default switches. Read with [Continuity](Continuity.md), [First Memory](FirstMemory.md) and [Alpha status](AlphaReadiness.md).

## P0 · Animation and desktop

| Report | Evidence and current status |
|---|---|
| Scratching hand apparently stuck | Reproduced simultaneous scratch and touch paws. A second issue let a silent gesture wait indefinitely for someone else's text. The normal timed scratch itself finished. Touch now ends scratching, blocks its return during the reaction and retracts on an independent clock. The text watchdog is relative to the original duration. |
| Cursor floats | A 10-unit displacement left the old grip behind. Once closed, the grip pivot now follows the contact point in the parent's coordinates. Beyond 39 board units it opens and retracts over 0.26 s. No cursor warping in pip_touch. |
| Disconnected wrists | The wrist now turns toward Pip when tracking a point. Frame review still shows an abrupt cut at the end of the original atlas. Claude should review sleeve continuity and a second bend pose before art sign-off. |
| Dazed expression | Diagonal targets could extend to 1.41 and the two eyes moved at different rates. Normal gaze now shares a fixation limited to 0.78. Authored asymmetries stay separate. Transitions out of a live face clear stale gaze and body cues. Subjective approval remains open. |
| Desktop rectangle | Native off-screen 128 px Godot window, alpha 0 at corner and 1 at centre, transparent, unfocusable and click-through. No opaque rectangle reproduced. desk_pip checks platform and native transparency, cancels a pending window on put_back, rechecks the scene after the wait and avoids redundant window moves. A viewport readback cannot establish Windows compositor behaviour. Separate edge_pip, outside and puppet paths were not exercised on the real desktop. puppet still has its own optional real cursor warp. Do not infer game-wide cursor safety. |
| Gesture interruptions | stage_checks failed four checks before and passed after. It also checked a transformation interruption. Existing itch_test, alive_test and pip_touch_test passed. The initial capture needed a pixel format conversion. Reviewed rendered 1080p crops. No blanket sign-off on finger anatomy, multi-monitor behaviour, all transformations or full motion. |

## P1 · Current trigger map

**Source audit plus selected runtime tests.** Eligibility is the earliest opportunity. A row marked debug is not in the normal release.

S = story score, not the displayed attempt. Standard main.legacy_story uses timeline 0 → 0, 1–2 → 2r−1, 3–13 → 6+3(r−3), then 36+2(r−13), plus floor of stored story bonus. Each end adds 0.75 and max(0,(round−4)/4). Imported files may already have credit. A long standard run cannot keep advancing this clock. Standard calm is the seeded Lore._calm_roll(S) excluding a hit at S−2, with probabilities 0/20/28/33% across phases 0–5, 6–15, 16–35, 36+. A calm score can postpone a discovery.

| Essential beat | Earliest eligibility | Blocks or fallback | Ordinary player |
|---|---|---|---|
| Group photograph | arc.on_new_run at stage ≥2, S≥3, still missing | Wait 5 s in eligible play then 1 s settled, or empty hand after 7 extra s. No tutorial, scene, menu, calm, pause, roll/animation lock or pending Round 10 workshop. New run rebuilds the queue. | Yes |
| Abnormalities and admission | Stage 3–5, playing with rolled dice. First bug after 30–60 active s then 45–90 at stage 3, 35–60 later. Standard admission on new run S≥11, or repeat bug path after two repeats with photo | Admission alone starts at 4 s, behind photo at 5 s after it. Same quiet checks. | Yes |
| Deterioration | Stages 1–10 start at S 0,3,6,11,11 with admission,16,27,32,36,38. Caps 2 without photo, 4 without admission, 5 without fake credits, 7 without devlog | A higher score alone cannot lift a cap. | Yes |
| Pip's six changes | Stage 5–10, part remaining and rip_stage below stage. Left eye, cheek, right eye, forehead, other cheek, mouth | Normal automatic path waits 3 active seconds, ≥2 scratches, no active stroke, zero scratch rest, free play, visible face, no scene, calm, gauze or queued wrap, flashes.can_beat. Retries in 3 s if blocked. No direct big_ok check. Fewer changes possible if stages skipped. | Yes without clicks |
| False ending and Maker archive | meta.on_new_run fakeend S≥15, devlog S≥28 | One eligible event per run. Earlier questions, other endings, outside checks and queue order can delay them. See queue below. | Yes, not guaranteed at threshold |
| Erosion | New non-returning, non-calm run. Zero before S8. S8–15 clamp(1+extra−returns,0,1). S≥16 clamp(1+floor((S−16)/2)+extra−returns,0,15). Distortion ≥3 at S divisible by 3 adds an extra step | Keep fading same friend, otherwise most-used among first four with lowest index breaking ties, Nib last. At fade 3 seat is gone. Without adjustments full losses at S20,26,32,38,44. | Yes |
| Goodbyes | friends.on_new_run queues gone seats with no died_i. First callback 3.5 s, subsequent 40 s, retries via when_quiet if busy, scene or outside play. Contract sale can call die separately | Standard Bo story, Tilly scrapbook, Mags calculation, Biscuit door, Nib sequence. Separate window, mirror, error, door film previews remain experimental. Collapse signals do not replace the standard films. | Standard yes, preview assignment no |
| Tapes | One missing tape per unlock_for_stage call. 6 → 004,001,m01. 7 → 012,009,017. 8 → 021,015,023,m04. 9 → 029,031,027,m02. 10 → 032,m03 | Ordered backfill at run start, also on experimental stage updates. Being eligible for stage 10 does not deliver all 15. | Yes, multiple calls |
| Historical 2D memories | JUN opens the console when global console flag set. remember plus 2019-07-16, 2019-12-24 or 2020-02-14. Jan 9 2020 needs Dec 24. 2021 needs Feb 14. jun command needs Jan 9 | Explicit dates, hidden dependencies. Global console access and per-slot memories differ. | Optional manual |
| Workshop F001 | Round 10, water_break_seen false, workshop allowed, rendered game | Wait for next frame, same run and play, no title, quiet if in scene. Avoid setting bypasses via door question. | Yes |
| Arcade MARCO | Campaign trial board, photo + admission. Separate debug offer needs 2 scored hands + photo + admission with clock.marco, or offer switch and run ≥4 with round ≥7 or 5 of 6 bored hands | Separate offer excludes rounds 9–11, calm, tutorial, prior marco answer and pursuit avoidance. Bored = two of hand <2.6 s, rerolls left, high/pair. | Debug only |
| Boat M008 | Campaign trial shop, photo + admission. Separate dive switch needs admission + water_break_seen, no completion, optional configured round, 2.4 s free shopping | Separate path excludes rounds 9–11, calm, locks, pending item, tutorial, mic, scene and occupied room. F9 arm is independent. | Debug only |
| Mirror F095 | Trial board, photo + admission + false credits | Shared trial gates below | Debug only |
| Shaft F014 | Trial board, mirror prerequisites + devlog | Does not require winning mirror, but earlier unresolved eligible routes take priority | Debug only |

meta.EVENTS priority in standard play is name 2, fav 7, birthday 8, label 9, best 10, alone 12, fakeend 15, see 19, realname 22, stay 26, devlog 28, checked 31, folder 24, message 21 then room2, out, note after Nib. Questions need attempt ≥2 and an intervening run. App and name conditions may skip rows. Normal flashes.big_ok checks 2,700 wall seconds and excludes calm. This is not the gate for every essential event.

### Debug campaign and friendships

M013 initializes from legacy S with minimum 1. Credit +0.12/hand, +0.32/clear, +1.5/loss. Campaign floor min(38,1+0.32×hands). Adventure thresholds stay fixed. One stage per advance, 3 s stage gap, 12 s scene gap. Every fourth attempt offers relief until 12 clears. Story clock prioritizes photo, admission, healing hold, due face, false credits, archive, then advancement. Needs focused free play and quiet ≥1.25 s, empty hand or quiet ≥22 s. Campaign additionally respects speech. A due essential face uses story_clock.present directly, bypassing scratch buildup and the 45-minute check.

First automatic opportunity requires photo, two distinct love_i/story_i contacts if available, ≥12 hands, ≥3 hands after photo and any intro_after. Introduction checks at hands 3 and 7, then at least one more hand. Board only, ≥8 s quiet, no recovery, gap or essential event. Later or interrupted opening waits four hands. Skip counts as resolved. Subsequent regular opportunities need a fresh attempt/hand/phase boundary, 1,200–1,800 active board/shop seconds since reservation, ≥8 s quiet, no recovery, story gap or pending story including advancement. Shared safety requires focus, no pause, onboarding, roll, lock, stare, pending item, menu, scene, other event, typing, voice, live mic or calm. Shop or empty hand, with a settled first-board exception at 22 s. Candidate order F001, MARCO, M008, F095, F014 filtered by phase, eligibility, content settings and unresolved status. Later deferrals impose ≥180 s. Completion and Skip survive reload. Manual requests can bypass timing. A short shop visit can miss the boat indefinitely.

Friendship is debug-only. First eligible hand 2, then 4 hands and 25 s apart. Needs a scoring reaction and available pair, no tutorial or competing scene. Queue waits 0.65 s and expires at 7 s. Bond and said advance on reply after 1.25 s. friendship_v1 stores slot memories. Collapse requires friendship and its own switch. The following are sequential offers, gated by a scoring reaction and the same spacing. Survivor callbacks, alternate turns and imitation can precede a stage. The separate emotional index is not the ten-stage face index.

| Collapse stage | Additional gate |
|---|---|
| Innocence | First eligible cue |
| Insecurity | One spoken exchange or any qualifying loss |
| Jealousy | Two exchanges or any qualifying loss |
| Denial | One loss |
| Possessiveness | Two losses and admission |
| Isolation | All five absent |
| Recognition | devlog, tapes 021 and m01 unlocked |
| Acceptance | Tape m03 unlocked |

A qualifying loss requires both gone and died, outside false normal. Aftermath gets precedence. Up to three copies run while the next index is 4 or 5. Friendship.observe fills the reaction array even for absent seats, allowing late offers. The risk is insufficient unlock calls and the difference between finding and hearing tapes. Verify with natural saves before activation.

## P1 · Performance and stability

**Tested** on Radeon RX 9060 XT, Godot 4.8 Vulkan Forward+, off-screen window, Dummy audio. stage_perf.gd with --fixed-fps 30 and user arguments 5 profile contact. 300 frames per scene, advancing simulated time by 1/30 s per frame. Native 1920×1080 view samples, no 720p samples. The parent harness briefly switches the quality preset between samples. Numbers below are wall-clock render throughput, not capped interactive FPS. Low = 1000 divided by mean milliseconds of the three slowest frames. Readback time itself excluded. The comparison uses fresh disposable profiles, only shader_cache and vulkan copied to the second. One pair of runs is diagnostic, not a hardware guarantee.

| Scene | Mean ms cold / warm | 1% low FPS cold / warm | Peak ms cold / warm | Largest entry gap ms cold / warm | Sampled cold video MiB |
|---|---:|---:|---:|---:|---:|
| Board startup | 1.75 / 1.11 | 10.9 / 36.8 | 253 / 59 | — | 215 |
| Workshop | 10.38 / 3.76 | 1.6 / 121.5 | 906 / 8.26 | 5187 / 519 | 650 |
| Marco | 20.69 / 1.84 | 0.6 / 94.4 | 3370 / 15.72 | 4493 / 802 | 526 |
| Out of Reach | 1.81 / 5.69 | 199 / 106 | 5.37 / 9.79 | 6794 / 3285 | 731 |
| Mirror | 23.31 / 6.24 | 0.5 / 47.9 | 4716 / 38.61 | 7399 / 784 | 1214 |
| Shaft | 2.94 / 6.16 | 226 / 130 | 4.77 / 7.68 | 4784 / 621 | 599 |

Peak process working set sampled every 120 ms was 4138 / 3437 MiB. Cold Godot heap/video went from 126/215 MiB before to 255/325 MiB after five exits. Zero orphans, stable node counts and ten buses in both final fresh passes. A separate replay reusing an entire previous save failed campaign_soak.gd:83. A node-path comparison identified a finished AudioStreamPlayer (777 → 776, no additions). stage_perf -- 5 profile settle waited 120 frames before baseline and passed all five exits on that restored slot with the original assertion. A preliminary benchmark itself orphaned nodes by creating an unstarted room. Fixed by measuring the running room instead. Late warm board frames settled near 6.3 ms, unlike the earlier sub-ms frames. These timings are not pure GPU times.

Final stage_checks passed all ten checks, including pause, restart, shared gaze and pending overlay cancellation. Returning from a desktop visit now relinquishes fullscreen only if the visit borrowed it and no archive is open. Fullscreen restoration needs manual testing.

**Open blocker** — cold Marco delays repeated at 3602 and 3370 ms. Draw pipeline count advanced from 107 to 113 across the latter stall. Caches materially change the result. Loading and scene creation before frame sampling also stall, especially the boat. Profile generation, import reads and renderer waits separately before introducing preloading. Test a loading-screen warmup using the actual materials and render targets before changing mirror quality. No visual settings reduced. Earlier 240-frame captures at uncapped simulation speed barely passed the opening cover and would have missed the stall.

**Visual review** — Marco's 1080p room viewport around 5.7 s shows the right hand reaching across the display with the wrist partly hidden by a large cuff. Around 6.9 s both thumbs overlap the lid, with the fingers under the laptop occluded. The closed lid appears slightly open. A grip gap beneath it cannot be ruled out. Keep detailed hand work with Claude. No full-motion sign-off or exhaustive five-room art inspection.

## P2 · Audio and narrative

Kept both approved changes. friends.cat_left starts at 3 through stage 4, drops to 2 at 5 and 1 at 6, then 0. cat_gone_1 locks it out in that save after the first completed goodbye. audio.gd suppresses it during distortion, the band or losses. Worker completion reselects the current request. The solo piano belongs to Put the Dice Down. The Marco laptop intentionally retains table music until the lid closes.

The Marco cache retains generated thud and Polo streams between visits. Real audio assets are still checked first. Direct generation took 51.29 ms versus 0.44 ms for cached access. This saves repeated work, leaves first-use cost and stores no input. The rendered room test passed the laptop ducking check. No estimate of subjective loudness or total overlap by ear.

## P3 · Experiment only

**Tested** dice_study.gd -- isolate. Same 80 seeds per tier across nine conditions, 2160 runs, round reached capped at 20. All changes below are isolated relative to the expanded trial. Full bot limitations in [DiceAlpha](DiceAlpha.md). Modifying an item pool also changes random draws and future purchases.

| Condition | Beginner | Average | Adaptive |
|---|---:|---:|---:|
| Standard | 11.68 | 16.39 | 19.06 |
| Expanded | 11.01 | 15.01 | 18.34 |
| Flat refresh cost 2 | 11.01 | 15.01 | 18.33 |
| Remove spend and income caps | 11.01 | 15.01 | 18.34 |
| Original charm pool | 12.23 | 16.05 | 18.93 |
| Original stickers | 10.91 | 15.91 | 18.71 |
| Original treats | 11.73 | 15.21 | 18.60 |
| Original dealing algorithm | 11.04 | 14.46 | 17.64 |
| All charms one coin cheaper | 12.36 | 16.60 | 19.41 |

**Proposed** — compare one discounted complementary charm in the first shop with the current offer. Keep the broader deal logic. Blanket discounts overshoot standard for all tiers. Bots only refresh at the highest tier and at most twice, so high refresh prices remain unevaluated. Removing resource limits had no detectable effect here. The experiment does not isolate each scaling combo. Keep the economy off pending human trials.

## Regression evidence

Disposable profiles only. Passed stage_checks, itch_test, pip_touch_test, alive_test, campaign_state, first_memory, campaign_sprint including rooms and rooms cancel, collapse_test live, friendship_test live, smoke_test, marco_test, marco_room_test, stage_perf, voice_test including 032 wait/cancel, cat_story_test first then again in the same profile, music_switch_test, farewell_test click and dice_study isolate. Room outcomes are controlled success or cancellation, with pause, restoration and reload. This is the scoped sprint suite, not every project script, all seven endings or an uninterrupted human campaign.

Temporary test copies redirected media and legacy test filenames to disposable storage. Corrected a test-copy parse error. Marco speech fixtures were absent on the first attempt and consumed after each pass. Restored the ten synthetic David/Zira clips from .wipe-check/core/voices and used fixed 30 FPS for the frame-counted offer timeout. Both voices passed recognition and noise discrimination. No microphone hardware or player recordings used. Some earlier audio fixtures reported ObjectDB warnings on shutdown (4 in voice, first cat and farewell, 20 in music_switch). Investigate teardown independently. Real desktop and hardware listening checks remain open.

### Ending eligibility and director review

Fake credits as above. Retained needs S≥50, all five gone and ≤2 returns. Brought Back requires S≥36, zero fade, ≥4 returns and ≥2 mem_ keys. Put the Dice Down needs Nib gone or S≥36, ≥3 breaks, away unseen and ≥5 timeline runs since declining, then agreement. These run-start branches compete in that order. The Last Entry follows the 2021 memory. Erased requires a fictional console deletion request for Pip at S≥16 and explicit confirmation. For Whoever Plays Next requires clicking JUN after ≥3 counted endings while June's is unseen.

**Proposed, for the director.** Keep Jan 9 and explain the diary as the plan to visit Mom, the loose dog as the immediate reason, and correct the crossing-midnight article. Distinguish the two 014s by source labels without changing save IDs. Treat 2D evidence as history, 3D contradictions as Pip's interpretation. Decide whether hearing the Maker's tape is required or offer an accessible transcript as equivalent evidence. Preserve alternate failures as branches and use the existing Put the Dice Down as the acceptance reference. See [all seven endings and chronology questions](Continuity.md). No rewrite or departure implemented.
