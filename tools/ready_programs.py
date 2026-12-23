"""Gathers the graphics programs the tests have made into one file for the exported game (game/scripts/core/ready_programs.gd).
Run:  python tools/ready_programs.py <game/ready/programs.zip or demo.zip> <folder with test profiles> [...]
Only programs made since the newest change to a shader or a room are any use, so give it the profiles of the last full round of tests.
The files hold compiled shader code only. The result is not in Git (.gitignore): it is made again for every build.
"""
import os, sys, zipfile
out, roots = sys.argv[1], sys.argv[2:]
found = {}
for root in roots:
    for d, _, files in os.walk(root):
        p = d.replace('\\', '/')
        if '/shader_cache/' not in p+'/': continue
        for f in files:
            if f.endswith('.cache'): found.setdefault(p.split('/shader_cache/')[1]+'/'+f, os.path.join(d, f))
os.makedirs(os.path.dirname(out), exist_ok=True)
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for k in sorted(found): z.write(found[k], k)
print(len(found), 'programs', round(sum(os.path.getsize(p) for p in found.values())/1e6, 1), 'MB, packed', round(os.path.getsize(out)/1e6, 1), 'MB')
