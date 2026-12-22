from pathlib import Path
import sys,wave
D=Path('.wipe-check/core/trailer')
sys.path.insert(0,str(D/'lib'))
from piper import PiperVoice,SynthesisConfig
model=PiperVoice.load(D/'lj.onnx')
for i,(text,speed) in enumerate([("Hello! This is Pip!",1.06),("Hewwo!",1.14),("And these are his friends!",.96),("Slow and steady, everyone.",.84),("Let's beat our high score!",.98),("Everything in its right place!",.81),("Woof! Woof!",.83),("I'll try my best!",1.02),("They'll help you throughout your run!",.91)]):
    with wave.open(str(D/f'v{i}.wav'),'wb') as w:
        model.synthesize_wav(text,w,SynthesisConfig(length_scale=speed,noise_scale=.49,noise_w_scale=.5))
        print(i,w.getnframes()/w.getframerate())
