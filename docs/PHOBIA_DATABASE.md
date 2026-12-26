# Phobia database · 100 planned fears

Status tracker for the fear experiences. The full design of each one, including story, access options and tests, is in [phobia-design-bible.md](phobia-design-bible.md). Scare and sound ideas are in [scare-direction.md](scare-direction.md).

- **This file** decides the status. **The bible** decides the design details. If a design changes, update the bible first, then the row here.
- F numbers are permanent names, not the order players meet them.
- Chapters are suggestions and are not approved.
- Fears marked * are themes or situations, not named phobias.
- Size: **M** medium, **H** high, **S** small.

## Status

| Word | Meaning |
|---|---|
| Proposed | Written down only |
| Prototype | Works separately, not in the game |
| Implemented | In the game |
| Tested | In the game, and its test passed after the last edit |

A fear is complete only when it meets all eight points in [MASTER_PLAN.md](MASTER_PLAN.md#what-every-fear-needs-before-it-counts-as-finished). The **User** column tracks the user's approval separately: **—** not reviewed, **Yes** approved, **No** rejected.

## Progress

**Goal since 23 December 2026, by the user's decision:** 50 finished fears first, then the rest of the 100. Today 19 are in the story, plus January 9. For the 85 that are not built there are [new outlines and an order for the next 31](core/Claude-planned-fears.md), Proposed. None is complete by the eight points yet: people have not played and approved them.

**In the story since 23 December 2026, by the user's decision:** F001, F002, SCOPO, MARCO, F031, F065, M008, F032, F095, TRYPANO, F042, F071, F051, F014, F013, F094, then January 9 (ROUTE9). Where a note below says "not in the campaign" or "F9 only", this line is newer. The rooms themselves still wait for the user's approval. [Order, times and tests](core/Claude-story-and-new-fears.md).

**Tested prototype, 24 December 2026, night:** TRYPANO has more, thinner and really pointed needles that take their time, asked for by the user ([log](DEVELOPMENT_LOG.md)). Proposed until played.

**Tested prototype, 26 December 2026:** every 3D room was played by strangers of eight kinds, every big scare was looked at in pictures, and what missed was fixed ([log](DEVELOPMENT_LOG.md)). No person has played it.

**Tested prototype, 26 December 2026:** **F007 Quiet Hours**, the laundry cellar (`f007_play`, `stranger`). No person has played it. [Log](DEVELOPMENT_LOG.md).

**Tested prototype, 25 December 2026, last:** F041 has a new place and story (honey instead of the park), and two common fears are new: **F083 flying** and **F081 fire** (`f041_play`, `f083_play`, `f081_play`, `stranger`). [Log](DEVELOPMENT_LOG.md). No person has played them.

**Tested prototype, 25 December 2026, night:** F041 plays in a park, F042 has a second house, a chase and a modelled spider, F013 a camp and a real fall, TRYPANO other people who have it too (`f041_play`, `f042_play`, `f013_play`, `trypano_play`, `stranger`). [Log](DEVELOPMENT_LOG.md). Proposed until played.

**Tested prototype, 25 December 2026, night:** F002, F031, F032, F065 and F095 are larger, asked for by the user (`f031_play`, `f032_play`, `f095_play`, `hall_fears_play`, `stranger`). [Log](DEVELOPMENT_LOG.md).

**Tested prototype, 25 December 2026, last session:** F042 and F094 are much larger, both with new moments, asked for by the user (`f042_play`, `hall_safe_play F094`, `stranger`). [Log](DEVELOPMENT_LOG.md).

**Tested prototype, 25 December 2026, evening:** F013 is a new room, the glass bridge, asked for by the user (`f013_play`). The figures of F065, F094 and F095 were made again, because the user did not believe them (`figure_look`, `father_look`). [Why](scare-notes-three-great-games.md).

**Tested prototype, 25 December 2026, morning:** F095, F065, F094 and F013 each have somebody who comes for him now, asked for by the user (`f095_play`, `hall_fears_play F065`, `hall_safe_play F094`, `f013_play`, `stranger`). [What comes, how it ends](core/Claude-which-fear.md#what-comes-for-him-and-how-it-ends). Not played by a person, not approved.

**Tested prototype, 25 December 2026:** a new fear, **F041 Trypophobia, fear of small holes**, asked for by the user (`f041_play`, normal and gentle). F051 is a chase down nine floors now, F032 has dolls that climb on him, and every fear but F014 and ROUTE9 ends in a hit. [What comes, how it ends, which rooms are strong enough](core/Claude-which-fear.md#what-comes-for-him-and-how-it-ends).

**Tested prototype, 24 December 2026, late:** no two fears share a scare or a hit any more, asked for by the user. [Whose is what](core/Claude-which-fear.md#nothing-twice). MARCO, the arcade, is Coulrophobia, "Fear of clowns", now (Proposed); Automatonophobia is F031 alone. F034, Clown unease, stays an idea and would need another fear if MARCO keeps this one.

**Tested prototype, 24 December 2026:** the scares in between of TRYPANO, F095, F002, F051, F071, MARCO and F032 now come out of the fear itself, asked for by the user. [Which fear has what](core/Claude-moving-like-a-game.md). The new ones are Proposed.

**Tested prototype, 23 December 2026:** M008, the boat: June, her mitten, after the jump, the ending. [Notes](core/Claude-boat-June.md).

**Tested prototype, 23 December 2026:** harder hits, quiet random things and new last moments in MARCO, F071, F051 and F094. [Which fear has what](core/Claude-harder-hits.md).

**Tested prototypes · F042 and F032**, 23 December 2026, from Astra's script. The user played F042 on 24 December: "everything worked ok", but it could not be finished and a can floated. Both fixed the same day. Tests: `f042_play.gd`, `f032_play.gd`, `f032_judge.gd`, `room_pause.gd`. The dice change of either is not built.

**Tested prototypes · F013 and F031**, 23 December 2026. Tests: `f013_play.gd`, `f031_play.gd`, `room_pause.gd`. [What happens, research, numbers](core/Claude-two-more-fears.md). The dice change of either is not built.

**Second pass, 21 December 2026** on every F9 encounter except F014: [what changed](core/Claude-every-phobia.md), then [ways in and hits](core/Claude-ways-in-and-hits.md) after the user's feedback. Not approved.

**Tested prototypes · F071 and F094** full F9 encounters, 2026-12-21, see [false security](core/Claude-false-security.md). Not approved, not in the campaign. Test: `hall_safe_play.gd`.

**Tested prototypes · F002 and F065** full F9 encounters, 2026-12-21, see [two new fears](core/Claude-new-fears.md). Not approved, not in the campaign. Test: `hall_fears_play.gd`.

**24 December 2026, from the user and the playtesters:** F013 has no long hand any more, what he trusts gives way instead ([before and now](core/Claude-two-more-fears.md), Tested prototype, `f013_play`, not approved). With his head down nobody turns further than 50 degrees to the side, in F014 and every other 3D room (`neck_test`).

**24 December 2026, evening:** F042, F031 and F065 have scares of their own ([ten, each with its reason](core/Claude-moving-like-a-game.md), Tested prototype, `fright_test`, not approved). F014, SCOPO, M008 and ROUTE9 have no random scares, only what happens in their story. F013 has three and F032 has three of its own since the same night.

**24 December 2026, night:** the user asked for many more dolls and another story in F032, and that every phobia uses only its own fear, with notes from games that are about it: [notes](scare-notes-by-fear.md), [room by room](core/Claude-which-fear.md). F032 is a new room to play (Tested prototype, `f032_play`, not approved). F051 lost two scares that belonged to no fear in particular.

**Prototype · F014** full F9 encounter with its own way in and out, see [Bathophobia](core/Bathophobia.md). Not approved, not in the campaign.

**Tested prototype · F095** rebuilt as the house on 2026-12-19, see [Spectrophobia](core/Spectrophobia.md). Not approved. Test: `house_play.gd`.

**Tested prototypes, F9 only, outside the 100** SCOPO Scopophobia and TRYPANO Trypanophobia (21 December 2026). Not approved for the campaign. Second round 22 December: a ward behind the corridor, 53 people in the street, then [hiding, being eaten and a real hospital](core/Claude-eaten-and-hospital.md), see [log](DEVELOPMENT_LOG.md). SCOPO shares its name with F004 *Audience of One*: open question. [Details](core/Claude-needles-and-neighbours.md)

**Tested · R004 3D prototypes only** F014, F051 and F095 run as F9 previews, including reduced variants. See `alpha_test.gd`, `mirror_play.gd` (F095) and [runtime evidence](core/Release004.md). No campaign order, permanent story facts or dice rules have been approved for these studies. F095 is now a [full encounter](core/Spectrophobia.md), still a preview. MARCO and M008 remain separately tracked.

**Implemented separately · Release 002 M008 Out of Reach** is the playable boat and dive reconstruction in the developer panel. No permanent dice rule. Keep F011 and these legacy counts intact until the director settles the 50-pattern mapping. Appearance and campaign placement remain provisional.

| | 3D experience | Dice change |
|---|---:|---:|
| Tested | 4 | 1 |
| Prototype | 0 | 0 |
| Proposed | 96 | 99 |

**Complete: 0 of 100.** F001 works in both parts and is waiting for the user's review.

### Suggested first five (awaiting the user's decision)

GPT's proposed build order is F001, F015, F031, F051, F021. This is not the story order.


## Darkness and uncertainty

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F001 | One More Build | Nyctophobia | 1 | Dad’s workshop at 03:07 | Two dice land in the dark after each roll and the lamp lights one. Rolling while the crickets are silent darkens three. Steady protects one die. | M | Tested | Tested | — |
| F002 | Borrowed Shade | Fear of shadows* | 1 | Lamp repair shop | Rotate a shadow marker to pair a die with its opposite seat for a sum of seven. | M | Prototype | Proposed | — |
| F003 | Party Line | Fear of being alone* | 2 | Empty apartment switchboard | Park a friend’s power for a hand to lend its charge to a neighbor. | M | Proposed | Proposed | — |
| F004 | Audience of One | Scopophobia | 2 | One-way testing booth | A visible observer predicts a hand class. Score a different class for a bonus. | M | Proposed | Proposed | — |
| F005 | Afterimage | Ghostly presence* | 7 | Dusty photograph studio | Expose one empty seat to recover its last rolled numeral as an optional target. | M | Proposed | Proposed | — |
| F006 | Unmarked Fuse | Fear of uncertain outcomes* | 1 | Fuse cupboard beneath the stairs | Inspect two sealed sticker tags and pick one, with free decline. | S | Proposed | Proposed | — |
| F007 | Quiet Hours | Fear of an unseen source* | 1 | Basement laundry | A ripple crosses adjacent dice. Catch it on a held seat to renew a notebook move. | S | Tested prototype (3D room; dice rule Proposed) | "The laundry cellar", user 2026-12-26. The room: Proposed | — |
| F008 | Between Tenants | Liminal unease* | 7 | Half-cleared motel reception | Check a die out of one hand to guarantee its seat in the next combo challenge. | M | Proposed | Proposed | — |
| F009 | Half Remembered | Familiarity distortion* | 2 | June’s breakfast nook | Restore two swapped seat labels by matching their known powers for a bonus hint. | S | Proposed | Proposed | — |
| F010 | Open Channel | Unwanted proximity* | 1 | Service elevator lobby | Place a decoy hold on a spare seat to draw a roaming penalty off a friend. | M | Proposed | Proposed | — |

## Space and scale

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F011 | Under the Wheel | Megalophobia | 3 | Turbine assembly hall | Expand one die across two seats for double pips at the cost of a scoring position. | H | Proposed | Proposed | — |
| F012 | Dust Budget | Fear of tiny objects* | 1 | Watchmaker’s bench | Combine two low faces into a single capped six and release one seat. | M | Proposed | Proposed | — |
| F013 | The First Crossing | Acrophobia | 6 | Glass bridge at a new resting place in the woods | Anchor one kept value as a floor for a single reroll. | M | Tested prototype | Place, bridge and tester: asked for by the user. Lines and end: Proposed | — |
| F014 | Fear of depths | Fear of depths* | 3 | Dry mine shaft | Choose a depth of reroll history to retrieve one face, spending that many saved marks. | M | Tested | Proposed | — |
| F015 | Vacant Possession | Kenophobia* | 7 | Cleared exhibition hall | Leave a seat out of a combo to multiply the distance between its endpoints. | M | Proposed | Proposed | — |
| F016 | Occlusion | Celestial dread* | 5 | Backyard observatory | Cover the predicted die before a rotating shadow crosses it to reveal a wild preview. | M | Proposed | Proposed | — |
| F017 | Loose Sky | Fear of falling upward* | 5 | Inverted schoolyard | Choose which edge attracts unheld dice before a gravity slide. | H | Proposed | Proposed | — |
| F018 | One Pixel | Cosmic insignificance* | 8 | Projection planetarium | Bank unused singletons across hands to create a constellation bonus. | H | Proposed | Proposed | — |
| F019 | Packing Error | Impossible volume* | 5 | Removal van | Put a pair into one virtual box and unpack it after the next roll. | H | Proposed | Proposed | — |
| F020 | Stand Here | Distorted perspective* | 2 | School photo stage | Line up partial pips across two seats to make a bonus face without changing either. | M | Proposed | Proposed | — |

## Water and depth

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F021 | Dead Intake | Submechanophobia* | 3 | Flooded service gallery | Divert a current between two lanes. A held die breaks the flow and leaves a downstream face in place. | H | Proposed | Proposed | — |
| F022 | No Shore | Thalassophobia | 3 | Night ferry tender | Choose intersecting horizontal and vertical bearing clues to reveal a mystery sticker. | H | Proposed | Proposed | — |
| F023 | Shallow End | Fear of immersion* | 2 | Indoor paddling pool | Spend a shallow move to slide one low die or flood a lane for a free full slide. | M | Proposed | Proposed | — |
| F024 | Still Lake | Unease at opaque lakes* | 3 | Fishing jetty | Let one die settle through a roll to expose both adjacent hidden faces. | M | Proposed | Proposed | — |
| F025 | Crosscurrent | River fear* | 6 | Storm culvert | Set one bumper so a drifting die swaps with a chosen seat. | M | Proposed | Proposed | — |
| F026 | Seventh Wave | Wave anxiety* | 3 | Seawall | Reserve one hold across a wave of forced position swaps. | H | Proposed | Proposed | — |
| F027 | Schooling | Unease around fish* | 4 | Aquarium service tunnel | Lure equal values toward a chosen die to make a contiguous set. | H | Proposed | Proposed | — |
| F028 | Below the Raft | Fear of submerged predators* | 3 | Floating repair pontoon | Throw a spare die as a decoy to shelter an unfinished straight for one roll. | H | Proposed | Proposed | — |
| F029 | List to Port | Shipwreck unease* | 7 | Capsized mail boat | Rotate a four-seat map to restore a printed pattern after a shuffle. | H | Proposed | Proposed | — |
| F030 | One Diver | Underwater isolation* | 3 | Flooded inspection bell | Link two nonadjacent friends. A held endpoint relays a single power across the gap. | H | Proposed | Proposed | — |

## Artificial life and imitation

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F031 | First Shift | Automatonophobia | 2 | Shop-window workshop | A mannequin copies the last hold mask. Intentionally change one seat to break the copy. | H | Tested prototype | Proposed | — |
| F032 | Joint Custody | Doll unease* | 2 | Attic dollhouse | Cover a friend for a hand to bank its unused power instead of losing it. | M | Tested prototype | Proposed | — |
| F033 | Slack Strings | Puppet fear* | 8 | Marionette theatre | Cut one of two linked hold controls so seats can separate on this roll. | H | Proposed | Proposed | — |
| F034 | Last Laugh | Clown unease* | 2 | Empty party hall | Stop a looping applause counter at a chosen score band for an optional tip. | M | Proposed | Proposed | — |
| F035 | Costume Return | Mask unease* | 8 | Costume checkroom | Assign one visible friend ability to a different seat for a single hand. | M | Proposed | Proposed | — |
| F036 | Right of Way | Robot anxiety* | 3 | Warehouse crossing | Write a priority order for automatic holds, then choose one manual override. | M | Proposed | Proposed | — |
| F037 | Default Settings | Technology distrust* | 8 | Automated apartment | Preview and veto one automatic shop suggestion to expose its actual tradeoff. | M | Proposed | Proposed | — |
| F038 | Two Frames Early | Uncanny valley* | 2 | Family video booth | Delay an echo die one move so its copied numeral arrives when needed. | H | Proposed | Proposed | — |
| F039 | Off the Clock | Animatronic unease* | 4 | Closed arcade stage | Park one cycling face between two rhythm steps to hold a chosen value. | H | Proposed | Proposed | — |
| F040 | Please Wait | Uncertain machine consciousness* | 8 | Dialogue recording booth | Choose whether Pip’s next suggestion is shown before or after your first hold. Both paths earn a clue. | M | Proposed | Proposed | — |

## Patterns and organic environments

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F041 | Honey | Trypophobia | 4 | An orchard with beehives, and the shed behind it | Group adjacent pips into a safe outline by choosing which one to cover. | M | Tested prototype (3D room; dice rule Proposed) | The fear: asked for by the user 2026-12-25. The park story was rejected by the user. The new one: Proposed | — |
| F042 | Tension Map | Spider fear* | 4 | Garden, greenhouse and the house behind it | Release linked holds starting from the least connected seat to earn a free move. | M | Tested prototype | Proposed | — |
| F043 | Porch Light | Flying insect unease* | 1 | Screened porch | Move a lure between scoring groups to keep a marked face clear. | M | Proposed | Proposed | — |
| F044 | Below the Soil | Burrowing unease* | 4 | Raised garden beds | Predict which seat a traveling bump will lift and reinforce it to double its pips. | M | Proposed | Proposed | — |
| F045 | One Trail | Ant colony unease* | 4 | Kitchen pantry | Draw a route through increasing values and redirect its tail after one roll. | H | Proposed | Proposed | — |
| F046 | Under the Fridge | Hidden infestation* | 4 | Shared kitchen | Slide a card under one die to record whether its value changed on reroll, even if it returns later. | S | Proposed | Proposed | — |
| F047 | Carbon Copy | Contamination fear* | 4 | Photocopy room | A carbon mark copies one sticker along a single selected contact. Stop it at a chosen boundary. | M | Proposed | Proposed | — |
| F048 | The Comb | Loose hair aversion* | 7 | Bathroom vanity | Untangle two crossed seat links by swapping their endpoints. | M | Proposed | Proposed | — |
| F049 | Nearly Even | Asymmetry discomfort* | 2 | Twin model bedrooms | Balance two side sums with a deliberately unmatched center die. | M | Proposed | Proposed | — |
| F050 | Mass Production | Unnatural repetition* | 8 | Toy printing line | Tag one natural face among copies to earn its original sticker bonus. | M | Proposed | Proposed | — |

## Time and infinity

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F051 | Almost There | Apeirophobia | 5 | Apartment stairwell | Place a die inside a smaller hand. Bring its mark back through two returns to close the outer hand for a bonus. | H | Tested | Proposed | — |
| F052 | Office Hours | Chronophobia | 2 | Home office at dusk | Spend a roll now or convert it into a clock token for a later hand. | M | Proposed | Proposed | — |
| F053 | Growth Chart | Fear of ageing* | 7 | Bedroom doorframe | Mature one charm through three hands or redeem its early benefit. | M | Proposed | Proposed | — |
| F054 | Eleven Fifty-Eight | Temporal loop* | 6 | Snowy entryway | Carry a single die across a repeated opening throw and change one choice. | H | Proposed | Proposed | — |
| F055 | Picture Inside Picture | Recursion* | 5 | Studio full of monitors | Resolve a two-die inset first to decide which outer seat can flip. | H | Proposed | Proposed | — |
| F056 | Almost Saved | Unfinished repetition* | 5 | Build server closet | Commit a partial sequence before the fifth slot to earn a fixed alternative bonus. | S | Proposed | Proposed | — |
| F057 | Missing Reel | Lost time* | 6 | Film cutting room | Insert one missing pip between two recorded rolls to complete an optional timeline. | M | Proposed | Proposed | — |
| F058 | Held Breath | Frozen time* | 1 | Kitchen mid-spill | Thaw dice in chosen order and apply the first thawed sticker last. | M | Proposed | Proposed | — |
| F059 | Both Copies | Contradictory timelines* | 7 | Mirrored police archive | Build two possible hands from one reroll and score their common subset as a side objective. | M | Proposed | Proposed | — |
| F060 | Any Minute | Temporal uncertainty* | 5 | Station waiting room | Reserve a range of future roll counts and claim a reward when the hand ends inside it. | M | Proposed | Proposed | — |

## Sound and sensory experiences

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F061 | Feedback | Sound sensitivity* | 1 | Recording studio | Route a multiplier around a feedback node to avoid losing an optional echo bonus. | S | Proposed | Proposed | — |
| F062 | The Count Between | Thunder anxiety* | 6 | Covered bus stop | Count beats between two marked rolls to choose the matching target sum. | M | Proposed | Proposed | — |
| F063 | Negative Space | Sudden silence* | 1 | Humming freezer aisle | Mute one seat in a visible rhythm and identify its missing value for a clue. | S | Proposed | Proposed | — |
| F064 | One Step Late | Delayed sound* | 5 | Tile underpass | A hold takes effect on the next roll. Schedule it before the target arrives. | M | Proposed | Proposed | — |
| F065 | Through the Wall | Ambiguous sound* | 2 | Adjoining bedrooms | Choose which of two friends supplied a shared clue by comparing separate power hints. | M | Prototype | Proposed | — |
| F066 | The Wrong Voice | Vocal imitation* | 8 | Intercom booth | Choose which printed rule a borrowed voice may invoke. Declining keeps normal play. | M | Proposed | Proposed | — |
| F067 | Draft | Wind unease* | 3 | Abandoned ventilation plant | Set a fan direction to push only unheld odd values one slot. | M | Proposed | Proposed | — |
| F068 | The Smell of Rain | Odor-linked unease* | 6 | Rain-soaked coatroom | Match two sensory tags on stickers to reveal the order of the next shop offers. | S | Proposed | Proposed | — |
| F069 | Cold Room | Fear of cold* | 7 | Unheated apartment | Warm one frozen sticker by keeping its die through a roll. Other dice remain usable. | M | Proposed | Proposed | — |
| F070 | Hot Enough | Fear of heat* | 3 | Projector booth | Rest a repeatedly used power to turn stored heat into points. | M | Proposed | Proposed | — |

## Architecture and confinement

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F071 | Room to Breathe | Claustrophobia | 4 | Moving archive shelves | Compress a run of adjacent dice into a pair of bookends to free a workspace. | M | Prototype | Proposed | — |
| F072 | On the Other Side | Fear of being trapped* | 7 | Fenced outdoor court | Unlock a held group by leaving one nominated die free until scoring. | M | Proposed | Proposed | — |
| F073 | Nearest Help | Agoraphobic situations | 6 | Crowded interchange | Reserve a support seat as a backup to a selected power without spending it twice. | H | Proposed | Proposed | — |
| F074 | Sideways | Narrow passage fear* | 3 | Maintenance duct | Rotate an L-shaped sticker template across three seats before placement. | M | Proposed | Proposed | — |
| F075 | Weight Limit | Bridge fear* | 6 | Pedestrian footbridge | Split high values between two spans and score their smaller subtotal as a bonus. | M | Proposed | Proposed | — |
| F076 | Last Train | Underground transit unease* | 5 | Subway carriage | Choose a destination before a moving seat cycles to its next slot. | H | Proposed | Proposed | — |
| F077 | The Bend | Place-linked dread* | 6 | Snowy corner near Route 9 | Choose near or far evidence windows on the same combo with equal rewards. | M | Proposed | Proposed | — |
| F078 | Floor Plan B | Impossible architecture* | 5 | Duplex with one extra room | Join two nonadjacent seats by matching their edge symbols for one straight. | H | Proposed | Proposed | — |
| F079 | Wrong Address | Domestic unfamiliarity* | 2 | Copy of Dad’s kitchen | Reassign the order of three power prompts to match a chosen routine. | M | Proposed | Proposed | — |
| F080 | No North | Spatial disorientation* | 1 | Rotating archive stacks | Keep one seat fixed while rotating the other four around it. | H | Proposed | Proposed | — |

## Nature and physical phenomena

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F081 | Firebreak | Fire fear* | 4 | A hotel corridor at night | Create an empty break in a chain of copying stickers before a bonus is consumed. | M | Tested prototype (3D room; dice rule Proposed) | "do some common fears", user 2026-12-25. The room: Proposed | — |
| F082 | Needle Field | Pointed object unease* | 4 | Sewing workshop | Pull metal-marked faces to one side without crossing a pinned anchor. | M | Proposed | Proposed | — |
| F083 | Cabin Pressure | Flight fear* | 5 | An aeroplane at night | Cross-check a rolling prediction against two stable clues before choosing a hand. | H | Tested prototype (3D room; dice rule Proposed) | "do some common fears", user 2026-12-25. The room: Proposed | — |
| F084 | Passenger Seat | Vehicle fear* | 6 | Parked car replaying a journey | Set a voluntary stop on an automated sequence and take over from that seat. | H | Proposed | Proposed | — |
| F085 | Freight | Rail dread* | 3 | Signal cabin above a freight yard | Set a brake point for a rolling total that advances once per kept high die. | M | Proposed | Proposed | — |
| F086 | White Plain | Natural vastness* | 7 | Snowfield behind the house | Estimate which of two totals is closer to a revealed goal, then verify with one die. | M | Proposed | Proposed | — |
| F087 | Local Forecast | Weather uncertainty* | 1 | Leaking conservatory | Choose a future bonus lane, then relocate it once after a forecast change. | M | Proposed | Proposed | — |
| F088 | Stone Choir | Unfamiliar rock formations* | 3 | Basalt cavern | Classify a sequence by resonance parity to locate a hollow wildcard. | M | Proposed | Proposed | — |
| F089 | Snow Blind | Extreme contrast* | 6 | Dark vestibule facing snow | Balance two contrast sliders to reveal complementary sticker hints with no actual loss of UI readability. | M | Proposed | Proposed | — |
| F090 | Against the Wind | Unnatural motion* | 4 | Orchard | Find the die moving before its neighbors and select its opposite to gain a reroll clue. | M | Proposed | Proposed | — |

## Identity and existence

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F091 | A Better Father | Fear of replacement* | 2 | Christmas living room | A copy offers a higher face. Keep the original to retain a personal sticker or accept a temporary substitute. | H | Proposed | Proposed | — |
| F092 | Red Ink | Failure fear* | 1 | Prototype review room | Choose one failed combo from history and convert its missing face into a hint. | S | Proposed | Proposed | — |
| F093 | The Clean Copy | Imperfection fear* | 7 | Proofreading room | Accept one imperfect pattern to conserve an edit token or spend it to polish the set. | S | Proposed | Proposed | — |
| F094 | Before the Bell | Fear of fear* | 8 | Empty rehearsal theatre | Choose which warning markers to suppress and predict their order for a side objective. | S | Prototype | Proposed | — |
| F095 | Next in the Mirror | Reflection unease* | 2 | Mirrored dressing room | Preview a mirrored hold. Choose the opposite two seats to unlock the drawer bonus. | H | Tested | Proposed | — |
| F096 | The Other Signature | Doppelgänger unease* | 7 | Developer’s signing desk | Two matching dice retain separate roll histories. Trace which one earned a stamp. | M | Proposed | Proposed | — |
| F097 | Left Behind | Abandonment fear* | 2 | After-school pickup line | Reserve an unused friend’s seat for a return bonus or pass the seat to another friend now. | M | Proposed | Proposed | — |
| F098 | No Witness | Existential uncertainty* | 8 | Game capture studio | Mark a die outside the scoring set and verify it retains a token after an unseen shuffle. | H | Proposed | Proposed | — |
| F099 | Borrowed Hands | Loss of agency* | 7 | Keyboard testing lab | Reorder two proposed automatic moves before confirming a hand. Manual play always remains available. | M | Proposed | Proposed | — |
| F100 | The Sample | Objectification* | 8 | Research mock-up constructed from Dad’s dashboards | Pick one score statistic to hide from fictional Pip and pursue a revealed friend objective in its place. | H | Proposed | Proposed | — |
