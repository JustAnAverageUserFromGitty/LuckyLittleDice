# Luck, order and copies in the shop (Tested prototype, 2026-12-23, Claude)

The user asked for a reroll that costs more each time, more and better items, luck-based ones, and charms that work on each other like Blueprint and Brainstorm in Balatro. All names, numbers and lines are **Proposed**.

**Reroll:** 2 coins, then 3, 4, 5 ... until the next shop. Also in the demo. `builds.cost()`.

| Charm | Does | Coins |
|---|---|---|
| Tracing Paper | What the charm below it does, once more | 10 |
| Follow Leader | What the top charm does, once more | 10 |
| Dominoes | x0.1 more mult per charm below it | 5 |
| Hungry Box | Each round it eats the charm below: +2 mult per coin that one cost | 6 |
| Lucky Clover | Every "1 in" chance is twice as likely | 6 |
| Coin Flip / Eight Ball | 1 in 2: x2 / 1 in 8: x8 | 7 / 7 |
| Wishbone | Each scored 6, 1 in 3: x1.5 | 6 |
| Scratch Card | 1 in 6 every hand: 6 coins | 4 |
| Raffle Ticket | A new number each round, +3 mult for each one scored | 5 |
| Unlucky Sock | Grows +1 mult whenever a chance misses | 5 |
| Do-Over | 1 in 3: a roll is free, up to 3 a hand | 6 |
| Window Shopper / Free Sample | +1 mult per reroll / first reroll free | 5 / 4 |
| Fuzzy Dice / Paper Crown | x1.5 per weight charm / x1.2 per charm of 4 coins or less | 6 / 6 |

Stickers: Lucky (5: 1 in 4 +12 mult, 1 in 4 4 coins), Crystal (4: x3, 1 in 4 it cracks). Treats: Fortune Cookie, Dandelion, Grab Bag.

- **Order counts.** Click a charm: two arrows and Sell appear beside the title.
- **The sum before scoring never knows the luck.** It shows the result without it, and "+?". The odds on a card are the real ones (`lucky_test` measures them).
- **Each charm shows what it did** in the row when a hand is scored: "x8", "+2 mult", "miss".
- A wild sticker picks its number before the luck is rolled, otherwise it would get six tries.
- Pip's lines for the box, the paper and expensive rerolls are in `main.LINES` and `uneasy.gd`.

**Balance** (`lucky_balance`): a player who always buys the best thing reaches round 25.6 on average instead of 22.2. Late runs are easier with good combinations. Nobody has played it yet.

**Where:** `core/lucky.gd` (cards, copies, odds), `rules.calc` (all charms now in one loop, top to bottom), `main.gd` from "Luck, order and copies". The 40,000-hand comparison (`lucky_test same OLD`) shows that every older charm counts as before.
**Try it:** F9, NEW ON THE TABLE, "5 luck charms" (five sets), "Next shop".
**Not touched:** Astra's trial with 15 more cards, 6 stickers and 6 treats stays off. It was never approved.

What it is based on: the reroll and the two copying jokers of [Balatro](https://pixeltwelve.com/guides/balatro-shop-prices-slots-rerolls), its [joker that doubles all odds](https://commonsensegamer.com/balatro-dice-joker-explained-hcfe/), and its designer on [managing risk](https://rogueliker.com/balatro-interview/).
