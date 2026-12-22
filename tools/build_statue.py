"""A colossal stone figure for the far ocean: the realistic human body, one piece, decimated.

Source: Blender Studio "Human Base Meshes" bundle v1.4.1, CC0 (body by the Blender community).
Run:  blender -b <human_base_meshes_bundle.blend> --factory-startup --disable-autoexec \
        --python tools/build_statue.py -- <project folder>
Makes game/assets/dive/statue.glb at real human size (1.69 m); the game scales it up.
"""
import bpy, sys
args = sys.argv[sys.argv.index('--')+1:]
project = args[0]
body = bpy.data.objects['GEO-body_male_realistic']
for m in body.modifiers:
    if m.type == 'MULTIRES': m.levels = m.render_levels = 2
dg = bpy.context.evaluated_depsgraph_get()
mesh = bpy.data.meshes.new_from_object(body.evaluated_get(dg), depsgraph=dg)
scene = bpy.data.scenes.new('Statue'); bpy.context.window.scene = scene
obj = bpy.data.objects.new('statue', mesh); scene.collection.objects.link(obj)
obj.matrix_world = body.matrix_world.copy()
bpy.context.view_layer.objects.active = obj; obj.select_set(True)
dec = obj.modifiers.new('less', 'DECIMATE'); dec.ratio = 1.0
faces = len(mesh.polygons)
dec.ratio = min(1.0, 34000/max(faces, 1))
bpy.ops.object.modifier_apply(modifier='less')
for p in obj.data.polygons: p.use_smooth = True
mat = bpy.data.materials.new('stone'); obj.data.materials.clear(); obj.data.materials.append(mat)
print('statue faces', len(obj.data.polygons), 'from', faces, 'dims', tuple(round(d, 3) for d in obj.dimensions))
bpy.ops.export_scene.gltf(filepath=project+'/game/assets/dive/statue.glb', use_selection=True, export_format='GLB',
    export_apply=True, export_normals=True, export_materials='PLACEHOLDER')
