extends Node
## Rides along in stranger.gd when the arguments contain "dump": writes down every surface that is there to be seen, and where it is, moment
## by moment. tools/solid.py then looks for things that hang in the air and for things that go through each other.
##   user://solid/faces.bin   triangles, nine floats each, in the space of their mesh
##   user://solid/scene.jsonl {"mesh": n, "from": triangle, "n": how many} and {"moment", "t", "phase", "cam", "nodes": [[id, path, mesh, flags, 12 floats]], "gone": [id]}
const EVERY:=1.6
const FAR:=14.                                # whatever moves further away than this, nobody sees well enough
const MOST:=70                                # moments
var r
var faces:FileAccess
var scene:FileAccess
var tris:=0
var known:={}                                 # mesh:surface -> number
var last:={}                                  # node -> [transform, mesh]
var next_:=0.
var count:=0
var grips:={}
var names:={}

func watch(room):
	r=room
	process_priority=2000
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://solid"))
	faces=FileAccess.open("user://solid/faces.bin",FileAccess.WRITE)
	scene=FileAccess.open("user://solid/scene.jsonl",FileAccess.WRITE)
	room.add_child(self)

func _process(_d):
	if not is_instance_valid(r) or r.closed or r.t<r.controls_at or count>=MOST or r.exiting>=0.:return
	var now:bool=r.t>=next_
	var why:="time"
	var plan:Dictionary=r.grasp() if r.has_method("grasp") else {}
	for side in plan:
		if plan[side].raise>.98:
			var id:=str(plan[side].get("id",""))+str(side)+str(r.get("phase"))+str(r.get("stage"))
			if not grips.has(id):grips[id]=r.t+.25
			elif grips[id]>0. and r.t>grips[id]:
				grips[id]=-1.
				now=true
				why="grip"
	if not now:return
	next_=r.t+EVERY
	take(why)

func take(why:String):
	var here_:Vector3=r.cam.global_position
	var world:World3D=r.cam.get_world_3d()
	var nodes:=[]
	var there:={}
	var stack:=[r.get_viewport() if r.get_viewport()!=get_tree().root else r]
	while not stack.is_empty():
		var n:Node=stack.pop_back()
		for c in n.get_children():
			if c is Node3D and not c.visible or c is CanvasItem and not c is SubViewportContainer or c is GPUParticles3D or c is CPUParticles3D:continue
			stack.append(c)
		if not n is GeometryInstance3D or n.get_world_3d()!=world or not n.is_visible_in_tree():continue
		if n.layers&r.cam.cull_mask==0:continue
		var id:=n.get_instance_id()
		there[id]=true
		if n is MeshInstance3D and n.mesh!=null:
			var bent:bool=n.skin!=null and n.get_node_or_null(n.skeleton)!=null
			var x:Transform3D=n.global_transform
			if bent:
				if n.global_position.distance_to(here_)>FAR:continue
				var baked:ArrayMesh=n.bake_mesh_from_current_skeleton_pose()
				var bones:Node=n.get_node(n.skeleton)
				for s in baked.get_surface_count():nodes.append([id*16+s,path_(n)+"|%d"%bones.get_instance_id(),write(baked,s,""),flags(n,s)|1|(64 if his(n) else 0),flat(x)])
				last[id]=[x,null]
				continue
			if last.has(id) and last[id][0]==x and last[id][1]==n.mesh:continue
			if last.has(id) and x.origin.distance_to(here_)>FAR:continue
			var moved:=2 if last.has(id) else 0
			last[id]=[x,n.mesh]
			for s in n.mesh.get_surface_count():nodes.append([id*16+s,path_(n),write(n.mesh,s,str(n.mesh.get_instance_id())),flags(n,s)|moved|(64 if his(n) else 0),flat(x)])
		elif n is MultiMeshInstance3D and n.multimesh!=null and n.multimesh.mesh!=null:
			if last.has(id):continue
			last[id]=[n.global_transform,null]
			var mm:MultiMesh=n.multimesh
			var most:=mm.instance_count if mm.visible_instance_count<0 else mm.visible_instance_count
			if most>2500 or most==0:
				print("DUMP leaves out ",path_(n)," ",most)
				continue
			for i in most:
				var x:Transform3D=n.global_transform*mm.get_instance_transform(i)
				if absf(x.basis.determinant())<1e-12:continue
				for s in mm.mesh.get_surface_count():nodes.append([-(id*4096+i*4+s),path_(n)+"#%d"%i,write(mm.mesh,s,str(mm.mesh.get_instance_id())),flags(n,s)|4,flat(x)])
	var gone:=[]
	for id in last.keys():
		if not there.has(id):
			gone.append(id)
			last.erase(id)
	for q in nodes:q[0]=str(q[0])
	scene.store_line(JSON.stringify({"moment":count,"why":why,"t":r.t,"phase":str(r.get("phase"))+" "+str(r.get("stage")),"fov":r.cam.fov,"basis":flat(r.cam.global_transform),"cam":[here_.x,here_.y,here_.z,r.yaw,r.pitch],"nodes":nodes,"gone":gone.map(func(g):return str(g))}))
	picture(count)
	count+=1

