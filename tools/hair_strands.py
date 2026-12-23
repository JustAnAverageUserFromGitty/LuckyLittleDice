"""The strands of the MakeHuman hairstyles (CC0) as one plain picture each: how light every strand is, without a colour, and where there is hair at all.
The colour is given in the game (people_hair.gdshader). Run:  python tools/hair_strands.py <folder with *_diffuse.png> <project>
"""
import sys, os, numpy as np
from PIL import Image
src, root = sys.argv[1:3]; out = os.path.join(root, 'game/assets/people/hair'); os.makedirs(out, exist_ok=True)
for style, size in dict(short01=1024, short02=1024, short04=1024, braid01=1024, bob01=1024, bob02=1024, long01=1024, ponytail01=1024).items():
    im = Image.open(os.path.join(src, style+'_diffuse.png')).convert('RGBA'); a = np.asarray(im, np.float32)/255; l = (a[..., :3]@np.array([.3, .59, .11], np.float32))**.8; w = a[..., 3]
    def soft(x, r):                                         # three plain averages one after the other are as good as a round one
        for ax in (0, 1, 0, 1, 0, 1): n = 2*r+1; c = np.cumsum(np.pad(x, [(r+1, r) if i == ax else (0, 0) for i in (0, 1)], 'edge').astype(np.float64), ax); x = ((np.take(c, range(n, c.shape[ax]), ax)-np.take(c, range(0, c.shape[ax]-n), ax))/n).astype(np.float32)
        return x
    broad = soft(l*w, 60)/np.maximum(soft(w, 60), 1e-3); fine = l/np.maximum(broad, .02); m = fine[w > .5].mean(); fine = fine/m; spread = np.sqrt(np.maximum(soft((fine-1)**2*w, 40)/np.maximum(soft(w, 40), 1e-3), 1e-5)); fine = 1+(fine-1)*np.minimum(1, .19/spread)   # as calm everywhere
    whole = broad/broad[w > .5].mean()                      # a painted shine or a dyed end is mostly taken out: the light in the room does that
    k = np.clip(.5*(1+(fine-1)*.75)*whole**.25, 0, 1); g = soft(k*w, 4)/np.maximum(soft(w, 4), 1e-3); k = np.where(w > .02, k, g)  # nothing dark at the edges
    r = Image.merge('LA', [Image.fromarray((x*255).astype(np.uint8)).resize((size, size), Image.LANCZOS) for x in (k, w)]); r.save(os.path.join(out, style+'.png'), optimize=True); print(style, os.path.getsize(os.path.join(out, style+'.png'))//1000, 'KB', 'mean', round(float(k[w > .5].mean()), 2), 'covered', round(float((w > .5).mean()), 2))
