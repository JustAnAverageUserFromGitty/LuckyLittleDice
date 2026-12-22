# Spectrophobia: built versus original design

**Documentation only · Claude, 2026-12-19.** M038 is frozen as a functional alpha and stays in preview. Nothing below has been started. It waits for human playtesting and Max's feedback.

**Source note.** The original Spectrophobia specification is not in this repository. The catalogue holds one line for F095: "Preview a mirrored hold. Choose the opposite two seats to unlock the drawer bonus." The three missing mechanics come from the director's message of 2026-12-19. Please send the full specification so this table can be checked against it.

## Is it a puzzle room?

Largely, yes. The concern is fair.

- Four of the seven stages are solved by reading the glass: key, drawing, chair, drawer. That makes the mirror **useful**. A useful object is hard to fear.
- The reflection never costs the player anything. He withholds and he leaves, but looking at him is always safe.
- Nothing makes the player avoid the mirror. Spectrophobia is a fear of looking, and this room rewards looking.

What already works as mirror horror: the late movement, the man who stays bent over the chair after you walk away, his turned back, and the last scene at the glass.

## Comparison

| Original element | Now | Gap |
|---|---|---|
| Convincing ordinary reflection | Built. 0.0 px error at four spots | None |
| Reflection that moves on its own | Built: delay, pointing, staying, turning, getting down, leaving | Few moments where he acts while you are doing something else |
| **Missing reflection** | Partly. He is gone only at the very end, as an exit | You never find yourself absent while you still need the mirror |
| **Faceless reflection** | Not built | Nothing about the face itself is ever wrong |
| **Presence visible only in reflective surfaces** | Not built. The second chair is an object, not a presence | No one else is ever in the glass. There is also only one reflective surface in the room |
| Mirrored hold in the dice game | Not built. No dice rule exists for F095 | The fear does not follow the player back to the table |
| Avoiding or covering the mirror | Not built | No reason to look away |

## What the missing mechanics would cost

Times are my own working time including test runs, and are rough. Max's review and playtesting come on top.

| Mechanic | How it would work | Reuses | New work | Time | Risk |
|---|---|---|---|---|---|
| **Missing reflection** | After the drawing, you look up and the room is there without you. The crate floats across the glass when you carry it | `only_here`, `only_there`, `change()` out of sight | One flag, one carried-object rule, a return moment, tests | 15 min | Low. No extra frame cost |
| **Faceless reflection** | His face is smooth only when you are far away or not looking straight at him. Near the glass it is normal again | `maker.gd`, gaze check | A second head shape in Blender, a blend between them, close pictures | 30 to 45 min | Medium. A half-finished blend looks like a bug. The current face is already the weakest part |
| **Presence only in reflections** | Someone stands in the glass where the room is empty. Also visible in the dark monitor, the window and the kettle, never directly | `only_there`, one-sided lamps | A figure, two or three small cheap reflective surfaces, placement rules, sound | 1 to 1.5 h | High. Each true reflection costs about 1.7 ms here, so small surfaces need a cheaper trick. Who it is would be a story decision |
| **Reason not to look** | The presence moves only while you watch the glass. The puzzles still need the glass | The presence above | Movement rule, gentle version, balance | 30 min after the presence | Medium. Depends on playtests |
| **Mirrored hold (dice)** | For one round, holding a die holds the one opposite | `fears/modifier.gd` | One dice rule with previews, tests | 20 to 30 min | Low to build. Changes difficulty, so it needs approval |

## Recommendation

If playtesters call it a puzzle room, add two things only: **the missing reflection**, then **the presence with a reason not to look**. Together they turn the mirror from a tool into a risk. The faceless reflection comes last. It is the most familiar image of the three and depends on the part of the art that is weakest.

To make room, cut one puzzle step. The crate is the best candidate, because placing it is the longest stretch without any threat.

## Questions for the playtest

1. When did you first stop trusting the mirror? What told you?
2. Did you ever avoid looking at it?
3. Was there a moment you were solving when you should have been afraid?
4. Who did you think the man was?
5. Did he do anything you only noticed afterwards?
6. Would you play it again? What would you look for?

## Outstanding weaknesses and open decisions

Weaknesses: his face and hair, small details lost on Worn tape, drawers that stay open, the key always in the same place, no human play or listening.

Decisions for Max: the text of June's drawing, the second chair, the reflection leaving with Bo, the clock at 11:58, and all new lines. They are listed in [Spectrophobia](Spectrophobia.md).
