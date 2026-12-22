"""Pip, painted: 2D only, Grease Pencil strokes in Blender. Run headless (no window opens):

    blender -b --factory-startup -P tools/pip_paint.py -- <out_dir> [name]

The face is described as tone in 2D (light, sockets, eyes, mouth). Then it's painted the way a
painter blocks in a portrait: big strokes first, smaller and smaller ones where there's detail,
each stroke picking its colour from that spot and running along the face's contours, not across.
"""
import bpy, math, random, sys, os
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0] if argv else "paint_out")
ONLY = argv[1] if len(argv) > 1 else ""
os.makedirs(OUT, exist_ok=True)


def mix(a, b, t):
    t = max(0.0, min(1.0, t))
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def sstep(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def ell(x, y, cx, cy, rx, ry):
    return math.hypot((x - cx) / rx, (y - cy) / ry)


# ---------------------------------------------------------------- the faces, as tone

def mouth_line(u):
    """Lips at rest: a whisper of a dip in the middle, the corners tucked in just slightly."""
    return -0.52 + 0.005 * (1 - u * u) - 0.01 * max(0.0, abs(u) - 0.75)


EYE = [0.16, 0.115]  # eye opening (half width, half height); set per image


def haunted(x, y):
    """Looking up at you: drained skin, black-ringed sockets, pale eyes with a pinprick, a nose she
    shouldn't have, a small mouth turned down. (x right, y up, -1..1)"""
    bg = mix((0.04, 0.035, 0.045), (0.14, 0.10, 0.08), sstep(-0.2, 1.0, x - y * 0.5) * 0.6)
    d = ell(x, y, 0.0, -0.03, 0.84, 0.88)
    if d > 1.0:
        return bg
    lit = 1.0 - min(1.0, math.hypot(x * 0.95, y - 0.12) / 1.05)
    lit = lit ** 0.85 - sstep(0.78, 1.0, d) * 0.6
    c = mix((0.15, 0.10, 0.09), (0.88, 0.82, 0.76), lit)
    c = mix(c, (0.80, 0.62, 0.64), 0.12 * lit)  # a ghost of her pink
    for s in (-1, 1):
        ex, ey = s * 0.33, 0.06
        # brow shadow, heavy: the head's tipped down
        c = mix(c, (0.20, 0.14, 0.12), 0.75 * (1 - sstep(0.0, 1.0, ell(x, y, ex, ey + 0.2, 0.3, 0.09))))
        # the socket: black rings, bruised bags under
        c = mix(c, (0.09, 0.06, 0.055), 0.92 * (1 - sstep(0.55, 1.0, ell(x, y, ex, ey, EYE[0] + 0.11, EYE[1] + 0.095))))
        c = mix(c, (0.30, 0.17, 0.15), 0.6 * (1 - sstep(0.3, 1.0, ell(x, y, ex, ey - 0.2, 0.2, 0.07))))
        e = ell(x, y, ex, ey, EYE[0], EYE[1])
        if e < 1.0:
            r = math.hypot(x - ex, y - ey + 0.01)
            c = mix((0.86, 0.84, 0.78), (0.70, 0.66, 0.60), sstep(0.6, 1.0, e))  # the white, shadowed at the edge
            if r < 0.105:
                c = (0.93, 0.91, 0.86)  # iris: almost white. nothing in there
            if 0.088 < r < 0.108:
                c = (0.50, 0.48, 0.44)
            if r < 0.026:
                c = (0.02, 0.015, 0.015)  # a pinprick. on you.
            if y > ey + EYE[1] * math.sqrt(max(0.0, 1 - ((x - ex) / EYE[0]) ** 2)) - 0.03:
                c = (0.08, 0.05, 0.05)  # the upper lid, its line
    # nose: a light ridge, a shadow under, two dark holes
    c = mix(c, (0.95, 0.90, 0.84), 0.35 * (1 - sstep(0.0, 1.0, ell(x, y, 0.01, -0.12, 0.045, 0.17))))
    c = mix(c, (0.22, 0.14, 0.12), 0.6 * (1 - sstep(0.2, 1.0, ell(x, y, 0.0, -0.33, 0.16, 0.06))))
    for s in (-1, 1):
        c = mix(c, (0.05, 0.03, 0.03), 1 - sstep(0.5, 1.0, ell(x, y, s * 0.065, -0.3, 0.035, 0.02)))
    # mouth: small, closed, at rest. not a ruled line: lips meeting. it wavers a little, is
    # thickest in the middle and fades out at the corners (which tuck in, just slightly)
    u = x / 0.19
    if abs(u) < 1.2:
        line = mouth_line(u)
        fade = 1 - sstep(0.75, 1.2, abs(u))
        th = 0.004 + 0.011 * fade
        dist = abs(y - line)
        c = mix(c, (0.30, 0.18, 0.16), 0.45 * fade * (1 - sstep(0.0, 0.045, y - line)) * (1 if y > line else 0))  # upper lip, in shadow
        c = mix(c, (0.70, 0.56, 0.52), 0.4 * fade * (1 - sstep(0.01, 0.05, line - y)) * (1 if y < line else 0))  # lower lip catches light
        c = mix(c, (0.12, 0.06, 0.06), fade * (1 - sstep(th * 0.5, th, dist)))  # where they meet
        c = mix(c, (0.24, 0.16, 0.14), 0.4 * fade * (1 - sstep(0.0, 0.03, abs(y - line + 0.095))))  # under the lip
    return c


from mathutils import noise as mnoise


def cold(x, y):
    """The other stare: calm, level, unblinking. Lit warm and low from one side. The lids sit low
    over pale grey-blue eyes, the brow is flat and heavy. Nothing in the face at all."""
    bg = mix((0.035, 0.03, 0.035), (0.12, 0.08, 0.05), sstep(-0.6, 0.6, -x - y * 0.3) * 0.5)
    d = ell(x, y, 0.0, -0.03, 0.84, 0.88)
    if d > 1.0:
        return bg
    lit = 1.0 - min(1.0, math.hypot(x + 0.55, y + 0.05) / 1.45)  # the lamp: her right, low
    lit = lit ** 0.9 - sstep(0.8, 1.0, d) * 0.55
    c = mix((0.10, 0.07, 0.06), (0.90, 0.76, 0.62), lit)
    c = mix(c, (0.80, 0.60, 0.60), 0.1 * lit)
    for s in (-1, 1):
        ex, ey = s * 0.33, 0.04
        c = mix(c, (0.12, 0.08, 0.07), 0.85 * (1 - sstep(0.0, 1.0, ell(x, y, ex, ey + 0.13, 0.3, 0.08))))  # the brow, low
        c = mix(c, (0.22, 0.15, 0.12), 0.55 * (1 - sstep(0.4, 1.0, ell(x, y, ex, ey, 0.25, 0.16))))
        e = ell(x, y, ex, ey, 0.17, 0.09)
        if e < 1.0:
            r = math.hypot(x - ex, y - ey + 0.02)
            c = mix((0.80, 0.76, 0.70), (0.55, 0.50, 0.45), sstep(0.5, 1.0, e))
            if r < 0.085:
                c = mix((0.62, 0.72, 0.78), (0.40, 0.50, 0.57), r / 0.085)  # pale, cold
            if 0.072 < r < 0.088:
                c = (0.22, 0.27, 0.30)
            if r < 0.022:
                c = (0.02, 0.02, 0.02)
            if y > ey + 0.03:
                c = (0.16, 0.10, 0.09)  # the lid, low over the top of it
    c = mix(c, (0.95, 0.85, 0.74), 0.3 * (1 - sstep(0.0, 1.0, ell(x, y, -0.02, -0.14, 0.045, 0.17))))
    c = mix(c, (0.16, 0.10, 0.08), 0.6 * (1 - sstep(0.2, 1.0, ell(x, y, 0.02, -0.33, 0.16, 0.06))))
    for s in (-1, 1):
        c = mix(c, (0.05, 0.03, 0.03), 1 - sstep(0.5, 1.0, ell(x, y, s * 0.065, -0.3, 0.035, 0.02)))
    u = x / 0.19
    if abs(u) < 1.2:
        line = mouth_line(u)
        fade = 1 - sstep(0.75, 1.2, abs(u))
        c = mix(c, (0.26, 0.16, 0.13), 0.45 * fade * (1 - sstep(0.0, 0.045, y - line)) * (1 if y > line else 0))
        c = mix(c, (0.72, 0.56, 0.46), 0.4 * fade * (1 - sstep(0.01, 0.05, line - y)) * (1 if y < line else 0))
    return c


# ---------------------------------------------------------------- Pip's own faces
# Framed exactly like her 34px sprite: head centre (16.5, 17), radius 15.6 -> in -1..1 units:
HC = (-0.029, 0.0)
HR = 0.918
PEX = (-0.324, 0.294)   # eye centres x (pixels 11.5 and 22)
PEY = 0.03              # eye centre y (pixel 16.5)
PM = -0.41              # mouth (pixel 24)
PCHEEK = ((-0.56, -0.235), (0.5, -0.235))

PIP = {
    # eyes: open / closed / smile (^ ^); lid: how open; brow: worried lines; mouth: kind; blush
    "normal":  dict(eyes="open", lid=1.0, brow=False, mouth="w", blush=1.0),
    "blink":   dict(eyes="closed", lid=0.0, brow=False, mouth="w", blush=1.0),
    "happy":   dict(eyes="smile", lid=0.0, brow=False, mouth="smile", blush=1.15),
    "worried": dict(eyes="open", lid=1.0, brow=True, mouth="worried", blush=0.8),
    "blank":   dict(eyes="open", lid=1.0, brow=False, mouth="flat", blush=0.0),
    "sad":     dict(eyes="open", lid=0.8, brow=True, mouth="sad", blush=0.6, tear=True),
}


def pip_mouth(kind, u):
    if kind == "w":
        return PM + 0.016 * math.cos(u * 2 * math.pi)
    if kind == "worried":
        return PM + 0.012 - 0.03 * u * u
    if kind == "sad":
        return PM - 0.01 - 0.055 * u * u + 0.03
    return PM  # flat (and the top of the smile)


def pip_face(expr):
    f = PIP[expr]

    def tone(x, y):
        d = ell(x, y, HC[0], HC[1], HR, HR * 0.97)
        if d > 1.0:
            return None  # transparent: only her
        # her pink, lit from the top left like the sprite, a little reflected light at the bottom
        q = math.hypot(x + 0.38, y - 0.42) / 1.75
        lit = 1.0 - min(1.0, q * q * 1.3) - sstep(0.82, 1.0, d) * 0.45
        lit += 0.1 * sstep(0.8, 1.0, d) * sstep(0.2, 0.8, -y)  # bounce light along the bottom
        c = mix((0.46, 0.22, 0.29), (0.99, 0.80, 0.84), lit)
        mot = mnoise.noise(Vector((x * 5.0, y * 5.0, 1.7)))
        c = mix(c, (0.80, 0.50, 0.56), 0.12 * (mot + 0.5))  # skin isn't one colour
        for (cx, cy) in PCHEEK:
            c = mix(c, (0.96, 0.48, 0.58), 0.55 * f["blush"] * (1 - sstep(0.1, 1.0, ell(x, y, cx, cy, 0.17, 0.11))))
        for ex in PEX:
            ey = PEY
            c = mix(c, (0.62, 0.34, 0.42), 0.35 * (1 - sstep(0.4, 1.0, ell(x, y, ex, ey, 0.19, 0.23))))  # a soft socket
            if f["eyes"] != "open":
                continue
            top = 0.17 * f["lid"]
            e = ell(x, y, ex, ey - (0.17 - top) * 0.5, 0.125, (0.17 + top) * 0.5)
            if e < 1.0:
                r = math.hypot(x - ex, y - ey + 0.01)
                c = mix((0.96, 0.93, 0.91), (0.72, 0.62, 0.64), sstep(0.55, 1.0, e))
                if r < 0.105:
                    c = mix((0.17, 0.10, 0.13), (0.42, 0.28, 0.32), sstep(-0.03, 0.08, -(y - ey)))  # light pools low in the iris
                if 0.093 < r < 0.107:
                    c = (0.10, 0.05, 0.07)
                if r < 0.048:
                    c = (0.03, 0.015, 0.02)
                if y > ey + top - 0.022:
                    c = (0.20, 0.11, 0.15)  # the upper lid's line
        # mouth
        kind = f["mouth"]
        u = (x - HC[0]) / 0.17
        if kind == "smile":
            if abs(u) < 1.0:
                top_y = PM + 0.035 + 0.02 * u * u
                bot_y = PM + 0.035 - 0.12 * math.sqrt(max(0.0, 1 - u * u))
                if bot_y < y < top_y:
                    c = mix((0.30, 0.05, 0.09), (0.88, 0.42, 0.52), sstep(bot_y + 0.06, bot_y, y) * (1 - abs(u)))  # inside, the tongue low
        elif abs(u) < 1.2:
            line = pip_mouth(kind, u)
            fade = 1 - sstep(0.75, 1.2, abs(u))
            c = mix(c, (0.62, 0.30, 0.38), 0.4 * fade * (1 - sstep(0.0, 0.04, y - line)) * (1 if y > line else 0))
            c = mix(c, (1.0, 0.78, 0.80), 0.35 * fade * (1 - sstep(0.008, 0.045, line - y)) * (1 if y < line else 0))
        if f.get("tear"):
            tx = PEX[0] + 0.03
            if abs(x - tx - (PEY - 0.12 - y) * 0.08) < 0.016 and PEY - 0.36 < y < PEY - 0.12:
                c = mix(c, (0.85, 0.92, 1.0), 0.55)
        return c

    def finals():
        out = []
        lid = (0.18, 0.09, 0.13)
        for ex in PEX:
            if f["eyes"] == "open":
                out.append(([(ex - 0.025, PEY + 0.05), (ex - 0.035, PEY + 0.055), (ex - 0.042, PEY + 0.045)], 0.028, (1, 1, 1)))  # big catchlight
                out.append(([(ex + 0.045, PEY - 0.055), (ex + 0.05, PEY - 0.057)], 0.013, (0.75, 0.66, 0.82)))  # small one
            elif f["eyes"] == "closed":
                out.append(([(ex + (i / 8 - 0.5) * 0.2, PEY - 0.01 - 0.03 * math.sin(math.pi * i / 8)) for i in range(9)], 0.011, lid))
            else:  # smile: ^ ^
                out.append(([(ex + (i / 8 - 0.5) * 0.22, PEY - 0.02 + 0.05 * math.sin(math.pi * i / 8)) for i in range(9)], 0.012, lid))
            if f["brow"]:
                s = -1 if ex < HC[0] else 1
                out.append(([(ex - s * 0.07, PEY + 0.27), (ex, PEY + 0.24), (ex + s * 0.07, PEY + 0.21)], 0.011, lid))
        ring = [(HC[0] + HR * 0.985 * math.cos(a), HC[1] + HR * 0.97 * 0.985 * math.sin(a)) for a in [i / 72 * 2 * math.pi for i in range(73)]]
        out.append((ring, 0.022, (0.40, 0.17, 0.24)))  # her outline, painted
        kind = f["mouth"]
        if kind == "smile":
            out.append(([(HC[0] + u * 0.17, PM + 0.035 + 0.02 * u * u) for u in [i / 12 * 2 - 1 for i in range(13)]], 0.009, (0.22, 0.05, 0.09)))
        else:
            w = 1.1
            out.append(([(HC[0] + u * 0.17, pip_mouth(kind, u)) for u in [i / 20 * 2 * w - w for i in range(21)]], 0.008, lid))
        return out

    tone.__name__ = "pip_" + expr
    return tone, finals()


def stare_finals(name):
    pts = [(u * 0.19, mouth_line(u)) for u in [i / 20.0 * 2.2 - 1.1 for i in range(21)]]
    out = [(pts, 0.0085, (0.13, 0.07, 0.07))]
    if name == "haunted":
        for ex in (-0.33, 0.33):
            out.append(([(ex - 0.009, 0.05), (ex, 0.0505), (ex + 0.009, 0.05)], 0.03, (0.02, 0.015, 0.015)))
            out.append(([(ex + 0.03 - 0.004, 0.09), (ex + 0.03 + 0.004, 0.09)], 0.014, (1, 1, 1)))
    return out


# ---------------------------------------------------------------- painting

def lum(c):
    return 0.0 if c is None else 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]


