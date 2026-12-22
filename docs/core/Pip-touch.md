# Pip: clicks, silences and "You're just like the others..."

Status 2026-12-20: reactions, pauses and falling tone **Tested**. The sequence is a **Prototype for review**, F9 only. Nothing here has been listened to or played by a person yet.

## Clicking Pip

`scripts/pip_touch.gd` (`main.touch`) holds the list of reactions, and `pip_faces.gd` draws 16 more faces for the drawn Pip.

- The least seen reaction that fits comes first. None returns within five others. This is kept with the save (`hz.answers.touch`).
- A line is said once, and not again for 12 runs. Until then only its face and gesture may return.
- Many reactions say nothing. Pip speaks three times a minute at most, and never over another line, the tutorial or a roll.
- What fits depends on the story stage, and on the moment: first click of a run, fast clicking, last hand, good score, a missing friend, wounds, or being left alone for a while.
- A click never opens a picture, a scene or a stare, and never blocks a button. Any other line ends the reaction. One exception stays: five quick clicks may start the itching when the story already has it due.
- Once Pip looks real, the new faces fall back on the six existing expressions. Gestures and paws still work.

## Changed behaviour to know about

Repeating roll, score or keep used to bring pictures back every 45 seconds, and sometimes the stare and fake crash. Now each picture appears once per save and at most one per run, and the stare never comes from playing. It can still come once each from pausing or switching windows over and over. The five old "stop touching me" lines and the four click pictures no longer come from clicks.

## Pauses

`scripts/beats.gd` gives each pause in a line its own length: the mark, the feeling, how long the thought was, and words that weigh something. Sad is slower than happy. Instant text has none. Pip's silence after a lost hand or run varies too.

## The falling tone

`tools/descent_sound.py` writes `audio/pip/descent.wav` and `descent_short.wav`. Fully synthesised, no recordings. A motor loses its load, is caught three times, and sinks onto something heavy.

## The sequence · Proposed wording and meaning

F9 → Like the Others, about 50 seconds. Pip stops in the middle of a word. The machine sinks while fingerprints come up on Pip's face. "You're just like the others..." Then Pip waits to see whether you touch. Both answers have their own quiet ending. No jumpscare, no penalty, and the table comes back exactly. The gentle version is smaller, stays drawn, and uses the short tone.

Esc opens pause, with Leave this and volume sliders. All sequences have those sliders now.

Films: `films/pip-touch.mp4`, `like-the-others.mp4`, `like-the-others-touch.mp4`, `like-the-others-reduced.mp4`.

## For the user to decide

1. Who "the others" are: earlier players, June, or never explained.
2. The wording, and which ending fits.
3. Whether it belongs in the story at all, and when.
