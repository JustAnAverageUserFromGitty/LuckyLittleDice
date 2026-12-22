# Pip’s first conversation · prototype

Open [pip_lab.tscn](../game/phobias/pip_lab.tscn) and press F6 in Godot 4.8. Use Preferences → Reset for a fresh lab profile. F5 still runs the existing game. The lab has a short practice table with the project’s art and combination evaluator. It has no story, currency, persistent hand or playable 3D encounters. Preview draw reveals design titles for developers only. Try Steady → Roll → Steady a free die → Roll → Restore demonstrates the proposed board effect.

![Opening](pip-intro.png)

Pip offers five small choices about places, paths, puzzles, listening and mysteries. Either is neutral. Skip this one records a skip. Skip to game immediately ends the opening and silences future prompts until re-enabled. Skipping every item individually does the same. Earlier choices remain editable through Preferences → Story interests. Reset requires confirmation and clears the entire lab profile including limits.

## Conversation contract

- [Questions](../game/phobias/questions.gd) owns the script, labels, stable IDs and windows. Keep IDs stable when editing wording. Retire a changed meaning under a new ID. There are 16 optional limit checks and eight character conversations. The latter never affect selection. Biscuit returning a mitten to the wrong hook can tell a story without profiling anyone.
- [Preferences](../game/phobias/preferences.gd) owns completion, limits and selection. Normal lab sessions use user://pip_design_lab_v1.json. No identifiers, personal files, microphones, networking or analytics. Failed saves show a warning. An invalid profile blocks selection until reset or a temporary all-excluded practice session. Production reset must include this profile if adopted.
- The host calls offer only when the board is idle, passing round, shop, run, chapter, quiet or chat and a cumulative completed-round counter. One prompt may be pending. Wait at least two completed rounds after each offer. Answer or dismiss once. A skipped ID is never offered again. Lab hands stand in for rounds and rotate simulated windows. A real adapter needs to persist the counter across runs and defer to story dialogue, movement, shop purchases and animations. No queue catch-up.
- [Catalogue](../game/phobias/catalogue.gd) holds proposed metadata. Filter by chapter and approved availability. Avoid on any tag excludes the entry. Gentle requires an explicitly supported reduced variant. Missing modes never escalate. Prefer unseen experiences, rotate categories when possible and give explicitly selected interests twice the category weight. Either, silence and personal dialogue grant no weight. With no eligible experience, return summary. The host must supply a quiet story equivalent with equal unlocks. The lab simply continues practice.
- Review every secondary tag against actual assets before a build becomes selectable. The preview assumes both variants for every proposal. A design record alone never certifies safe content. Recheck eligibility after changes and before launch. Keep a visible leave or reduce action in each room.

![Steady after rolling](pip-table.png)

## Playtest protocol

From the game directory with a Godot executable on PATH, run `godot res://phobias/pip_lab.tscn -- --pip-study=5`. Replace 5 with 3 or 8 for comparisons. These modes use memory only and print opening duration and skip status locally. Eight adds three follow-ups for research only. The normal opening is capped at five.

Assign one variant per consenting new player. Start from the same device and fresh profile. Let people play unaided. Use an observer stopwatch from first painted line to first playable hand and separately to first roll. Record no personal answers. Ask “What did Pip remember?”, “How would you leave a topic out?” and “Which line, if any, took you out of the game?” Check whether they can skip and change a preference unaided. Count voluntary hands after the first and any interrupted actions or stacked prompts.

| Opening | Players | Median / p90 seconds to table | All answered / starts | Skip to game / starts | Median extra hands | Understood controls / starts | Interruptions | Naturalness 1–5 |
|---|---|---|---|---|---|---|---|---|
| 3 | 0 | — | — | — | — | — | — | — |
| 5 | 0 | — | — | — | — | — | — | — |
| 8 study only | 0 | — | — | — | — | — | — | — |

Aim for 30–60 seconds without forced delays. Report skip times separately. Prefer three if five adds friction without improving understanding. Revise unclear choices regardless of timing. Human evidence is pending. Repeat in the integrated game before release.

[Scripted tests](../game/tests/pip_lab_test.gd) passed in Godot 4.8 with Compatibility rendering for all three lengths. They exercise selection, all catalogue tags, invalid profiles, local reload, skip, spacing, editing interests, reset and restoring a face. Machine timings include rendering and scripted inputs and cannot measure player engagement.
