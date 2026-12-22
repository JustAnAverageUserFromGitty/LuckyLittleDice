# Stability corrections · 21 December 2026

**Tested internal build.** Previous stability work provisionally approved. No new story fact, release economy, campaign activation, hand art or public release approved. Tests used disposable profiles under .wipe-check/core, Godot 4.8 and dummy audio. Preserve the game’s existing music arrangements, mic choices and accessibility options.

## P0 · Room entry

Room.start requests a room's dynamic models only after entry is committed and the table is suspended. An opaque still with a loading label covers actual viewport preparation. Playback, mic opening and encounter time start afterward. Escape during loading requests pause on entry. No new idle dice-table worker. Marco previews the laptop and temporary particle emitters. Mirrors begin disabled and the bedroom prepares selected camera positions plus the first skinned reach, without playing cues or recording false poses.

**Tested** with stage_perf.gd, one process per room and an empty application profile at native 1920×1080, Forward+ on RX 9060 XT. Fixed 30 Hz simulation, 300 measured rendered frames, VSync disabled. Wall times are samples. No OS or GPU driver cache purge. These measurements do not represent entire encounters or first-launch guarantees.

| Room | Preparation ms | Largest sampled in-room frame ms |
|---|---:|---:|
| Workshop | 5,917 | 8.15 |
| Marco Polo | 6,208 | 799.57 |
| Out of Reach | 12,273 | 7.38 |
| Spectrophobia | 21,567 | 129.47 |
| Bathophobia | 8,502 | 51.47 |

The first pass still hit 4,151 ms during the mirror intro. Warming just the later camera poses left a 7,069 ms outlier. Adding the first skinned reach moved the large draw-pipeline burst under cover. Profiling overlapped other work, so repeat on target hardware. Long synchronous GPU compilation can still freeze the loading label. The final Marco outlier coincides with impact at 8.1 s. The separate forced graphics change and exit test hit 3.27 s in the mirror room. Do not call these stalls solved. No reduction in quality settings. campaign_sprint.gd rooms passed pause, board restoration and five saved outcomes. An earlier rooms cancel pass also passed. Forced Escape during preparation, real mic hardware and a full manual campaign remain unverified.

## P1 · Director review

[Complete original Continuity.md](Continuity.md) is submitted unchanged. Its description of the old unlock-only check is historical. No proposed lore edits or ending rewrites were made.

**Tested** with discovery_test.gd, its restore pass, collapse_test.gd and campaign_sprint.gd. The existing tapes list records entitlement only. Slot-local presented_records tracks presentation through the archive or playback panel, including silent full transcripts, without inferring comprehension. A scrolling transcript must reach its last page. Recognition requires the devlog milestone, actual log presentation and tapes 021 and m01. Acceptance also requires m03. A legacy slot can replay evidence. Existing completed stages are not revoked. Original ending keys are unchanged.

| Simulated round limit | Hands to story credit 38 | Attempts |
|---|---:|---:|
| 2 | 104 | 14 |
| 6 | 114 | 7 |
| 26 | 112 | 3 |
| Unbroken | 116 | 1 |

**Bottleneck.** Story credit is not story completion. One unlock per stage advance supplied only 004, 001, m01, 012 and 009. The 021 and m03 prerequisites were still unavailable via that path. The progression simulation assumes discoveries are resolved when eligible. **Proposed for approval** after the appropriate stages, offer missing essential records in quiet shop visits during the same run. Keep listening optional and support the same text path. No thresholds or loss requirements were changed.

## P2 · Price study

**Prototype only** in F9 Shop builds + rising prices. The first unrepeated deal pairs one of six targets with a related charm at one coin off. A tooltip names the pairing. Neither a purchase nor a reroll transfers the discount to other stock. Standard stock and prices remain unchanged. The across-the-board discount is simulation only.

**Tested** with dice_study.gd offers, 80 matched seeds per tier and policy, 1,200 runs. Means are round reached, capped at 20. Distinct sets count unordered final charm IDs, not unique strategies. Clears require winning round 20.

| Policy | Beginner / average / optimized | Distinct sets | Clears |
|---|---|---|---|
| Standard | 11.68 / 16.39 / 19.06 | 77 / 79 / 74 | 1 / 6 / 40 |
| Expanded | 11.01 / 15.01 / 18.34 | 53 / 58 / 71 | 0 / 1 / 28 |
| All expanded charms one cheaper | 12.36 / 16.60 / 19.41 | 55 / 67 / 66 | 0 / 12 / 60 |
| Partner discount | 10.83 / 14.58 / 18.34 | 53 / 58 / 71 | 0 / 0 / 28 |
| Prefer affordable pair | 10.83 / 14.58 / 17.05 | 53 / 58 / 69 | 0 / 0 / 16 |

The optimizing bot normally rerolled instead of taking both. When encouraged to buy the pair it took both in 51 of 80 runs. Mean final wallet for optimized players was 9.56 standard, 4.73 expanded, 5.45 cheaper and 4.90 when preferring the pair. Under blanket discounts 77 of 80 optimized runs had at least two scaling items among Echo, Rent, Grow, Film, Momentum, Collector and Relay. They averaged 19.68 versus 12.67 in the other three. Selection and survival bias preclude a causal claim. Keep standard prices. Test whether real players enjoy a cheap second pick before considering adoption. dice_alpha.gd and discovery_test.gd checked the 62 cards, sticker and reroll behavior, Mags, actual discounted debit and standard restoration.

## P3 · Technical follow-up

- **Audio.** Verbose music_switch_test.gd initially retained 13 WAVs and 13 playback handles. Using the existing test drain eliminated the warning on retest. A forced --quit-after 900 internal alpha still retained one WAV and one playback handle. No delay added to real quit and no music changes. Recheck ordinary exits on hardware.
- **Desktop.** stage_checks.gd passed. Vulkan's native transparent flag was true and the rendered corner had zero alpha after hide/show at 96, 192 and 128 px. DisplayServer reported compositor transparency unavailable. This is a plausible reason for the rectangle. No actual desktop pixels captured and no overlay settings changed. Test optional in-window fallback with Claude before rollout.
- **Claude handoff.** Please review wrist atlas termination, sleeve continuity and second bend on the touch poses. Check the laptop cuff around 5.7 s and closed-lid grip around 6.9 s. No artwork changed here.
- **Internal alpha.** tools/alpha_build.ps1 succeeded. Two 900-frame disposable-profile launches exited 0. First reported 165 FPS with VSync at startup. This is not a gameplay benchmark. Verbose mode also reported a duplicate AMD layer and an incompatible Overwolf Vulkan layer skipped by the loader. No system changes made. No publication. [Trailer and source record](../../promo/trailer/README.md) are separate from the game package.
