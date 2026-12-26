"""The register of every sound, picture and model in the game: docs/collaboration/asset-review.csv, one line each, with where it comes from.
The user's rule (23 Dec 2026): every sound effect and every picture is CC0 or the user's own. "Own" is what the user recorded or made and
what this project's tools make from nothing or from CC0. One exception, asked for by the user: the TV static of audio/camera/. Run from the project root: python -I tools/asset_register.py [check]
A file no rule below knows is printed and the tool fails, so nothing without a source gets into the game unnoticed. `check` writes nothing."""
import os, re, sys, csv, io
EXT = ('.png', '.jpg', '.jpeg', '.webp', '.svg', '.ico', '.wav', '.ogg', '.mp3', '.glb', '.gltf', '.bin', '.exr', '.hdr')
FS = 'tools/sources/cc0_freesound/SOURCES.md'
# first match wins. Kinds: CC0, OWN (the user's recording or picture, or made by our tools), AI (made for the user by a picture tool), TERMS (free, but not CC0)
RULES = [
    (r'assets/ph/(modular_chainlink_fence|modular_electricity_poles)/', 'CC0', 'Poly Haven, made lighter by us, assets/ph/CREDITS.md'),
    (r'assets/ph/', 'CC0', 'Poly Haven, assets/ph/CREDITS.md, files identical to the published ones (23 Dec 2026)'),
    (r'assets/(hall_|wooden_planks_|worn_brick_wall_)|assets/dive/stone_', 'CC0', 'Poly Haven concrete_floor, wooden_planks, worn_brick_wall, identical to the published 2K files (23 Dec 2026)'),
    (r'assets/night/(metal_office_desk|wooden_crate_01)', 'CC0', 'Poly Haven, docs/night-assets.md'),
    (r'assets/night/(father_arm|long_hand)|assets/pip/arm', 'OWN', 'tools/build_hands.py, tools/long_hand.py from Human Base Meshes (Blender Studio, CC0)'),
    (r'assets/night/(maker|maker_blank)|assets/night/head_shade', 'OWN', 'tools/build_maker.py, tools/build_father.py, tools/head_shade.gd from Human Base Meshes (Blender Studio, CC0)'),
    (r'assets/night/june_bo', 'OWN', "June's drawing, drawn for the game, docs/night-assets.md"),
    (r'assets/night/', 'OWN', 'tools/build_night.py, tools/workshop.py, tools/build_break.py, docs/night-assets.md'),
    (r'assets/people/real/', 'CC0', 'Poly Haven cloth and MakeHuman skin, tools/build_real.py, assets/people/CREDITS.md'),
    (r'assets/people/shroud/', 'OWN', 'tools/build_shroud.py, simulated on our own people'),
    (r'assets/gorge/(fir|pine|leaf|bush|kloofendal)', 'CC0', 'Poly Haven, tools/build_forest.py, assets/gorge/CREDITS.md'),
    (r'assets/gorge/', 'OWN', 'tools/build_gorge.py, tools/glass_cracks.py, assets/gorge/CREDITS.md'),
    (r'audio/bridge/scream', 'OWN', 'the creator\'s own scream, reshaped by tools/bridge_glass.py'),
    (r'audio/bridge/|audio/steps/glass/|audio/shock/floor', 'CC0', 'tools/bridge_glass.py and tools/bridge_sound.py: Freesound recordings and computed parts, '+FS),
    (r'assets/spider/', 'OWN', 'tools/build_spider.py, from nothing, assets/spider/CREDITS.md'),
    (r'audio/web/(pizz|low|run|crowd)', 'CC0', 'Violin and cello pizzicato by sgossner, Freesound 374531 and 372757, tools/spider_sound.py, '+FS),
    (r'assets/holes/', 'CC0', 'MakeHuman and Blender Studio base meshes, reworked by tools/build_pitted.py and tools/build_eye.py, assets/holes/CREDITS.md'),
    (r'assets/night/father_skin', 'CC0', 'MakeHuman skins, mixed by tools/build_father.py, assets/people/CREDITS.md'),
    (r'assets/people/hair/', 'CC0', 'MakeHuman system assets, tools/hair_strands.py, assets/people/CREDITS.md'),
    (r'assets/people/house/', 'OWN', 'game/tests/bake_audience.gd, our own people sitting, standing and leaning over, from Human Base Meshes (Blender Studio, CC0)'),
    (r'audio/night/glass_ring', 'OWN', 'tools/glass_ring.py, from nothing'),
    (r'assets/people/', 'OWN', 'tools/build_people.py from Human Base Meshes (Blender Studio, CC0), assets/people/CREDITS.md'),
    (r'assets/dive/(statue|monk|grin|ocean)', 'OWN', 'tools/build_statue.py, build_monk.py, build_grin.py from Human Base Meshes (Blender Studio, CC0)'),
    (r'assets/dive/(flare_|cabin)', 'OWN', 'tools/make_storm_flare_audio.py and tools/build_dive.py, from nothing'),
    (r'assets/dive/', 'OWN', 'tools/build_dive.py, tools/build_relics.py, from nothing'),
    (r'assets/m032/anim/', 'CC0', 'Quaternius Universal Animation Library, licence beside it'),
    (r'assets/m032/pacific', 'CC0', 'Blue whale NE Pacific, NOAA, given CC0 on its Wikimedia Commons page, docs/m032/README.md'),
    (r'assets/m032/.*\.wav', 'OWN', 'tools/make_gale_audio.py, tools/make_storm_flare_audio.py, from nothing'),
    (r'assets/m032/', 'OWN', 'tools/m032_stage.py, tools/m032_rig.py, docs/m032/README.md'),
    (r'assets/attic/', 'OWN', 'tools/build_doll.py'), (r'assets/cars/', 'OWN', 'tools/build_cars.py, from nothing'),
    (r'assets/walls/', 'OWN', 'drawn by tools/wall_papers.py with the project fonts'),
    (r'assets/dressing/(june_chair|test_log)', 'OWN', 'tools/june_chair.py'), (r'assets/dressing/', 'OWN', 'tools/build_dressing.py'),
    (r'assets/email/', 'OWN', 'tools/scare_face.gd, a face calculated from nothing'), (r'assets/house/', 'OWN', 'tools/build_house.py'),
    (r'assets/photo/', 'OWN', 'tools/pip_photo.py and tools/pip_paint.py, rendered in Blender'),
    (r'assets/plants/', 'OWN', 'tools/leaf_cards.py'), (r'assets/shaft/', 'OWN', 'tools/build_shaft.py'),
    (r'assets/sounds/whispers/', 'CC0', 'Four Voices Whispering, geoneo0, CREDITS.txt beside them'),
    (r'assets/(demo_hand|logo|start)|^(icon)', 'OWN', 'tools/demo_hand.py, tools/logo.py'),
    (r'art/real/(hand_point|pip_eye|pip_mouth)', 'OWN', 'made by the user, who said so on 23 Dec 2026'),
    (r'art/real/(pip_gestures|pip_hands)', 'AI', "made for the user by Astra's picture tool on 16 Dec 2026 (identical in Astra's own output folder)"),
    (r'art/real/pip_palms', 'AI', 'tools/pip_palms.py, painted from pip_gestures.png'),
    (r'art/real/fault_', 'OWN', 'tools/all_your_fault.py'),
    (r'audio/action/', 'CC0', 'Music from OpenGameArt: Since 2 A.M. by TAD, Covert Action by congusbongus, audio/action/CREDITS.txt'),
    (r'audio/ambience/kit_', 'CC0', 'Game Jam Audio Kit, LICENSE-CC0-kit_files.txt'),
    (r'audio/ambience/real_scrape', 'CC0', 'Chair scrape, Freesound 325278, tools/found_sounds.py'),
    (r'audio/ambience/real_', 'OWN', "the user's own recordings, tools/real_takes.py, tools/real_combos.py"),
    (r'audio/kit/', 'CC0', 'Game Jam Audio Kit, LICENSE-CC0-Game_Jam_Audio_Kit.txt'),
    (r'audio/(steps|foley)/', 'CC0', 'Kenney Impact Sounds and CC0 Freesound recordings, tools/foley.py, tools/found_sounds.py, docs/audio-sources.md'),
    (r'assets/pip/last/', 'OWN', 'drawn by the game itself, tools/last_faces.gd'),
    (r'audio/boots/', 'OWN', 'tools/boot_sound.py from CC0 recordings, docs/audio-sources.md'),
    (r'audio/night/(crickets|0\d-footstep|clink|thud|sit|stand|lean|boards|swallow|sloshing)', 'CC0', 'OpenGameArt and Freesound, docs/fear-resources.md'),
    (r'audio/night/door_squeal', 'OWN', "the user's own recording, tools/real_takes.py"),
    (r'audio/night/', 'CC0', 'OpenGameArt packs cut by tools/room_sound.py, docs/fear-resources.md, docs/night-assets.md'),
    (r'audio/dive/hump_', 'CC0', 'Diving with whales, KEVOY, Freesound 82325, tools/make_dive_audio.py, '+FS),
    (r'audio/dive/', 'OWN', 'tools/make_dive_audio.py, from nothing'),
    (r'audio/knock/', 'OWN', "the user's own knuckles, tools/clean_sounds.py"),
    (r'audio/place/nextdoor', 'CC0', "hospital waiting room, rthijs, Freesound 614805, with the user's own vent, tools/clean_sounds.py, "+FS),
    (r'audio/place/chair', 'CC0', 'Chair scrape, Freesound 325278, tools/found_sounds.py'),
    (r'audio/place/(house_air|pipe)', 'OWN', "the user's own recordings, tools/real_takes.py"),
    (r'audio/(honey|cabin|fire|wash)/', 'CC0', 'Freesound recordings cut by tools/honey_sound.py, cabin_sound.py, fire_sound.py and wash_sound.py, tools/sources/cc0_freesound/SOURCES.md, '+FS),
    (r'audio/steps/grass/', 'CC0', 'Freesound recordings cut by tools/grass_steps.py, tools/sources/cc0_freesound/SOURCES.md, '+FS),
    (r'assets/fire/', 'CC0', 'Unity Labs free VFX flipbooks, CC0, unity.com/blog/engine-platform/free-vfx-image-sequences-flipbooks'),
    (r'assets/cabin/', 'OWN', 'tools/build_cabin.py, from nothing'),
    (r'audio/holes/|audio/shock/holes', 'CC0', 'RPG Sound Pack by artisticdude, CC0, opengameart.org/content/rpg-sound-pack, cut by tools/holes_sound.py'),
    (r'audio/gantry/(nut|plate_|loose)|audio/shock/gives', 'OWN', 'tools/heights_sounds.py from CC0 recordings, tools/sources/cc0_metal/SOURCES.md'),
    (r'audio/gantry/', 'CC0', 'Freesound recordings cut by tools/gantry_sounds.py, tools/sources/cc0_freesound/SOURCES.md, '+FS),
    (r'audio/shop/(topple|hand_drops)', 'OWN', 'tools/small_cuts.py from shop/joint and shop sounds (CC0) and our own theatre/trunk and theatre/slam1'),
    (r'audio/place/bark', 'OWN', 'tools/small_cuts.py, one bark out of our own place/dog0 (tools/place_sound.py)'),
    (r'audio/shop/', 'CC0', 'Freesound recordings cut by tools/shop_sounds.py, tools/sources/cc0_freesound/SOURCES.md, '+FS),
    (r'audio/camera/', 'TERMS', "TV Static by DRAGON-STUDIO, Pixabay 323620, Pixabay Content License, asked for by the user (23 Dec 2026), mixed with a hiss and a motor of our own, tools/camera_static.py"),
    (r'audio/scopo/park', 'CC0', 'Greenwich park, ilmari_freesound, Freesound 703427, tools/found_sounds.py'),
    (r'audio/scopo/(scream|screech)[23]', 'CC0', "monster scream 1, nincamindza07, Freesound 844763, under the user's own scream, tools/found_sounds.py"),
    (r'audio/(pip_rattle|pip_unwind)', 'OWN', "the user's own recording 47"),
    (r'audio/cross_|audio/wipe/', 'OWN', 'tools/wipe_sound.py, tools/yeet_sound.py, tools/real_combos.py'),
    (r'audio/shock/', 'OWN', "tools/scare_sound.py, scare_sound_rooms.py, shock_sound.py, slam_sound.py, bite_sound.py, real_takes.py from the user's recordings and CC0 ones (tools/sources/cc0_scares/SOURCES.md)"),
    (r'audio/(farewell|friends|meow)/', 'OWN', "music written for the game, tools/farewell_piano.py, friend_music.py, cat_songs.py. The cat is calculated, docs/core/Cat-instrument.md"),
    (r'audio/(arcade|archive|attic|breath|email|goodbye|hands|keys|killed|pip|place|scopo|shaft|table|theatre|trypano|web)/', 'OWN',
     "calculated by the project's own sound tools or cut from the user's own recordings, docs/audio-sources.md, docs/core/Claude-real-recordings.md"),
]
# What the tools start from. It is in the public project folder, not in the game.
SOURCES = [(r'^tools/foley_src/', 'CC0', 'Kenney Impact Sounds and Freesound, docs/audio-sources.md'), (r'^tools/night_sources/', 'CC0', 'Poly Haven, docs/night-assets.md'),
    (r'^tools/sources/not_in_git/', 'TERMS', 'README.txt beside them, never in Git'), (r'^tools/sources/(\w+)/', 'CC0', 'SOURCES.md beside them'), (r'^docs/core/farewell/', 'OWN', 'tools/farewell_piano.py'), (r'^game/bin/vosk/', 'TERMS', 'Speech model, neither sound nor picture. Apache 2.0, game/bin/vosk/LICENSE.txt')]
