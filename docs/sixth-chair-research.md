# The sixth chair

Design notes for the itch.io demo, 16 December 2026

## What separates the references

| Work | What the player learns to trust | What changes | Design decision here |
| --- | --- | --- | --- |
| [DDLC, interview with Dan Salvato](https://nintendoeverything.com/interview-doki-doki-literature-club-creator-dan-salvato-on-new-plus-version-journey-to-switch-more/) | The conventions of an ordinary social game | The player begins doubting their own place and control in it | Let the same word, “keep”, mean a die choice, a kindness, then a measurement. Keep the arithmetic honest. |
| [OMORI, WIRED review](https://www.wired.com/story/omori-rpg-review/) | Friends have shared routines, combat roles and a photographic history | Revisiting an ordinary memento can uncover a gap in memory | Give each friend a mundane habit. Let an object carry the loss. A chewed card belongs to Biscuit even when his portrait is gone. |
| [Five Nights at Freddy’s 3, official description](https://store.steampowered.com/app/354140?l=english) | Objects can survive the people and business that made them | A later attraction sells the history of the earlier one | June's place card, the Maker's sample and the archive index are the same document at different dates. |
| [Humans: Milestone](https://biorobot.itch.io/humans-milestone) | The player solves problems under pressure | Performance is evidence in someone else's experiment | The dashboard can describe a decision the player actually made. |
| [DAEMON](https://katopiratgames.itch.io/daemon) | Desktop tools feel familiar | Everyday interfaces carry part of the fiction | One local archive connects a message, a search and a console. Chat only recognizes scripted replies. |

These games establish ordinary expectations before changing what earlier events mean. Their emotional centers differ. My reading of DDLC emphasizes the player's uncertain position, OMORI's friendships and memory, and FNAF's reconstruction of the past from surviving evidence. Lucky Little Dice can ask a different question. What if the only person who made room for you was also being measured?

## Research and limits

[Bopp and colleagues, Exploring Emotional Attachment to Game Characters](https://acris.aalto.fi/ws/portalfiles/portal/38172805/SCI_Bobb_Exploring_Emotional.pdf) surveyed 213 players and described seven forms of attachment. Admiring a character's competence and caring about their welfare can be distinct. Preserve useful powers even as friendship dialogue develops. A player may like Mags because she doubles a hand before they care that she forgets to count herself.

[Paralysing Fear, DiGRA](https://dl.digra.org/index.php/dl/article/view/1051) analyzes six games and separates player, character and system parameters. Apply that distinction to the Christmas memory. The father can sit on the floor. The company can still misinterpret the resulting longer session. The player can always close the archive. Neither paper tests this game's effectiveness. These are design hypotheses.

## Public code reviewed

- [Monika After Story greeting rules](https://github.com/Monika-After-Story/MonikaModDev/blob/master/Monika%20After%20Story/game/script-greetings.rpy) filter events by priorities, eligibility and timing. In main.do_score, generic feedback previously replaced a friend or product line on the very same frame. Give a resolved request priority, then story, then generic feedback. Leave tutorials and endings room.
- [OpenOMORI example map](https://github.com/dazacode/openomori/blob/main/examples/story-demo/maps/1001.spec.json) associates triggers with local actions. Compare memory._use and tapes.BY_STAGE. A voluntary action now unlocks a particular tape, and a specific playable memory changes an archive result.
- [ScaryMazeGame on itch.io](https://eddex.itch.io/scarymazegame), [main.gd](https://github.com/eddex/ScaryMazeGame/blob/main/main.gd) and [darkness.gd](https://github.com/eddex/ScaryMazeGame/blob/main/darkness.gd) separate level resets from display effects and normalize coordinates for a shader. Keep round-local request state separate from the file's relationship history. Drive both directions of the bandage animation with the same normalized surface.
- These are public mod, toolkit and jam-game references. No proprietary game source, dialogue, assets or third-party code were imported.

## What each clue knows

1. May 6, 2019. June is left out when everyone must form groups of five. Tilly offers to share her number. June draws a chair for the next person. Tape 006 opens after the first successful request.
2. July 16–17. Existing tape M01 records the first erosion experiment. In M05 the Maker reclassifies the spare seat as the only observed person. Earn it after three requests. The other five are controls in his model.
3. December 24. The father can sit on the floor beside June. Searching “december” then reveals a different account of the same evening. This small kindness cannot erase his earlier decisions.
4. Now. A player can choose to keep a particular die. The dashboard counts those actions. The same friend's name brings up an object after their disappearance. A saved seat is not protection from the existing story.
5. Retained. Read “a new friend” in light of who occupied the sixth chair. Let the player make the connection.

Here “minority” starts with being outnumbered and excluded by a rule that everyone else fits. The story does not assign an identity to the player or equate a specific community with a horror device.

## Timing and review

- Rounds 1 and 2 teach the dice. From round 3, show a request before rolling, the bonus before scoring and one response after scoring. Every fourth round starting at 5 leaves the table quiet.
- Pip's paw approaches, hesitates, makes contact and follows the folded image's transform. The current expression supplies the moving piece. The reveal uses the same gauze curvature in reverse.
- After a focus change, leave a quiet interval before an appearance. A returning player can see a reference to the last seat. The new interaction needs neither tab contents nor a real search or message.
- Test with fresh players. Ask which friend's name they remember, what the extra chair meant before and after M05, and whether they noticed the difference between saving a seat and saving a friend. If they only remember the interface, give the friends more quiet time before the reveal.

