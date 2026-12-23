# Putting the page on itch.io

## The demo first (23 December 2026)

Everything below still works, with these differences:

| Box | For the demo |
|---|---|
| Title | Lucky Little Dice (Demo) |
| Release status | In development / Demo |
| File | `builds/LuckyLittleDice-demo-windows.zip`. Tick **Windows** only |
| Install instructions | Extract the whole .zip and launch LuckyLittleDiceDemo.exe |
| Description | `demo-description.html`, not `description.html`: the other one promises a workshop, endings and a microphone, and the demo has none of them. Paste it in HTML view (`<>`) and save without editing it in the normal view, which can rewrite it. It needs no pictures. `images/roll.gif` is optional, under "Pip is so happy you're here". No custom CSS: it only uses tags and styles seen on live itch.io pages on 2026-12-23 |
| Screenshots | `demo-images/demo_1` to `demo_6`, in that order. All six are in the demo |
| Trailer | Leave it empty, or say clearly that it shows the full game |
| AI disclosure | Yes. Tick Code, Text and Graphics: Pip's flat hands came from an AI picture tool. The notes show no sound from an AI sound generator. The project's own programs, written with AI, calculate many of them. If itch.io's question covers that, tick Sound too |

Publish only when all of it is there: a page goes to the top of "Most Recent" once, the first time it's made public. A **draft** can be shared with testers before that.

**Checked 23 December:** every sound effect and picture is CC0 or yours ([list](../../docs/collaboration/asset-review.csv)). You said you made `hand_point.png`, `pip_mouth.png` and `pip_eye.png`.

Built like the ULTRAKILL Prelude page: one painting that stays still behind a dark see-through column. It needs **no custom CSS**, so you don't have to ask itch.io for anything.

## 1. Make the project

itch.io → Dashboard → Create new project. Kind: Downloadable. Save it as a **draft**.

| Box | Put in |
|---|---|
| Title | Lucky Little Dice |
| Short description | A cozy dice game about five good friends. Please stay for one more round. |
| Cover image | `images/cover.gif` (Biscuit goes, then the light goes). `images/cover.png` if it won't take the GIF |
| Trailer | Upload `../trailer-quiet/Lucky Little Dice - One more roll v4.mp4` to YouTube, then paste the link. It has blood and self-injury in it, so set its age settings honestly |
| Screenshots | `shot_1` to `shot_6`, in that order. It starts cute and doesn't stay cute |
| Install instructions | Extract the .zip file and launch LuckyLittleDice.exe. Pip will do the rest. |
| AI disclosure | Answer truthfully. itch.io asks for it |
| Classification / content | Mark the horror, blood and self-harm wherever it asks |

## 2. The description

1. Fill in the `[EDIT ME]` line at the bottom of `description.html`.
2. In the description box, switch to HTML (`<>`) and paste the whole file.
3. The four pictures will be broken, because they are still on your computer. Click each one, delete it and insert the same file from `images/`: `roll.gif`, `five_sixes.gif`, `everybody_else.gif`, `fault_words.gif`.

## 3. The look

Save, open the page, press **Edit theme**.

| Setting | Value |
|---|---|
| Background (BG) | `#1a0710` |
| Column (BG2) | `#1b0b14`, opacity about 80% |
| Text | `#f3e6df` |
| Headers | `#ffffff` |
| Links | `#ff7aa8` |
| Buttons | `#de5080` |
| Font, and header font | DotGothic16 (it's on Google Fonts, the same letters as the game) |
| Banner | `images/logo.png` |
| Background image | `images/background.png`, repeat, centred, **fixed** (not scrolling) |
| Screenshots | On the right, in a column |

The names in itch.io's editor may be a little different.

## 4. Look before you publish

- Open the draft logged out, wide, narrow and on a phone. On a phone the column covers the painting. That's normal.
- Pip's eye should be outside the column on the right, and the friends on the left.

## The full game: not yet

`game/audio/knock/knock_real.mp3` has no proof that you're allowed to share it, and neither has the shark in `game/assets/dive/shark_trial/`. Neither is in the demo. Files without a complete record: `docs/collaboration/asset-review.csv`.
