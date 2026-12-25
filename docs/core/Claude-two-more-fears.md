# Two more fears: heights (F013) and figures that look alive (F031)

23 December 2026, Claude. Both **Tested prototype**, in the story and under F9. Nothing here is approved yet. All spoken lines are **Proposed**.

## F013 · The Last Rung (Acrophobia)

> **Replaced on 25 December 2026** by the glass bridge, *The First Crossing*, at the user's wish. [What it does now](Claude-which-fear.md#heights-since-25-december). The rest of this part is history.

A night job on the sign over Route 9. He climbs, hooks on, changes three lamps, and somebody else is standing on the wire.

**What frightens here, since 24 December 2026.** The user: "fears of heights has nothing to do with the long fingers, make them make sense". The long hand is gone from this room. Nothing up here takes hold of him: what he trusts lets go. One sentence carries it, and he says it himself, early: "It only holds one!"

| Where | Before | Now |
|---|---|---|
| Behind the sign | four long fingers feel round the edge | the step he came over loses a nut (one hears how long it falls), then its bolts. It hangs by one corner in a truck's headlights, he is thrown over the hole on one hand, it drops, and lands behind the truck. The other one crouches half a metre away. Then he has to step back over the hole |
| The third lamp | a hand pulls him over the rail | a second hook clicks shut on his wire, the rail under his hand gives a finger's breadth, silence, and the rail tears out with his weight on it |
| On the rope, too late | a hand covers his eyes | whoever held the rope lets go. He falls towards the road and a truck, and it is dark before he is there. Nothing is ever hit |
| The very end | pulled backwards by nobody | the click at his own belt, and somebody hangs from him: a helmet, two strips of a vest, both hands on his line |

While he changes a lamp his other hand holds the rail. The gentle version has none of the four and stays as it was; reduced effects shorten the fall and take the sway out.

| Rule from the research | What it became |
|---|---|
| Fear of heights is worst where nothing near the eyes stands still | open rungs, a deck of wire mesh, the lights of cars below through it |
| People freeze, stiffen and stop looking | the walk gets shorter on the deck, he looks at his hands while he works |
| One hook means one moment without a hook at every post | the moment of unhooking is the game |

Files: `rooms/f013.gd`, `f013_gantry.gd`, `f013_crew.gd`, `f013_rope.gdshader`, `f013_wire.gdshader`. Sounds: `tools/gantry_sounds.py`, `tools/heights_sounds.py`. Test: `f013_play` (`play1` to the hiding place and out, `play2` from the last wire on, `late` he never reaches for the ring, `gentle`).

## F031 · First Shift (Automatonophobia)

A clothes shop, at night. The new clerk is a dummy with a spring and motors. Somebody has to show it how a parcel is packed.

1. **It copies.** First after him, then with him, then before him. It also copies what he never meant to show: the look over his shoulder when the bell rings, two taps on a loose lamp. The third time it looks round to the door **before** the bell rings, and pushes over an empty parcel.
2. **Nine o'clock.** The lights go by themselves, and the clerk runs down. That is true and harmless. The switch is by the door.
3. **Three times the switch.** A flicker. Then light, and nobody at the bench. Then light, and it stands behind him, holding a switch that is not there.
4. **Among them.** One place in the window is free. It goes along the row and puts everybody right: a head, an arm. Then his collar, his wrist, his fingers one by one, his chin. It leans in and looks whether anything moves.
5. **Back to work.** It packs nothing, in the dark. When he is nearly out, it stops.
6. **The run**, 11 seconds: the same corridor, the same clothes rail in the way as at the start, the shutter he came in by. Then its shoes stand under the light, and it falls over like a board, face down, and lifts its head.
7. **Morning.** He stands in the window. His hand is still in the pose, and it is not skin any more. Somebody in his jumper comes out of the shop, straightens his collar twice, taps twice on the glass, and goes home.

Caught: straight to 7. Gentle version (flashing lights off): the light comes on, its head has turned right round to him, and he goes home by the back.

| Rule from the research | What it became |
|---|---|
| A figure is eeriest when nobody can say whether it is a thing or a person | it has the people's body and a shell over it, no breath, no weight, one speed, a stop, a tremble |
| Mannequins are carried in parts and set right by hand | that is what it does to him |
| A chore first, two wrong things nobody mentions (docs/scare-notes-fears-to-fathom.md) | three parcels, the glance and the taps |

Files: `rooms/f031.gd` (what happens, by `phase`; `_ways` is the one path both of them follow, his soft and its at one speed), `f031_shop.gd` (place), `f031_clerk.gd` (the clerk, the dummies, the coats, `falls`), `f031_plastic.gdshader`. Sounds: `tools/shop_sounds.py`, all from CC0 recordings. The clerk's scream is a roll of packing tape, slowed down.

Test: `f031_play` (`play1` parcels, `play2` dark and round, `play3` run and end, `caught`, `gentle`, `speed`, `look`).

## Numbers (one PC, Radeon RX 9060 XT)

| | F013 | F031 |
|---|---|---|
| middle picture | 6.1 ms | 6.1 ms |
| slowest 1 in 100 | 6.5 ms | 6.4 ms |
| longest | 25.6 ms | 44 ms, behind closed eyes |
| made ahead at the table | 6.5 s | 10.3 s |

## For Astra

- `worker.gd`: a job may carry `arm`, how far he may reach for a thing before he lets go of it (.74 m without it).
- `route9_yard.gd`: the snow field is worked out on another core (`_field_of`). January 9 uses it too.
- `memories.gd`: F013 after F014, F031 after MARCO. `story_route.gd` expects 17 fears.
- **Not built:** the dice change of either fear. The director's proposals are in PHOBIA_DATABASE.md.
