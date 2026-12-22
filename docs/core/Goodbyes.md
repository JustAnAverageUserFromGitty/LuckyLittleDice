# Five ways to lose a friend

Status 2026-12-20: **Prototypes for review**, F9 only, `suggest` 99, never scheduled. No person has played them. Who gets which, and every line, is a **proposal**.

| Film | Friend | What happens | Afterwards |
|---|---|---|---|
| Door | Biscuit | A knock he knows. A warm, empty room. He looks back at you once and goes home | Nib slides a pencil toward his seat and waits |
| Reflection | Tilly | The one in the glass keeps posing after she stops. Pip covers the mirror | Somebody identical hops back out, moves exactly when Pip moves, and talks with Pip's voice. Bo waits for her trumpet |
| Corruption | Mags | The sum only works without her. The table repairs itself, politely | Everybody smiles in the same frame. Bo remembers five endings, then four |
| Window | Bo | He types his ending in a small window and it stops answering. Wait, or Let him rest | Biscuit thumps twice, and it is Bo's turn |
| Box | Nib | A line in the felt, a draft, a pencil that never lands. The board opens on a tray with one space exactly Nib's size | The pencil is back. Bo starts "Once upon a..." |

## What changed in this sprint

- The other friends are part of every film: they look, lean, jump, shrink back and grieve, the nearest first.
- The one who leaves has a head with its own weight, and crouches before jumping.
- Seventeen sounds made for these films by `tools/goodbye_sound.py`: wood, felt, cloth, relays, a small fan, a warm room, a draft. None rings high.
- The door, corruption and window stories are unchanged apart from their endings. The reflection gained the replacement. The box is new.

## Different from the director's table

The director proposed the door for Bo and an outside hand for Biscuit. The door film was already Biscuit's and the window Bo's, and the brief asked to improve rather than rebuild, so both stayed. Mags keeps the corruption, because the mirror belongs to Tilly's film. Nib has the director's opening board, in place of Astra's strings idea. `collapse.gd` still lists `strings`.

## Rules kept

No blood, injury or jumpscare. Corruption changes at most three times a second, once in the gentle version. The window is drawn by the game and touches nothing on the computer. Esc pauses, with Leave this and volume. Afterwards the table, friends and save are as they were.

## Conflict to settle

`friends.gd` already has a goodbye for each friend, and Nib's is tied to Pip. These films do not replace them. After approval, replace the matching branch at `friends.die`'s existing wait. Never start a film from `goodbye_started`.

## Files

`events/goodbye.gd` (shared, with the other friends), `goodbye_door`, `_mirror`, `_error`, `_window`, `_board`. Test: `goodbye_play.gd -- all`, with `gentle`, `rest`, `shots` or `film`. Films: `films/goodbye-*.mp4`.

## The ones who are left

`friend_acts.gd` (`main.friend_acts`) acts out Astra's signals while the Friendship and Collapse previews are on. Choices, timing and words stay in `core/friendship.gd` and `core/collapse.gd`.

- Bo bows and looks up from down there. Tilly bends her knees for the second hop. Mags counts to three. Biscuit thumps twice, listens, and once more, softer. Nib turns to the seat and leaves a pencil halfway, then takes it back.
- A win goes along the row and stops at the first gap: twice after a loss, then every fourth win.
- After a goodbye everybody looks at the seat, one after the other. Between hands Nib sometimes looks at Biscuit's.
- Reduced effects: nobody moves.

Test and film: `friends_play.gd`, `films/friends-left-behind.mp4`.

## For the user to decide

1. For each friend: the existing goodbye, the new one, or both at different points.
2. The five assignments above.
3. Who is at Biscuit's door, or whether it is never said.
4. The wording.
