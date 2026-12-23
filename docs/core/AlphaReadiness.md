# Windows internal alpha · 20 December 2026

**Current build · 21 December.** [Post-stability rebuild and limits](Corrections.md) supersedes the earlier binary notes below. The internal EXE and PCK include the current cat music and targeted fixes. Two isolated launches passed. Forced shutdown still warns about one WAV and its playback. Do not distribute. Earlier measurements and licence inventories below describe the preceding snapshot.

**21 December source update · Internal only.** [Stability sprint and exact trigger table](StageAudit.md). The existing binary predates this sprint. Source tests passed five controlled room completions, cancellation, reload and a restored-slot cleanup pass. Release blockers include cold graphics stalls up to 4.72 s during sampled play and 7.40 s in entry gaps, unconfirmed desktop compositing, hardware audio and licensing checks below. Rebuild before deployment. No distribution approval.

**Tested snapshot. Internal use only.** Launch [LuckyLittleDice.exe](../../builds/DiceAlpha/LuckyLittleDice.exe) with its adjacent PCK, bin and notices intact. No installer, signature, upload or public distribution. This snapshot predates Claude's late cat_voice.gd edit at 22:15:59. Rebuild before reviewing his revised mix.

## Profiles and configuration

The staged release uses %APPDATA%/LuckyLittleDice-InternalAlpha. The source project retains its own profile. F9 is debug-only. The alpha plays standard balance with the new scoring and roll presentation. Test the expanded shop in a debug game via F9 → Shop builds + rising prices. [Study and limitations](DiceAlpha.md).

Run from the repository root with PowerShell and the matching [Godot 4.8 stable](https://godotengine.org/download/archive/4.8-stable/) Windows console and x86_64 release template.

```powershell
pwsh -NoProfile -File tools/alpha_build.ps1 -Godot 'C:/Users/macbu/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64_console.exe' -Template .wipe-check/dice-alpha/windows_release_x86_64.exe
```

Use the script for isolation. It stages a copy, sets the alpha directory there and packages the offline listener, model, helper and notices. The official template archive SHA256 checked before extraction was b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78. Staging copies and template cache remain under .wipe-check. Refresh the separately generated inventory when assets change.

## Verification

- Exported release, disposable Windows profile, 1280×720, Dummy audio, 1,200 frames. Exit 0 after 14.24 s including startup and shutdown. Observed ~1,045 MiB peak working set sampled at 150 ms. Startup reported 82 then 156–165 FPS. Verified separate alpha directory. This was a launch check only.
- Rendered project, Radeon RX 9060 XT, Vulkan Forward+, 1920×1080, 640 measured frames including three rolls. Median 6.697 ms, p95 6.943 ms, maximum 38.676 ms. One machine, 2D only.
- alpha_probe synthetic legacy user://test_save.json round trip preserved the group photo, tapes, notes, admission, M008 completion and relationship memories. No live profile migration or new mid-run resume promise.
- dice_alpha verified item text fit, score preview and payout, fast rolls and escalating prices. See the study for simulation and regression results.
- Still needed before distribution are a clean second Windows PC, full human playthrough, audio listening, optional microphone and keyboard checks, 3D performance and release input checks. No F9 gameplay test was performed in the exported executable.

## Licensing review

[AssetInventory.csv](../../builds/DiceAlpha/notices/AssetInventory.csv) covers 616 source media files by path, size and evidence. This counts source material, including files that may not be used at runtime.

- **Solved 23 December** — the knock without known rights was replaced by the user's own recording, and [every file has a source](../collaboration/asset-review.csv).
- **Open** — 356 files need individual mapping or creator confirmation. One derived cat sample needs source-term review. Recheck later cat revisions separately.
- **Supporting records** — 258 files have grouped evidence covering two Action Pack tracks, three fonts, 94 foley files, 62 night assets, five whispers, 27 kit and ambience assets, 64 ph assets and one animation library. Confirm source URLs, edits and applicable notices per shipped file. See [audio sources](../audio-sources.md), [night assets](../night-assets.md) and [fear resources](../fear-resources.md).
- Engine notices and Vosk model records are packaged. Verify every redistributed helper and runtime DLL against its source and license before public release. Inventory coverage is not legal clearance.
