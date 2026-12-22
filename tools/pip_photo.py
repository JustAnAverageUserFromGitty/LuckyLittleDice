"""Pip, photographed. Run headless (no window ever opens):

    blender -b --factory-startup -P tools/pip_photo.py -- <out_dir> [only_name]

Builds Pip's round head as a real object (flesh that light passes into, pores, wet eyes with real
lids, lips) and renders:
  pip_<expr>.png   272x272, for every face the game uses (normal, blink, happy, worried, blank, sad),
                   framed exactly like the 34px pixel sprite (head centre, eyes and mouth on the
                   same spots) so the game can slide from pixel art to photo, stage by stage.
  stare_cold.png, stare_haunted.png   576x576, the two death stares.
Everything is procedural: no downloaded models or textures.
"""
import bpy, bmesh, math, sys, os
from mathutils import Vector, Matrix, noise

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0] if argv else "photo_out")
ONLY = argv[1] if len(argv) > 1 else ""
os.makedirs(OUT, exist_ok=True)

# Sprite layout (34px): head centre (16.5, 17), radius 15.6. In head units (radius 1):
EYE_X = 0.335          # eyes at x 11.5 and 22 -> about -0.32 / +0.35
EYE_Z = 0.03           # eye centre height (image y 16.5 -> just above the middle)
MOUTH_Z = -0.45        # mouth at image y 24
CHEEK = (0.6, -0.27)
ORTHO = 2.0 * 17.0 / 15.6  # the camera sees exactly what the 34px sprite holds


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def node(nt, kind, loc=(0, 0), **inputs):
    n = nt.nodes.new(kind)
    n.location = loc
    for k, v in inputs.items():
        if k in n.inputs:
            n.inputs[k].default_value = v
    return n


def pset(n, names, v):
    """Set the first input that exists (names differ across Blender versions)."""
    for nm in names:
        if nm in n.inputs:
            n.inputs[nm].default_value = v
            return


# ---------------------------------------------------------------- materials

