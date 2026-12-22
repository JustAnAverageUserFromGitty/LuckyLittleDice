"""Read-only local Git preflight. Run from the repository root with Python 3.10+."""
from pathlib import Path
import re, subprocess, sys
def git(*args):
    return subprocess.check_output(['git',*args])
def listing(*args):
    return {x.decode('utf8') for x in git(*args,'-z').split(b'\0') if x}
def check():
    paths=listing('ls-files','-co','--exclude-standard')
    problems=[]
    def require(test,where):
        if not test:problems.append(where)
    for name in ['game/.godot/imported/example.ctex','builds/out.exe','.wipe-check/cache/sample',
                 'game/export_credentials.cfg','game/settings.json','game/slot1.json','game/test_save.json',
                 'game/pip_memory.json','promo/trailer/render.mp4','.env','key.pfx','tools/cat_src/meow.mp3',
                 'game/audio/knock/knock_real.mp3','game/assets/dive/shark_trial/shark_trial.glb']:
        require(subprocess.run(['git','check-ignore','--quiet','--no-index',name]).returncode==0,name)
    for name in ['game/project.godot','game/main.tscn','game/export_presets.cfg',
                 'game/bin/.gdignore','game/scripts/main.gd','game/bin/WordListener.cs',
                 'game/bin/vosk/model/am/final.mdl','game/audio/cat/voice.json']:
        require(name in paths,name)
    forbidden=listing('ls-files','-ci','--exclude-standard')
    problems.extend(sorted(forbidden))
    sizes={}
    private=re.compile(rb'-----BEGIN (?:[A-Z]+ )*PRIVATE KEY-----|(?<![a-zA-Z0-9])(?:github_pat_|gh[pousr]_|sk-proj-|xox[baprs]-)[a-zA-Z0-9_-]{20,}|AKIA[A-Z0-9]{16}|(?i:(?:api[_-]?key|access[_-]?token|password|secret[_-]?key)\s*[:=]\s*["\x27][^"\x27\n]{8,})')
    for name in sorted(paths):
        p=Path(name)
        if p.is_symlink() or not p.is_file():
            problems.append(name)
            continue
        sizes[name]=p.stat().st_size
        require(sizes[name]<=100*1024**2,name)
        if name.endswith('.import'):require(name[:-7] in paths,name)
        if p.suffix in {'.md','.txt','.cfg','.gd','.gdshader','.godot','.tscn','.py','.cs','.json','.ps1','.bat','.html','.yml','.toml','.import','.ini','.xml','.sh','.tres','.gltf'}:
            require(not private.search(p.read_bytes()),'review possible credential in '+name)
    require(len({p.casefold() for p in paths})==len(paths),'case collision')
    top=max(sizes,key=sizes.get)
    print(len(paths),'working files,',sum(sizes.values()),'bytes. Largest:',top,sizes[top])
    print('Problems:',len(problems),*problems[:20],sep='\n')
    return int(bool(problems))
if __name__=='__main__':sys.exit(check())

