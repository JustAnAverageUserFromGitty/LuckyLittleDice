# Out of Reach · M032

**Prototype · character art and staging**  
The creator approved the choreography and reusable sequencing in principle, plus the audio direction. Final likenesses, recorded voices and campaign placement remain open.

[Full in-engine take with audio](Out-of-Reach.mp4) · [Father, reduced effects](Father.png) · [June, reduced effects](June.png)

| Time from the shop | Shot |
|---|---|
| 00:33 | [The remaining mitten](Mitten.jpg) |
| 01:14 | [Mirror](Mirror.jpg) |
| 01:23 | [Deck](Deck.jpg) |
| 01:27 | [Chest strap](Vest.jpg) |
| 02:00 | [Grip](Goggles.jpg) |
| 02:02 | [Mask edge](Mask.jpg) |
| 02:15 | [Playable dive](Dive.jpg) |

**Implemented · launch and controls**

Load a slot, then use F9 → Arm next shop. Give the shop 2.4 uninterrupted seconds after the tutorial, with menus and microphone setup closed. The content preference to avoid the encounter still applies. F9 → Opening goes directly to the wake-up. Dive bypasses the film. Esc or P pauses. Resume, Skip introduction and Leave encounter are separate actions. Enter cannot skip. Worn tape is the strongest camera setting.

The launcher extends the existing room. Set project setting `story/m032_intro` to false to select the original for comparison. `story/m008_shop_round` still defaults to 0. There is no new permanent story trigger. The original underwater environment and ending remain in the original room. These character changes apply to the introduction.

**Prototype · visual review**

The cabin uses a low berth, fitted joinery and a narrow route past the cabinet, informed by the [Ranger Tugs R-29 S](https://www.rangertugs.com/models/model-category/r-29-s) and [R-29 listing and interior descriptions](https://shestakovyachtsales.com/s3/yachts-for-sale/motor/29/united-states/fort-myers/ranger-tugs-r-29-2011-no-agenda-en.pdf#page=11). The deck is simplified for the father's sightline. Direct photo comparison was limited by unavailable PDF previews.

June's guarded stance changes into opposing arm and leg swings as she runs. [Child gait reference](https://pubmed.ncbi.nlm.nih.gov/30145475/) informed the movement review. There was no frame-matched motion reference. The bare fingers have separate weights. The mitten follows its wrist. The humanoid bone map has no imported retargeted clip test. Check upper sleeves, fingertip contact and the final step into the doorway during manual review. Both faces remain stylized and dialogue is subtitled without final performances or lip sync.

**Implemented · assets and sources**

- Blender 5.3.1 builds `game/assets/m032/June.glb` from project meshes in `tools/m032_rig.py`. `tools/m032_stage.py` makes Set, Door, Reflection, Goggles, Pull and Vest using the project's mesh helpers. No external character models or animation packs were imported.
- NOAA, [Blue Whale NE Pacific 1x](https://commons.wikimedia.org/wiki/File:Blue_Whale_NE_Pacific_1x.oga), CC0 1.0. `game/assets/m032/pacific.wav` is the 48–70 second excerpt at 4× speed with level adjustment, fades and conversion to mono 44.1 kHz. It supplies distant calls, including a pitch-shifted variant.
- Rain (outside and on the cabin roof) and the dive flare's strike, ignition, burn and burn-out are synthesized by `tools/make_storm_flare_audio.py`, with no recordings or downloads. They are the project's own work.
- Water displacement and bubbles are generated locally. Existing project sounds supply the room, equipment and distant structural cue. See [fear resources](../fear-resources.md) and [night assets](../night-assets.md).

**Tested · Claude, 2026-12-18 · continued from Astra**

The user asked for these changes:
- The father no longer clips the berth or the gunwale ([test](../../game/tests/m032_clip.gd)).
- June runs like a child ([gait](Claude-june-gait.png)).
- The boat rocks in a heavy downpour with nothing but sea to the horizon ([storm](Claude-storm.png)).
- Dive flares are lit by hand, with sound, and burn out ([flare](Claude-flare-strike.png)).

A later pass the same day added June's acting, a gale sea, looser father movement, a bigger furnished boat and stronger tape ([boat](Claude-bigger-boat.png), [tape](Claude-boat-tape.png), [hands and jump](Claude-gale-hands.png)). The video and JPGs above show the earlier boat. June's idle and talking clips come from the Quaternius Universal Animation Library, CC0 (`game/assets/m032/anim`).

The new sounds still need a headphone check.
