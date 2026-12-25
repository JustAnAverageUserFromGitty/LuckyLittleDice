"""Trees for a forest seen from above (F013, the glass bridge): scanned trees from Poly Haven (CC0) have millions of leaves each.
Here every tree becomes a stack of slices: five standing ones each way and four lying ones, so it has depth from every side, also from right above.
Run:  blender -b --factory-startup --disable-autoexec --python tools/build_forest.py -- <folder with the downloads> <out folder> <kind> [tile]
Makes <kind>_a.png (colour with the light that reaches it, alpha) and <kind>_n.png (which way it faces, in the tree's own space).
Tiles: 8 across, 2 down. 0-4 slices along x, 5-9 along z, 10 and 11 the whole tree from both sides, 12-13 hold the four lying ones, lowest first.
"""
import bpy, sys, os, json, math
import numpy as np
SRC, OUT, KIND = sys.argv[sys.argv.index('--')+1:][:3]; TILE = int((sys.argv[sys.argv.index('--')+1:]+['256'])[3])
KINDS = {'fir_a': ('fir_sapling_medium', 'fir_sapling_medium_a_LOD0'), 'fir_b': ('fir_sapling_medium', 'fir_sapling_medium_b_LOD0'), 'pine_a': ('pine_sapling_medium', 'pine_sapling_medium_a_LOD0'),
    'pine_c': ('pine_sapling_medium', 'pine_sapling_medium_c_LOD0'), 'leaf': ('tree_small_02', 'tree_small_02_LOD0'), 'bush': ('shrub_02', 'shrub_02_c')}
name, part = KINDS[KIND]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f'{SRC}/{name}/{name}_1k.gltf')
for o in list(bpy.data.objects):
    if o.name != part: bpy.data.objects.remove(o)
t = bpy.data.objects[part]; t.location = (0, 0, 0); sc = bpy.context.scene; bpy.context.view_layer.update()
n = len(t.data.vertices); v = np.empty(n*3); t.data.vertices.foreach_get('co', v); v = v.reshape(-1, 3)@np.array(t.matrix_world.to_3x3()).T; lo, hi = v.min(0), v.max(0)
half = max(np.percentile(np.abs(v[:, 0]), 99.95), np.percentile(np.abs(v[:, 1]), 99.95))*1.02; high = hi[2]*1.01; del v
sc.render.engine = 'CYCLES'; c = sc.cycles; c.samples = 20; c.use_denoising = False; c.diffuse_bounces = 2; c.transparent_max_bounces = 24; c.use_adaptive_sampling = False; c.pixel_filter_type = 'BOX'
sc.render.use_persistent_data = True; sc.render.film_transparent = True; sc.view_settings.view_transform = 'Standard'
p = bpy.context.preferences.addons['cycles'].preferences
for kind in ('OPTIX', 'CUDA', 'HIP', 'ONEAPI'):
    try:
        p.compute_device_type = kind; p.get_devices()
        if any(d.type == kind for d in p.devices):
            for d in p.devices: d.use = d.type == kind
            c.device = 'GPU'; print('on', kind); break
    except Exception: pass
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (1, 1, 1, 1)
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = 'ORTHO'; far = 40.
def shot(where, turn, wide, tall, near, deep, px, py, path):
    cam.location, cam.rotation_euler = where, turn; cam.data.ortho_scale = max(wide, tall); cam.data.clip_start, cam.data.clip_end = near, deep
    sc.render.resolution_x, sc.render.resolution_y = px, py; sc.render.pixel_aspect_x, sc.render.pixel_aspect_y = 1, 1
    if abs(wide/tall-px/py) > 1e-3: sc.render.pixel_aspect_x = (wide/tall)/(px/py) if (wide/tall) > (px/py) else 1; sc.render.pixel_aspect_y = 1 if (wide/tall) > (px/py) else (px/py)/(wide/tall)
    sc.render.filepath = path; sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'; sc.render.image_settings.color_depth = '8'; bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load(path); a = np.empty(px*py*4, np.float32); im.pixels.foreach_get(a); bpy.data.images.remove(im); return a.reshape(py, px, 4)[::-1]
