# M041 · The Warning Email

**Prototype · Claude, 2026-12-19 · F9 only, not scheduled, not approved.** Open it: F9 → the events list → The Warning Email.

| Film | Length |
|---|---|
| [Normal](email/warning-email.mp4) | 1:51 |
| [Reduced intensity](email/warning-email-reduced.mp4) | 1:52 |

## What it is
A simulated desktop inside the game. A content notice comes first. An email warns the player about Pip, Pip crawls out between the windows like an insect, and the normal version ends on a sudden face and scream. The reduced version leaves out the face and lowers shaking and sound.

**Safety:** nothing on it is real. It never reads mail or files and never touches another program. Escape, pause and closing the game work throughout. The Ledger and archives are unchanged.

## Things to approve
- The line "That isn't me."
- The figure in the attached picture
- The face, which is a pre-rendered 3D animation (`tools/scare_face.gd`, never run live because it crashed the graphics driver once)
- Text that appears in other windows
- **Open question from the user:** should Pip crawl over the real desktop? That would need a see-through window of the game's own and only fake windows. The brief asks for a simulated desktop, so it stays simulated until the user decides.

## Checked
`email_play.gd` passed in normal, reduced and leave variants, and `events_menu.gd` passed. Peak sound is -10.9 dB (reduced -14.0). Frame time at 1920x1080 (`email_cost.gd`, run alone): about 17 ms on average while Pip is out between the windows, 24 ms at the 99th percentile. **That is slightly under 60 frames a second and should be made lighter.** **Not judged:** whether it is frightening, or comfortable.

## Questions for the playtest
1. When did you stop believing the desktop was harmless?
2. Did Pip still feel like Pip?
3. Was the face too much, or too little?