## What he sees at that moment, for tools/solid_look.py.
func picture(k:int):
	await RenderingServer.frame_post_draw
	if is_inside_tree():get_tree().root.get_texture().get_image().save_jpg("user://solid/m%03d.jpg"%k,.86)

## Is it his own body, or does it hang from his eyes?
func his(n:Node)->bool:
	var q:=n
	while q!=null and q!=r:
		if q==r.cam:return true
		if "arms" in r:
			for side in r.arms:if q==r.arms[side].arm:return true
		if q.get_script()!=null and str(q.get_script().resource_path).get_file() in ["own_body.gd","running_arms.gd","hands.gd"]:return true
		q=q.get_parent()
	return false

func flat(x:Transform3D)->Array:
	return [x.basis.x.x,x.basis.x.y,x.basis.x.z,x.basis.y.x,x.basis.y.y,x.basis.y.z,x.basis.z.x,x.basis.z.y,x.basis.z.z,x.origin.x,x.origin.y,x.origin.z].map(func(f):return snappedf(f,.000001))

## 1 bent (skeleton)  2 has moved  4 one of many  8 only its shadow  16 see-through  32 no depth or added light: not a thing
func flags(n:GeometryInstance3D,s:int)->int:
	var f:=0
	if n.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:f|=8
	if n.transparency>.95:f|=32
	var m:Material=n.material_override
	if m==null and n is MeshInstance3D:m=n.get_active_material(s)
	if m==null and n is MultiMeshInstance3D:m=n.multimesh.mesh.surface_get_material(s)
	if m is BaseMaterial3D:
		if m.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:f|=16
		if m.blend_mode!=BaseMaterial3D.BLEND_MODE_MIX or m.no_depth_test:f|=32
		if m.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA and m.albedo_color.a<.02:f|=32
	elif m is ShaderMaterial and m.shader!=null:
		var c:String=m.shader.code
		if "ALPHA" in c:f|=16
		if "blend_add" in c or "blend_mul" in c or "depth_test_disabled" in c:f|=32
	return f

func path_(n:Node)->String:
	var id:=n.get_instance_id()
	if names.has(id):return names[id]
	var a:=[]
	var q:=n
	while q!=null and q!=r and a.size()<5:
		var w:=str(q.name)
		a.push_front(("~"+str(q.get_index())) if w.begins_with("@") else w)
		q=q.get_parent()
	var res:=""
	if n is MeshInstance3D and n.mesh!=null and n.mesh.resource_path!="":res=" ("+n.mesh.resource_path.get_file()+")"
	names[id]="/".join(a)+res
	return names[id]

func write(mesh:Mesh,s:int,key:String)->int:
	var k:=key+":"+str(s)
	if key!="" and known.has(k):return known[k]
	var a:=mesh.surface_get_arrays(s) if not mesh is ArrayMesh or mesh.surface_get_primitive_type(s)==Mesh.PRIMITIVE_TRIANGLES else []
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX] if a.size()>0 and a[Mesh.ARRAY_VERTEX]!=null else PackedVector3Array()
	var out:=PackedVector3Array()
	if a.size()>0 and a[Mesh.ARRAY_INDEX]!=null and a[Mesh.ARRAY_INDEX].size()>0:
		var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		out.resize(ix.size())
		for i in ix.size():out[i]=v[ix[i]]
	else:out=v
	var n:=out.size()/3
	faces.store_buffer(out.slice(0,n*3).to_byte_array())
	var num:=known.size()
	if key=="":k="bent%d"%num
	known[k]=num
	scene.store_line(JSON.stringify({"mesh":num,"from":tris,"n":n}))
	tris+=n
	return num

func _exit_tree():
	if scene==null:return
	scene.close()
	faces.close()
	print("DUMP %d moments, %d surfaces, %d triangles"%[count,known.size(),tris])
