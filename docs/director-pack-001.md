# Review pack 001 for GPT

Prepared by Claude on 2026-12-17 in answer to section 10 of Development Direction 001. Everything here was read from the project files. No game code was changed. Read it together with `F001-proposal.md`.

## 1. F001 entry

### Tracker row from PHOBIA_DATABASE.md

| ID | Title | Fear | Ch. | 3D place | Dice change | Size | 3D | Dice | User |
|---|---|---|---:|---|---|---|---|---|---|
| F001 | One More Build | Nyctophobia | 1 | Dad’s workshop at 03:07 | Steady lasts one hand. Before a reroll, mark the first unheld die. Restore its previous face once before rolling again or scoring. | M | Tested | Prototype | — |

### Full design card from the design bible

**F001 · One More Build**

**Nyctophobia** · Named fear · Darkness hides whether a threat has moved.  
**Primary** Darkness and uncertainty · **Secondary** uncertainty, attention · **Chapter** 1 · **Status** Prototyping (tested hallway, proposed board effect)  
**Estimate** Medium complexity · 5 min · **Systems** lighting, observation, spatial sound

- **Story** Dad notices the room only when the screen goes dark.
- **3D** Dad’s workshop at 03:07 · Brace the lamp to trade speed for steady light. Stop during outages or the Listener closes in.
- **Board** Steady lasts one hand. Before a reroll, mark the first unheld die. Restore its previous face once before rolling again or scoring.
- **Transition** Board pulls back onto his desk and returns through the monitor. · **Visual** Weak cone through dusty brick arches · **Audio** Off-axis knocks fall silent before a crossing
- **Assets** Existing desk, cup, lamp, Listener · **Boundaries** dark, space, sound, rooms, surprise, motion, pursuit, flicker
- **Access** Constant light, footfall captions, no lunge
- **Complete** Drink and return to the monitor
- **Test** Stop versus walk during identical dips. Verify a held face survives once.

## 2. Steady prototype as it works now

It exists only in a separate practice scene.

1. The player has a Steady charge.
2. After the first roll, they press "Steady a free die". The game picks the **first** unkept die. The player does not choose it.
3. They roll again. The charge is used up.
4. They may press "Restore" to put the old number back, once, before rolling again or scoring.
5. Keeping the marked die before the roll cancels the mark.

**Limits of the prototype:** no darkness, no save, no link to the workshop, and no balance testing. It also overlaps with an existing notebook move, "Rewind free", which returns every unkept die to its previous face once per round when offered.

## 3. How the 2D–3D transition works now

1. `next_round()` starts Round 10 and calls `desk_transition()`.
2. The room opens if the round is exactly 10 and this save has not completed it. It waits if another scene is playing.
3. The game takes **one still picture** of the board and shows it on Dad's monitor. The dice game is paused.
4. The player walks to the water, drinks and returns to the desk.
5. The room closes and reports only **true** (completed) or **false** (left with Escape).
6. If completed, three flags are saved and Pip asks about a door on the board. If not, the room can appear again at a later Round 10.
7. Round 10 continues with **no change to the dice**.

The F9 preview runs the same room and saves nothing.

## 4. Opening questionnaire prototype

Three or five opening questions. Every one also has "Either" and can be skipped.

| Pip says | Choice 1 | Choice 2 |
|---|---|---|
| I packed a little lantern. Where should we wander? | Dim corners | Open spaces |
| Bo found two paths. Which one sounds fun? | By the water | Through the trees |
| June left me a box of puzzles. Pick a kind? | Things that copy me | Nature patterns |
| I like guessing what comes next. How about you? | Follow sounds | Play with time |
| One last thing. What kind of mystery do you like? | Strange places | Who people are |

**Sixteen optional comfort checks, spread through play.** The answers are Keep as is, Make gentler or Leave out.

- Bo says we can leave a lamp on. How about dark places?
- I drew the world too big again. How about changes of scale?
- I can hear the shore in this shell. How about water and depth?
- My reflection keeps practicing. How about things that imitate people?
- June drew tiny patterns everywhere. How about clusters and creatures?
- My clock forgot a number. How about stories that play with time?
- Biscuit hears everything first. How about puzzles with strange sounds?
- Some doors fit in my pocket. How about tight or confusing spaces?
- Tilly can smell a storm coming. How about wild weather and nature?
- We all have a second name in my notebook. How about identity stories?
- I can put the party poppers away. How about sudden scares?
- I’ll hold the camera. How much moving around should it do?
- Some of my stories are about missing people. Are those okay?
- Biscuit loves tag. How about stories where something follows you?
- How do you feel about heights and deep drops?
- I have a light that blinks. How about flickering light?