def paint(tone, finals, seed=7, inside=None):
    rnd = random.Random(seed)
    gp = bpy.data.grease_pencils.new("paint")
    mat = bpy.data.materials.new("brush")
    bpy.data.materials.create_gpencil_data(mat)
    mat.grease_pencil.show_stroke = True
    mat.grease_pencil.show_fill = False
    mat.grease_pencil.color = (1, 1, 1, 1)
    gp.materials.append(mat)
    base = bpy.data.materials.new("base")  # the underpainting: solid, so no gaps show through
    bpy.data.materials.create_gpencil_data(base)
    base.grease_pencil.show_stroke = False
    base.grease_pencil.show_fill = True
    base.grease_pencil.fill_color = (1, 1, 1, 1)
    gp.materials.append(base)
    ob = bpy.data.objects.new("paint", gp)
    bpy.context.scene.collection.objects.link(ob)
    layer = gp.layers.new("canvas")
    try:
        layer.use_lights = False  # paint is paint: not lit by the scene
    except Exception:
        pass
    dr = layer.frames.new(0).drawing

    def grad(x, y, h=0.01):
        gx = lum(tone(x + h, y)) - lum(tone(x - h, y))
        gy = lum(tone(x, y + h)) - lum(tone(x, y - h))
        return gx / (2 * h), gy / (2 * h)

    passes = [(0.075, 0.055, 0.0, 5), (0.038, 0.03, 0.0, 5), (0.018, 0.016, 0.9, 4), (0.008, 0.008, 3.0, 3)]
    strokes = []
    for (rad, step, need, npts) in passes:
        cells = []
        y = -1.0
        while y <= 1.0:
            x = -1.0
            while x <= 1.0:
                cells.append((x + rnd.uniform(-step, step) * 0.5, y + rnd.uniform(-step, step) * 0.5))
                x += step
            y += step
        rnd.shuffle(cells)
        for (x, y) in cells:
            c = tone(x, y)
            if c is None:
                continue
            gx, gy = grad(x, y)
            g = math.hypot(gx, gy)
            if g < need:
                continue
            if g > 0.05:
                dx, dy = -gy / g, gx / g
            else:
                a = math.radians(rnd.uniform(15, 40))
                dx, dy = math.cos(a), math.sin(a)
            j = rnd.uniform(-0.045, 0.045)
            c = tuple(max(0.0, min(1.0, v + j + rnd.uniform(-0.015, 0.015))) for v in c)
            ln = rad * rnd.uniform(2.2, 3.6)
            bend = rnd.uniform(-0.25, 0.25)
            pts = []
            for k in range(npts):
                t = k / (npts - 1) - 0.5
                pts.append((x + dx * ln * t - dy * ln * bend * (t * t - 0.25), y + dy * ln * t + dx * ln * bend * (t * t - 0.25)))
            strokes.append((pts, rad * rnd.uniform(0.85, 1.15), c))
    under = None
    if inside:
        mid = tone(HC[0], HC[1])
        under = [(HC[0] + HR * 0.99 * math.cos(a), HC[1] + HR * 0.97 * 0.99 * math.sin(a)) for a in [i / 96 * 2 * math.pi for i in range(96)]]
        strokes.insert(0, (under, 0.001, mid))
    strokes += finals  # last: the marks that must be exact (pupils, catchlights, lids, the mouth)
    dr.add_strokes([len(s[0]) for s in strokes])
    for i, (pts, rad, c) in enumerate(strokes):
        st = dr.strokes[i]
        st.softness = 0.35
        if i == 0 and under:
            st.material_index = 1
            st.cyclic = True
            st.fill_color = (c[0] ** 2.2 * 0.85, c[1] ** 2.2 * 0.85, c[2] ** 2.2 * 0.85, 1.0)
            st.fill_opacity = 1.0
        n = len(pts)
        for k, (px, py) in enumerate(pts):
            p = st.points[k]
            p.position = Vector((px, 0.0, py))
            p.radius = rad * (0.55 + 0.45 * math.sin(math.pi * (k + 0.5) / n))  # a brush lifts at its ends
            if inside and 0 < i < len(strokes) - len(finals):
                p.radius = min(p.radius, max(0.0005, inside(px, py)))  # never past her edge
            p.opacity = 0.92
            p.vertex_color = (c[0] ** 2.2, c[1] ** 2.2, c[2] ** 2.2, 1.0)  # (Blender wants linear)
    return len(strokes)


