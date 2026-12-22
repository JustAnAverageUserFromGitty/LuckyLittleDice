# The Collapse of Friendship · creative submission · 20 December 2026

**Prototype, experimental.** In a debug run, F9 → Core tests → Collapse preview also enables Friendship preview. Both start off. For a clean comparison disable both. Use a disposable slot. Completed beats stay with that slot. The regular campaign, first memory requirements, dice, rewards and friend abilities are unchanged.

## Proposed progression and complete new script

The row order below is Pip's emotional progression. The order of individual losses remains the existing game's decision. Each row needs the previous one. The existing friendship conversation spacing applies. Story scenes, tutorials, calm runs and new dialogue take priority. A skipped or interrupted line before the last row appears earns no credit. No reward, penalty, real-time wait or reopening requirement.

| Beat | Opportunity | Exact proposed wording |
|---|---|---|
| Innocence | First eligible scored hand after the tutorial and initial friendship spacing | We're all in this together! |
| Insecurity | One completed friend exchange | Did I miss a bit? |
| Jealousy | Two completed exchanges | I thought that was our joke. |
| Denial | First confirmed empty seat | Just a little display bug. / I can still see the seat. |
| Possessiveness | After three imitations, two losses and the existing admission | The only friend you need is me. / Only me. |
| Isolation | All five seats empty | I left time for the cheer. / It's very long. |
| Recognition | Maker log and tapes 021 and m01 unlocked | He wrote down forty percent. / She said nobody saw. / I counted your turns, too. |
| Acceptance | Maker's m03 unlocked after recognition | You can stop here. / We'll still be friends. |

A previously bereaved file may pass the friendship-count checks through an existing loss. Tape checks mean unlocked, not proof anyone listened. June remembers round nine going unnoticed. Her father recorded a forty percent increase in session length. Pip finds his own counter. The possessive line gets no reward, player agreement or affectionate response. The silence after it is the consequence. Acceptance leaves Pip on the board.

Between denial and possessiveness Pip copies an absent friend, tries again late with “That's how it went, right?”, then tries to lead both halves of “Everyone together! / Hip, hip... / ...”. A small Pip in the speech area echoes a delayed gesture. Candidate lines in seat order are “Once upon a time...”, “Give that a ten!”, “In order, everyone!”, “Woof?!” and “...h-hi.” These are text and movement cues. No new voice recordings. The other [friend exchanges](Friendship.md) remain available. The collapse preview supplies its own Pip responses to avoid late possessiveness after acceptance.

## Proposed loss map for Claude

| Existing loss | Candidate visual and cue ID | Relationship callback after play resumes |
|---|---|---|
| Bo | Fictional window stops mid-story · bye_window | Biscuit thumps twice and waits. |
| Tilly | Reflection continues posing alone · bye_mirror | Mags says “I kept your ten. In ink.” Nib checks the little crown. Bo says “That's your cue.” |
| Mags | Corruption rearranges the row · bye_error | Tilly starts “Give that a...” Biscuit waits beside two sticks. |
| Biscuit | Door opens to a familiar sound · bye_door | Nib slides a pencil over. Tilly starts “Hold still for the...” |
| Nib | Proposed strings go slack over the empty chair · strings | Bo starts “Once upon a...” Mags says “I left a blank.” |

The callbacks require a remembered exchange and a survivor still allowed to speak. For other pairings the survivor falls back to “Where was I?”, “Ready? One, two...”, “One space too many.”, *listens* or *looks over*, respectively, in Bo, Tilly, Mags, Biscuit, Nib order. A scoring gesture leads into a single unfinished reply per directed pair, then that pair's empty-seat beat retires. Reduced effects suppress movement, including the linked missing-seat gesture. No fake input, desktop access or outside files.

**Animation handoff.** friends.die owns commitment and still runs each original scene. collapse.goodbye_started(seat, concept, reason, partners) passes partner seats and completed exchange counts. goodbye_finished(seat, mask) runs before the original save. imitation(seat, attempt) accompanies the small Pip. The [four existing film previews](Goodbyes.md) still restore the board. Do not play a second film from the start signal. Once approved, replace the corresponding visual branch at the existing await point and preserve cleanup. Strings is a proposal without a film. No new permanent mapping.

## Sound and space

Empty portrait spaces retain their dice and controls. The group snapshot leaves gaps. Missing scoring voices fall silent and win cues lose 1.6 dB per loss. The generated jazz, shop and intense arrangements shed high percussion, then accents, keyboard or pad, kick and finally low or arpeggiated accompaniment. Each mix uses the same timing and fades in after background synthesis. The title, slowed theme and licensed stereo tracks stay intact. No cached originals are overwritten.

**Decisions requested.** Review the film assignments, Nib's strings concept, text and the all-five isolation requirement. Test whether a person can reach the discoveries in ordinary play, whether the empty beat feels legible at high speed, and whether the remaining melody is comfortable. No final departure or campaign activation.