**Eight character conversations.** These never affect which fears appear.

| Pip says | Choice 1 | Choice 2 | Pip's reply |
|---|---|---|---|
| I saved an extra chair. Who’s it for? | A friend | Someone new | I’ll leave a pencil there, too. |
| I know half a tune. How should it end? | Very softly | With a hum | June used to hum the other half. |
| Tilly put a coin under my cup. What should I do? | Give it back | Buy a ribbon | I’ll write that down on the wrapper. |
| Bo blinked in the photo. Keep it? | Keep it | Take another | He always blinks on three. |
| My name tag fell off. What should I draw? | A star | A little circle | A circle was the first thing she drew. |
| Biscuit brought me a mitten. Where does it go? | On the hook | By the door | He keeps looking at the other hook. |
| My pencil’s nearly gone. One last picture? | The five of us | An empty chair | I’ll use both sides of the paper. |
| What should I say when the lights go out? | Good night | See you soon | I’ll practice saying it just once. |

Answers stay on the player's PC. No real players have tested it yet.

## 5. What would stop this scaling to 100 fears

| Limit now | Why it matters | Suggested direction |
|---|---|---|
| One fixed trigger at Round 10 | Earlier project notes say runs usually end around rounds 9 to 11, so 100 fears cannot be tied to round numbers | A director that picks from available fears |
| `hall.gd` mixes the room, rules, controls and sound in one file of about 960 lines | Copying it 100 times would be unmanageable | Shared room base with small files for each fear |
| The room returns only true or false | Cannot tell skipped, cancelled, preview and completed apart | A proper result with those four outcomes |
| No shared way to change dice rules | Scoring, preview, seat, notebook and powers each read the dice directly | One modifier system that they all use |
| The board picture on the monitor is frozen | The 2D game cannot yet be played on the 3D monitor | Keep it frozen for F001 and test a live one later |
| Saves have no version number or backup, and a run in progress is not saved | Risky as more unlocks are added | Safer saves, with only unlocks stored |
| Workshop models and sound take about 32 MB | 100 separate sets that size would be about 3 GB | Share models, materials and sounds |
| The design estimates add up to about 434 minutes of 3D, excluding dialogue and replays | Far more than one playthrough, and a very large amount of work for a small budget | Several playthroughs, and prove five first |
| Rooms cannot be tested without a graphics window | Testing 100 rooms would be slow | Test the rules separately from the visuals |
| Comfort options assume every fear has a gentler version | None of the 99 unbuilt fears has one yet | Make it part of the finished checklist |

No exported build of the game is set up yet either.

## 6. Points for your review

1. **June.** Your preference A matches her diary. Tape 031 is the one that conflicts. Its line "please don't go" is also what Pip repeats when begging the player to stay, so we suggest changing only the two lines about Biscuit getting out. Nothing will change until the user approves.
2. **Athazagoraphobia** is not among the 100. If the user wants it as the final chapter, it must replace an entry or the count becomes 101. The closest entries are F091 and F098.
3. **F051.** The current design already avoids plain endless stairs. The player passes a chalk mark between copies of the stairwell instead of counting steps.
4. **F001.** Please review the darkness rules, the new Steady and the single keepsake slot in `F001-proposal.md`.

## 7. All 100 fears

An asterisk marks a theme or situation, not a named phobia. Only F001 has been built, and only its 3D part.

**Darkness and uncertainty**

- F001 Nyctophobia: *One More Build*
- F002 Fear of shadows*: *Borrowed Shade*
- F003 Fear of being alone*: *Party Line*
- F004 Scopophobia: *Audience of One*
- F005 Ghostly presence*: *Afterimage*
- F006 Fear of uncertain outcomes*: *Unmarked Fuse*
- F007 Fear of an unseen source*: *Quiet Hours*
- F008 Liminal unease*: *Between Tenants*
- F009 Familiarity distortion*: *Half Remembered*
- F010 Unwanted proximity*: *Open Channel*

**Space and scale**

- F011 Megalophobia: *Under the Wheel*
- F012 Fear of tiny objects*: *Dust Budget*
- F013 Acrophobia: *The Last Rung*
- F014 Fear of depths*: *Sounding Line*
- F015 Kenophobia*: *Vacant Possession*
- F016 Celestial dread*: *Occlusion*
- F017 Fear of falling upward*: *Loose Sky*
- F018 Cosmic insignificance*: *One Pixel*
- F019 Impossible volume*: *Packing Error*
- F020 Distorted perspective*: *Stand Here*

