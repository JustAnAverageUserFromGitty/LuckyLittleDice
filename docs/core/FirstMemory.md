# First memory · 20 December 2026

**Tested prototype.** F9 → Campaign test on an isolated slot. Normal play still uses Round 10. F7 shows the opening requirements. The developer export records opening_hands and opening_friends for the initial prompt. Timing choices remain experimental.

## What opens the workshop

The first automatic visit needs the group photograph and introductions to two distinct friends. The pilot must have scored at least 12 hands across attempts, with at least three after the picture. Hands need no minimum score. A long loss streak, the first successful run and an existing file can all qualify. There is no real-time gate for the first visit. The existing short story and dialogue recovery checks still apply.

The first eligible board opportunity presents Visit, Later and Skip. After Later or an early exit, wait four more hands before the next automatic offer. The existing voluntary request remains available. Skip counts as resolved for scheduling and starts a fresh 20–30 active-board-minute window. A visit reserves that window on entry. The player can progress without accepting. Content limits still filter rooms. No workshop prompt in the shop.

Fast play can leave no empty hand after dialogue. After 22 quiet seconds the first invitation can use a settled roll. This never permits an active roll, unfinished dialogue, open menu or calm run. Story credit accumulates during the introduction. A visit grants no face changes or advanced story stage.

## Character interactions

Bo falling asleep on a held die and Nib thanking the player connect affection to a choice. Tilly's scrapbook and Mags tracking scores show two reasons for remembering a number. Biscuit finding a pencil gives the table an object with personal meaning. The photo then makes “always together” a promise the player has context for.

The normal hold and score lines alone can miss players who never hold or seldom win. The campaign reuses first lines from friends.talk after hands three and seven when introductions are missing. It favours a saved seat when available, avoids absent friends, and never requires a pet, coin, six, win or answer. If fewer than two friends are available on an old file, exhausted choices cannot deadlock the story. No new dialogue, currency or art. The counters confirm a line was shown, not that the player read or cared about it.

## Automated route results

Godot 4.8, disposable user directories, fixed 15 fps, seed 42644. No manual encounter requests or Pip clicks. The pilot accepted the first natural offer, exited once the workshop viewport was attached, verified the board and skipped the repeat. These game-clock timings exclude playing the workshop objectives. This is one run per strategy, not a human time estimate.

| Strategy and action interval | Photo hand | Entry hand | Friends seen | Run / round | Workshop | First face change |
|---|---:|---:|---|---|---:|---:|
| Fast, keep high dice and shop, 0.4 s | 12 | 18 | Bo, Tilly, Biscuit, Nib | 2 / 4 | 1:22 | 3:33 |
| Average, limited rerolls, 1 s | 8 | 12 | Bo, Tilly, Nib | 1 / 6 | 0:50 | 2:37 |
| Slow, score first roll, 2 s | 8 | 12 | Tilly, Mags, Biscuit | 1 / 5 | 1:04 | 3:13 |

All entered in arc stage 2 before admission. The fast strategy takes more actions per hand and encountered more dialogue. Its initial empty-hand-only test missed every invitation for 900 simulated seconds. After the settled-roll fallback, the rolled dice, holds, points, remaining rolls and hands, coins, phase and round matched on return. The other two returned to empty hands.

**Regression checks.** first_memory verifies missing photo, friend fallback, preserved credit, avoidance, safe board, calm, dialogue, animation, Later across a slot reload, Skip, no repeat in the same hand and subsequent variable eligibility. campaign_sprint, pacing_trial, pacing_probe and campaign_state cover scheduling, diagnostics, baseline and save behavior. The initial subsequent-visit fixture tried to launch twice on the same hand. It now asserts that rejection before advancing one hand.

**Human test.** Check whether players recall two friends without prompting, whether they had time to read the photo line, and whether a prompt after a settled roll feels intrusive. Compare a fresh visit with Later. Verify that the first change still feels earned after playing the whole workshop. Keep the campaign disabled by default pending that review.
