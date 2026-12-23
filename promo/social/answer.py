"""Somebody sent a sound? This makes the answer: their sound, slower, deeper, then the monster. About 13 seconds, 1080 x 1920.
  python promo/social/answer.py "C:/path/to/their-sound.m4a" "A FRIDGE"          any sound or video file; the loudest part is used
The film lands beside this file as answer-a-fridge.mp4. Ask the sender before posting it."""
import os, subprocess, sys
from pathlib import Path
if len(sys.argv) < 3: sys.exit(__doc__)
f = Path(sys.argv[1]).resolve()
if not f.is_file(): sys.exit('No file there: %s' % f)
os.chdir(Path(__file__).resolve().parents[2])
sys.exit(subprocess.run([sys.executable, 'promo/social/funny.py', 'promo/social', 'game/audio/voice/raw', 'promo/social/art', 'yours', str(f), sys.argv[2]]).returncode)
