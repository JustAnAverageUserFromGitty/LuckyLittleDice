# Friendship preview · 20 December 2026

**Tested prototype · Complete dialogue submission for creative review.** Personalities, relationships and the first line of each Pip response below have provisional approval. Persistence is approved. The remaining writing and gestures await review. Open F9 during a run and select Friendship preview under Core tests after each launch. No campaign switch required. [Staged Godot capture](Friendship.png).

Bo tells stories at his own pace and dips into a bow. Tilly makes a performance of everything, down to her double hop. Mags counts out a beat and quietly bends the rules for Tilly. Biscuit answers with gifts and an excited shake. Nib peeks up late and eventually takes the lead.

## Proposed exchanges

Read left to right in speaker order. A reply has to appear before the friends remember their exchange. Scoring can substitute the first exchange.

| Speakers | First exchange | Later |
|---|---|---|
| Bo / Nib | Want to hear the end? → Could we start over? | Once upon a... → Wait. Let me tell it. |
| Tilly / Mags | Give that a ten! → Out of six? ...Ten. | Did you keep my ten? → In ink. |
| Biscuit / Nib | *nudges a pencil over* → You can sit here. | *puts a paw on the page* → There. Now we both signed. |
| Mags / Bo | That story had four endings. → Five. I left one at home. | You brought the fifth ending! → I knew you'd count. |
| Tilly / Biscuit | Hold still for the picture! → *licks the lens* | Look! You came out blurry. → *wags even faster* |
| Mags / Nib | I left a blank in my notes. → Is it my size? | I saved you that space. → I wrote us in. |
| Bo / Tilly | Once upon a time... → Wait! I do the trumpet. | Ready for your solo? → Prrrra! ...Go on. |
| Biscuit / Mags | *drops a stick* → One. Good. Go get two. | *drops two sticks* → You remembered! |
| Tilly / Nib | Want a crown too? → A little one. For my pocket. | Still got that crown? → I'm wearing it. |
| Bo / Biscuit | You know this bit, don't you? → *thumps twice* | How does it end? → *thumps twice* |

- pair · Biscuit / Nib · *sets two pencils side by side* → One each?
- two · Biscuit / Mags · *brings two pairs of sticks* → Four! Just two next time.
- small · Mags / Bo · Four in a row. End of story. → You're missing the fifth.
- large · Bo / Tilly · All five, in order. Maestro? → Ta-da-da-DA!
- full · Mags / Nib · Full house. I kept a blank. → For me?
- five · Tilly / Mags · Five of us! Give that a ten! → You can have eleven.

## Proposed Pip responses

- Welcome · “Go on. I'm listening!” or “I love when you two do that.”
- After admission at stage 5+ · “Did I miss a bit?” or “Can I sit between you?”
- After false credits at stage 6+ · “I thought that was our joke.” or “Save a little for me, okay?”
- After the development log at stage 7+ · “Tell me first next time.” or “I'll pick who goes next.”

Later responses require all earlier discoveries and yield on calm runs. Pip usually leaves every other exchange alone. After a pair exhausts its lines, *looks over* → *looks back* can prompt an unheard later response. No new campaign credit. Completed exchanges and displayed Pip responses stay with the file across retries, toggles and restarts. An interrupted opener earns no callback.

## Silent callbacks

When two friends who have spoken score together, one offers a gesture and the other answers. Bo bows, Tilly flourishes, Mags counts twice, Biscuit wags and Nib peeks up. Once a goodbye has finished, a scoring survivor can lean toward the missing seat and wait through the answering beat. A missing die can prompt the same response. No new line, controls or timer for the player. The first opportunity favors someone with a shared memory. If nobody knew the friend yet, someone can still look over. Gestures are spaced by three hands, with at least nine hands between looks toward the same empty seat per session. Reduced effects suppress these gestures.

## Claude handoff

Review portrait movement with the existing animation layer and propose custom poses. Listen to m.friendship.motion(seat, gesture) for score, celebrate, kept, miss, speak and reply. Idle poses run in friendship.animate. Replace the matching fallback when adding art to avoid double motion. No sprite edits here.

The preview emits departure(seat, reason, memories) at the existing friends.die commitment. Each partner seat maps to a pair index and completed exchange count. Reason can be empty. Use this context for a callback once the director approves. The signal never picks a disappearance, changes its timing or launches a second scene. The individual goodbye assignments remain open.

Claude can use ritual(leader, partner, missing) for matching animation. The lead starts 0.85 seconds after scoring, with the answer at 1.50 seconds. For missing=true animate only the survivor. Keep the absent seat still. Check Nib waiting for Biscuit, Tilly waiting for Mags and the reverse. Existing seat.absence and goodbye films remain untouched. Human review should check recall, rapid rolls and whether Pip sounds hurt before he sounds controlling.
