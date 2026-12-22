# Horror director · 20 December 2026

**Prototype for human testing only.** In a debug build, choose a disposable slot and turn on F9 → Campaign test. Use F7 during play and export the local report from F9. No new switch, campaign approval or encounter schedule. The default route still uses the original 45-minute wall clock. Do not switch modes on a real save for comparisons. Existing campaign test progress remains slot-local.

## Treatment

- **Atmosphere.** Dread is the internal budget for effect frequency. It does not assess the player's feelings. Cap at the phase ceiling (40, 60 or 80). At the peak, block atmospheric checks and incidental refills for 90 seconds of focused play. A fresh peak cannot reset this countdown. Pauses, menus, lost focus, scenes and 3D time do not consume it. Recovery is session-local. F7 distinguishes relief from ordinary quiet.
- **Story.** Give pending discoveries the next suitable boundary. The existing clock still handles the photo, admission, face changes, false credits and log. Keep healing, previous stage, visibility, calm runs, dialogue and gameplay checks. Admission and friend loss protect their lines without moving the major deadline. Required story scenes can happen during atmospheric recovery. This is relief from incidental pressure, not a promise that every scene is gentle.
- **Major.** Existing campaign deadlines use 20–30 active board minutes. Ordinary major checks yield to recovery and pending discoveries. Keep the existing Round 10 workshop exception and voluntary requests. The Warning Email uses the major event start hook. This trial does not add an automatic email trigger. Test reservations leave the original wall-clock stamp alone.
- **Measurement.** The report's cooldown_blocked_boundaries counts a candidate once at a safe run/hand/phase boundary when the deadline alone is in the way. A delayed opportunity can still be offered later. story_delay_frames measures blocked frames rather than distinct missed events. Relief start/end entries use active board time. Do not count a partial interval across shutdown.

## Automated comparison

Godot 4.8, disposable profiles, microphone disabled. In pacing_trial the original isolated 281 peak needed 788.75 seconds to drain to five. With new incidental inputs attempted every half second, 60, 90 and 120 seconds ended on time. They respectively blocked 4, 6 and 8 of 10 probes spaced 15 seconds apart. Use 90 provisionally as the middle setting. Human comfort and fear remain unmeasured.

After a reservation, sampling an otherwise eligible major every five minutes blocked eight checks before minute 45 in the original. Across 100 seeded campaign draws it blocked an average 4.55 checks. The first successful sample fell at minute 25 or 30. These are synthetic samples of actual gate functions. They are distinct from workshop starts and from the time it takes to reach the required story stage.

Campaign route trial used seed 42644, windowed fixed 15 fps with accelerated rendering, onboarding skipped, no clicks on Pip, no manual requests. It accepted an offered workshop, then left it after the viewport was attached to continue measuring the board. No forced completion. Timings are game seconds up to 900 seconds, ten retries or both observations. The original uses real wall timers for some checks, which advance more slowly than simulated time in this harness. One sample per strategy cannot predict human timing. Different scheduler choices can change subsequent random draws.

| Route | Admission | First face change | First 3D viewport | Stopped | Cooldown-only boundaries |
|---|---:|---:|---:|---:|---:|
| Score first, default | 176.46 | unseen | unseen | 592.06 | No timed workshop route |
| Score first, test | 96.59 | 119.86 | unseen | 900.06 | 9 workshop |
| Keep and shop, default | 435.32 | 702.79 | 98.59 | 742.53 | Round 10 bypass |
| Keep and shop, test | 174.32 | 199.99 | 108.92 | 239.79 | 2 workshop |

The test pilot reached Pip's first change 23.27 and 25.67 seconds after admission. The original keep strategy took 267.47 seconds from admission. The original score-first session ended without a change after admission and ten retries. Score-first peaked below Round 10 on both routes. Campaign test kept the first workshop eligible after the photo but its automatic deadline was beyond the sample.

For keep and shop, the test report logged 18 roll frames and 10 dialogue frames holding face progression. On score-first, counts across all face changes included 510 calm frames, 466 scene frames, 97 dialogue frames, 83 roll frames, 36 shop frames and 12 game-over frames. These are deliberate waits. They can overlap with other gates. The original has no comparable delay report.

**Verification.** pacing_trial, pacing_probe, campaign_sprint and campaign_state passed. The trial invoked the email reservation hook, not the full email presentation. It also started the real face sequence with zero scratches during relief and verified that calm, bandages and story gaps still block it. An early accelerated workshop exit attempted playback before attachment and a subsequent legacy trial terminated abnormally without a trace. The pilot now draws the requested frame and waits for the live viewport before leaving. All four final comparison runs exited successfully with empty error logs. The comparison is not a full rendering or accessibility audit.

**Decision after human tests.** Compare perceived relief and narrative clarity with Campaign test on and off, including players below Round 10. Decide whether to keep 90 seconds and whether the first invitation needs a separate earlier opportunity. No default changes approved.