def skin_mat(stare=""):
    m = bpy.data.materials.new("skin")
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = node(nt, "ShaderNodeOutputMaterial", (900, 0))
    bsdf = node(nt, "ShaderNodeBsdfPrincipled", (600, 0))
    nt.links.new(bsdf.outputs[0], out.inputs[0])
    tc = node(nt, "ShaderNodeTexCoord", (-900, 0))
    # mottled skin: big soft blotches + fine freckling
    big = node(nt, "ShaderNodeTexNoise", (-600, 200))
    pset(big, ["Scale"], 3.5); pset(big, ["Detail"], 6.0)
    fine = node(nt, "ShaderNodeTexNoise", (-600, -100))
    pset(fine, ["Scale"], 60.0); pset(fine, ["Detail"], 8.0)
    nt.links.new(tc.outputs["Object"], big.inputs["Vector"])
    nt.links.new(tc.outputs["Object"], fine.inputs["Vector"])
    ramp = node(nt, "ShaderNodeValToRGB", (-300, 200))
    base = (0.74, 0.44, 0.46, 1) if not stare else (0.58, 0.45, 0.42, 1)
    ramp.color_ramp.elements[0].color = (0.52, 0.24, 0.28, 1) if not stare else (0.38, 0.27, 0.25, 1)
    ramp.color_ramp.elements[1].color = base
    nt.links.new(big.outputs["Fac"], ramp.inputs["Fac"])
    mix = node(nt, "ShaderNodeMix", (0, 200))
    mix.data_type = "RGBA"
    mix.blend_type = "MULTIPLY"
    pset(mix, ["Factor"], 0.3)
    nt.links.new(ramp.outputs["Color"], mix.inputs[6])
    nt.links.new(fine.outputs["Color"], mix.inputs[7])
    # vertex colour carries painted detail (blush, dark sockets, lips)
    vc = node(nt, "ShaderNodeVertexColor", (0, -100))
    vc.layer_name = "paint"
    mul = node(nt, "ShaderNodeMix", (300, 100))
    mul.data_type = "RGBA"
    mul.blend_type = "MULTIPLY"
    pset(mul, ["Factor"], 1.0)
    nt.links.new(mix.outputs[2], mul.inputs[6])
    nt.links.new(vc.outputs["Color"], mul.inputs[7])
    nt.links.new(mul.outputs[2], bsdf.inputs["Base Color"])
    pset(bsdf, ["Subsurface Weight", "Subsurface"], 0.35)
    pset(bsdf, ["Subsurface Radius"], (0.9, 0.35, 0.2))
    pset(bsdf, ["Subsurface Scale"], 0.06)
    pset(bsdf, ["Roughness"], 0.42)
    pset(bsdf, ["Specular IOR Level", "Specular"], 0.45)
    # pores and fine wrinkles
    pores = node(nt, "ShaderNodeTexVoronoi", (-300, -300))
    pset(pores, ["Scale"], 180.0)
    nt.links.new(tc.outputs["Object"], pores.inputs["Vector"])
    bump = node(nt, "ShaderNodeBump", (300, -300))
    pset(bump, ["Strength"], 0.4)
    pset(bump, ["Distance"], 0.004)
    nt.links.new(pores.outputs["Distance"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return m


def eye_mat(er=0.17, pupil=0.2, iris_col=(0.16, 0.10, 0.06), veins=0.25, pale=False):
    m = bpy.data.materials.new("eye")
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = node(nt, "ShaderNodeOutputMaterial", (900, 0))
    bsdf = node(nt, "ShaderNodeBsdfPrincipled", (600, 0))
    nt.links.new(bsdf.outputs[0], out.inputs[0])
    tc = node(nt, "ShaderNodeTexCoord", (-1000, 0))
    sep = node(nt, "ShaderNodeSeparateXYZ", (-800, 0))
    nt.links.new(tc.outputs["Object"], sep.inputs[0])
    # distance from the front pole (the eye looks down local -Y)
    xz = node(nt, "ShaderNodeCombineXYZ", (-600, 0))
    nt.links.new(sep.outputs["X"], xz.inputs["X"])
    nt.links.new(sep.outputs["Z"], xz.inputs["Y"])
    ln = node(nt, "ShaderNodeVectorMath", (-400, 0))
    ln.operation = "LENGTH"
    nt.links.new(xz.outputs[0], ln.inputs[0])
    dv = node(nt, "ShaderNodeMath", (-280, 0))
    dv.operation = "DIVIDE"
    dv.inputs[1].default_value = er  # eyeball radius: 0 at the front pole, 1 at the side
    nt.links.new(ln.outputs["Value"], dv.inputs[0])
    ramp = node(nt, "ShaderNodeValToRGB", (-150, 0))
    nt.links.new(dv.outputs["Value"], ramp.inputs["Fac"])
    els = ramp.color_ramp.elements
    iris_r = 0.55
    els[0].position = 0.0
    els[0].color = (0.005, 0.004, 0.004, 1)
    els[1].position = iris_r + 0.04
    els[1].color = (0.86, 0.82, 0.78, 1)
    e = els.new(pupil); e.color = (0.01, 0.008, 0.008, 1)
    ic = (0.75, 0.73, 0.68) if pale else iris_col
    e = els.new(pupil + 0.02); e.color = (*[c * 0.6 for c in ic], 1)
    e = els.new(iris_r * 0.75); e.color = (*ic, 1)
    e = els.new(iris_r); e.color = (*[c * 0.35 for c in ic], 1)  # limbal ring
    # iris fibres
    fib = node(nt, "ShaderNodeTexNoise", (-400, -250))
    pset(fib, ["Scale"], 40.0)
    nt.links.new(tc.outputs["Object"], fib.inputs["Vector"])
    mixf = node(nt, "ShaderNodeMix", (150, 0))
    mixf.data_type = "RGBA"; mixf.blend_type = "OVERLAY"
    pset(mixf, ["Factor"], 0.35)
    nt.links.new(ramp.outputs["Color"], mixf.inputs[6])
    nt.links.new(fib.outputs["Color"], mixf.inputs[7])
    # red veins toward the edge of the white
    vn = node(nt, "ShaderNodeTexNoise", (-150, -300))
    pset(vn, ["Scale"], 14.0); pset(vn, ["Detail"], 10.0); pset(vn, ["Distortion"], 2.0)
    nt.links.new(tc.outputs["Object"], vn.inputs["Vector"])
    vr = node(nt, "ShaderNodeValToRGB", (100, -300))
    vr.color_ramp.elements[0].position = 0.5
    vr.color_ramp.elements[0].color = (1, 1, 1, 1)
    vr.color_ramp.elements[1].position = 0.56
    vr.color_ramp.elements[1].color = (1, 0.45, 0.45, 1)
    nt.links.new(vn.outputs["Fac"], vr.inputs["Fac"])
    mv = node(nt, "ShaderNodeMix", (400, -100))
    mv.data_type = "RGBA"; mv.blend_type = "MULTIPLY"
    pset(mv, ["Factor"], veins)
    nt.links.new(mixf.outputs[2], mv.inputs[6])
    nt.links.new(vr.outputs["Color"], mv.inputs[7])
    nt.links.new(mv.outputs[2], bsdf.inputs["Base Color"])
    pset(bsdf, ["Roughness"], 0.3)
    pset(bsdf, ["Subsurface Weight", "Subsurface"], 0.1)
    pset(bsdf, ["Coat Weight", "Clearcoat"], 1.0)
    pset(bsdf, ["Coat Roughness", "Clearcoat Roughness"], 0.02)
    pset(bsdf, ["Coat IOR"], 1.376)
    return m


def glass_mat():
    m = bpy.data.materials.new("cornea")
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    pset(b, ["Base Color"], (1, 1, 1, 1))
    pset(b, ["Transmission Weight", "Transmission"], 1.0)
    pset(b, ["Roughness"], 0.0)
    pset(b, ["IOR"], 1.376)
    pset(b, ["Coat Weight", "Clearcoat"], 0.0)
    try:
        m.blend_method = "HASHED"
    except Exception:
        pass
    return m


def flat_mat(name, col, rough=0.6, emit=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    pset(b, ["Base Color"], (*col, 1))
    pset(b, ["Roughness"], rough)
    pset(b, ["Subsurface Weight", "Subsurface"], 0.2)
    return m


# ---------------------------------------------------------------- the head

def smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def g2(dx, dz, sx, sz):
    return math.exp(-((dx / sx) ** 2 + (dz / sz) ** 2))


def build_head(f):
    """f: the face. Keys: lid_top (0 shut..1 wide), lid_bot, lid_curve (happy squint), brow (+ up,
    - down), brow_in (worried: inner ends up), mouth ('w','smile','flat','down','open'), sunk
    (socket depth), nose (0..1), blush, tear."""
    bpy.ops.mesh.primitive_uv_sphere_add(segments=320, ring_count=160, radius=1.0)
    head = bpy.context.object
    head.name = "head"
    me = head.data
    bm = bmesh.new()
    bm.from_mesh(me)
    kill = []
    for v in bm.verts:
        p = v.co.copy()
        n = p.normalized()
        x, y, z = n.x, n.y, n.z
        if y > 0.2:
            v.co = n * 1.0
            continue
        d = 0.0
        for s in (-1, 1):
            ex = s * EYE_X
            dx = x - ex
            dz = z - EYE_Z
            # socket: sunk in around the eye
            d -= f["sunk"] * g2(dx, dz, 0.2, 0.17)
            # brow ridge above
            bz = EYE_Z + 0.2 + 0.05 * f["brow"] + (0.07 * f["brow_in"] * (1 - abs(dx + s * 0.1) / 0.25) if abs(dx) < 0.25 else 0)
            d += 0.05 * g2(dx, z - bz, 0.2, 0.05)
            # lids: the opening is an almond; the rim bulges a little
            top = EYE_Z + 0.14 * f["lid_top"]
            bot = EYE_Z - 0.12 * f["lid_bot"]
            curve = f.get("lid_curve", 0.0)
            w = 0.15
            u = dx / w
            if abs(u) < 1.0:
                shape = math.sqrt(max(0.0, 1 - u * u))
                t_edge = EYE_Z + (top - EYE_Z) * shape + curve * 0.05 * (1 - u * u)
                b_edge = EYE_Z - (EYE_Z - bot) * shape + curve * 0.06 * (1 - u * u)
                if b_edge < z < t_edge and t_edge - b_edge > 0.012:
                    kill.append(v)
                # lid rims: soft bulge just outside the opening
                dt = z - t_edge
                db = b_edge - z
                if 0 <= dt < 0.06:
                    d += 0.018 * (1 - dt / 0.06) * shape
                if 0 <= db < 0.05:
                    d += 0.012 * (1 - db / 0.05) * shape
            # cheeks round out
            d += 0.03 * g2(x - s * CHEEK[0], z - CHEEK[1], 0.2, 0.15)
        # the nose she shouldn't have: a soft ridge, a tip, two nostrils
        nz = f["nose"]
        if nz > 0:
            d += 0.06 * nz * g2(x, z + 0.18, 0.07, 0.1)
            d += 0.02 * nz * g2(x, z + 0.05, 0.04, 0.15)
            for s in (-1, 1):
                d -= 0.03 * nz * g2(x - s * 0.045, z + 0.25, 0.025, 0.018)
        # mouth
        mz = MOUTH_Z
        mw = 0.17
        mk = f["mouth"]
        if abs(x) < mw * 1.3:
            u = x / mw
            if mk == "smile":
                line = mz + 0.06 * u * u
                if abs(u) < 1 and line - 0.0 > z > mz - 0.09 * math.sqrt(max(0, 1 - u * u)):
                    kill.append(v)
            elif mk == "open":
                if (u * u + ((z - mz) / 0.08) ** 2) < 1:
                    kill.append(v)
            else:
                if mk == "w":
                    line = mz + 0.025 * math.cos(u * 2 * math.pi) * (1 if abs(u) < 1 else 0)
                elif mk == "down":
                    line = mz - 0.045 * u * u
                elif mk == "worried":
                    line = mz + 0.01 - 0.03 * u * u
                else:
                    line = mz
                if abs(u) < 1:
                    dz = z - line
                    d -= 0.03 * g2(0, dz, 1, 0.012) * (1 - u * u)  # the lip line, pressed in
                    d += 0.025 * g2(0, dz - 0.035, 1, 0.025) * (1 - u * u) ** 0.5  # upper lip
                    d += 0.03 * g2(0, dz + 0.045, 1, 0.03) * (1 - u * u) ** 0.5  # lower lip
        # skin: tiny lumps, nothing is perfectly round
        d += 0.0025 * noise.noise(n * 14.0)
        v.co = n * (1.0 + d)
    bmesh.ops.delete(bm, geom=list(set(kill)), context="VERTS")
    # paint: blush, lips, the dark of the sockets
    col = bm.loops.layers.color.new("paint")
    for face in bm.faces:
        for lp in face.loops:
            n = lp.vert.co.normalized()
            x, z = n.x, n.z
            c = Vector((1.0, 1.0, 1.0))
            for s in (-1, 1):
                k = g2(x - s * CHEEK[0], z - CHEEK[1], 0.14, 0.1) * f["blush"]
                c = c.lerp(Vector((1.0, 0.55, 0.6)), k * 0.7)
                sk = g2(x - s * EYE_X, z - EYE_Z, 0.2, 0.16) * f["dark"]
                c = c.lerp(Vector((0.25, 0.16, 0.16)), sk)
                if f.get("tear") and s == -1:
                    tz = z - (EYE_Z - 0.12)
                    if -0.25 < tz < 0 and abs(x - (-EYE_X + 0.04)) < 0.012:
                        c = c * 0.75
            k = g2(x, (z - MOUTH_Z) / 2.2, 0.17, 0.04)
            c = c.lerp(Vector((0.85, 0.45, 0.48)), k * 0.6)
            lp[col] = (c.x, c.y, c.z, 1.0)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = True
    mod = head.modifiers.new("sub", "SUBSURF")
    mod.levels = 1
    mod.render_levels = 1
    head.scale = (1.0, 1.0, 0.97)
    head.data.materials.append(skin_mat(f.get("stare", "")))
    # behind the holes: the eyes, and a wet dark mouth
    for s in (-1, 1):
        ex = s * EYE_X
        ez = EYE_Z
        er = f.get("eye_r", 0.17)
        sn = Vector((ex, -math.sqrt(max(0.0, 1 - ex * ex - ez * ez)), ez)).normalized()
        ec = sn * (1.0 - f["sunk"] - er - 0.02)  # below the socket's dip: nothing pokes through
        ey = ec.y
        bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32, radius=er, location=ec)
        eye = bpy.context.object
        bpy.ops.object.shade_smooth()
        # behind and around it: wet, dark-red inner lid, so a gap is flesh, never a hole
        bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, radius=er + 0.05, location=ec - sn * 0.065)
        lin = bpy.context.object
        bpy.ops.object.shade_smooth()
        lin.data.materials.append(flat_mat("inner_lid", (0.42, 0.12, 0.13), 0.18))
        eye.rotation_euler = (math.radians(f.get("look_up", 0.0)), 0, math.atan2(sn.x, -sn.y) * 0.0)
        eye.data.materials.append(eye_mat(er, f.get("pupil", 0.2), f.get("iris", (0.16, 0.10, 0.06)), f.get("veins", 0.25), f.get("pale", False)))
        # the eyeball's own frame: local -Y looks at the camera; tilt to look up
        if f.get("tear") and s == -1:
            bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=0.018, location=(ex + 0.04, ey - 0.06, ez - 0.17))
            bpy.context.object.data.materials.append(glass_mat())
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, radius=0.26, location=(0, -0.5, MOUTH_Z))
    cav = bpy.context.object
    cav.data.materials.append(flat_mat("mouth", (0.12, 0.02, 0.03), 0.3))
    if f["mouth"] in ("smile", "open"):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(0, -0.78, MOUTH_Z + 0.02))
        teeth = bpy.context.object
        teeth.scale = (0.2, 0.04, 0.045)
        bpy.ops.object.modifier_add(type="BEVEL")
        teeth.modifiers[-1].width = 0.01
        teeth.data.materials.append(flat_mat("teeth", (0.85, 0.80, 0.68), 0.35))
        bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=0.09, location=(0, -0.74, MOUTH_Z - 0.06))
        tongue = bpy.context.object
        tongue.scale = (1.3, 1.0, 0.5)
        tongue.data.materials.append(flat_mat("tongue", (0.75, 0.25, 0.32), 0.25))
    return head


