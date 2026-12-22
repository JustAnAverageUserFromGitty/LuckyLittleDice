# Standalone dice study · 20 December 2026

**Tested prototype, balance approval pending.** In the Godot debug game, choose F9 → Shop builds + rising prices before the first shop. The Windows release build keeps standard offers. The price curve, score goals, friend powers and narrative gates in the standard game remain unchanged. No new art dependencies.

## What's in the box

| Kind | Standard | Existing experimental | New | Trial total |
|---|---:|---:|---:|---:|
| Charms | 25 | 9 | 6 | 40 |
| Stickers | 6 | 0 | 6 | 12 |
| Treats | 4 | 0 | 6 | 10 |

The standard pool already has per-round scaling, weights on 1, 3 and 6, scored parity, pair, straight and house incentives, sixes, low dice, roll conservation, last-roll payoffs, combo scaling, money and a story charm. The earlier experiment adds Small Fry, Prism, Tandem, Recipe, Relay, Rainy Day, Receipt, Backpack and Inside Out. The standard stickers offer points, income, multiplication, wildcard, mult and a charm collection payoff. The old treats add hands, rolls, combo training or a lower goal.

| Trial addition | Decision |
|---|---|
| Hopscotch | Keep 1, 3, 5 to turn a pair or two pair into a short straight. Try Odd Party. |
| Gears | Score 2, 4 and 6 together. The 2–6 straight works, as does Plus One on two even pairs with an even kicker. |
| Plus One | Keep the kicker of two pair to earn its face effect and friend charge. |
| Baton | Hold three fully charged friends in the scoring set instead of spending every power immediately. |
| New Trick | Switch combos and borrow the previous combo's higher level for this calculation only. |
| Footbridge | Convert a 1/6 full house into five of a kind. This can give up a Cozy Home bonus. |
| Lifeline / Twin | The 1 joins any scoring set. The 2 rewards other matching faces. |
| Key / Corner | Place the 3 with a ready friend or keep the 4 for straights. |
| Clock / Token | The 5 rewards unused rolls. The 6 pays only on the last roll. |
| Toast / Mint | Score all dice on the first hand or upgrade the next pair to two pair. |
| Soda / Pie | A straight adds two rolls to the following hand. A full house trains future pairs. |
| Jam / Cocoa | Find 1 and 2 together for a double. Cocoa gives awake friends one charge immediately. |

Other new food is a one-shot next-round effect. A consumed effect is removed only when scoring. Trial receipt counts at most 12 spent coins. Earned scoring coins cap at 6 per hand, separate from normal round and ability income. Trial refreshes cost 2, 3, 4, 6, 8 then +2 each, reset each shop. Those settings live in core/builds.gd. After the first win the trial offers a hand objective and a resource or flexibility choice, both priced at 7 or less. From shop three, the first deal favors a scaling charm and a partner for something owned, if available. Return and Old Note keep their existing priority.

## Reproducible simulation

Run tests/dice_study.gd in Godot with a fresh profile under .wipe-check/core. Each pass runs 24 groups × 80 fixed seeds, using rules.evaluate, first-run targets, shop dealing, five charm slots, charge management and actual costs. Two passes used matched seeds, not independent cohorts. See [first pass](dice-results-first.json) and [revised shop](dice-results.json). Round reached includes a failed round. The model stops at 20 and understates upper tails. Cap counts players who cleared round 20. Wallet is coins at exit. Peak is the largest exit wallet. Refresh counts are totals.

| Policy | Standard round | Trial round | Standard wallet | Trial wallet | Trial peak | Cap /80 | Refresh |
|---|---:|---:|---:|---:|---:|---:|---:|
| Beginner | 11.68 | 11.01 | 7.69 | 5.85 | 27 | 0 | 0 |
| Average | 16.39 | 15.01 | 8.63 | 5.05 | 27 | 1 | 0 |
| Optimised adaptive | 19.06 | 18.34 | 9.56 | 4.72 | 28 | 28 | 92 |
| early | 17.63 | 15.05 | 9.28 | 3.49 | 27 | 5 | 13 |
| even | 16.99 | 15.79 | 12.82 | 5.50 | 32 | 8 | 50 |
| house | 18.32 | 16.66 | 9.49 | 4.10 | 28 | 14 | 63 |
| late | 18.76 | 17.89 | 12.21 | 6.10 | 51 | 21 | 88 |
| low | 17.91 | 15.70 | 2.31 | 3.35 | 16 | 6 | 58 |
| odd | 15.20 | 16.27 | 3.75 | 1.76 | 11 | 10 | 50 |
| pairs | 18.84 | 16.94 | 10.41 | 4.42 | 32 | 18 | 53 |
| six | 17.71 | 17.21 | 16.66 | 8.09 | 47 | 27 | 81 |
| straight | 17.45 | 15.49 | 6.34 | 4.13 | 26 | 10 | 56 |

Beginner keeps a repeated high value, takes at most one reroll and buys the first affordable charm. Average keeps the most frequent number, uses Mags selectively and buys upgrades. Optimised is a heuristic with targeted keeps, priority buys and up to two refreshes, not a perfect solver. Adaptive prefers pairs, switches toward straights or low values with matching charms. Early scores a pair or better quickly. Late favors exhausting rolls. All models omit horror, optional objectives, notebook moves, selling and all active powers except Mags. The simulation limits wildcards to one and buys at most one of each item type per shop. Results describe these policies, not humans.

