# What other horror games do, and what we took · Claude · 2026-12-22

Asked for by the user: "research more of how humanize the experiance in phobia and add more items that are unquie or that set pip off". Read from interviews and articles, not from playing the games. Everything built from it is a **tested prototype**, and the charm lines and ward lines are **Proposed**.

## What they do

| Game | What works, in the makers' or reviewers' account | Ours |
|---|---|---|
| Amnesia, The Bunker (Frictional) | Start from the feeling, then drop whatever is fun but works against it. The player's own mistake is the best fright | Doors in the watched street: he has to shut them himself, and too late is too late |
| The Bunker | Slow, audible handling. Frights follow what the player does, not a line on the floor | `fright.gd` waits until he turns round, at a different moment every visit |
| Amnesia | What the player believes matters more than what the code does | The hospital people are never a danger. Nobody says so |
| Alien: Isolation | The background steps back and his own breath and clatter come forward as the threat gets near. Ordinary noises keep the body real | Footsteps now sit under the room, every place has its own life (`_life()`), and it stops when it should |
| P.T. | The same corridor, one thing different each time | Already in the stairs and the theatre |
| Still Wakes the Deep | From the designer's own fear as a child. The way out gets narrower. Doors were the hardest thing. Stamina was cut because it only annoyed | Shelves: the way out is a crawl. Doors now swing away from him |
| Inscryption | Objects that ask something of you | Five charms that unsettle Pip |
| SUBSUMED, Mouthwashing | You pull yourself forward by hand. Strength comes from having little | The crawl under the shelves |

Also used: a prepared player startles harder, and sound does most of it. A scare in the corner of the eye beats one in the middle. Look for what was safe as a child and turn it a little.

## What was built from it

**Random frights** (`rooms/fright.gd`). One or two per visit, first after 24 to 75 seconds, never the same moment. `face`: somebody is right there when he turns round, a third of a second. `slam`: something falls behind him. `ear`: a breath at one ear until he looks. Not in the shelves, the sound house or the theatre: they live on nothing coming. Not in the street, the boat or the depths either, which have their own. The mirror house only has the sounds, because nothing wrong is ever in that room itself. With flashes off or reduced motion there is only a soft sound. Never in the 2D game.

**Something comes along** (`scripts/follows.gd`). One to two and a half minutes after an F9 room, back at the dice: one quiet sound from in there at one ear, and for three seconds the game's own window has another name ("they are still outside"). Once per visit. Not a jumpscare. The title stays as it is with outside effects off or in streamer mode. The titles are Proposed. Test `follows_test`.

**Five charms**, prices and effects in `rules.gd`, Pip's lines in `scripts/uneasy.gd`:

| Charm | Effect | What Pip does |
|---|---|---|
| Hand Mirror | Dice read the same backwards: x3 | "Is it looking at me?" |
| Candle Stub | First hand of the round: x2 | "It hasn't got any shorter. ...Have you been counting?" |
| Empty Frame | +1 mult per empty charm slot | "Who goes in there?" |
| Loose Button | Exactly four dice score: +40 | "It isn't mine. I don't have a shirt." |
| Name Tag | A die that shows its own place: +2 mult | "Don't write on it." |

No line says a fact about June or the father. Anything that would change Pip's story waits for the user.

## Sources

[Frictional, four ways to design for horror](https://www.gamedeveloper.com/design/four-ways-to-design-for-horror-from-i-amnesia-i-dev-frictional-games) · [Ten horror design tips](https://www.gamedeveloper.com/design/10-horror-game-design-tips) · [Making of The Bunker](https://www.superjumpmagazine.com/the-making-of-amnesia-the-bunker) · [Lying to players](https://www.gamedeveloper.com/design/-i-amnesia-i-dev-makes-the-case-for-why-lying-to-players-is-sometimes-good-game-design) · [The Bunker, interview](https://gamingbolt.com/amnesia-the-bunker-interview-semi-open-world-structure-stalker-and-more) · [Rebirth, interview](https://www.siliconera.com/amnesia-rebirth-interview-letting-players-frighten-themselves/) · [Still Wakes the Deep, lead designer](https://storymodeinfo.substack.com/p/still-wakes-the-deep-lead-designer) · [Still Wakes the Deep, interview](https://www.techradar.com/gaming/still-wakes-the-deep-interview) · [Why jump scares work](https://www.popsci.com/science/why-jump-scares-are-effective/) · [The audio of Alien: Isolation](https://www.pcgamer.com/the-audio-of-alien-isolation) · [Inscryption review](https://www.pcgamer.com/inscryption-review) · [P.T.](https://en.wikipedia.org/wiki/P.T._(video_game)) · [Influence of P.T.](https://filmstories.co.uk/features/the-lasting-influence-of-hideo-kojimas-p-t/) · [SUBSUMED](https://store.steampowered.com/app/4259220/SUBSUMED) · [Minimalism in Mouthwashing](https://www.superjumpmagazine.com/minimalism-in-mouthwashing/)