rows, lost = [], []
for r, _, fs in (x for top in ('game', 'tools/foley_src', 'tools/night_sources', 'tools/sources', 'docs/core/farewell') for x in os.walk(top)):
    r = r.replace('\\', '/')
    if '/.godot' in r or r.startswith('game/tests') or r.startswith('game/ready') or r.startswith('game/bin') and not r.startswith('game/bin/vosk/model'): continue
    for f in sorted(fs):
        if not f.lower().endswith(EXT+(('.mid',) if r.startswith('docs') else ())) and not r.startswith('game/bin/vosk/model'): continue
        p = r+'/'+f; q = p[5:] if p.startswith('game/') else p
        hit = next((x for x in SOURCES if re.search(x[0], p)), None)
        if hit: rows.append((p, os.path.getsize(p), hit[1], hit[2])); continue
        for pat, kind, why in RULES:
            if re.search(pat, q): rows.append((p, os.path.getsize(p), kind, why)); break
        else: lost.append(p)
rows.sort(); n = {}
for x in rows: n[x[2]] = n.get(x[2], 0)+1
print(len(rows), 'files', n); print('No source:', len(lost), *lost[:60], sep='\n')
if 'check' not in sys.argv:
    o = io.StringIO(); w = csv.writer(o, lineterminator='\n'); w.writerow(('Project path', 'Bytes', 'Kind', 'Source')); w.writerows(rows)
    open('docs/collaboration/asset-review.csv', 'w', encoding='utf-8', newline='\n').write(o.getvalue())
sys.exit(bool(lost))
