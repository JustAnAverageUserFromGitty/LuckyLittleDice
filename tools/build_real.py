"""What makes skin and clothes look like something: a scanned weave for four kinds of cloth (Poly Haven, CC0), the blotches of real skin
(MakeHuman's old man, CC0), and the fine net of lines and pores that all skin has, computed.
Run:  python -I tools/build_real.py <project> <folder of the Poly Haven surfaces> <MakeHuman system.zip>
Out:  game/assets/people/real/*.jpg|png, with import settings for 3D"""
import sys, os, io, zipfile
import numpy as np
from PIL import Image
ROOT, PH, MH = sys.argv[1:4]; OUT = ROOT+'/game/assets/people/real/'; os.makedirs(OUT, exist_ok=True)
def imp(n, normal):
    p = OUT+n+'.import'
    if os.path.exists(p): return
    s = {'compress/mode': 2, 'compress/high_quality': 'false', 'compress/lossy_quality': .7, 'compress/hdr_compression': 1, 'compress/normal_map': 1 if normal else 2, 'compress/channel_pack': 0, 'mipmaps/generate': 'true', 'mipmaps/limit': -1, 'roughness/mode': 0, 'roughness/src_normal': '""', 'process/fix_alpha_border': 'false', 'process/premult_alpha': 'false', 'process/normal_map_invert_y': 'false', 'process/hdr_as_srgb': 'false', 'process/hdr_clamp_exposure': 'false', 'process/size_limit': 0, 'detect_3d/compress_to': 1}
    open(p, 'w', newline='\n').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://assets/people/real/%s"\n\n[params]\n\n' % n+''.join('%s=%s\n' % q for q in s.items()))
def save(n, a, normal=False): Image.fromarray(np.clip(a, 0, 255).astype('u1')).save(OUT+n, quality=93); imp(n, normal); print(n, os.path.getsize(OUT+n)//1024, 'KB')
def soft(a, r):
    """a blur that goes round the edges of the tile"""
    f = np.fft.fftfreq(a.shape[0])[:, None]**2+np.fft.rfftfreq(a.shape[1])[None]**2; return np.fft.irfft2(np.fft.rfft2(a, axes=(0, 1))*np.exp(-2*np.pi**2*r*r*(f[..., None] if a.ndim == 3 else f)), a.shape[:2], axes=(0, 1))
def tile(a, m=.22):
    """the picture runs over its own edges"""
    n = a.shape[0]; k = int(n*m); w = np.linspace(0, 1, k); w = w*w*(3-2*w); b = a[:n-k].astype(float).copy(); b[:k] = a[:k]*w[:, None, None]+a[n-k:]*(1-w)[:, None, None]; a = b; c = a[:, :n-k].copy(); c[:, :k] = a[:, :k]*w[None, :, None]+a[:, n-k:]*(1-w)[None, :, None]; return c
# cloth: only how light it is against its own mean, because every piece has a colour of its own
for n, src in (('jersey', 'cotton_jersey'), ('shirt', 'rough_linen'), ('denim', 'denim_fabric_05'), ('wool', 'caban')):
    d = PH+'/'+src+'/'+src; a = np.asarray(Image.open(d+'_nor_gl_2k.jpg').convert('RGB').resize((1024, 1024), Image.LANCZOS)); save(n+'_n.jpg', a, True)
    a = np.asarray(Image.open(d+'_diff_2k.jpg').convert('L').resize((1024, 1024), Image.LANCZOS)).astype(float); a = a/np.maximum(soft(a, 60), 1); a = .5+(a-a.mean())*min(1.3, .13/max(a.std(), 1e-3)); save(n+'_d.jpg', a*255)
# skin: the shoulder and chest of the old man
a = Image.open(io.BytesIO(zipfile.ZipFile(MH).read('skins/old_caucasian_male/old_lightskinned_male_diffuse.png'))).convert('RGB').crop((640, 160, 1000, 400)); a = np.asarray(a.resize((1080, 720), Image.LANCZOS)).astype(float)[:720, 180:900]; a = tile(a); lo = np.stack([soft(a[..., k], 70) for k in range(3)], -1); r = a/np.maximum(lo, 1); r = .5+(r-r.mean((0, 1)))*1.9; save('skin_d.jpg', np.asarray(Image.fromarray(np.clip(r*255, 0, 255).astype('u1')).resize((1024, 1024), Image.LANCZOS)))
# the net: every spot of skin is a small island with furrows round it, and where furrows meet there is a pore
S, C = 1024, 64; rng = np.random.default_rng(5); jit = rng.random((C, C, 2)); lift = rng.random((C, C)); y, x = np.mgrid[0:S, 0:S]/S*C; cy, cx = y.astype(int), x.astype(int); D = []
for dy in (-1, 0, 1):
    for dx in (-1, 0, 1): j = jit[(cy+dy) % C, (cx+dx) % C]; D.append(np.hypot((cy+dy+j[..., 0]-y)*.8, cx+dx+j[..., 1]-x))
D = np.sort(np.stack(D), 0); furrow = np.clip((D[1]-D[0])/.22, 0, 1); pore = np.clip((D[2]-D[0])/.16, 0, 1); H = furrow**.6*.55+pore*.45; H = soft(H, 1.1)+.55*soft(rng.random((S, S)), 9)*6
gy = (np.roll(H, -1, 0)-np.roll(H, 1, 0))*1.0; gx = (np.roll(H, -1, 1)-np.roll(H, 1, 1))*1.0; n = np.stack([-gx, gy, np.ones_like(H)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); save('skin_n.png', (n*.5+.5)*255, True)