def render(name, tone, finals, size, transparent):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = size
    sc.render.resolution_y = size
    sc.render.film_transparent = transparent
    sc.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.new("w")
    sc.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.04, 0.035, 0.045, 1)
    cd = bpy.data.cameras.new("cam")
    cd.type = "ORTHO"
    cd.ortho_scale = 2.0
    cam = bpy.data.objects.new("cam", cd)
    sc.collection.objects.link(cam)
    cam.location = (0, -5, 0)
    cam.rotation_euler = (math.radians(90), 0, 0)
    sc.camera = cam
    n = paint(tone, finals, inside=(lambda x, y: (1.0 - ell(x, y, HC[0], HC[1], HR, HR * 0.97)) * HR) if transparent else None)
    sc.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    if transparent:
        _solid_inside(sc.render.filepath, tone, size)
    print("PAINTED", name, n, "strokes", flush=True)


def _solid_inside(path, tone, size):
    """Under the paint, a solid base coat: any gap between strokes inside her shows the base colour
    of that spot, never the background. (Her edge keeps its soft alpha.)"""
    import numpy as np
    img = bpy.data.images.load(path)
    px = np.array(img.pixels[:], dtype=np.float32).reshape(size, size, 4)
    for j in range(size):
        y = (j + 0.5) / size * 2.0 - 1.0  # (Blender's rows go bottom-up)
        for i in range(size):
            x = (i + 0.5) / size * 2.0 - 1.0
            if ell(x, y, HC[0], HC[1], HR, HR * 0.97) > 0.965:
                continue
            a = px[j, i, 3]
            if a >= 0.999:
                continue
            b = tone(x, y)
            if b is None:
                continue
            px[j, i, :3] = px[j, i, :3] * a + np.array(b, dtype=np.float32) * (1.0 - a)
            px[j, i, 3] = 1.0
    img.pixels[:] = px.ravel()
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()


EYE[0], EYE[1] = 0.2, 0.2  # (chosen: the widest round eyes)
JOBS = [("stare_haunted", haunted, stare_finals("haunted"), 576, False),
        ("stare_cold", cold, stare_finals("cold"), 576, False)]
for k in PIP:
    t, fin = pip_face(k)
    JOBS.append(("pip_" + k, t, fin, 272, True))
for (name, tone, fin, size, tr) in JOBS:
    if ONLY and ONLY != name:
        continue
    render(name, tone, fin, size, tr)
print("PIP_PAINT_DONE", flush=True)
