"""Puts together what tests/room_files.gd found: python tools/room_files.py <folder with test profiles> [...]   -> game/scripts/core/room_files.json
A picture that belongs to a model of the same folder comes with it, so only the model is named."""
import glob, json, os, sys
out = {}
for root in sys.argv[1:]:
    for p in glob.glob(root+'/**/files_*.json', recursive=True):
        d = json.load(open(p, encoding='utf-8')); f = d['files']; models = {os.path.dirname(x) for x in f if x.endswith(('.gltf', '.glb'))}
        out[d['room']] = [x for x in f if x.endswith(('.gltf', '.glb')) or not any(os.path.dirname(x) == m or os.path.dirname(x) == m+'/textures' for m in models if m.startswith('assets/ph/'))]
json.dump(out, open(os.path.join(os.path.dirname(__file__), '../game/scripts/core/room_files.json'), 'w', encoding='utf-8'), indent=0, sort_keys=True); print({k: len(v) for k, v in out.items()})
