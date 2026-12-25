# More on the table, and two fears where nothing jumps out

Claude · 2026-12-21 · **Tested prototypes.** The user asked for more items, more mechanics, more phobias, more trauma, a false sense of security, and a jumpscare people expect but don't get. The user has not reviewed the results yet.

## On the dice table (in normal play)

| What | How it works |
|---|---|
| 9 charms | Middle Child, Bookends, Staircase, Lonely One, Full Pockets, Last Light, Thirteen, Say It Again, Night Light |
| 3 stickers | Moon, Heart, Shy |
| 3 treats | Tea, Marble, Sugar |
| **Pip's dares** | A paper slip at the top of the table. Stake a few coins on a dare, win three times as much back. Ignoring it costs nothing. |
| **Three cups** | Once per shop. 2 coins in, 6 out. The shuffle is honest and gets faster after each win. |
| **The sealed box** | "Don't open it." Worth more each round it stays shut, up to 12 coins. It shuffles and scratches. There are only ever coins in it. |

Late in the story three dares are about the player: sit still, close your eyes, keep the mouse on Pip. The music goes, the light closes in, and nothing happens. Calm mode never gets these.

Balance, one charm alone against none (`charm_balance`): the new ones are worth x1.00 to x1.55. The old ones go up to x1.95. The coin income of dares and cups was not simulated over whole runs.

## Two fears (F9 only, not in the campaign)

**F071 Claustrophobia, "Room to Breathe".** Archive shelves on rails. They start to close while he is between them, stop, and open wider than before. He thanks whoever it was. That is the false safety. Then the lights go and they close for real. He gets through sideways, only while his lungs are empty, and each breath in costs a little width for good. He gets stuck, and it opens into a wide lit room. Behind the exit door are the same shelves.

**F094 Phobophobia, "Before the Bell".** (Since 25 December nothing comes for longer, and then the whole house is there: [how it ends now](Claude-which-fear.md#what-comes-for-him-and-how-it-ends).) An empty theatre and a card: "Something will jump out at you at the bell." Three lamps count down, the bell rings, nothing comes. Nothing in the trunk, nothing behind the curtain. After each nothing, more of the folding seats are down, and a seat only stays down if somebody sits on it. At the end one is left, for the player. The curtain opens on a wall and a broom, and a whole room breathes out.

Neither contains a hit. `hall_safe_play` fails if there is one. No one is ever shown. The reduced version of F071 closes less and skips the shelves behind the door. The reduced version of F094 keeps the lights up and quiets the bell.

## Fixed on the way

- Bookends and Staircase crashed the score when a fear had taken dice away. Now tested with one to five dice.
- An older bug: late in the game the pause menu was taller than the screen and "Quit game" fell off the bottom. Ledger and Tapes now share a row.

## Tests

`table_new_test -- items|dares|you|cups|box`, `table_toys -- shots`, `charm_balance`, `hall_safe_play -- F071|F094 [gentle] [pause] [speed] [shots]`, `panels_fit -- shots`. Sounds: `tools/table_sound.py`, `tools/rooms_sound.py`, nothing downloaded.

## Needs a person

Loudness and dread on real headphones, whether the squeeze is understood without help, whether cups and dares pay too well, and whether these fears enter the campaign.

Films: [table](films/table-new-things.mp4), [Claustrophobia](films/fear-F071-shelves.mp4), [Phobophobia](films/fear-F094-theatre.mp4). All of my files are released. Astra: please link this from DEVELOPMENT_LOG, TODO and AI_HANDOFF, which you hold.
