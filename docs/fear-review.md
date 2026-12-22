# Lucky Little Dice · World integration review

**Decision requested** Approve one reversible test in a disposable slot. Keep Round 10 and the eight chapters intact. The [catalogue](phobia-design-bible.md) is a set of possible reconstructions. Its numbers never imply unlock order.

## What exists

| Location under game | Working boundary observed in source | Reuse or constraint |
|---|---|---|
| project.godot, main.tscn, scripts/main.gd | Godot 4.8, Compatibility, 640 × 360 canvas, window fitting. new_run → start_round → do_roll → _roll_done → do_score → next_round or _end_run | Keep the board in charge of input. Do not ask questions while animating a roll, scoring, wiping or showing an event. |
| scripts/rules.gd, seat.gd, notebook.gd, album.gd | Combination scoring, seat rewards, planned objectives and collection | Both preview and commit call R.evaluate. Changing just one would make a displayed score unreliable. Apply face changes before both. Keep doubling and seat claims in their existing order. |
| scripts/meta.gd, arc.gd, lore.gd, horror.gd | Run dialogue, attachment, progression, scripted beats and returning-player context | Give story dialogue priority. Existing question scheduling and the new optional chats need a single busy flag. Never use story answers as evidence of a preference. |
| scripts/pip_morph.gd, round_wipe.gd | Character phases and cleanup presentation | Wait for an idle board. Preserve current cleanup schedule. |
| scripts/meta.gd desk_transition, scripts/hall.gd | Exact Round 10 gate, water_break_seen, F9 preview. A CanvasLayer suspends board play while a SubViewport renders the room. A captured frame goes on a QuadMesh. | The desk image is frozen. Reuse the lamp, XZ movement, collision checks, two gates, listener response to footsteps, spatial sound and reverb. Rectangle checks will need replacing for stairs and vertical traversal. |
| main.gd _save and file start | Slot JSON includes horror state and a last-board summary. Starting a file can create a new run. meta.G crosses slots. | A summary cannot restore a pending hand. Keep rewards out of global state. Version fields and test old saves on copies. |

The existing hall returns a boolean. It can set story flags but cannot represent preview, interruption, accessible bypass and a completed reward separately. No existing hand consumes a hall result. The lab exercises the proposed board half independently.

**Privacy boundary.** Existing meta/apps code includes OS account and process context and outside-game actions. Review those features and their defaults separately before release. The lab imports art and rules and has no link to those sources. Use fictional records exclusively for reconstructions. Apply existing reduced-flash choices as a minimum across scenes.

## First playable link proposed

Dad steadies the flashlight. Back on the table, the little lantern beside a die stays lit when the other faces change. Pip says “You can put one thing back. Just one.” The same action now means something different to the father.

1. At the existing gate, snapshot the board and suspend its input. Give the visit a slot, run, encounter ID and unique token. A preview token has no write privileges.
2. A small director resolves a chapter against approved playable variants, content limits and prior visits. An unavailable or excluded mandatory beat gets an equivalent quiet text route with the same reward. Offer that route explicitly. Escape alone means cancel and restore input.
3. Return a versioned result with token, outcome, optional story flag and allowed effect ID. Only completion or an elected summary can queue Steady. Validate against the active token. Persist the receipt, visit and pending charge together in the slot with a checked temporary write and backup. Ignore duplicates.
4. At the next playable hand let the player arm the first free die before a reroll. Offer one restore until the next roll or score. Cancel arming if held. Consume once. A saved pending reward survives a restart until assigned. Once assigned, expire it on hand end or run abandonment. No cash, power or target changes.
5. Restore audio, cursor and focus on every exit. Test quit before return, duplicate signal, load, slot switch, F9, cancel, summary, all held, last roll, loss, preview versus score and no preference file. Reject integration if a charge duplicates or a skip costs progress.

Keep the snapshot for this experiment. For a later live monitor, render only the board subtree into a SubViewport, display its texture on both surfaces, and map ray hits to board coordinates only while seated. Avoid sampling the viewport that draws the monitor. Check aspect, focus, scaling and frame time on target machines before changing scene ownership. See [viewport guidance](https://docs.godotengine.org/en/stable/tutorials/rendering/viewports.html).

## Five prototypes in engineering order

| ID | Player experiment | What would justify keeping it |
|---|---|---|
| F001 One More Build | Brace the lamp, then undo one die change | Players recognize the connection and voluntarily risk a reroll. |
| F031 First Shift | Change a gesture to expose imitation, then break a copied hold pattern | Players can outsmart it without a tutorial. |
| F015 Vacant Possession | Triangulate an outlet in an empty hall, leave a deliberate gap on the board | Empty space becomes useful without a pursuer. |
| F051 Almost There | Carry a chalk mark through repeated stairs, then return it from a nested hand | Players solve infinity without counting floors or grinding. |
| F021 Dead Intake | Watch floating markers reveal a coasting rotor, then block a current with a held die | Players predict delayed motion without relying on audio alone. |

Use one registry and director, a shared room host for movement, interaction, audio and exits, and small scene-specific mechanics. Load one room at a time. Add scale, repetition, imitation and water modules only when the corresponding test needs them. Each entry needs a scene, supported modes, a quiet equivalent, modifier and independent fixture before inclusion in the playable manifest. Measure frame times, memory after repeated transitions and input latency against the unmodified board.

## Story and pacing decisions

June’s 4,812 runs belong to her. The current player downloaded the game after D.H. The father built friends for June, optimized attachment, then turned retention into revenge after the January 9, 2020 Route 9 accident. Biscuit, the headphones and June’s drawings connect the rooms. Pip can repeat June’s recordings and the Maker’s instructions without disclosing whether he understands either. A reconstruction is no proof of a new historical event.

The reported 18 runs peaking at Round 11 make ten new rounds per chapter a poor default. Keep the first reveal at Round 10 for comparison. Test an optional cumulative route after that, with branch encounters and an archive for replay. Record voluntary time to first return, repeated losses and whether players notice the board change. Do not require 100 clears. Chapter eight, route thresholds, repeat rewards and the archive remain open decisions.
