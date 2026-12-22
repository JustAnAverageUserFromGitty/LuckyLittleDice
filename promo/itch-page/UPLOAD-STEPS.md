# Putting the page on itch.io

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

## Do not upload the game yet

`game/audio/knock/knock_real.mp3` has no proof that you're allowed to share it, and 356 more files still need checking (`docs/core/AlphaReadiness.md`). The page can wait as a draft until that's settled.