# ---------------------------------------------------------------- camera, light, render

def scene_setup(size, light="flash", tilt=0.0):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 96
    sc.cycles.use_denoising = True
    try:
        sc.cycles.device = "CPU"
    except Exception:
        pass
    sc.render.resolution_x = size
    sc.render.resolution_y = size
    sc.render.film_transparent = light == "flash"
    sc.view_settings.view_transform = "AgX" if "AgX" in [i.identifier for i in sc.view_settings.bl_rna.properties["view_transform"].enum_items] else "Filmic"
    sc.view_settings.look = "None"
    world = bpy.data.worlds.new("w")
    sc.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.004, 0.003, 0.004, 1)
    cam_d = bpy.data.cameras.new("cam")
    cam_d.type = "ORTHO" if light == "flash" else "PERSP"
    cam_d.ortho_scale = ORTHO
    cam_d.lens = 150
    cam = bpy.data.objects.new("cam", cam_d)
    sc.collection.objects.link(cam)
    if light == "flash":
        cam.location = (0, -10, 0)
    else:
        cam.location = (0, -9.2, 0.35 + tilt)  # a little above: she looks up into it
    cam.rotation_euler = (math.radians(90) - math.atan2(cam.location.z, 9.2) if light != "flash" else math.radians(90), 0, 0)
    sc.camera = cam
    if light != "flash":
        cam_d.dof.use_dof = True
        cam_d.dof.focus_distance = 8.4
        cam_d.dof.aperture_fstop = 2.0

    def lamp(kind, loc, energy, color=(1, 1, 1), size=0.5):
        ld = bpy.data.lights.new(kind + str(len(bpy.data.lights)), kind)
        ld.energy = energy
        ld.color = color
        if kind == "AREA":
            ld.size = size
        ob = bpy.data.objects.new(ld.name, ld)
        sc.collection.objects.link(ob)
        ob.location = loc
        tr = ob.constraints.new("TRACK_TO")
        tg = bpy.data.objects.new("t" + ld.name, None)
        sc.collection.objects.link(tg)
        tr.target = tg
        return ob

    if light == "flash":  # an on-camera flash in a dark room: hard, flat, close, slightly above
        lamp("AREA", (0.15, -6, 0.5), 380, (1.0, 0.96, 0.9), 0.35)
        lamp("AREA", (-3, 2, 2.5), 120, (0.6, 0.65, 0.9), 2.0)  # a faint cold rim from behind
    elif light == "cold":  # a warm lamp, low, from her right
        lamp("AREA", (-4.5, -4.0, -0.2), 600, (1.0, 0.82, 0.64), 1.2)
        lamp("AREA", (4, -3, 1.0), 25, (0.5, 0.6, 0.8), 3.0)
    else:  # haunted: hard light from below and in front, nothing else
        lamp("SPOT", (0.2, -5.0, -2.2), 1400, (0.95, 0.92, 0.86))
        bpy.data.lights[-1].spot_size = math.radians(40)
    # (film grain is added in the game, so it can move)