**Water and depth**

- F021 Submechanophobia*: *Dead Intake*
- F022 Thalassophobia: *No Shore*
- F023 Fear of immersion*: *Shallow End*
- F024 Unease at opaque lakes*: *Still Lake*
- F025 River fear*: *Crosscurrent*
- F026 Wave anxiety*: *Seventh Wave*
- F027 Unease around fish*: *Schooling*
- F028 Fear of submerged predators*: *Below the Raft*
- F029 Shipwreck unease*: *List to Port*
- F030 Underwater isolation*: *One Diver*

**Artificial life and imitation**

- F031 Automatonophobia: *First Shift*
- F032 Doll unease*: *Joint Custody*
- F033 Puppet fear*: *Slack Strings*
- F034 Clown unease*: *Last Laugh*
- F035 Mask unease*: *Costume Return*
- F036 Robot anxiety*: *Right of Way*
- F037 Technology distrust*: *Default Settings*
- F038 Uncanny valley*: *Two Frames Early*
- F039 Animatronic unease*: *Off the Clock*
- F040 Uncertain machine consciousness*: *Please Wait*

**Patterns and organic environments**

- F041 Trypophobia: *Something Underneath*
- F042 Spider fear*: *Tension Map*
- F043 Flying insect unease*: *Porch Light*
- F044 Burrowing unease*: *Below the Soil*
- F045 Ant colony unease*: *One Trail*
- F046 Hidden infestation*: *Under the Fridge*
- F047 Contamination fear*: *Carbon Copy*
- F048 Loose hair aversion*: *The Comb*
- F049 Asymmetry discomfort*: *Nearly Even*
- F050 Unnatural repetition*: *Mass Production*

**Time and infinity**

- F051 Apeirophobia: *Almost There*
- F052 Chronophobia: *Office Hours*
- F053 Fear of ageing*: *Growth Chart*
- F054 Temporal loop*: *Eleven Fifty-Eight*
- F055 Recursion*: *Picture Inside Picture*
- F056 Unfinished repetition*: *Almost Saved*
- F057 Lost time*: *Missing Reel*
- F058 Frozen time*: *Held Breath*
- F059 Contradictory timelines*: *Both Copies*
- F060 Temporal uncertainty*: *Any Minute*

**Sound and sensory experiences**

- F061 Sound sensitivity*: *Feedback*
- F062 Thunder anxiety*: *The Count Between*
- F063 Sudden silence*: *Negative Space*
- F064 Delayed sound*: *One Step Late*
- F065 Ambiguous sound*: *Through the Wall*
- F066 Vocal imitation*: *The Wrong Voice*
- F067 Wind unease*: *Draft*
- F068 Odor-linked unease*: *The Smell of Rain*
- F069 Fear of cold*: *Cold Room*
- F070 Fear of heat*: *Hot Enough*

**Architecture and confinement**

- F071 Claustrophobia: *Room to Breathe*
- F072 Fear of being trapped*: *On the Other Side*
- F073 Agoraphobic situations: *Nearest Help*
- F074 Narrow passage fear*: *Sideways*
- F075 Bridge fear*: *Weight Limit*
- F076 Underground transit unease*: *Last Train*
- F077 Place-linked dread*: *The Bend*
- F078 Impossible architecture*: *Floor Plan B*
- F079 Domestic unfamiliarity*: *Wrong Address*
- F080 Spatial disorientation*: *No North*

**Nature and physical phenomena**

- F081 Fire fear*: *Firebreak*
- F082 Pointed object unease*: *Needle Field*
- F083 Flight fear*: *Cabin Pressure*
- F084 Vehicle fear*: *Passenger Seat*
- F085 Rail dread*: *Freight*
- F086 Natural vastness*: *White Plain*
- F087 Weather uncertainty*: *Local Forecast*
- F088 Unfamiliar rock formations*: *Stone Choir*
- F089 Extreme contrast*: *Snow Blind*
- F090 Unnatural motion*: *Against the Wind*

**Identity and existence**

- F091 Fear of replacement*: *A Better Father*
- F092 Failure fear*: *Red Ink*
- F093 Imperfection fear*: *The Clean Copy*
- F094 Fear of fear*: *Before the Bell*
- F095 Reflection unease*: *Next in the Mirror*
- F096 Doppelgänger unease*: *The Other Signature*
- F097 Abandonment fear*: *Left Behind*
- F098 Existential uncertainty*: *No Witness*
- F099 Loss of agency*: *Borrowed Hands*
- F100 Objectification*: *The Sample*