## Interpretation and approval

- The first expanded deal diluted useful items. Revising it moved beginner 9.10 → 11.01, average 14.40 → 15.01 and adaptive 17.90 → 18.34. All remain below standard. Keep the trial optional.
- Sixes still work. Their exit wallet dropped from 16.66 to 8.09. The adaptive and last-roll strategies went farther. A single sixes nerf would miss the bigger advantage of stacking scaling charms.
- The first goal increase after round five compounds the first-run growth from 36% to about 45.5% before rounding. Trial beginner losses peaked at round 11 and average at 14. The cap hides the hardest wall for optimised builds. Measure experienced-run targets separately before altering the curve.
- In the adaptive trial, Echo + Grow reached 20 in 7/7 co-ownerships and Echo + Rent in 8/8. Film + Grow averaged 18.68 over 40. These are selection-biased associations. Acquiring a second charm already requires survival. Test additive stacking as a separate proposal.
- Odd Party and Even Steven can already trigger on a lone high die. Hopscotch and Prism overlap when collecting different faces. Early cash-out lagged despite Patience. Token and Gold compete for a single income role. Still Here deliberately has no scoring effect. Echo's 17 purchases from 557 offers suggest a price problem under this policy. Do not remove rare or story items based on the bot.
- Next review should compare what people buy in the opening shop, reroll spending and unspent power dots. Keep the five-slot limit. Do not change campaign gates based on this test.

## Presentation and verification

F toggles quick rolls outside the tutorial. Hold Shift for a quick roll. A two-impact tumble uses the existing six-face shader. The existing reduced-effects setting softens rotation and suppresses the landing bounce. Score shows final arithmetic including Mags and bonuses. Hover for levels and coin income. With the friendship preview active, available scoring friends are listed. Existing scoring reactions keep their triggers. Major hands have a named score pop. The shop shows short labels and full tooltips including selected face replacement or stacking. No new Claude art was edited.

Rendered dice_alpha checked all 62 card descriptions and header bounds, six live sticker applications, Cocoa, score preview, shop prices and roll speed. The matched roll took 25 versus 14 frames at 30 fixed FPS. core_sim also passed.

## Usage · optimised adaptive trial

Purchase frequency is buys per appearance, not activation rate. The JSON includes all policy groups, end-round histograms and co-ownership counts.

| ID | Bought | Offered | Frequency |
|---|---:|---:|---:|
| allin | 16 | 63 | 25% |
| baton | 7 | 44 | 16% |
| book | 61 | 146 | 42% |
| bridge | 8 | 72 | 11% |
| carry | 6 | 77 | 8% |
| clock | 97 | 134 | 72% |
| cocoa | 44 | 157 | 28% |
| collector | 8 | 13 | 62% |
| corner | 80 | 116 | 69% |
| cozy | 9 | 38 | 24% |
| dreams | 1 | 18 | 6% |
| echo | 17 | 557 | 3% |
| evens | 8 | 40 | 20% |
| film | 68 | 123 | 55% |
| gears | 7 | 87 | 8% |
| gold | 85 | 119 | 71% |
| grow | 48 | 266 | 18% |
| guest | 7 | 76 | 9% |
| hug | 10 | 75 | 13% |
| jackpot | 0 | 13 | 0% |
| jam | 49 | 130 | 38% |
| jar | 7 | 66 | 11% |
| juice | 31 | 137 | 23% |
| key | 101 | 152 | 66% |
| mint | 68 | 159 | 43% |
| momentum | 16 | 53 | 30% |
| mult | 72 | 114 | 63% |
| odd | 8 | 36 | 22% |
| pairs | 7 | 51 | 14% |
| pal | 97 | 130 | 75% |
| patience | 9 | 38 | 24% |
| penny | 40 | 144 | 28% |
| pie | 61 | 133 | 46% |
| piggy | 1 | 12 | 8% |
| plus | 89 | 127 | 70% |
| pocket | 9 | 39 | 23% |
| prism | 6 | 91 | 7% |
| receipt | 4 | 39 | 10% |
| recipe | 4 | 85 | 5% |
| relay | 18 | 27 | 67% |
| rent | 41 | 287 | 14% |
| reverse | 0 | 20 | 0% |
| sixes | 1 | 15 | 7% |
| skip | 6 | 63 | 10% |
| snack | 57 | 156 | 37% |
| soda | 60 | 147 | 41% |
| spare | 80 | 119 | 67% |
| steps | 7 | 76 | 9% |
| still | 0 | 20 | 0% |
| streak | 2 | 56 | 4% |
| switch | 7 | 34 | 21% |
| tandem | 8 | 88 | 9% |
| third | 3 | 20 | 15% |
| tiny | 8 | 56 | 14% |
| toast | 67 | 170 | 39% |
| token | 87 | 120 | 73% |
| twin | 71 | 103 | 69% |
| weight1 | 5 | 45 | 11% |
| weight3 | 2 | 30 | 7% |
| weight6 | 0 | 49 | 0% |
| wild | 45 | 132 | 34% |
| x2 | 76 | 113 | 67% |