FACES = {
    #            lid_top lid_bot brow brow_in mouth      sunk  nose blush dark
    "normal":  dict(lid_top=0.95, lid_bot=1.0, brow=0.0, brow_in=0.0, mouth="w", sunk=0.04, nose=0.35, blush=0.8, dark=0.15),
    "blink":   dict(lid_top=0.0, lid_bot=0.0, brow=0.0, brow_in=0.0, mouth="w", sunk=0.04, nose=0.35, blush=0.8, dark=0.2),
    "happy":   dict(lid_top=0.35, lid_bot=0.15, lid_curve=1.0, brow=0.2, brow_in=0.0, mouth="smile", sunk=0.03, nose=0.35, blush=1.0, dark=0.1),
    "worried": dict(lid_top=1.0, lid_bot=1.0, brow=0.4, brow_in=1.0, mouth="worried", sunk=0.05, nose=0.35, blush=0.6, dark=0.25),
    "blank":   dict(lid_top=0.85, lid_bot=0.9, brow=0.0, brow_in=0.0, mouth="flat", sunk=0.06, nose=0.35, blush=0.0, dark=0.35, veins=0.4),
    "sad":     dict(lid_top=0.7, lid_bot=0.95, brow=0.3, brow_in=1.0, mouth="down", sunk=0.06, nose=0.35, blush=0.5, dark=0.35, tear=True),
}
STARES = {
    "stare_cold":    dict(lid_top=0.62, lid_bot=0.9, brow=-0.7, brow_in=-0.3, mouth="flat", sunk=0.08, nose=0.8, blush=0.0, dark=0.45,
                          iris=(0.42, 0.52, 0.58), pupil=0.1, veins=0.15, stare="cold"),
    "stare_haunted": dict(lid_top=1.12, lid_bot=1.1, eye_r=0.19, brow=0.2, brow_in=0.3, mouth="down", sunk=0.09, nose=0.9, blush=0.0, dark=0.8,
                          pupil=0.045, pale=True, veins=0.5, stare="haunted", look_up=6.0),
}


def render(name, f, size, light, tilt=0.0):
    clear()
    head = build_head(f)
    if light == "haunted":
        head.rotation_euler = (math.radians(-10), 0, 0)  # tipped down: looking up at you
    scene_setup(size, light, tilt)
    bpy.context.scene.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("RENDERED", name, flush=True)


for k, f in FACES.items():
    if ONLY and ONLY != k:
        continue
    render("pip_" + k, f, 272, "flash")
for k, f in STARES.items():
    if ONLY and ONLY != k:
        continue
    render(k, f, 576, "cold" if "cold" in k else "haunted", 0.25 if "haunted" in k else 0.0)
print("PIP_PHOTO_DONE", flush=True)