def spread(a, rounds):
    """The colour goes on past the edge of the leaves, or there would be a dark line round every one."""
    levels = [np.concatenate([a[..., :3]*a[..., 3:], a[..., 3:]], 2)]
    while min(levels[-1].shape[:2]) > 1: q = levels[-1]; levels.append(q[:q.shape[0]//2*2, :q.shape[1]//2*2].reshape(q.shape[0]//2, 2, q.shape[1]//2, 2, 4).mean((1, 3)))
    out = levels[-1]
    for q in levels[-2::-1]:
        up = np.repeat(np.repeat(out, 2, 0), 2, 1)[:q.shape[0], :q.shape[1]]; have = np.clip(q[..., 3:]*4, 0, 1); own = q/np.maximum(q[..., 3:], 1e-4); own[..., 3:] = 1; out = own*have+up*(1-have)
    a = a.copy(); a[..., :3] = out[..., :3]; return a
def all_shots(tag):
    W, H = TILE, TILE*2; A = np.zeros((H*2, W*8, 4), np.float32); tmp = f'{OUT}/_{KIND}_{tag}.png'; s = 2*half/5
    def put(i, q): r, k = divmod(i, 8); A[r*H:(r+1)*H, k*W:(k+1)*W] = q
    for i in range(5):                              # near to far, looking along -y and along -x (Blender)
        put(i, shot((0, -far, high/2), (math.pi/2, 0, 0), 2*half, high, far-half+i*s, far-half+(i+1)*s, W, H, tmp))
        put(5+i, shot((far, 0, high/2), (math.pi/2, 0, math.pi/2), 2*half, high, far-half+i*s, far-half+(i+1)*s, W, H, tmp))
    put(10, shot((0, -far, high/2), (math.pi/2, 0, 0), 2*half, high, .1, 80, W, H, tmp)); put(11, shot((far, 0, high/2), (math.pi/2, 0, math.pi/2), 2*half, high, .1, 80, W, H, tmp))
    for i in range(4):
        q = shot((0, 0, far), (0, 0, 0), 2*half, 2*half, far-high*(i+1)/4, far-high*i/4 if i else far+1, W, W, tmp); k = 4+i//2; r = 1; y = r*H+(i % 2)*W; A[y:y+W, k*W:(k+1)*W] = q
    return A
def save(a, path):
    im = bpy.data.images.new('o', a.shape[1], a.shape[0], alpha=True, float_buffer=False); im.pixels.foreach_set(np.clip(a[::-1], 0, 1).astype(np.float32).ravel()); im.filepath_raw = path; im.file_format = 'PNG'; im.save()
col = all_shots('a')
for m in t.data.materials:                          # the same again, with which way it faces for a colour
    nt = m.node_tree; b = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED'); out = next(x for x in nt.nodes if x.type == 'OUTPUT_MATERIAL'); g = nt.nodes.new('ShaderNodeNewGeometry')
    q = nt.nodes.new('ShaderNodeVectorMath'); q.operation = 'MULTIPLY_ADD'; q.inputs[1].default_value = (.5, .5, .5); q.inputs[2].default_value = (.5, .5, .5); nt.links.new(g.outputs['Normal'], q.inputs[0]); e = nt.nodes.new('ShaderNodeEmission'); nt.links.new(q.outputs[0], e.inputs[0]); tr = nt.nodes.new('ShaderNodeBsdfTransparent'); mx = nt.nodes.new('ShaderNodeMixShader')
    if b.inputs['Alpha'].is_linked: nt.links.new(b.inputs['Alpha'].links[0].from_socket, mx.inputs[0])
    else: mx.inputs[0].default_value = 1
    nt.links.new(tr.outputs[0], mx.inputs[1]); nt.links.new(e.outputs[0], mx.inputs[2]); nt.links.new(mx.outputs[0], out.inputs['Surface'])
sc.view_settings.view_transform = 'Raw'; c.samples = 8
nor = all_shots('n'); nor[..., :3] = nor[..., [0, 2, 1]]; nor[..., 2] = 1-nor[..., 2]          # Blender to Godot
A = spread(col, 0); N = spread(nor, 0); N[..., 3] = 1; save(A, f'{OUT}/{KIND}_a.png'); save(N, f'{OUT}/{KIND}_n.png')
json.dump({'half': float(half), 'high': float(high)}, open(f'{OUT}/{KIND}.json', 'w')); print('MADE', KIND, round(half, 2), round(high, 2), A.shape)
