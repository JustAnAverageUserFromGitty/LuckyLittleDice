# Release 004 · Campaign integration · 19 December 2026

## 1. M039 · Tested simulation only

Godot 4.8, pace_compare.gd. Pairs below count sessions with four eligible starts out of 60. Each pair compares the current 45-minute wall clock with a 20–30-minute active window sampled once per reservation. Same seeds and hands for each pair. No scenes played.

| Three-hour model | Short runs | Typical | Long runs |
|---|---|---|---|
| Immediate knowledge, legacy | 60 / 60 | 54 / 60 | 0 / 58 |
| Immediate knowledge, experimental credit ceiling | 60 / 60 | 59 / 60 | 57 / 60 |
| Delayed knowledge, legacy | 60 / 60 | 17 / 60 | 0 / 52 |
| Same plus 30 minutes away at minute 90 | 60 / 60 | 31 / 60 | 0 / 52 |
| No voice memo or January memory | 0 / 0 | 0 / 0 | 0 / 0 |

Synthetic histories use 1–3, 4–8 or 16–26 rounds per attempt. Exclude workshop, calm windows and 22% of other hands. Assume admission when eligible. Stress cases include scene duration and illustrative delays of 10, 2, 0 and 15 minutes for happier, count, closer and turns. Missing knowledge yielded only two starts per session in both arms. These are sensitivity tests, not observed discovery times. Other major scenes could reduce opportunities further. Recommend playtesting active time with a persisted deadline, keeping story gates absolute. No change to flashes.big_ok, live content or campaign timing.

## 2. Natural progression · Tested
campaign_route.gd after onboarding, no F9. Rapid first-roll scoring reached photo and admission on hand 68, run 5, best round 6. Keeping high faces and buying affordable charms reached workshop eligibility on hand 12, run 1, round 10 with story 1. On the default route deep-round credit arrives only at loss. Skill still separates story time from board time. These are automated strategies, not user studies.

## 3. Loss and interruption · Tested
The run already serializes horror.answers and horror.meta. No duplicate ledger or schema change. Fixed meta.run_event so the default route, like M013, commits fakeend after credits return and devlog after the archive becomes visible. campaign_state.gd confirmed cancellation before either commit, five losses with duplicate callbacks, disk reloads and retry preserving completed discoveries.

## 4. Deterioration gates · Tested
Both clocks use story_clock.unlocked_stage. Without the photo cap at 2, without admission cap at 4, without fake credits cap at 5, without the Maker archive cap at 7. These are the existing discovery thresholds mapped onto the following stage. Tour remains isolated. Keep raw story credit and old wound data. Legacy credits recorded in either place count. campaign_state.gd tested missing milestones on high-credit files and reload. core_sim.gd completed the six stage changes in all three cohorts.

## 5. Encounter registration · Tested
fears/registry.gd separates catalogue discovery from CAMPAIGN permission. A room file alone cannot schedule itself. F001 retains its bespoke workshop handoff. M008 keeps its shop launcher outside the numbered catalogue. MARCO uses the existing offer. F014, F051 and F095 remain preview-only. campaign_state.gd checked the matrix at rounds 1, 9, 10, 11 and 26.

## 6. Developer-only routes · Tested
core_live.gd entry passed with a renderer. Default shop stayed safe, the dive switch respected a pending sticker, Escape paused/resumed and Enter did not skip pause. Simulated cancellation and completion callbacks restored the board and only completion persisted. Marco stayed off independently, respected avoidance and yielded to the workshop. No whole dive played. A configured M008 round now only narrows its opt-in switch.

## 7. Save and regression checks · Tested

- campaign_state.gd replaced the in-memory Horror object and reloaded an interrupted Round 10 profile. The existing workshop record migrated, its room stayed closed, its dice round resumed once, and abort left that round owed. Preview and cancellation earned no Marco completion. This exercises the existing narrative save contract. It does not add exact mid-hand restoration.
- core_live.gd play, later and calm passed. The Run 2 / Round 26 fixture used 25 simulated clears, then real photo, admission and first change under M013. Checked pause, focus, suspend, loss credit, disabled defaults, credits and archive reload. The default clock still awards deep-run credit only at loss. Do not turn on M013 to mask this discrepancy.
- Final natural routes took 69 hands to admission after four losses and 12 hands to Round 10 eligibility with keeps. They skipped onboarding and used a scripted policy. Full human campaign, live equipment, power loss during a disk write and exported build were not tested.

## 8. Maintenance

Use Godot 4.8 with a fresh APPDATA and LOCALAPPDATA under .wipe-check/core for each test. Run one at a time with a timeout, --path game --fixed-fps 30 --audio-driver Dummy -s res://tests/NAME.gd and optional -- MODE. Use --headless for pace_compare, core_sim, campaign_state, campaign_route and core_live play/later/calm. Use a renderer for core_live entry and marco_room_test. Never aim these scripts at a player's profile.

Keep discovery credit and display stage separate. On interruption retry a missing discovery, never manufacture its flag to avoid a delay. Existing legacy records cannot always distinguish a previously started prelude from a completed one. They remain valid to avoid erasing player progress. The normal route can skip intermediate stage numbers when banked credit is released. M013 remains the controlled alternative.

For a future room register metadata and boundaries first, then test in preview. Only add a campaign entry after approval. Choose the existing launcher that matches the interaction or provide a new one with its own readiness checks. Mark dice true only for an approved follow-up rule. Check skip, cancel, duplicate completion, save and resume before enabling a route. Independent experiments must explicitly opt in on debug builds. Do not reuse M008 as a numbered fear.
