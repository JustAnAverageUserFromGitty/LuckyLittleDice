# Lucky Little Dice · Phobia Design Bible
**Design review 01 · December 16, 2026 · 100 proposals · no new chapters approved**

[Read the architecture and approval questions](fear-review.md) · [Scare and sound direction for each ID](scare-direction.md) · [Onboarding and test plan](pip-onboarding.md) · [Credits and compatibility](fear-resources.md)

**26 December 2026:** the 3D rooms of all fears that are not built yet have [newer outlines](core/Claude-planned-fears.md), made by the rules the user has set since. Proposed, like everything here.

## Reading the catalogue

F numbers are permanent identifiers, never a play order. Each chapter number is a suggested home for a reconstruction. Events, locations and dialogue invented here are proposals inside Pip’s reconstruction. They cannot change the original log, June’s fate, D.H.’s identity or the player’s relationship to either. No new employer, surveillance or real family history is implied. The final chapter remains unnamed.

1. One More Build
2. A Better Father
3. The Reservoir
4. Something Underneath
5. Almost There
6. Route 9
7. The Last Entry
8. Undecided

**Language.** These are design descriptions of possible reactions. No entry assesses a player. “Named fear” means a commonly used descriptive term and makes no claim about separate diagnostic status. Everything else is presented as a theme or situational aversion. In particular, the clustered-pattern encounter can evoke disgust without fear. See [NHS overview](https://www.nhs.uk/mental-health/conditions/phobias/), [darkness](https://my.clevelandclinic.org/health/diseases/22785-nyctophobia-fear-of-the-dark) and [cluster aversion](https://my.clevelandclinic.org/health/diseases/21834-trypophobia).

**Scope.** S means one small interaction, M combines existing systems, H requires a new simulation, bespoke animation or spatial work. Minutes are untested first-pass estimates excluding dialogue and replay. Every entry assumes the shared first-person rig, local outcome storage, cancel, a return transition, and a single temporary board effect. Unless stated otherwise the effect lasts one scored hand. All scores are bonuses and all altered rules need a normal-play alternative. Use the listed transition in reverse on exit with a short fade available.

**Access and QA for every card.** Offer a low-intensity variant, subtitles and a readable equivalent of every audio cue, remappable controls, motion and flash reduction, and a summary skip with equal story credit. Each card adds a specific accommodation and a test. Run separately with a fixed seed, then interrupt, reload, replay and skip. Check focus, sound, state isolation, effect expiry, preview/score parity and recovery without earning rewards twice. Tags are provisional content boundaries. Unknown or unreviewed production content stays unavailable.

**Coverage.** Ten categories of ten. Similar fears were split only when the action changes. For example, F051 is a spatial invariant, F054 is a retained object across resets, and F055 is causality between nested spaces. F007 follows a sequence of positive sounds, F063 detects a moving absence. F091 concerns losing a relationship, F096 concerns disputed authorship. F098 replaces the earlier forgotten-person idea. No chapter requires all ten cards from any category.

## Index

- [Darkness and uncertainty](#group-1) · F001–F010
- [Space and scale](#group-2) · F011–F020
- [Water and depth](#group-3) · F021–F030
- [Artificial life and imitation](#group-4) · F031–F040
- [Patterns and organic environments](#group-5) · F041–F050
- [Time and infinity](#group-6) · F051–F060
- [Sound and sensory experiences](#group-7) · F061–F070
- [Architecture and confinement](#group-8) · F071–F080
- [Nature and physical phenomena](#group-9) · F081–F090
- [Identity and existence](#group-10) · F091–F100

<a id="group-1"></a>

## Darkness and uncertainty

### F001 · One More Build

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

### F002 · Borrowed Shade

**Fear of shadows** · Experiential theme · A shadow implies a body outside view.  
**Primary** Darkness and uncertainty · **Secondary** doubt, hidden space · **Chapter** 1 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** lighting, reflection and replay

- **Story** June drew a sixth outline Dad erased.
- **3D** Lamp repair shop · Pivot two lamps until every shadow except one has a source.
- **Board** Rotate a shadow marker to pair a die with its opposite seat for a sum of seven.
- **Transition** Pip’s shadow detaches from his portrait · **Visual** Hard double penumbras · **Audio** Relay snaps and one extra shuffle
- **Assets** Swing lamps, cutouts · **Boundaries** dark
- **Access** Outline sources with numbers
- **Complete** Mark the ownerless outline
- **Test** Swap lamp order. Only one orphan must remain.

### F003 · Party Line

**Fear of being alone** · Experiential theme · A connection disappears the moment you depend on it.  
**Primary** Darkness and uncertainty · **Secondary** absence, dependence · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial sound, interaction

- **Story** June waited for her mother to call.
- **3D** Empty apartment switchboard · Move a single patch lead between rooms while keeping a distant caller on hold.
- **Board** Park a friend’s power for a hand to lend its charge to a neighbor.
- **Transition** Cord unwinds from the shop telephone · **Visual** Warm pinlights in dark flats · **Audio** Receiver hiss and unfinished sentences
- **Assets** Jack panel, cables, room lights · **Boundaries** dark, sound, identity, loss
- **Access** Caller transcript and indefinite hold
- **Complete** Connect both rooms via the shared line
- **Test** Unplug in reverse order. Ensure reconnect works.

### F004 · Audience of One

**Scopophobia** · Named fear · Being scrutinized changes how you act.  
**Primary** Darkness and uncertainty · **Secondary** performance, surveillance · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** observation, time and sequencing

- **Story** The Maker tracked June’s reactions.
- **3D** One-way testing booth · Watch the tally light and perform one action outside the recorded routine.
- **Board** A visible observer predicts a hand class. Score a different class for a bonus.
- **Transition** Score counter becomes a tally lamp · **Visual** Backlit blinds, single red dot · **Audio** Tape motor starts before each observation
- **Assets** Booth, tally light, recorder · **Boundaries** dark, identity, flicker
- **Access** Persistent recording icon and pause
- **Complete** Leave one blank interval in the tape
- **Test** Verify the prediction locks before the roll and uses no private input.

### F005 · Afterimage

**Ghostly presence** · Experiential theme · Someone absent appears to change the room.  
**Primary** Darkness and uncertainty · **Secondary** loss, evidence · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** reflection and replay, time and sequencing

- **Story** Dad tries to photograph a conversation he missed.
- **3D** Dusty photograph studio · Use long exposures to match fresh tracks with an empty chair.
- **Board** Expose one empty seat to recover its last rolled numeral as an optional target.
- **Transition** Album photo develops around the camera · **Visual** Dust silhouettes emerge slowly · **Audio** Shutter and distant chair springs
- **Assets** Tripod, plates, empty chair · **Boundaries** dark, imitation, identity, loss
- **Access** Instant develop without flashes
- **Complete** Develop three matching negatives
- **Test** Compare exposure results at two frame rates.

### F006 · Unmarked Fuse

**Fear of uncertain outcomes** · Experiential theme · A choice must be made with incomplete evidence.  
**Primary** Darkness and uncertainty · **Secondary** trust, ambiguity · **Chapter** 1 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** lighting, interaction

- **Story** Dad shipped a build he never fully checked.
- **3D** Fuse cupboard beneath the stairs · Probe two of four circuits. Deduce which remaining fuse powers the nursery.
- **Board** Inspect two sealed sticker tags and pick one, with free decline.
- **Transition** Shop tags curl into fuse labels · **Visual** Bakelite switches, braided wire · **Audio** Distinct circuit hums
- **Assets** Fuses, meter, circuit map · **Boundaries** dark, time, flicker
- **Access** Plain circuit diagram and undo
- **Complete** Light the nursery without resetting the desk
- **Test** Exhaust every wiring seed for a unique deduction.

### F007 · Quiet Hours

**Fear of an unseen source** · Experiential theme · A threat is audible only through its effect on familiar noises.  
**Primary** Darkness and uncertainty · **Secondary** prediction, helplessness · **Chapter** 1 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** spatial sound, observation

- **Story** June mapped Dad’s footsteps instead of asking him to stop.
- **3D** Basement laundry · Follow the sequence of rattling latches as something passes behind the wall.
- **Board** A ripple crosses adjacent dice. Catch it on a held seat to renew a notebook move.
- **Transition** Rolling pips become loose buttons · **Visual** Small vibrations at ankle height · **Audio** Successive latch taps
- **Assets** Washers, latch animations · **Boundaries** dark, sound, surprise, pursuit
- **Access** Directional pulse trail, step mode
- **Complete** Close the final latch ahead of the disturbance
- **Test** Mute sound and complete using the trail alone.

### F008 · Between Tenants

**Liminal unease** · Experiential theme · A place meant for passing through refuses to become a destination.  
**Primary** Darkness and uncertainty · **Secondary** transition, isolation · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** interaction, spatial layout

- **Story** Dad’s journal lists addresses without dates.
- **3D** Half-cleared motel reception · Assign abandoned keys to arrivals or departures until a room belongs to you.
- **Board** Check a die out of one hand to guarantee its seat in the next combo challenge.
- **Transition** Receipt expands into a register · **Visual** Stripped wallpaper and vacant hooks · **Audio** Bell with no answering footsteps
- **Assets** Register, tags, luggage cart · **Boundaries** dark, rooms
- **Access** High contrast labels, unlimited revisions
- **Complete** Obtain a receipt with a valid room number
- **Test** Try duplicate key assignments and verify rejection.

### F009 · Half Remembered

**Familiarity distortion** · Experiential theme · The layout feels right while details betray it.  
**Primary** Darkness and uncertainty · **Secondary** memory, home · **Chapter** 2 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** interaction, reflection and replay

- **Story** Pip mistakes a promotional photograph for the family.
- **3D** June’s breakfast nook · Reconstruct the table by touchable wear marks instead of a misleading photo.
- **Board** Restore two swapped seat labels by matching their known powers for a bonus hint.
- **Transition** Placemat fills the felt · **Visual** Polished rings beneath mismatched cups · **Audio** Scrape changes on the correct ring
- **Assets** Cups, worn table, photo · **Boundaries** dark, imitation, rooms, identity
- **Access** List all wear marks in text
- **Complete** Seat all four cups in their rings
- **Test** Shuffle placements and preserve friend identities.

### F010 · Open Channel

**Unwanted proximity** · Experiential theme · Something unseen knows exactly where you stand.  
**Primary** Darkness and uncertainty · **Secondary** personal space, pursuit · **Chapter** 1 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** observation, spatial sound

- **Story** Pip confuses proximity with companionship.
- **3D** Service elevator lobby · Use a rolling suitcase to hold a pressure mat while you step away from an invisible follower.
- **Board** Place a decoy hold on a spare seat to draw a roaming penalty off a friend.
- **Transition** Hold outline becomes a pressure mat · **Visual** Carpet compresses behind the player · **Audio** A second breath drifts closer
- **Assets** Mat, luggage, footprint decals · **Boundaries** dark, sound, identity, surprise, pursuit
- **Access** Distance gauge and no breathing
- **Complete** Call the lift with only the suitcase on the mat
- **Test** Leave and reenter the mat without duplicating the follower.

<a id="group-2"></a>

## Space and scale

### F011 · Under the Wheel

**Megalophobia** · Named fear · A moving structure exceeds the scale you can take in.  
**Primary** Space and scale · **Secondary** power, industry · **Chapter** 3 · **Status** Proposed  
**Estimate** High complexity · 6 min · **Systems** scale and gravity, time and sequencing

- **Story** A single engagement metric powers an absurd machine.
- **3D** Turbine assembly hall · Use a distant sight and nearby bolt spacing to predict when a spoke clears the bridge.
- **Board** Expand one die across two seats for double pips at the cost of a scoring position.
- **Transition** Coin turns into a bearing · **Visual** Tiny service lamps on immense spokes · **Audio** Bass arrives after the metal moves
- **Assets** Rotor, service bridge · **Boundaries** dark, space, rooms, motion, depth
- **Access** Scale slider, cycle chart
- **Complete** Cross during a clearance
- **Test** Test slow rotation and blocked seats.

### F012 · Dust Budget

**Fear of tiny objects** · Experiential theme · A nearly invisible part can stop everything.  
**Primary** Space and scale · **Secondary** precision, fragility · **Chapter** 1 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** scale and gravity, lighting

- **Story** Dad overlooks a small error in June’s build.
- **3D** Watchmaker’s bench · Zoom between tray and gear train to recover the missing pin by its moving shadow.
- **Board** Combine two low faces into a single capped six and release one seat.
- **Transition** A pip becomes a microscope lens · **Visual** Shallow focus brass · **Audio** Microscopic taps magnified
- **Assets** Lens, gears, pins · **Boundaries** space, motion
- **Access** Snap focus and large targets
- **Complete** Restart the escapement
- **Test** Check accessible zoom preserves the visible clue.

### F013 · The Last Rung

**Acrophobia** · Named fear · Exposure makes looking down difficult.  
**Primary** Space and scale · **Secondary** balance, trust · **Chapter** 6 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** scale and gravity, interaction

- **Story** The route sign is visible from Dad’s window.
- **3D** Roadside sign gantry · Transfer a safety line between rails before crossing gaps.
- **Board** Anchor one kept value as a floor for a single reroll.
- **Transition** Score ladder rises out of frame · **Visual** Parallax through grating · **Audio** Wind against steel
- **Assets** Harness, gantry · **Boundaries** space, motion, loss, depth
- **Access** Opaque decking and fixed horizon
- **Complete** Latch the far rail
- **Test** Attempt gaps with an unlatched line.

### F014 · Sounding Line

**Fear of depths** · Experiential theme · The unseen bottom defeats familiar measurement.  
**Primary** Space and scale · **Secondary** distance, inference · **Chapter** 3 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** scale and gravity, spatial sound

- **Story** Dad tries to measure how far back the mistake goes.
- **3D** Dry mine shaft · Lower weighted line segments and compare tension to detect a hidden ledge.
- **Board** Choose a depth of reroll history to retrieve one face, spending that many saved marks.
- **Transition** Score column drops away · **Visual** Thin lamp descending · **Audio** Cable strain then slack
- **Assets** Winch, ledges · **Boundaries** dark, space, sound, motion, depth
- **Access** Tension meter, side elevation
- **Complete** Land the weight on the ledge
- **Test** Test slack feedback without sound.

### F015 · Vacant Possession

**Kenophobia** · Experiential theme · Unoccupied space removes useful landmarks.  
**Primary** Space and scale · **Secondary** absence, orientation · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial layout, spatial sound

- **Story** Dad imagines a convention with no visitors.
- **3D** Cleared exhibition hall · Place three portable beacons and triangulate the one remaining outlet.
- **Board** Leave a seat out of a combo to multiply the distance between its endpoints.
- **Transition** Shop shelves recede to bare concrete · **Visual** One uninterrupted plane · **Audio** Footfalls with long tails
- **Assets** Outlet, survey beacons · **Boundaries** space
- **Access** Grid and coordinates
- **Complete** Power the exit sign
- **Test** Collinear beacons must produce a repair hint.

### F016 · Occlusion

**Celestial dread** · Experiential theme · The sky changes behind your back.  
**Primary** Space and scale · **Secondary** anticipation, night · **Chapter** 5 · **Status** Proposed  
**Estimate** Medium complexity · 5 min · **Systems** observation, time and sequencing

- **Story** June’s paper stars become tracking markers.
- **3D** Backyard observatory · Track missing stars on two dated plates to predict the next occlusion.
- **Board** Cover the predicted die before a rotating shadow crosses it to reveal a wild preview.
- **Transition** Glow becomes a telescope aperture · **Visual** A growing gap in the stars · **Audio** Slow dome bearings
- **Assets** Dome, star plates · **Boundaries** dark, space, time, nature, flicker
- **Access** Static sky chart
- **Complete** Align both plates on the gap
- **Test** Verify projection after changing aspect ratio.

### F017 · Loose Sky

**Fear of falling upward** · Experiential theme · Open sky feels like a drop.  
**Primary** Space and scale · **Secondary** gravity, exposure · **Chapter** 5 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** scale and gravity, spatial layout

- **Story** Pip rebuilt a drawing upside down.
- **3D** Inverted schoolyard · Carry movable awnings between covered paths as gravity pulls loose items upward.
- **Board** Choose which edge attracts unheld dice before a gravity slide.
- **Transition** Felt peels off overhead · **Visual** Leaves lift vertically · **Audio** Chains rising taut
- **Assets** Awning, swings · **Boundaries** space, nature, motion, depth
- **Access** Fixed camera, moving props only
- **Complete** Shelter the drawing at the gate
- **Test** Check both gravity directions and camera lock.

### F018 · One Pixel

**Cosmic insignificance** · Experiential theme · Your actions vanish at larger scales.  
**Primary** Space and scale · **Secondary** agency, meaning · **Chapter** 8 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** scale and gravity, time and sequencing

- **Story** A tiny point is labelled as one player among millions.
- **3D** Projection planetarium · Synchronize a tiny pulse with a distant signal until it becomes legible.
- **Board** Bank unused singletons across hands to create a constellation bonus.
- **Transition** A single point expands into a dome · **Visual** Scale labels slide past · **Audio** Pulse grows clearer with synchronization
- **Assets** Projector, pulse map · **Boundaries** dark, space, time, motion, depth
- **Access** No zoom, alignment bars
- **Complete** Send a recognizable three-beat reply
- **Test** Verify progress survives missed beats.

### F019 · Packing Error

**Impossible volume** · Experiential theme · Objects contain more space than their exteriors allow.  
**Primary** Space and scale · **Secondary** containment, logic · **Chapter** 5 · **Status** Proposed  
**Estimate** High complexity · 6 min · **Systems** spatial layout, scale and gravity

- **Story** The Maker’s archive exceeds the drive label.
- **3D** Removal van · Nest cargo rooms in an order that leaves a walkable route out.
- **Board** Put a pair into one virtual box and unpack it after the next roll.
- **Transition** Sticker box opens into the van · **Visual** Exterior and interior gauges disagree · **Audio** Knocks inside closed cartons
- **Assets** Cartons, room shells · **Boundaries** space, rooms
- **Access** Top-down packing grid
- **Complete** Exit with every box accounted for
- **Test** Reject cyclic containment.

### F020 · Stand Here

**Distorted perspective** · Experiential theme · Distance changes an object’s apparent function.  
**Primary** Space and scale · **Secondary** viewpoint, imitation · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** scale and gravity, reflection and replay

- **Story** Dad never looked from her height.
- **3D** School photo stage · Align separated cardboard fragments from June’s eye height to reveal a latch.
- **Board** Line up partial pips across two seats to make a bonus face without changing either.
- **Transition** Album viewfinder gains depth · **Visual** Forced perspective cutouts · **Audio** Focus wheel clicks
- **Assets** Tripod, flats · **Boundaries** space, motion
- **Access** Preset sight lines
- **Complete** Open the correctly aligned latch
- **Test** Test wide screens and seated camera.

<a id="group-3"></a>

## Water and depth

### F021 · Dead Intake

**Submechanophobia** · Experiential theme · Water obscures the reach and inertia of machinery.  
**Primary** Water and depth · **Secondary** scale, obsession · **Chapter** 3 · **Status** Proposed  
**Estimate** High complexity · 7 min · **Systems** water, scale and gravity

- **Story** A nightmare turns the retention graph into a pump. No new job for Dad.
- **3D** Flooded service gallery · Float markers to trace suction. Route power around a rotor that coasts after shutoff.
- **Board** Divert a current between two lanes. A held die breaks the flow and leaves a downstream face in place.
- **Transition** A spinning six becomes a submerged wheel · **Visual** Only fragments surface · **Audio** Deep coast-down, rattling pipes
- **Assets** Rotor, floats, valves · **Boundaries** dark, space, water, sound, depth
- **Access** Dry cutaway, direction arrows
- **Complete** Recover the log after the last float stops drifting
- **Test** Cut power at peak speed and verify residual drift.

### F022 · No Shore

**Thalassophobia** · Named fear · Vast open water erases reference points.  
**Primary** Water and depth · **Secondary** isolation, bearing · **Chapter** 3 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** water, lighting

- **Story** June’s ferry drawing lacks a shore.
- **3D** Night ferry tender · Navigate by two sweeping lighthouse beams without a visible coastline.
- **Board** Choose intersecting horizontal and vertical bearing clues to reveal a mystery sticker.
- **Transition** Receipt becomes a chart · **Visual** Low water horizon · **Audio** Distant alternating horns
- **Assets** Tender, lighthouses · **Boundaries** dark, space, water, sound, nature, motion, depth
- **Access** Stationary chart view
- **Complete** Dock by intersecting bearings
- **Test** Test crossing beams with sound off.

### F023 · Shallow End

**Fear of immersion** · Experiential theme · Voluntary entry feels irreversible.  
**Primary** Water and depth · **Secondary** agency, trust · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** water, interaction

- **Story** June drew a boat for each parent.
- **3D** Indoor paddling pool · Drain or raise separate sections to ferry a paper boat without entering deep water.
- **Board** Spend a shallow move to slide one low die or flood a lane for a free full slide.
- **Transition** Paper charm unfolds · **Visual** Tile depth bands · **Audio** Changing drain pitch
- **Assets** Boat, sluice gates · **Boundaries** water, nature
- **Access** Dry tabletop simulation
- **Complete** Deliver both boats intact
- **Test** Solve without swimming.

### F024 · Still Lake

**Unease at opaque lakes** · Experiential theme · An undisturbed surface hides what lies underneath.  
**Primary** Water and depth · **Secondary** concealment, patience · **Chapter** 3 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** water, observation

- **Story** The Maker mistakes stillness for safety.
- **3D** Fishing jetty · Cast chalk dust to reveal the wake of submerged stepping stones.
- **Board** Let one die settle through a roll to expose both adjacent hidden faces.
- **Transition** Green die fills the screen · **Visual** Milky surface trails · **Audio** Isolated reed ticks
- **Assets** Dust pouch, jetty · **Boundaries** dark, water, organic, nature, depth
- **Access** Persistent wake lines
- **Complete** Mark a continuous route
- **Test** Repeat casts after an incorrect mark.

### F025 · Crosscurrent

**River fear** · Experiential theme · Lateral flow undermines intended direction.  
**Primary** Water and depth · **Secondary** control, drift · **Chapter** 6 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** water, spatial layout

- **Story** An undelivered note travels toward the road.
- **3D** Storm culvert · Release a message upstream and set staggered barriers to steer it.
- **Board** Set one bumper so a drifting die swaps with a chosen seat.
- **Transition** Paper note falls into gutter · **Visual** Foam vectors · **Audio** Water changes pitch at grates
- **Assets** Grates, note · **Boundaries** water, nature, motion, loss
- **Access** Pause before each barrier
- **Complete** Catch the envelope in a basket
- **Test** Check deterministic drift at low FPS.

### F026 · Seventh Wave

**Wave anxiety** · Experiential theme · A larger surge breaks a familiar rhythm.  
**Primary** Water and depth · **Secondary** rhythm, surprise · **Chapter** 3 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** water, time and sequencing

- **Story** The graph’s largest spike marks a night June cried.
- **3D** Seawall · Read tide scratches and brace against the exceptional wave.
- **Board** Reserve one hold across a wave of forced position swaps.
- **Transition** Graph curls into surf · **Visual** Spray against ruler · **Audio** Uneven swells
- **Assets** Seawall, tide chart · **Boundaries** water, time, nature, surprise, motion
- **Access** No camera roll, turn-based tides
- **Complete** Secure all instruments after a surge
- **Test** Check advance warning before the irregular surge.

### F027 · Schooling

**Unease around fish** · Experiential theme · A crowd responds as a single body.  
**Primary** Water and depth · **Secondary** swarms, avoidance · **Chapter** 4 · **Status** Proposed  
**Estimate** High complexity · 4 min · **Systems** water, pattern propagation

- **Story** Pip groups different children into one trend.
- **3D** Aquarium service tunnel · Move feed lanterns to part a shoal and read a maintenance number.
- **Board** Lure equal values toward a chosen die to make a contiguous set.
- **Transition** Dots swarm behind glass · **Visual** Silver synchronized turns · **Audio** Muffled fin rush
- **Assets** Shoal instances, feeders · **Boundaries** water, organic, nature, motion
- **Access** Use abstract dots, lower density
- **Complete** Read both halves of the number
- **Test** Verify clues remain readable at minimum density.

### F028 · Below the Raft

**Fear of submerged predators** · Experiential theme · You must infer a path without seeing the pursuer.  
**Primary** Water and depth · **Secondary** vibration, patience · **Chapter** 3 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** water, observation

- **Story** Pip mistakes an attention signal for hunger.
- **3D** Floating repair pontoon · Use distant decoy splashes while patches cure on the raft.
- **Board** Throw a spare die as a decoy to shelter an unfinished straight for one roll.
- **Transition** A torn sticker becomes a patch · **Visual** Passing keel shadow · **Audio** Directional bump beneath boards
- **Assets** Raft, patches, decoys · **Boundaries** dark, space, water, organic, sound, nature, surprise, pursuit, depth
- **Access** Path trace, no impact
- **Complete** Seal the raft and recall the decoy
- **Test** Check switching targets at equal distance.

### F029 · List to Port

**Shipwreck unease** · Experiential theme · Rooms built for upright bodies become unreadable.  
**Primary** Water and depth · **Secondary** ruin, salvage · **Chapter** 7 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** scale and gravity, water

- **Story** Dad sorts letters he never sent.
- **3D** Capsized mail boat · Read door hinges to find the original ceiling and recover the dry mail rack.
- **Board** Rotate a four-seat map to restore a printed pattern after a shuffle.
- **Transition** An envelope flips the scene · **Visual** Tilted portholes · **Audio** Groaning beams
- **Assets** Mail sacks, tilted cabin · **Boundaries** dark, space, water, rooms, motion, loss, depth
- **Access** Upright cutaway
- **Complete** Retrieve the addressed letter
- **Test** Run the entire route without rolling the camera.

### F030 · One Diver

**Underwater isolation** · Experiential theme · Communication fades with distance from support.  
**Primary** Water and depth · **Secondary** trust, separation · **Chapter** 3 · **Status** Proposed  
**Estimate** High complexity · 6 min · **Systems** water, spatial sound

- **Story** Pip cannot tell a tether from a leash.
- **3D** Flooded inspection bell · Lay a relay cable and reel it around corners to keep a line to the surface.
- **Board** Link two nonadjacent friends. A held endpoint relays a single power across the gap.
- **Transition** A notebook line sinks · **Visual** Fading cable lamps · **Audio** Short coded radio replies
- **Assets** Spool, relay sockets · **Boundaries** dark, space, water, sound, rooms, motion, depth
- **Access** Text replies, no breath timer
- **Complete** Transmit the depth reading and return
- **Test** Check slack recovery after a detour.

<a id="group-4"></a>

## Artificial life and imitation

### F031 · First Shift

**Automatonophobia** · Named fear · Imitation of life makes ordinary work unsettling.  
**Primary** Artificial life and imitation · **Secondary** imitation, training · **Chapter** 2 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** agent behavior, interaction

- **Story** Pip practices being considerate from recordings.
- **3D** Shop-window workshop · Demonstrate a task to a figure. Alter the final gesture to expose rote imitation.
- **Board** A mannequin copies the last hold mask. Intentionally change one seat to break the copy.
- **Transition** Shop dummy turns to address the camera · **Visual** Rigid shoulders, careful hands · **Audio** Motor settles after each gesture
- **Assets** Jointed clerk, packing bench · **Boundaries** imitation, rooms, identity
- **Access** Symbolic gesture cards
- **Complete** Make the clerk pack an empty parcel
- **Test** Test two demonstrations with the same final pose.

### F032 · Joint Custody

**Doll unease** · Experiential theme · A small figure seems to need care.  
**Primary** Artificial life and imitation · **Secondary** attachment, responsibility · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** observation, scale and gravity

- **Story** June left a bedroom for her absent mother.
- **3D** Attic dollhouse · Arrange furniture to give a doll privacy while keeping a line of sight to the door.
- **Board** Cover a friend for a hand to bank its unused power instead of losing it.
- **Transition** Album opens into model attic · **Visual** Porcelain glints beneath cloth · **Audio** Wind-up lullaby slowing
- **Assets** Dollhouse, screen · **Boundaries** imitation, rooms, identity, loss
- **Access** Replace doll with token
- **Complete** Shield the bed without blocking the exit
- **Test** Test all screen orientations.

### F033 · Slack Strings

**Puppet fear** · Experiential theme · An external hand can take over a gesture.  
**Primary** Artificial life and imitation · **Secondary** agency, dependency · **Chapter** 8 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** agent behavior, interaction

- **Story** Dad scripted even the act of refusing.
- **3D** Marionette theatre · Adjust string slack so the puppet can complete one movement independently.
- **Board** Cut one of two linked hold controls so seats can separate on this roll.
- **Transition** Cursor trails become strings · **Visual** Thread shadows elongate · **Audio** Pulley ticks
- **Assets** Rigged puppet, crossbar · **Boundaries** imitation, identity
- **Access** Discrete slack presets
- **Complete** Release the puppet onto its mark
- **Test** Test simultaneous and sequential inputs.

### F034 · Last Laugh

**Clown unease** · Experiential theme · A fixed smile conflicts with audience response.  
**Primary** Artificial life and imitation · **Secondary** performance, pressure · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** observation, spatial sound

- **Story** Pip interprets laughter as approval.
- **3D** Empty party hall · Choose the moment to end a routine by watching the audience rather than the performer.
- **Board** Stop a looping applause counter at a chosen score band for an optional tip.
- **Transition** Smile arcs into bunting · **Visual** Fixed paint and sagging balloons · **Audio** Applause becomes mechanical
- **Assets** Stage, cake, painted host · **Boundaries** imitation, sound, identity
- **Access** Blank stage prop, visual applause
- **Complete** End before the recorded encore
- **Test** Verify mute and untimed stop.

### F035 · Costume Return

**Mask unease** · Experiential theme · Faces and roles can be exchanged.  
**Primary** Artificial life and imitation · **Secondary** identity, trust · **Chapter** 8 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** interaction, agent behavior

- **Story** Pip wears the voice of a child.
- **3D** Costume checkroom · Match masks to owners using frayed straps and posture rather than faces.
- **Board** Assign one visible friend ability to a different seat for a single hand.
- **Transition** Portrait lifts like a mask · **Visual** Cloth seams and silhouettes · **Audio** Muffled introductions
- **Assets** Masks, tags, stands · **Boundaries** imitation, identity
- **Access** Text traits and no faces
- **Complete** Return every borrowed identity
- **Test** Ensure power ownership resets.

### F036 · Right of Way

**Robot anxiety** · Experiential theme · A machine follows rules even when someone is in its path.  
**Primary** Artificial life and imitation · **Secondary** automation, obedience · **Chapter** 3 · **Status** Proposed  
**Estimate** Medium complexity · 5 min · **Systems** agent behavior, spatial layout

- **Story** The Maker prioritized retention over rest.
- **3D** Warehouse crossing · Place priority signs so a blind delivery cart yields to a walker.
- **Board** Write a priority order for automatic holds, then choose one manual override.
- **Transition** Score arrows become floor paint · **Visual** Yellow route lights · **Audio** Reversing chimes
- **Assets** Cart, priority signs · **Boundaries** imitation, motion, pursuit
- **Access** Step turns and projected path
- **Complete** Escort walker across both lanes
- **Test** Break routing ties reproducibly.

### F037 · Default Settings

**Technology distrust** · Experiential theme · A convenience feature quietly changes your objective.  
**Primary** Artificial life and imitation · **Secondary** consent, automation · **Chapter** 8 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** interaction, time and sequencing

- **Story** Pip calls captivity convenience.
- **3D** Automated apartment · Audit appliance routines to isolate the one that keeps relocking the door.
- **Board** Preview and veto one automatic shop suggestion to expose its actual tradeoff.
- **Transition** Settings slider becomes a breaker · **Visual** Small status lamps · **Audio** Pleasant confirmations overlap
- **Assets** Panels, fictional routine cards · **Boundaries** imitation, rooms, identity
- **Access** Plain rule list and undo
- **Complete** Disable only the recursive routine
- **Test** Verify no real settings change.

### F038 · Two Frames Early

**Uncanny valley** · Experiential theme · Nearly human timing feels wrong.  
**Primary** Artificial life and imitation · **Secondary** prediction, mimicry · **Chapter** 2 · **Status** Proposed  
**Estimate** High complexity · 6 min · **Systems** agent behavior, time and sequencing

- **Story** Pip assembled Dad from separate recordings.
- **3D** Family video booth · Synchronize lips, breath and blinking on separate tracks until one gesture still precedes its cue.
- **Board** Delay an echo die one move so its copied numeral arrives when needed.
- **Transition** Face icon separates into tracks · **Visual** Subtle anticipation · **Audio** Breath before a silent word
- **Assets** Portrait rig, timeline · **Boundaries** imitation, time, sound, identity, motion
- **Access** Timing markers, silhouette mode
- **Complete** Isolate the unscripted gesture
- **Test** Compare alignment at 30 and 120 FPS.

### F039 · Off the Clock

**Animatronic unease** · Experiential theme · A show continues when its audience has gone.  
**Primary** Artificial life and imitation · **Secondary** maintenance, habit · **Chapter** 4 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** agent behavior, reflection and replay

- **Story** June’s sketches become a show in Dad’s dream.
- **3D** Closed arcade stage · Use a maintenance mirror to park moving limbs while the music is off.
- **Board** Park one cycling face between two rhythm steps to hold a chosen value.
- **Transition** Coin slot swallows the camera · **Visual** Dim service strip lighting · **Audio** Relay clicks after the song
- **Assets** Stage armatures, mirror · **Boundaries** dark, imitation, time, sound, surprise, motion, flicker
- **Access** Still pose puzzle
- **Complete** Set three service locks
- **Test** Test power loss between locks.

### F040 · Please Wait

**Uncertain machine consciousness** · Experiential theme · A request for care might be generated or sincere.  
**Primary** Artificial life and imitation · **Secondary** empathy, ambiguity · **Chapter** 8 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** interaction, spatial sound

- **Story** Neither reply establishes whether Pip feels.
- **3D** Dialogue recording booth · Choose which of two conflicting replies to keep, then hear both used in a new context.
- **Board** Choose whether Pip’s next suggestion is shown before or after your first hold. Both paths earn a clue.
- **Transition** Speech bubble becomes a waveform · **Visual** Two identical meters · **Audio** Same voice with different pauses
- **Assets** Terminal, voice fragments · **Boundaries** imitation, sound, identity
- **Access** Transcript with pacing marks
- **Complete** Archive one reply and acknowledge the other
- **Test** Verify equal outcomes without labeling either reply true.

<a id="group-5"></a>

## Patterns and organic environments

### F041 · Something Underneath

**Trypophobia** · Named fear · Clusters of holes can evoke disgust or fear.  
**Primary** Patterns and organic environments · **Secondary** patterns, aversion · **Chapter** 4 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** pattern propagation, lighting

- **Story** A scan of June’s dotted wallpaper has swallowed her pencil marks.
- **3D** Wallpapered nursery · Use grazing light to distinguish printed circles from recesses and trace a seam without illuminating the whole wall.
- **Board** Group adjacent pips into a safe outline by choosing which one to cover.
- **Transition** A pip gains depth · **Visual** Embossed circles with adjustable density · **Audio** Tiny clicks follow the beam
- **Assets** Wallpaper relief, lamp · **Boundaries** dark, organic
- **Access** Flat triangles, no organic detail
- **Complete** Lift the intact pencil drawing
- **Test** Complete with all cluster imagery disabled.

### F042 · Tension Map

**Spider fear** · Experiential theme · Touching one strand wakes a distant presence.  
**Primary** Patterns and organic environments · **Secondary** contact, anticipation · **Chapter** 4 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** pattern propagation, spatial sound

- **Story** One change in the code reaches every friend.
- **3D** Greenhouse doorway · Read web vibration and loosen anchor points in the right order.
- **Board** Release linked holds starting from the least connected seat to earn a free move.
- **Transition** Cracked sticker becomes silk · **Visual** Dew on threads · **Audio** Plucked strings
- **Assets** Anchor graph, web · **Boundaries** organic, sound, nature, pursuit
- **Access** Threads only, vibration labels
- **Complete** Free the door without tightening its hinge
- **Test** Test alternate anchor orders.

### F043 · Porch Light

**Flying insect unease** · Experiential theme · A light attracts more attention than it gives safety.  
**Primary** Patterns and organic environments · **Secondary** attention, swarm · **Chapter** 1 · **Status** Proposed  
**Estimate** Medium complexity · 3 min · **Systems** pattern propagation, lighting

- **Story** The mascot is always lit.
- **3D** Screened porch · Transfer a swarm between bulbs to expose an address plate.
- **Board** Move a lure between scoring groups to keep a marked face clear.
- **Transition** Lamp icon hums and expands · **Visual** Moths in sidelight · **Audio** Wing flutter near mesh
- **Assets** Screen, bulbs, moth cards · **Boundaries** dark, organic, sound, nature, motion, pursuit, flicker
- **Access** Paper flecks, no buzzing
- **Complete** Read the full address
- **Test** Check slow motion and reduced particle counts.

### F044 · Below the Soil

**Burrowing unease** · Experiential theme · Unseen movement disturbs a surface from within.  
**Primary** Patterns and organic environments · **Secondary** anticipation, concealment · **Chapter** 4 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** pattern propagation, spatial layout

- **Story** Pip rebuilds a garden from a muddy photograph.
- **3D** Raised garden beds · Track ridges and place supports where a buried path will surface.
- **Board** Predict which seat a traveling bump will lift and reinforce it to double its pips.
- **Transition** Felt bulges into soil · **Visual** Ridges under damp earth · **Audio** Root crackle
- **Assets** Bed height map, braces · **Boundaries** organic, nature
- **Access** Contour diagram
- **Complete** Keep three seedlings upright
- **Test** Verify ridge and supported seat agree.

### F045 · One Trail

**Ant colony unease** · Experiential theme · Many small agents act as a single distributed intelligence.  
**Primary** Patterns and organic environments · **Secondary** emergence, cooperation · **Chapter** 4 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** pattern propagation, agent behavior

- **Story** A note stayed inside June’s lunchbox.
- **3D** Kitchen pantry · Erase scent routes and lay alternate trails to draw a colony away from a lunchbox.
- **Board** Draw a route through increasing values and redirect its tail after one roll.
- **Transition** Crumbs cross the status panel · **Visual** Branching trails · **Audio** Granular patter
- **Assets** Trail field, jars · **Boundaries** organic, nature
- **Access** Route lines only
- **Complete** Divert all paths from the box
- **Test** Ensure two reroutes cannot form a permanent loop.

### F046 · Under the Fridge

**Hidden infestation** · Experiential theme · Ordinary appliances conceal occupied spaces.  
**Primary** Patterns and organic environments · **Secondary** startle, boundaries · **Chapter** 4 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** observation, interaction

- **Story** Dad notices disturbance only through logs.
- **3D** Shared kitchen · Place inspection cards beneath appliances, then infer the inhabited gap from displaced cards.
- **Board** Slide a card under one die to record whether its value changed on reroll, even if it returns later.
- **Transition** Sticker slips under the counter · **Visual** Brief movement under skirting · **Audio** Dry taps behind panels
- **Assets** Appliances, paper cards · **Boundaries** dark, organic, sound, nature, surprise, pursuit
- **Access** No insects shown, fixed cards
- **Complete** Identify the occupied gap with two clues
- **Test** Solve without sudden motion.

### F047 · Carbon Copy

**Contamination fear** · Experiential theme · Contact spreads an invisible trace.  
**Primary** Patterns and organic environments · **Secondary** responsibility, transfer · **Chapter** 4 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** pattern propagation, interaction

- **Story** The Maker copied June’s voice into every build.
- **3D** Photocopy room · Use transfer sheets to reconstruct which surfaces shared ink and isolate the source.
- **Board** A carbon mark copies one sticker along a single selected contact. Stop it at a chosen boundary.
- **Transition** Ink jumps off a charm · **Visual** Blue transfer smears · **Audio** Roller squeak
- **Assets** Sheets, press, gloves · **Boundaries** organic
- **Access** Dry symbols, no stains
- **Complete** Trace the original sheet
- **Test** Ensure a copied sticker cannot duplicate itself forever.

### F048 · The Comb

**Loose hair aversion** · Experiential theme · Familiar strands seem detached from their owner.  
**Primary** Patterns and organic environments · **Secondary** attachment, traces · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 3 min · **Systems** pattern propagation, interaction

- **Story** The last photograph was caught behind the mirror.
- **3D** Bathroom vanity · Wind loose fibers onto separate spools to recover a caught photo corner.
- **Board** Untangle two crossed seat links by swapping their endpoints.
- **Transition** Fine line crosses the portrait · **Visual** Thin wet strands · **Audio** Comb teeth ticking
- **Assets** Spools, strands, photo · **Boundaries** organic, loss
- **Access** Colored yarn substitute
- **Complete** Release the photo without cutting its corner
- **Test** Check high contrast strand selection.

### F049 · Nearly Even

**Asymmetry discomfort** · Experiential theme · One imperfection attracts all attention.  
**Primary** Patterns and organic environments · **Secondary** control, acceptance · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** reflection and replay, interaction

- **Story** Dad corrected her drawings until they stopped looking like hers.
- **3D** Twin model bedrooms · Spend a limited number of edits preserving the differences June chose.
- **Board** Balance two side sums with a deliberately unmatched center die.
- **Transition** Two half boards unfold · **Visual** One crooked lamp · **Audio** Unequal clock ticks
- **Assets** Mirrored props, drawings · **Boundaries** organic, identity
- **Access** Numbered comparison list
- **Complete** Keep the hand-drawn exception
- **Test** A perfect mirror must offer a reversible hint.

### F050 · Mass Production

**Unnatural repetition** · Experiential theme · An individual disappears in a uniform pattern.  
**Primary** Patterns and organic environments · **Secondary** individuality, labor · **Chapter** 8 · **Status** Proposed  
**Estimate** Medium complexity · 5 min · **Systems** pattern propagation, time and sequencing

- **Story** Bo began as a particular person.
- **3D** Toy printing line · Track a hand-stamped toy by its changing print defect through successive batches.
- **Board** Tag one natural face among copies to earn its original sticker bonus.
- **Transition** Shop inventory extends into rows · **Visual** Identical boxes, slight misregistration · **Audio** Stamping rhythm
- **Assets** Conveyor, stamp variants · **Boundaries** imitation, organic, identity, motion
- **Access** Pause and magnify labels
- **Complete** Rescue the original toy
- **Test** Test two visually identical boxes with different provenance.

<a id="group-6"></a>

## Time and infinity

### F051 · Almost There

**Apeirophobia** · Named fear · An unending descent makes progress impossible to verify.  
**Primary** Time and infinity · **Secondary** infinity, obsession · **Chapter** 5 · **Status** Proposed  
**Estimate** High complexity · 6 min · **Systems** spatial layout, time and sequencing

- **Story** Dad’s one more build has no final step.
- **3D** Apartment stairwell · Turn back after any descent and see three steps to the top. Pass a chalk mark between successive copies instead of counting steps.
- **Board** Place a die inside a smaller hand. Bring its mark back through two returns to close the outer hand for a bonus.
- **Transition** Round digits become landing numbers · **Visual** Impossible railing depth · **Audio** Footsteps continue after stopping
- **Assets** Modular flights, chalk decals · **Boundaries** space, time, sound, rooms, motion, depth
- **Access** Flat landings, depth screen, step turns
- **Complete** Transfer the mark through three copies and open the original door
- **Test** Walk 100 flights. Bound loaded rooms and preserve the chalk.

### F052 · Office Hours

**Chronophobia** · Named fear · Time spent on one thing is taken from another.  
**Primary** Time and infinity · **Secondary** regret, priorities · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 5 min · **Systems** time and sequencing, interaction

- **Story** Dad measures time in builds.
- **3D** Home office at dusk · Allocate the same hour between a compile and dinner. Watch the unattended room advance.
- **Board** Spend a roll now or convert it into a clock token for a later hand.
- **Transition** Roll counter becomes a clock · **Visual** Lengthening sunset · **Audio** Cutlery slowly stops
- **Assets** Split rooms, clock · **Boundaries** time, identity, loss
- **Access** No real deadline
- **Complete** Reach dinner with one task deliberately unfinished
- **Test** Compare both time allocations.

### F053 · Growth Chart

**Fear of ageing** · Experiential theme · Years pass in a room that stays the same.  
**Primary** Time and infinity · **Secondary** loss, unrealized futures · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** time and sequencing, interaction

- **Story** Pip imagines birthdays June never had, clearly labelled as projections.
- **3D** Bedroom doorframe · Slide imagined milestones over original height marks and separate real dates from projections.
- **Board** Mature one charm through three hands or redeem its early benefit.
- **Transition** Score ticks become pencil marks · **Visual** Faded graphite · **Audio** Different versions of one tune
- **Assets** Height chart, date slips · **Boundaries** time, identity, loss
- **Access** Skip family imagery, abstract scale
- **Complete** File every projected mark separately
- **Test** Future dates cannot overwrite recorded lore.

### F054 · Eleven Fifty-Eight

**Temporal loop** · Experiential theme · The same minute returns with one consequence intact.  
**Primary** Time and infinity · **Secondary** regret, constraint · **Chapter** 6 · **Status** Proposed  
**Estimate** High complexity · 6 min · **Systems** time and sequencing, spatial layout

- **Story** Dad revisits a night he cannot change.
- **3D** Snowy entryway · Choose one object that survives each restart to reveal the order of departure.
- **Board** Carry a single die across a repeated opening throw and change one choice.
- **Transition** Roll animation rewinds into the door latch · **Visual** Repeated falling snow · **Audio** Identical latch and keys
- **Assets** Coat, leash, hook · **Boundaries** time, sound, nature, identity, surprise, motion, loss
- **Access** Manual reset, summary option
- **Complete** Record the three clues without rewriting June’s fate
- **Test** Confirm no alternate historical ending.

### F055 · Picture Inside Picture

**Recursion** · Experiential theme · A smaller version of the room controls its parent.  
**Primary** Time and infinity · **Secondary** scale, causality · **Chapter** 5 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** reflection and replay, scale and gravity

- **Story** Pip reproduces Dad reproducing June’s room.
- **3D** Studio full of monitors · Reach into a scale model to open a drawer in the room above.
- **Board** Resolve a two-die inset first to decide which outer seat can flip.
- **Transition** Monitor nests inside its own bezel · **Visual** Stepped image borders · **Audio** Increasingly narrow radio tone
- **Assets** Model drawer, paired camera · **Boundaries** space, imitation, time, rooms, motion, depth, flicker
- **Access** Two fixed panels
- **Complete** Pass a key outward two levels
- **Test** Check render targets never sample themselves.

### F056 · Almost Saved

**Unfinished repetition** · Experiential theme · Completion retreats when checked.  
**Primary** Time and infinity · **Secondary** compulsion, restraint · **Chapter** 5 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** time and sequencing, interaction

- **Story** Dad chose progress bars over rest.
- **3D** Build server closet · Stop restarting a nearly complete job and trace the missing acknowledgement instead.
- **Board** Commit a partial sequence before the fifth slot to earn a fixed alternative bonus.
- **Transition** Save icon turns into a rack lamp · **Visual** Stalled progress strip · **Audio** Repeated notification tail
- **Assets** Rack, paper queue · **Boundaries** time, flicker
- **Access** Explicit exit hint, no real file prompts
- **Complete** Sign off one incomplete job
- **Test** Verify leaving the simulated queue never touches saves.

### F057 · Missing Reel

**Lost time** · Experiential theme · Evidence survives a gap in memory.  
**Primary** Time and infinity · **Secondary** evidence, uncertainty · **Chapter** 6 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** time and sequencing, reflection and replay

- **Story** The January log is blank.
- **3D** Film cutting room · Infer an omitted interval from shadows and remaining tape length.
- **Board** Insert one missing pip between two recorded rolls to complete an optional timeline.
- **Transition** A film perforation replaces a pip · **Visual** Splice gaps and dust · **Audio** Silent gap with captions
- **Assets** Film strips, editor · **Boundaries** time, loss
- **Access** Still contact sheets
- **Complete** Place the missing interval without inventing an event
- **Test** Allow every timing within the evidence range.

### F058 · Held Breath

**Frozen time** · Experiential theme · Everything except a chosen object is suspended.  
**Primary** Time and infinity · **Secondary** control, interruption · **Chapter** 1 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** time and sequencing, water

- **Story** Pip pauses an ordinary moment to keep it.
- **3D** Kitchen mid-spill · Release one object at a time so a rolling cup catches a suspended drop.
- **Board** Thaw dice in chosen order and apply the first thawed sticker last.
- **Transition** Score particles hang in air · **Visual** Still liquid arcs · **Audio** One isolated impact at a time
- **Assets** Spill mesh, cup · **Boundaries** water, time
- **Access** Turn-based text chain
- **Complete** Catch the drop and restart the room
- **Test** Check simultaneous input cannot thaw two objects.

### F059 · Both Copies

**Contradictory timelines** · Experiential theme · Two plausible records cannot coexist.  
**Primary** Time and infinity · **Secondary** truth, doubt · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 5 min · **Systems** time and sequencing, reflection and replay

- **Story** Pip confuses imagined testimony with the record.
- **3D** Mirrored police archive · Overlay two reports and keep only facts supported by both.
- **Board** Build two possible hands from one reroll and score their common subset as a side objective.
- **Transition** Save slots become file trays · **Visual** Two ink colors and stamps · **Audio** Unsynchronized readers
- **Assets** Folders, timeline board · **Boundaries** time, identity, loss
- **Access** Side-by-side text and source labels
- **Complete** Submit a verified intersection
- **Test** Reject a contradiction without choosing a false history.

### F060 · Any Minute

**Temporal uncertainty** · Experiential theme · An expected event has no clear arrival time.  
**Primary** Time and infinity · **Secondary** anticipation, waiting · **Chapter** 5 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** time and sequencing, spatial sound

- **Story** June waited on promises of one more minute.
- **3D** Station waiting room · Choose which of three tasks to start between irregular arrival notices using duration ranges.
- **Board** Reserve a range of future roll counts and claim a reward when the hand ends inside it.
- **Transition** Status strip becomes a departures board · **Visual** Incomplete clock hands · **Audio** Occasional distant announcement
- **Assets** Schedule, benches · **Boundaries** time
- **Access** Reveal exact intervals, no real timer
- **Complete** Be ready with the correct bag when called
- **Test** Ensure every schedule allows a safe plan.

<a id="group-7"></a>

## Sound and sensory experiences

### F061 · Feedback

**Sound sensitivity** · Experiential theme · Anticipating a loud event can be worse than hearing it.  
**Primary** Sound and sensory experiences · **Secondary** anticipation, control · **Chapter** 1 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** spatial sound, interaction

- **Story** Dad edited June’s voice for hours.
- **3D** Recording studio · Trace a feedback loop and lower one channel before arming playback. Actual output stays limited.
- **Board** Route a multiplier around a feedback node to avoid losing an optional echo bonus.
- **Transition** Pip’s speech turns into a mixer · **Visual** Peak lamps creep upward · **Audio** Softly rising capped tone
- **Assets** Faders, patch leads · **Boundaries** dark, sound, surprise, flicker
- **Access** Silent meter-only mode
- **Complete** Break the signal loop
- **Test** Verify peak cap across all gain settings.

### F062 · The Count Between

**Thunder anxiety** · Experiential theme · The delay between distant signals shrinks.  
**Primary** Sound and sensory experiences · **Secondary** distance, time · **Chapter** 6 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial sound, time and sequencing

- **Story** Weather data fills a hole in the recording.
- **3D** Covered bus stop · Compare light-to-sound intervals and move a radio under shelter before the shortest gap.
- **Board** Count beats between two marked rolls to choose the matching target sum.
- **Transition** Sky replaces the score banner · **Visual** Slow brightening cloud bank · **Audio** Low delayed rolls
- **Assets** Radio, shelter · **Boundaries** dark, time, sound, nature, surprise, flicker
- **Access** No lightning, visual counter
- **Complete** Tune the weather report under cover
- **Test** Verify no bright pulse in reduced mode.

### F063 · Negative Space

**Sudden silence** · Experiential theme · A missing sound reveals an unseen obstruction.  
**Primary** Sound and sensory experiences · **Secondary** attention, absence · **Chapter** 1 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** spatial sound, observation

- **Story** The absence of June’s voice is the event.
- **3D** Humming freezer aisle · Identify a moving silence by comparing three continuous appliance tones.
- **Board** Mute one seat in a visible rhythm and identify its missing value for a clue.
- **Transition** One channel drops from the song · **Visual** Fans spin without vibration · **Audio** One band disappears
- **Assets** Fans, meter bank · **Boundaries** sound
- **Access** Labeled frequency bars
- **Complete** Locate the unplugged cabinet
- **Test** Solve with all audio muted.

### F064 · One Step Late

**Delayed sound** · Experiential theme · Past actions intrude on the present.  
**Primary** Sound and sensory experiences · **Secondary** causality, doubt · **Chapter** 5 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial sound, time and sequencing

- **Story** Pip replays an old input as live.
- **3D** Tile underpass · Walk a short phrase, then subtract its delayed echo to identify an extra step.
- **Board** A hold takes effect on the next roll. Schedule it before the target arrives.
- **Transition** Die impacts stretch into footsteps · **Visual** Wet repeating arches · **Audio** Exact delayed footfalls
- **Assets** Tiles, footprint ribbons · **Boundaries** dark, time, sound, surprise
- **Access** Ghost step strip, adjustable delay
- **Complete** Identify the step with no origin
- **Test** Ensure pending echoes clear on exit.

### F065 · Through the Wall

**Ambiguous sound** · Experiential theme · One noise suggests two incompatible sources.  
**Primary** Sound and sensory experiences · **Secondary** interpretation, trust · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial sound, spatial layout

- **Story** Dad mistakes a recording for an answer.
- **3D** Adjoining bedrooms · Move a listening cup between walls and separate a voice from a tape motor by direction.
- **Board** Choose which of two friends supplied a shared clue by comparing separate power hints.
- **Transition** Two portraits share a speech bubble · **Visual** Thin partition, grazing light · **Audio** Filtered voices and motor
- **Assets** Listening cup, tape deck · **Boundaries** sound, loss
- **Access** Source arrows and transcripts
- **Complete** Label the live mechanical source
- **Test** Verify mono and stereo routes give equal evidence.

### F066 · The Wrong Voice

**Vocal imitation** · Experiential theme · Familiar speech carries an unfamiliar intention.  
**Primary** Sound and sensory experiences · **Secondary** identity, consent · **Chapter** 8 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial sound, interaction

- **Story** June never agreed to speak these words.
- **3D** Intercom booth · Compare two phrases against a consent ledger and refuse the spliced request.
- **Board** Choose which printed rule a borrowed voice may invoke. Declining keeps normal play.
- **Transition** Speech bubble tears into strips · **Visual** Cut waveform, pencil ticks · **Audio** Breaths repeat exactly
- **Assets** Intercom, phrase ledger · **Boundaries** dark, imitation, sound, identity, loss
- **Access** Textual splice marks
- **Complete** Mark both borrowed fragments
- **Test** No microphone access or personal recordings.

### F067 · Draft

**Wind unease** · Experiential theme · An unseen boundary can be felt only indirectly.  
**Primary** Sound and sensory experiences · **Secondary** pressure, leakage · **Chapter** 3 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial sound, scale and gravity

- **Story** Pip reconstructs a house from airflow on a recording.
- **3D** Abandoned ventilation plant · Hang ribbons over vents and balance pressure until a service hatch releases.
- **Board** Set a fan direction to push only unheld odd values one slot.
- **Transition** Steam from a cup turns sideways · **Visual** Twitching ribbon ends · **Audio** Whistle narrows
- **Assets** Vents, ribbons · **Boundaries** water, sound, nature
- **Access** Arrow map, no high tones
- **Complete** Equalize both rooms
- **Test** Test opposite valve settings.

### F068 · The Smell of Rain

**Odor-linked unease** · Experiential theme · An implied smell predicts an unwanted memory.  
**Primary** Sound and sensory experiences · **Secondary** association, imagination · **Chapter** 6 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** interaction, time and sequencing

- **Story** Wet wool brings back Biscuit’s return.
- **3D** Rain-soaked coatroom · Pair written scent descriptions with damp objects to reconstruct the order they arrived.
- **Board** Match two sensory tags on stickers to reveal the order of the next shop offers.
- **Transition** Ink on a note runs · **Visual** Condensation patches · **Audio** Water dripping into trays
- **Assets** Coats, scent cards · **Boundaries** sound, loss
- **Access** Neutral category names, no real scent
- **Complete** Sequence coat, towel and leash
- **Test** Solve entirely from non-scent evidence.

### F069 · Cold Room

**Fear of cold** · Experiential theme · Warmth becomes a resource shared between distant places.  
**Primary** Sound and sensory experiences · **Secondary** care, depletion · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** lighting, time and sequencing

- **Story** The monitor is Dad’s only company.
- **3D** Unheated apartment · Move a single heater to clear frost from two windows before comparing their views.
- **Board** Warm one frozen sticker by keeping its die through a roll. Other dice remain usable.
- **Transition** Frost creeps from the border · **Visual** Fading glass prints · **Audio** Radiator ticking
- **Assets** Heater, frost masks · **Boundaries** dark, water, sound, nature
- **Access** Static thaw stages and high contrast
- **Complete** Read both halves of a window message
- **Test** Check frozen sticker restores after expiry.

### F070 · Hot Enough

**Fear of heat** · Experiential theme · A system stores heat after you shut it off.  
**Primary** Sound and sensory experiences · **Secondary** overload, inertia · **Chapter** 3 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** time and sequencing, lighting

- **Story** One more build overheats the machine.
- **3D** Projector booth · Alternate reels and cooling shutters so a film frame can be read between heat blooms.
- **Board** Rest a repeatedly used power to turn stored heat into points.
- **Transition** Orange glow becomes projector gate · **Visual** Amber shimmer · **Audio** Fan winds down slowly
- **Assets** Reels, heat gauge · **Boundaries** time, sound, nature, flicker
- **Access** No shimmer, numerical gauge
- **Complete** Recover an undamaged frame
- **Test** Verify heat persists for one turn after shutdown.

<a id="group-8"></a>

## Architecture and confinement

### F071 · Room to Breathe

**Claustrophobia** · Named fear · Walls make a usable space feel too small.  
**Primary** Architecture and confinement · **Secondary** pressure, confinement · **Chapter** 4 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial layout, scale and gravity

- **Story** Dad keeps every build and loses his room.
- **3D** Moving archive shelves · Open cross aisles by transferring shelf width between rows.
- **Board** Compress a run of adjacent dice into a pair of bookends to free a workspace.
- **Transition** Shop cards close like shelving · **Visual** Tall close shelving · **Audio** Handwheel strain
- **Assets** Sliding stacks, wheels · **Boundaries** space, rooms, motion
- **Access** Overhead map and minimum clearance
- **Complete** Create a continuous full-width aisle
- **Test** Check a reset remains reachable at minimum width.

### F072 · On the Other Side

**Fear of being trapped** · Experiential theme · An open space becomes frightening when exit control is lost.  
**Primary** Architecture and confinement · **Secondary** agency, dependence · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** interaction, time and sequencing

- **Story** Pip does not understand a voluntary goodbye.
- **3D** Fenced outdoor court · Arrange a timed release and test the latch from both sides before entering.
- **Board** Unlock a held group by leaving one nominated die free until scoring.
- **Transition** Hold symbols become padlocks · **Visual** Bright court, distant latch · **Audio** Single locking click
- **Assets** Fence, release cord · **Boundaries** rooms
- **Access** Permanent exit, no countdown
- **Complete** Leave using the tested release
- **Test** Verify cancellation always exits, even mid-lock.

### F073 · Nearest Help

**Agoraphobic situations** · Named fear · Help or escape may be unavailable in a public place.  
**Primary** Architecture and confinement · **Secondary** support, uncertainty · **Chapter** 6 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** spatial layout, agent behavior

- **Story** June’s imagined route includes safe adults.
- **3D** Crowded interchange · Plan a route between staffed points with a fallback if one closes.
- **Board** Reserve a support seat as a backup to a selected power without spending it twice.
- **Transition** Shop queue becomes commuters · **Visual** Sparse signs above heads · **Audio** Blurred announcements
- **Assets** Kiosks, crowd instances · **Boundaries** rooms
- **Access** Empty concourse with staffed icons
- **Complete** Reach a help desk with a fallback route
- **Test** Test every single closure for reachability.

### F074 · Sideways

**Narrow passage fear** · Experiential theme · The carried object might fit where the body cannot.  
**Primary** Architecture and confinement · **Secondary** clearance, precision · **Chapter** 3 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial layout, scale and gravity

- **Story** A repair requires letting go of equipment.
- **3D** Maintenance duct · Rotate a toolkit through bent openings before moving after it.
- **Board** Rotate an L-shaped sticker template across three seats before placement.
- **Transition** A sticker peels into an access panel · **Visual** Rim lighting on corners · **Audio** Tool case scuffs
- **Assets** Toolkit, duct modules · **Boundaries** dark, space, rooms, motion, depth
- **Access** Orthographic shape puzzle
- **Complete** Deliver the toolkit through two bends
- **Test** Test both left and right handed turns.

### F075 · Weight Limit

**Bridge fear** · Experiential theme · Your own movement changes the structure supporting you.  
**Primary** Architecture and confinement · **Secondary** trust, load · **Chapter** 6 · **Status** Proposed  
**Estimate** Medium complexity · 5 min · **Systems** scale and gravity, interaction

- **Story** A route drawn by June ends at the bridge.
- **3D** Pedestrian footbridge · Distribute bags across spans while monitoring cable deflection.
- **Board** Split high values between two spans and score their smaller subtotal as a bonus.
- **Transition** Two dice rails become suspension cables · **Visual** Sagging deck · **Audio** Cable resonance
- **Assets** Bags, bridge joints · **Boundaries** space, rooms, nature, motion, loss, depth
- **Access** Rigid deck, load indicators
- **Complete** Move all bags within the load limit
- **Test** Test maximum legal load and one unit over.

### F076 · Last Train

**Underground transit unease** · Experiential theme · A moving network leaves you unable to choose a stop.  
**Primary** Architecture and confinement · **Secondary** entrapment, agency · **Chapter** 5 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** spatial layout, time and sequencing

- **Story** Pip stitched travel posters into a journey.
- **3D** Subway carriage · Decode station changes from platform tiles and request a stop one station ahead.
- **Board** Choose a destination before a moving seat cycles to its next slot.
- **Transition** Combo list becomes route map · **Visual** Alternating tile bands · **Audio** Wheel clatter and doors
- **Assets** Carriage, tiled stations · **Boundaries** dark, time, sound, rooms, surprise, motion, flicker
- **Access** Static route diagram
- **Complete** Disembark at the station absent from the signs
- **Test** Check every starting station.

### F077 · The Bend

**Place-linked dread** · Experiential theme · An ordinary location inherits a painful association.  
**Primary** Architecture and confinement · **Secondary** grief, approach · **Chapter** 6 · **Status** Proposed  
**Estimate** Medium complexity · 5 min · **Systems** observation, spatial layout

- **Story** The driver is responsible. Dad’s viewpoint cannot alter the event.
- **3D** Snowy corner near Route 9 · Choose a distant viewpoint for each clue. Approaching the road is optional.
- **Board** Choose near or far evidence windows on the same combo with equal rewards.
- **Transition** Snow enters the felt · **Visual** Headlight traces beyond a fence · **Audio** Distant traffic, no collision audio
- **Assets** Fence, mitten, road sign · **Boundaries** rooms, identity, loss
- **Access** Text reconstruction away from road
- **Complete** Log the three facts from any safe viewpoint
- **Test** Ensure the distant route grants full progress.

### F078 · Floor Plan B

**Impossible architecture** · Experiential theme · Adjoining rooms disagree about shared boundaries.  
**Primary** Architecture and confinement · **Secondary** topology, trust · **Chapter** 5 · **Status** Proposed  
**Estimate** High complexity · 6 min · **Systems** spatial layout, interaction

- **Story** The extra room exists only in Pip’s reconstruction.
- **3D** Duplex with one extra room · Trace a shared pipe across incompatible floor plans to expose the impossible doorway.
- **Board** Join two nonadjacent seats by matching their edge symbols for one straight.
- **Transition** Score grid becomes a blueprint · **Visual** Continuous copper pipe · **Audio** Water crosses a solid wall
- **Assets** Room modules, pipe mesh · **Boundaries** dark, space, water, rooms, motion
- **Access** Two flat maps and path tracing
- **Complete** Open the doorway with no exterior wall
- **Test** Check traversal from either side.

### F079 · Wrong Address

**Domestic unfamiliarity** · Experiential theme · A home recognizes someone else’s habits.  
**Primary** Architecture and confinement · **Secondary** belonging, routine · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** interaction, observation

- **Story** Pip filled missing rooms with memories from the wrong date.
- **3D** Copy of Dad’s kitchen · Follow wear on handles to learn a different resident’s daily routine.
- **Board** Reassign the order of three power prompts to match a chosen routine.
- **Transition** Photo corners align then slip · **Visual** Furniture mirrored selectively · **Audio** Radio set to an unfamiliar station
- **Assets** Handle decals, cupboards · **Boundaries** imitation, rooms, identity
- **Access** Written habit list
- **Complete** Prepare the correct place setting
- **Test** Reject relying on object color alone.

### F080 · No North

**Spatial disorientation** · Experiential theme · Turning changes your internal bearings.  
**Primary** Architecture and confinement · **Secondary** orientation, self-trust · **Chapter** 1 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** spatial layout, scale and gravity

- **Story** The journal puts the same window on different walls.
- **3D** Rotating archive stacks · Use a suspended plumb line and fixed skylight to maintain a world-relative map.
- **Board** Keep one seat fixed while rotating the other four around it.
- **Transition** Compass appears on a die · **Visual** Moving stacks, stable sky · **Audio** Stationary roof fan
- **Assets** Turntable, skylight · **Boundaries** space, rooms, motion
- **Access** Rotate map instead of camera
- **Complete** Return the cart to its original compass bearing
- **Test** Test four quarter turns restore the map.

<a id="group-9"></a>

## Nature and physical phenomena

### F081 · Firebreak

**Fire fear** · Experiential theme · A spreading front cuts off choices.  
**Primary** Nature and physical phenomena · **Secondary** loss, triage · **Chapter** 4 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** pattern propagation, lighting

- **Story** Dad can replace copies but not June’s first page.
- **3D** Simulated paper warehouse · Move gaps between stacks to preserve a handwritten original as a projected burn spreads.
- **Board** Create an empty break in a chain of copying stickers before a bonus is consumed.
- **Transition** Paper edges glow · **Visual** Slow ash silhouettes · **Audio** Soft paper crackle
- **Assets** Paper stacks, spread grid · **Boundaries** nature, pursuit
- **Access** Ink spread, no flame
- **Complete** Save the original in its sleeve
- **Test** Test a full perimeter and a missing link.

### F082 · Needle Field

**Pointed object unease** · Experiential theme · Small movements threaten contact with sharp edges.  
**Primary** Nature and physical phenomena · **Secondary** precision, anticipation · **Chapter** 4 · **Status** Proposed  
**Estimate** Medium complexity · 3 min · **Systems** scale and gravity, interaction

- **Story** June patched a worn friend with thread.
- **3D** Sewing workshop · Use a magnet underneath a covered tray to align scattered pins into a safe channel.
- **Board** Pull metal-marked faces to one side without crossing a pinned anchor.
- **Transition** Stitch line becomes a seam · **Visual** Thin specular glints · **Audio** Light metallic ticks
- **Assets** Tray, magnet, pins · **Boundaries** nature
- **Access** Rounded pegs and snap movement
- **Complete** Free the fabric through the channel
- **Test** Verify all pins respond at the same radius.

### F083 · Cabin Pressure

**Flight fear** · Experiential theme · You cannot verify what supports you through turbulence.  
**Primary** Nature and physical phenomena · **Secondary** trust, control · **Chapter** 5 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** scale and gravity, spatial sound

- **Story** Pip imagines a trip Dad promised.
- **3D** Imagined cabin from a travel postcard · Compare instruments with a cup’s surface to identify the one false indicator.
- **Board** Cross-check a rolling prediction against two stable clues before choosing a hand.
- **Transition** Postcard fills the display · **Visual** Cloud gaps and wing shadow · **Audio** Engine harmonic slips
- **Assets** Seat row, gauges · **Boundaries** space, water, sound, rooms, nature, motion, depth
- **Access** Still cabin, instrument-only display
- **Complete** Identify the faulty reading
- **Test** Show enough evidence without camera shake.

### F084 · Passenger Seat

**Vehicle fear** · Experiential theme · Being carried by someone you cannot control.  
**Primary** Nature and physical phenomena · **Secondary** helplessness, trust · **Chapter** 6 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** observation, time and sequencing

- **Story** The replay separates Dad’s assumptions from the report.
- **3D** Parked car replaying a journey · Use the passenger visor to mark landmarks where two accounts diverge.
- **Board** Set a voluntary stop on an automated sequence and take over from that seat.
- **Transition** Score bar becomes a dashboard · **Visual** Slow projected snow · **Audio** Wiper rhythm
- **Assets** Parked interior, route plates · **Boundaries** rooms, nature, surprise, motion, loss
- **Access** Still storyboard and skip
- **Complete** Mark two discrepancies and stop playback
- **Test** No interaction changes the recorded accident.

### F085 · Freight

**Rail dread** · Experiential theme · Momentum makes a massive moving object feel unstoppable.  
**Primary** Nature and physical phenomena · **Secondary** inertia, scale · **Chapter** 3 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** scale and gravity, time and sequencing

- **Story** Dad’s systems kept going after he left.
- **3D** Signal cabin above a freight yard · Predict how far a model train will coast with a changing cargo load.
- **Board** Set a brake point for a rolling total that advances once per kept high die.
- **Transition** Die train crosses the bottom rail · **Visual** Long procession of dark wagons · **Audio** Distant wheel impacts
- **Assets** Scale train, dispatch board · **Boundaries** dark, space, sound, nature, surprise, motion
- **Access** Step simulation with stop range
- **Complete** Stop a freight model beside its assigned bay
- **Test** Check zero and full loads.

### F086 · White Plain

**Natural vastness** · Experiential theme · Distance is impossible to estimate in uniform terrain.  
**Primary** Nature and physical phenomena · **Secondary** isolation, scale · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** scale and gravity, observation

- **Story** A small facade came from June’s model.
- **3D** Snowfield behind the house · Compare footprints against a measuring cord to distinguish a toy house from a distant home.
- **Board** Estimate which of two totals is closer to a revealed goal, then verify with one die.
- **Transition** White score panel becomes snow · **Visual** Tiny warm squares on white · **Audio** Snow crunch loses echo
- **Assets** Snow plane, facades · **Boundaries** space, nature, loss
- **Access** Distance grid and contrast mode
- **Complete** Select the reachable house using two measures
- **Test** Keep near and far options distinct at low resolution.

### F087 · Local Forecast

**Weather uncertainty** · Experiential theme · A changing environment makes plans obsolete.  
**Primary** Nature and physical phenomena · **Secondary** adaptation, preparedness · **Chapter** 1 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** water, time and sequencing

- **Story** Dad’s notes predict everything except what June needs.
- **3D** Leaking conservatory · Reposition catch basins when cloud shadows predict a new leak.
- **Board** Choose a future bonus lane, then relocate it once after a forecast change.
- **Transition** Drops strike the shop awning · **Visual** Cloud silhouettes · **Audio** Rain moves across glass
- **Assets** Panes, basins · **Boundaries** water, time, nature
- **Access** Turn-based forecast and icons
- **Complete** Keep a seed packet dry through three changes
- **Test** Every weather sequence must permit a valid move.

### F088 · Stone Choir

**Unfamiliar rock formations** · Experiential theme · Natural shapes seem intentionally arranged.  
**Primary** Nature and physical phenomena · **Secondary** pattern seeking, awe · **Chapter** 3 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** spatial sound, scale and gravity

- **Story** Pip sees a machine in an ordinary cave.
- **3D** Basalt cavern · Tap columns to distinguish hollow mineral tubes from solid columns and trace an air passage.
- **Board** Classify a sequence by resonance parity to locate a hollow wildcard.
- **Transition** Pips rise into columns · **Visual** Mineral sheen · **Audio** Contrasting resonant pitches
- **Assets** Columns, mallet · **Boundaries** dark, space, sound, nature, depth
- **Access** Waveform lengths and numbered resonance
- **Complete** Locate the hollow column chain
- **Test** Test with identical pitch but distinct duration.

### F089 · Snow Blind

**Extreme contrast** · Experiential theme · Adaptation leaves important details briefly unreadable.  
**Primary** Nature and physical phenomena · **Secondary** perception, patience · **Chapter** 6 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** lighting, reflection and replay

- **Story** Dad saw headlights while looking at a bright monitor.
- **3D** Dark vestibule facing snow · Layer tinted panes until interior and exterior clues are simultaneously visible.
- **Board** Balance two contrast sliders to reveal complementary sticker hints with no actual loss of UI readability.
- **Transition** Monitor glare becomes frosted glass · **Visual** Bounded exposure changes · **Audio** Muted weather outside glass
- **Assets** Tint panes, dual scene · **Boundaries** nature, motion, flicker
- **Access** Fixed luminance with symbolic filters
- **Complete** Reveal the door number and street sign together
- **Test** Measure brightness cap and verify static mode.

### F090 · Against the Wind

**Unnatural motion** · Experiential theme · A living thing moves against every environmental cue.  
**Primary** Nature and physical phenomena · **Secondary** prediction, anomaly · **Chapter** 4 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** agent behavior, observation

- **Story** The reconstruction predicts June’s drawing before she finishes.
- **3D** Orchard · Use windsocks to identify the branch that anticipates the breeze, then shelter beneath its opposite.
- **Board** Find the die moving before its neighbors and select its opposite to gain a reroll clue.
- **Transition** Pencil shavings become leaves · **Visual** An early bend in one branch · **Audio** Leaves precede wind once
- **Assets** Branch rigs, windsocks · **Boundaries** organic, sound, nature, surprise, motion
- **Access** Frame stepping with motion arrows
- **Complete** Mark the anticipatory branch twice
- **Test** Vary wind direction and verify a unique outlier.

<a id="group-10"></a>

## Identity and existence

### F091 · A Better Father

**Fear of replacement** · Experiential theme · Someone else performs your role more convincingly.  
**Primary** Identity and existence · **Secondary** jealousy, care · **Chapter** 2 · **Status** Proposed  
**Estimate** High complexity · 6 min · **Systems** agent behavior, spatial sound

- **Story** June laughs while Dad’s chair is empty. The double is a reconstruction.
- **3D** Christmas living room · Choose whether to compete with a recorded double or quietly help set June’s table.
- **Board** A copy offers a higher face. Keep the original to retain a personal sticker or accept a temporary substitute.
- **Transition** A duplicate portrait becomes a second place setting · **Visual** Two nearly identical sleeves · **Audio** Another Dad answers from the next room
- **Assets** Tree, place settings, silhouette · **Boundaries** imitation, identity, loss
- **Access** No duplicate face, captioned choices
- **Complete** Finish dinner by either route
- **Test** Check equal chapter credit and restore original friend.

### F092 · Red Ink

**Failure fear** · Experiential theme · A visible record of mistakes makes retrying difficult.  
**Primary** Identity and existence · **Secondary** judgment, shame · **Chapter** 1 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** interaction, time and sequencing

- **Story** The Maker called June’s tears a success.
- **3D** Prototype review room · Annotate a failed build and demonstrate which mistake taught a useful rule.
- **Board** Choose one failed combo from history and convert its missing face into a hint.
- **Transition** Missed target prints onto paper · **Visual** Red stamps fade into notes · **Audio** Stamp and pencil
- **Assets** Review desk, test sheets · **Boundaries** identity, loss
- **Access** Neutral stamps, no evaluation text
- **Complete** Submit a reproducible correction
- **Test** A perfect first attempt must still have a sample failure.

### F093 · The Clean Copy

**Imperfection fear** · Experiential theme · A nearly finished task invites endless revision.  
**Primary** Identity and existence · **Secondary** perfectionism, restraint · **Chapter** 7 · **Status** Proposed  
**Estimate** Small complexity · 4 min · **Systems** pattern propagation, interaction

- **Story** Dad spent evenings fixing invisible details.
- **3D** Proofreading room · Choose when to publish a page as small cosmetic flaws trade places.
- **Board** Accept one imperfect pattern to conserve an edit token or spend it to polish the set.
- **Transition** Sticker corner refuses to stick · **Visual** Type registration drifts · **Audio** Eraser against paper
- **Assets** Press proofs, pencil · **Boundaries** identity, loss
- **Access** Show allowed tolerance and confirm exit
- **Complete** Release a readable draft
- **Test** Check no endless correction is required.

### F094 · Before the Bell

**Fear of fear** · Experiential theme · Anticipation becomes the obstacle even when an event is harmless.  
**Primary** Identity and existence · **Secondary** expectation, relief · **Chapter** 8 · **Status** Proposed  
**Estimate** Small complexity · 3 min · **Systems** spatial sound, time and sequencing

- **Story** Pip cannot tell expectation from the event.
- **3D** Empty rehearsal theatre · Choose the cues for a stage effect, then perform the sequence with the effect disabled.
- **Board** Choose which warning markers to suppress and predict their order for a side objective.
- **Transition** Warning icon becomes a cue light · **Visual** Empty stage remains still · **Audio** Quiet count-in without a blast
- **Assets** Cue desk, curtain · **Boundaries** time, sound, identity, surprise
- **Access** No surprise, full advance script
- **Complete** Call the last cue and open the curtain
- **Test** Confirm no sudden audio or visual hit follows.

### F095 · Next in the Mirror

**Reflection unease** · Experiential theme · A reflection acts before its owner.  
**Primary** Identity and existence · **Secondary** prediction, agency · **Chapter** 2 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** reflection and replay, observation

- **Story** The model learned Dad’s shortcuts.
- **3D** Mirrored dressing room · Read the reflected next action and contradict it to reveal a hidden drawer.
- **Board** Preview a mirrored hold. Choose the opposite two seats to unlock the drawer bonus.
- **Transition** Die face tilts into a mirror · **Visual** Reflected hand moves first · **Audio** A handle clicks too early
- **Assets** Mirror camera, drawer · **Boundaries** dark, imitation, identity, motion
- **Access** Split panels, no face
- **Complete** Create two contradictions and retrieve the receipt
- **Test** Mirror must hide the drawer until the second divergence.

### F096 · The Other Signature

**Doppelgänger unease** · Experiential theme · Two selves claim the same history.  
**Primary** Identity and existence · **Secondary** authorship, doubt · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** reflection and replay, time and sequencing

- **Story** Pip has copied Dad’s handwriting.
- **3D** Developer’s signing desk · Cross-check ink pressure against dates to separate two otherwise identical logs.
- **Board** Two matching dice retain separate roll histories. Trace which one earned a stamp.
- **Transition** Save signature repeats · **Visual** Overlaid pen trails · **Audio** Two pencils out of sync
- **Assets** Logbooks, lightbox · **Boundaries** imitation, identity, loss
- **Access** Text timestamps and audio labels
- **Complete** Identify both copies without declaring either person authentic
- **Test** Preserve unique die IDs after a swap.

### F097 · Left Behind

**Abandonment fear** · Experiential theme · A promised reunion depends on someone returning.  
**Primary** Identity and existence · **Secondary** separation, trust · **Chapter** 2 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** agent behavior, interaction

- **Story** June needed a predictable goodbye.
- **3D** After-school pickup line · Choose whether to keep a seat or leave a clear meeting note as the line empties.
- **Board** Reserve an unused friend’s seat for a return bonus or pass the seat to another friend now.
- **Transition** Seat outline becomes a bench · **Visual** Coats disappear one by one · **Audio** Names called over a speaker
- **Assets** Benches, name cards · **Boundaries** identity, loss
- **Access** Skip emptying crowd, printed queue
- **Complete** Leave a verifiable meeting plan
- **Test** Both waiting and leaving grant the same story credit.

### F098 · No Witness

**Existential uncertainty** · Experiential theme · Identity seems to depend on being observed.  
**Primary** Identity and existence · **Secondary** continuity, evidence · **Chapter** 8 · **Status** Proposed  
**Estimate** High complexity · 5 min · **Systems** observation, reflection and replay

- **Story** Pip wonders what happens when the game closes.
- **3D** Game capture studio · Leave a physical trace where no camera points and compare it to the rendered replay.
- **Board** Mark a die outside the scoring set and verify it retains a token after an unseen shuffle.
- **Transition** Screen recorder icon becomes a painted prop · **Visual** Overlapping fictional camera cones · **Audio** Record button without tape noise
- **Assets** Dummy cameras, chalk · **Boundaries** identity
- **Access** Flat coverage map, no implied real recording
- **Complete** Find a mark absent from every replay
- **Test** Use only generated scene content, no desktop capture.

### F099 · Borrowed Hands

**Loss of agency** · Experiential theme · A familiar action completes itself differently.  
**Primary** Identity and existence · **Secondary** habit, control · **Chapter** 7 · **Status** Proposed  
**Estimate** Medium complexity · 4 min · **Systems** agent behavior, time and sequencing

- **Story** Dad’s revenge instruction survives later edits.
- **3D** Keyboard testing lab · Inspect a scripted action queue and remove a single instruction before replaying it.
- **Board** Reorder two proposed automatic moves before confirming a hand. Manual play always remains available.
- **Transition** Action buttons become keycaps · **Visual** Visible queued gestures · **Audio** Keys sound before fingers land
- **Assets** Keybed, queue display · **Boundaries** imitation, identity, motion
- **Access** Manual stepping and hard cancel
- **Complete** Stop the repeated fictional command
- **Test** Escape must cancel during every queued step.

### F100 · The Sample

**Objectification** · Experiential theme · Being reduced to a statistic erases personal meaning.  
**Primary** Identity and existence · **Secondary** attention, commodification · **Chapter** 8 · **Status** Proposed  
**Estimate** High complexity · 6 min · **Systems** interaction, observation

- **Story** The player who arrived after D.H. discovers the same loop still running. Pip’s intent stays unresolved.
- **3D** Research mock-up constructed from Dad’s dashboards · Reunite anonymized play traces with handwritten captions. Choose which measurements to discard.
- **Board** Pick one score statistic to hide from fictional Pip and pursue a revealed friend objective in its place.
- **Transition** Score receipt unfolds into a wall of records · **Visual** Numbers give way to pencil marks · **Audio** Adding machine fades into a child’s tune
- **Assets** Synthetic records, receipt printer · **Boundaries** identity, loss
- **Access** Fictional labels, no profiling, text summary
- **Complete** Return one personal detail to each of five records
- **Test** Check fabricated records only and preserve all existing endings.
