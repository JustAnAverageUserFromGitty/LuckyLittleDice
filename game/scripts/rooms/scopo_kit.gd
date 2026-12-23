extends RefCounted
## Things a neighbourhood is made of, built in code: houses one can walk into, trees, lawns, a bicycle, a car, a playground.
## Every maker takes a parent and adds what is solid to `solids` (Rect2 in x and z of the world), for walking and for path finding.
const Forms:=preload("res://scripts/rooms/forms.gd")
const SURF:=preload("res://scripts/rooms/scopo_surface.gdshader")
const LEAF:=preload("res://scripts/rooms/scopo_leaf.gdshader")
const KINDS:={"siding":0,"brick":1,"shingles":2,"slabs":3,"asphalt":4,"paint":5,"lino":6,"ceiling":7,"plaster":8,"carpet":9,"boards":10,"bark":11,"chips":12,"lawn":13,"cloth":14}
var view:Node
var solids:=[]
var blinds:=[]                               # {node, bar, tall, at, wide}
var doors:=[]                                # {node, at, open, to, rect, side, name}
var rng:=RandomNumberGenerator.new()
var _mats:={}
var _tree_kinds:=[]

func _init(into:Node,seed_:=7):
	view=into
	LEAF.set_default_texture_parameter("leaves",preload("res://assets/plants/leaf_cards.png"))
	rng.seed=seed_

func mat(kind:String,tone:String,second:="808080",how:={})->ShaderMaterial:
	var id:=kind+tone+second+str(how)
	if not _mats.has(id):
		var m:=ShaderMaterial.new()
		m.shader=SURF
		m.set_shader_parameter("kind",KINDS[kind])
		m.set_shader_parameter("tone",Color(tone))
		m.set_shader_parameter("second",Color(second))
		for k in how:m.set_shader_parameter(k,how[k])
		_mats[id]=m
	return _mats[id]

func plain(tone:String,rough:=.6,metal:=0.)->StandardMaterial3D:
	var id:="p"+tone+str(rough)+str(metal)
	if not _mats.has(id):_mats[id]=Forms.stuff(tone,rough,metal)
	return _mats[id]

func glass(tone:="93a7b4",a:=.16)->StandardMaterial3D:
	var id:="glass"+tone+str(a)
	if not _mats.has(id):
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(Color(tone),a)
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness=.04
		m.metallic=.25
		m.metallic_specular=.9
		_mats[id]=m
	return _mats[id]

func node(parent:Node,at:Vector3,turn:=0.)->Node3D:
	var n:=Node3D.new()
	parent.add_child(n)
	n.position=at
	n.rotation.y=turn
	return n

func box(parent:Node,at:Vector3,size:Vector3,m:Material,round_:=0.,turn:=Vector3.ZERO)->MeshInstance3D:
	var mesh:Mesh
	if round_>0.:mesh=Forms.block(size,round_)
	else:
		mesh=BoxMesh.new()
		mesh.size=size
	return Forms.put(parent,mesh,m,at,turn)

func rod(parent:Node,points:Array,r:float,m:Material,n:=10)->MeshInstance3D:return Forms.put(parent,Forms.pipe(points,r,n),m)

## A flat round end or wheel, or a ball: anything turned. profile: Vector2(radius, height) from the bottom up.
func turned(parent:Node,profile:Array,m:Material,at:=Vector3.ZERO,turn:=Vector3.ZERO,n:=20)->MeshInstance3D:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in profile.size():
		for k in n+1:
			var a:=TAU*k/n
			st.set_uv(Vector2(float(k)/n,float(i)))
			st.add_vertex(Vector3(cos(a)*profile[i].x,profile[i].y,sin(a)*profile[i].x))
	# Which side is out follows from the way the outline runs round (closed along the axis), so it can be given up or down.
	var area:=0.
	for i in profile.size()-1:area+=profile[i].x*profile[i+1].y-profile[i+1].x*profile[i].y
	for i in profile.size()-1:
		for k in n:
			var q:=i*(n+1)+k
			for e in ([q,q+1,q+n+1,q+1,q+n+2,q+n+1] if area>0. else [q,q+n+1,q+1,q+1,q+n+1,q+n+2]):st.add_index(e)
	st.generate_normals()
	return Forms.put(parent,Forms.made(st.commit_to_arrays()),m,at,turn)

## Something solid, given in the space of `n` (turned by quarter turns only).
func solid(n:Node3D,at:Vector3,size:Vector3)->Rect2:
	# All four corners: with two, a thing that stands at an angle was as good as not there.
	var r:=Rect2()
	for i in 4:
		var c:Vector3=n.global_transform*(at+Vector3(size.x*(.5 if i%2 else -.5),0,size.z*(.5 if i>1 else -.5)))
		r=Rect2(c.x,c.z,0,0) if i==0 else r.expand(Vector2(c.x,c.z))
	solids.append(r)
	return r

func many(parent:Node,mesh:Mesh,m:Material,places:Array,custom:=[],shadow:=true)->MultiMeshInstance3D:
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=not custom.is_empty()
	mm.mesh=mesh
	mm.instance_count=places.size()
	for i in places.size():
		mm.set_instance_transform(i,places[i])
		if mm.use_custom_data:mm.set_instance_custom_data(i,Color(custom[i],0,0))
	var n:=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=m
	if not shadow:n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n

## Join everything under `n` that never moves, one mesh for each material. A house goes from 400 draws to about ten.
## What has the meta "moves" stays as it is, with all that hangs on it.
## Every material lies a hair's breadth further out than the one before it. Where two pieces share a plane (the two faces of a wall
## seen from its end, a frame flush with the plaster) one of them always wins, instead of the picture flickering between them.
const HAIR:=.00025
var layer:={}                                # material -> how many hairs

func bake(n:Node3D)->void:bake_all([n])

## Several at once. Reading and making meshes happens here, the sums on every core there is. A street of houses took four seconds.
func bake_all(ones:Array,breathe:=Callable())->void:
	var jobs:=[]                                 # one mesh to be: [node, material, shadow, pieces, hairs, result]
	var gone:=[]
	for n in ones:
		var sets:={}
		var todo:=[n]
		var inv:Transform3D=n.global_transform.affine_inverse()
		while not todo.is_empty():
			var q:Node=todo.pop_back()
			if q.has_meta("moves"):continue
			todo.append_array(q.get_children())
			if not q is MeshInstance3D or q.material_override==null:continue
			var id:=str(q.material_override.get_instance_id())+"/"+str(q.cast_shadow)
			if not sets.has(id):
				if not layer.has(q.material_override):layer[q.material_override]=layer.size()%16
				sets[id]=[n,q.material_override,q.cast_shadow,[],layer[q.material_override]*HAIR,[]]
				jobs.append(sets[id])
			var where:Transform3D=inv*q.global_transform
			for i in (1 if q.mesh is PrimitiveMesh else q.mesh.get_surface_count()):sets[id][3].append([_numbers(q.mesh,i),where,q.mesh.get_meta("coarse",[])])
			gone.append(q)
			if breathe.is_valid():await breathe.call()
	if jobs.is_empty():return
	var task_:=WorkerThreadPool.add_group_task(func(k:int):jobs[k][5]=join(jobs[k][3],jobs[k][4]),jobs.size(),-1,true,"join a room's pieces")
	while breathe.is_valid() and not WorkerThreadPool.is_group_task_completed(task_):await Engine.get_main_loop().process_frame
	WorkerThreadPool.wait_for_group_task_completion(task_)
	for j in jobs:
		if breathe.is_valid():await breathe.call()
		var mesh:=ArrayMesh.new()
		var far:Dictionary=j[5].pop_back()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,j[5],[],far)
		mesh.set_meta("numbers",j[5])           # his hands want to feel it next (touch.gd), which then lets go of them
		var m:=Forms.put(j[0],mesh,j[1])
		m.cast_shadow=j[2]
		m.set_meta("baked",true)
	for q in gone:
		if q.get_child_count()==0:q.free()
		else:q.mesh=null

static var _boxes:={}                        # size -> its numbers. Most of a house is planks of a few sizes
static func _numbers(mesh:Mesh,i:int)->Array:
	if mesh is BoxMesh:
		var id:=[mesh.size,mesh.subdivide_width,mesh.subdivide_height,mesh.subdivide_depth]
		if not _boxes.has(id):
			if _boxes.size()>1500:_boxes.clear()
			_boxes[id]=mesh.get_mesh_arrays()
		return _boxes[id]
	if mesh is PrimitiveMesh:return mesh.get_mesh_arrays()
	if mesh.get_surface_count()==1 and mesh.has_meta("numbers"):return mesh.get_meta("numbers")
	return mesh.surface_get_arrays(i)

## Position, normal and uv, nothing else, always indexed: meshes made in different ways can only be joined when they agree.
## pieces: [[arrays, where, [how far off the simple one is, its index]], ...]. The last entry of what comes back is for a distance:
## the rounding on a window frame is 8 mm and 588 triangles, and from across the street it is less than a pixel. Runs on another thread, so it touches nothing but these numbers.
static func join(pieces:Array,out_by:float)->Array:
	var at:=PackedVector3Array()
	var way:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var ix:=PackedInt32Array()
	var simple:=PackedInt32Array()
	var off:=0.
	for p in pieces:
		var a:Array=p[0]
		var where:Transform3D=p[1]
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var n:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
		var from:=at.size()
		var count:=v.size()
		if out_by>0.:
			v=v.duplicate()                        # the numbers are shared by every piece of this shape
			for k in count:v[k]+=n[k]*out_by
		at.append_array(where*v)
		way.append_array(Transform3D(where.basis,Vector3.ZERO)*n)
		var u=a[Mesh.ARRAY_TEX_UV]
		if u!=null and u.size()==count:uv.append_array(u)
		else:uv.resize(from+count)
		var i=a[Mesh.ARRAY_INDEX]
		var to:=ix.size()
		if i==null or i.size()==0:
			ix.resize(to+count)
			for k in count:ix[to+k]=from+k
		else:
			var j:PackedInt32Array=i
			ix.resize(to+j.size())
			for k in j.size():ix[to+k]=from+j[k]
		var less:Array=p[2] if p.size()>2 else []
		if less.is_empty():simple.append_array(ix.slice(to))
		else:
			off=maxf(off,less[0]*where.basis.get_scale().length()*.578)
			var j:PackedInt32Array=less[1]
			var s:=simple.size()
			simple.resize(s+j.size())
			for k in j.size():simple[s+k]=from+j[k]
	for k in way.size():way[k]=way[k].normalized()
	var out:=[]
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX]=at
	out[Mesh.ARRAY_NORMAL]=way
	out[Mesh.ARRAY_TEX_UV]=uv
	out[Mesh.ARRAY_INDEX]=ix
	out.append({off:simple} if off>0. and simple.size()<ix.size()*.7 else {})
	return out

# ---------------------------------------------------------------- outdoors

func daylight(cam:Camera3D)->DirectionalLight3D:
	var e:=cam.environment if cam.environment!=null else Environment.new()
	cam.environment=e
	e.background_mode=Environment.BG_SKY
	e.sky=Sky.new()
	var s:=ShaderMaterial.new()
	s.shader=preload("res://scripts/rooms/scopo_sky.gdshader")
	e.sky.sky_material=s
	e.sky.radiance_size=Sky.RADIANCE_SIZE_128
	e.sky.process_mode=Sky.PROCESS_MODE_QUALITY
	e.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy=1.
	e.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode=Environment.TONE_MAPPER_AGX
	e.tonemap_exposure=.98
	e.ssao_enabled=true
	e.ssao_radius=.7
	e.ssao_intensity=1.6
	e.fog_enabled=true
	e.fog_density=.0011
	e.fog_light_color=Color("b9cbd8")
	e.fog_sky_affect=0.
	e.glow_enabled=true
	e.glow_intensity=.25
	e.glow_bloom=.02
	e.adjustment_enabled=true
	e.adjustment_saturation=1.12
	cam.far=260.
	var sun:=DirectionalLight3D.new()
	view.add_child(sun)
	sun.rotation=Vector3(-.80,.72,0)
	sun.light_color=Color("fff0d6")
	sun.light_energy=2.5
	sun.light_angular_distance=.5
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=62.
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.shadow_bias=.04
	sun.shadow_normal_bias=1.2
	return sun

func lawn(at:Rect2,y:=0.)->void:
	var m:=PlaneMesh.new()
	m.size=at.size
	Forms.put(view,m,mat("lawn","3c5a1c","6f8a34"),Vector3(at.get_center().x,y,at.get_center().y))

## Real blades where one walks past. In squares, so far ones cost nothing.
func blades(area:Rect2,holes:Array=[],thick:=34.)->void:
	if not _mats.has("tuft"):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var r:=RandomNumberGenerator.new()
		r.seed=3
		for k in 9:
			var a:=r.randf()*TAU
			var o:=Vector3(r.randfn(0.,.05),0,r.randfn(0.,.05))
			var way:=Vector3(cos(a),0,sin(a))
			var side:=way.cross(Vector3.UP)*.0042
			var tall:=r.randf_range(.045,.090)
			var tip:=o+way*tall*r.randf_range(.2,.6)+Vector3(0,tall,0)
			var mid:=o+way*tall*.12+Vector3(0,tall*.55,0)
			for v in [[o-side,0.],[o+side,0.],[mid+side*.8,.55],[o-side,0.],[mid+side*.8,.55],[mid-side*.8,.55],[mid-side*.8,.55],[mid+side*.8,.55],[tip,1.]]:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(0,v[1]))
				st.add_vertex(v[0])
		_mats["tuft"]=st.commit()
		var m:=ShaderMaterial.new()
		m.shader=LEAF
		m.set_shader_parameter("kind",1)
		m.set_shader_parameter("tone",Color("466822"))
		m.set_shader_parameter("second",Color("86a044"))
		_mats["blade"]=m
	var cell:=7.
	for i in ceili(area.size.x/cell):
		for j in ceili(area.size.y/cell):
			var r:=Rect2(area.position+Vector2(i,j)*cell,Vector2.ONE*cell).intersection(area)
			var places:=[]
			var ids:=[]
			for k in int(r.get_area()*thick):
				var q:=Vector2(rng.randf_range(r.position.x,r.end.x),rng.randf_range(r.position.y,r.end.y))
				if holes.any(func(h):return h.has_point(q)):continue
				var c:=r.get_center()
				places.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.7,1.25)),Vector3(q.x-c.x,0,q.y-c.y)))
				ids.append(rng.randf())
			if places.is_empty():continue
			var n:=many(view,_mats["tuft"],_mats["blade"],places,ids,false)
			n.position=Vector3(r.get_center().x,0,r.get_center().y)
			n.visibility_range_end=24.
			n.visibility_range_end_margin=4.
			n.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF

func _tree_kind(k:int)->Dictionary:
	while _tree_kinds.size()<=k:
		var r:=RandomNumberGenerator.new()
		r.seed=50+_tree_kinds.size()
		var bars:=[]
		var tips:=[]
		_branch(r,Vector3.ZERO,Vector3(r.randfn(0,.05),1,r.randfn(0,.05)).normalized(),2.5+r.randf()*.5,.17,0,bars,tips)
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for b in bars:st.append_from(b,0,Transform3D())
		var places:=[]
		var ids:=[]
		for tip in tips:
			for q in 17:
				var at:Vector3=tip+Vector3(r.randfn(0,.42),r.randfn(0,.34),r.randfn(0,.42))
				places.append(Transform3D(Basis.from_euler(Vector3(r.randf()*TAU,r.randf()*TAU,r.randf()*TAU)).scaled(Vector3.ONE*r.randf_range(.42,.70)),at))
				ids.append(r.randf())
		_tree_kinds.append({"wood":st.commit(),"leaves":places,"ids":ids})
	return _tree_kinds[k]

func _branch(r:RandomNumberGenerator,at:Vector3,way:Vector3,long_:float,thick:float,deep:int,bars:Array,tips:Array):
	var points:=[at]
	var p:=at
	var d:=way
	for i in 4:
		d=(d+Vector3(r.randfn(0,.13),r.randf_range(.0,.10),r.randfn(0,.13))).normalized()
		p+=d*long_/4.
		points.append(p)
	# tapered: two pieces
	bars.append(Forms.pipe(points.slice(0,3),thick,9 if deep==0 else 6))
	bars.append(Forms.pipe(points.slice(2,5),thick*.80,9 if deep==0 else 6))
	if deep>=2:
		tips.append(p)
		tips.append(points[3])
	if deep<3:
		var n:=4 if deep==0 else 3
		for k in n:
			var a:=TAU*k/n+r.randf()*1.1
			var out:=(d*.75+Vector3(cos(a),r.randf_range(.1,.5),sin(a))*.95).normalized()
			_branch(r,points[4] if k%2==0 or deep>0 else points[3],out,long_*r.randf_range(.56,.74),thick*.52,deep+1,bars,tips)

func tree(at:Vector3,k:=0,size:=1.,autumn:=0.)->Node3D:
	var kind:=_tree_kind(k%4)
	var n:=node(view,at,rng.randf()*TAU)
	n.scale=Vector3.ONE*size
	Forms.put(n,kind.wood,mat("bark","4a3c2e","8a7a66"))
	turned(n,[Vector2(.34,-.05),Vector2(.24,.06),Vector2(.18,.28)],mat("bark","4a3c2e","8a7a66"))
	var id:="leaf%d"%int(autumn*10)
	if not _mats.has(id):
		var m:=ShaderMaterial.new()
		m.shader=LEAF
		m.set_shader_parameter("tone",Color("35551a").lerp(Color("7a5a18"),autumn))
		m.set_shader_parameter("second",Color("7c9a38").lerp(Color("c08a2c"),autumn))
		_mats[id]=m
	if not _mats.has("card"):
		var q:=QuadMesh.new()
		q.size=Vector2(1.,1.)
		_mats["card"]=q
	many(n,_mats["card"],_mats[id],kind.leaves,kind.ids)
	# the roots and what the trunk leans
	solids.append(Rect2(at.x-.42*size,at.z-.42*size,.84*size,.84*size))
	return n

func hedge(a:Vector3,b:Vector3,tall:=1.1,wide:=.7)->void:
	var long_:=a.distance_to(b)
	var n:=node(view,(a+b)*.5,atan2((b-a).x,(b-a).z))
	box(n,Vector3(0,tall*.47,0),Vector3(wide*.8,tall*.94,long_-.06),plain("1c2a10",1.),.12)
	var places:=[]
	var ids:=[]
	for i in int(long_*tall*75):
		var q:=Vector3(rng.randf_range(-.5,.5)*wide,rng.randf()*tall,rng.randf_range(-.5,.5)*long_)
		match rng.randi()%5:
			0,1:q.x=wide*.45*(1 if rng.randf()<.5 else -1)
			2:q.y=tall
			_:q.x=signf(q.x)*wide*.48
		places.append(Transform3D(Basis.from_euler(Vector3(rng.randf()*TAU,rng.randf()*TAU,rng.randf()*TAU)).scaled(Vector3.ONE*rng.randf_range(.16,.27)),q))
		ids.append(rng.randf())
	if not _mats.has("card"):
		_mats["card"]=QuadMesh.new()
	if not _mats.has("leaf0"):
		var m:=ShaderMaterial.new()
		m.shader=LEAF
		m.set_shader_parameter("tone",Color("35551a"))
		m.set_shader_parameter("second",Color("7c9a38"))
		_mats["leaf0"]=m
	many(n,_mats["card"],_mats["leaf0"],places,ids)
	if absf(a.x-b.x)<.01 or absf(a.z-b.z)<.01:solid(n,Vector3(0,0,0),Vector3(wide,1,long_))

func picket(a:Vector3,b:Vector3,tone:="e9e7df")->void:
	var long_:=a.distance_to(b)
	var n:=node(view,(a+b)*.5,atan2((b-a).x,(b-a).z))
	var m:=mat("paint",tone,"808080",{"dirt":.5})
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var slat:=BoxMesh.new()
	slat.size=Vector3(.02,.86,.075)
	st.append_from(slat,0,Transform3D(Basis(),Vector3(0,.47,0)))
	var top:=PrismMesh.new()
	top.size=Vector3(.075,.05,.02)
	st.append_from(top,0,Transform3D(Basis(Vector3.UP,PI*.5),Vector3(0,.925,0)))
	var mesh:=st.commit()
	var places:=[]
	for i in int(long_/.13):places.append(Transform3D(Basis(Vector3.RIGHT,rng.randfn(0,.006)),Vector3(0,0,-long_*.5+.065+i*.13)))
	many(n,mesh,m,places)
	for y in [.25,.70]:box(n,Vector3(-.025,y,0),Vector3(.03,.07,long_),m)
	for i in int(long_/2.4)+1:box(n,Vector3(-.05,.5,-long_*.5+i*2.4),Vector3(.09,1.,.09),m)
	solid(n,Vector3.ZERO,Vector3(.14,1,long_))

# ---------------------------------------------------------------- houses

## A wall along z of `n` from z0 to z1 at x, with holes: [z, width, bottom, top]. Two skins: outside (towards +x if out>0) and inside.
func wall(n:Node3D,along:String,x:float,z0:float,z1:float,y0:float,y1:float,holes:Array,outer:Material,inner:Material,thick:=.16,out:=1.,solid_:=true):
	var cuts:=holes.duplicate()
	cuts.sort_custom(func(a,b):return a[0]<b[0])
	var parts:=[]
	var z:=z0
	for h in cuts:
		var a:float=h[0]-h[1]*.5
		var b:float=h[0]+h[1]*.5
		if a>z:parts.append([z,a,y0,y1,true])
		if h[2]>y0:parts.append([a,b,y0,h[2],true])
		if h[3]<y1:parts.append([a,b,h[3],y1,h[2]<=y0+.05 and false])
		z=b
	if z<z1:parts.append([z,z1,y0,y1,true])
	for p in parts:
		# What stands behind a closed piece of wall need not be drawn, in a room whose view asks for it (use_occlusion_culling).
		if (p[1]-p[0])*(p[3]-p[2])>.5:
			var o:=OccluderInstance3D.new()
			var hides:=BoxOccluder3D.new()
			hides.size=Vector3(.02,p[3]-p[2]-.02,p[1]-p[0]-.02) if along=="z" else Vector3(p[1]-p[0]-.02,p[3]-p[2]-.02,.02)
			o.occluder=hides
			n.add_child(o)
			o.position=Vector3(x,(p[2]+p[3])*.5,(p[0]+p[1])*.5) if along=="z" else Vector3((p[0]+p[1])*.5,(p[2]+p[3])*.5,x)
		for k in 2:
			var off:=(thick*.25)*(out if k==0 else -out)
			var c:=Vector3(x+off,(p[2]+p[3])*.5,(p[0]+p[1])*.5)
			var s:=Vector3(thick*.5,p[3]-p[2],p[1]-p[0])
			if along=="x":
				c=Vector3(c.z,c.y,c.x)
				s=Vector3(s.z,s.y,s.x)
			box(n,c,s,outer if k==0 else inner)
		if solid_ and p[4]:
			var c:=Vector3(x,0,(p[0]+p[1])*.5)
			var s:=Vector3(thick,1,p[1]-p[0])
			if along=="x":
				c=Vector3(c.z,0,c.x)
				s=Vector3(s.z,1,s.x)
			solid(n,c,s)

## Blind cloth: a rough weave, a pressed fold every seven centimetres, and years of sun.
var linen_:StandardMaterial3D
func _linen()->StandardMaterial3D:
	if linen_!=null:return linen_
	var im:=Image.create(128,128,false,Image.FORMAT_RGB8)
	var g:=RandomNumberGenerator.new()
	g.seed=71
	var warp:=[]
	for x in 128:warp.append(g.randf_range(-.035,.035))
	for y in 128:
		var weft:=g.randf_range(-.03,.03)
		var fold:=fposmod(y/32.,1.)
		var press:=.10*sin(fold*TAU)-.20*exp(-pow((fold-.5)*22.,2.))
		for x in 128:
			var k:float=.93+warp[x]+weft+press+g.randf_range(-.03,.03)
			im.set_pixel(x,y,Color(.73*k,.68*k,.565*k))
	im.generate_mipmaps()
	linen_=StandardMaterial3D.new()
	linen_.albedo_texture=ImageTexture.create_from_image(im)
	linen_.uv1_triplanar=true
	linen_.uv1_scale=Vector3.ONE/.28
	linen_.roughness=.97
	linen_.backlight_enabled=true
	linen_.backlight=Color(.30,.27,.20)
	linen_.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return linen_

func window(n:Node3D,along:String,at:Vector3,wide:float,tall:float,trim:Material,out:=1.,how:={})->Node3D:
	var w:=node(n,at,0. if along=="z" else PI*.5)
	var o:=out if along=="z" else -out
	var f:=.075
	for s in [-1,1]:
		box(w,Vector3(0,0,s*(wide*.5+f*.4)),Vector3(.20,tall+f*2.,f),trim,.008)
		box(w,Vector3(0,s*(tall*.5+f*.4),0),Vector3(.20 if s>0 else .27,f,wide+f*2.6),trim,.008)
	for s in ([0] if wide<1.3 else [-1,1]):box(w,Vector3(0,0,s*wide/6.),Vector3(.045,tall,.035),trim)
	box(w,Vector3(0,0,0),Vector3(.045,.035,wide),trim)
	if how.get("blind",false):
		# A roller blind. It hangs from the top of the frame; scale y rolls it up. Hidden until somebody has pulled it down.
		var b:=node(w,Vector3(-o*.062,tall*.5+.02,0))
		b.set_meta("moves",true)
		var linen:=_linen()
		box(b,Vector3(0,-(tall+.03)*.5,0),Vector3(.006,tall+.05,wide+.05),linen)
		var bar:=node(b,Vector3(0,-(tall+.05),0))
		box(bar,Vector3(0,.012,0),Vector3(.016,.024,wide+.03),plain("8d8268",.8),.004)
		rod(w,[Vector3(-o*.062,tall*.5+.03,-wide*.5-.02),Vector3(-o*.062,tall*.5+.03,wide*.5+.02)],.022,linen,12)
		b.hide()
		blinds.append({"node":b,"bar":bar,"tall":tall,"at":w.global_transform*Vector3(-o*.062,0,0),"wide":wide})
	var pane:=box(w,Vector3(o*.01,0,0),Vector3(.008,tall,wide),glass("8fa9ba",.22) if how.get("open",true) else plain("12181d",.05,.4))
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if how.get("curtains",true):
		var cl:=mat("cloth",how.get("cloth","d8d2c4"))
		cl.set_shader_parameter("still",true)
		var share:float=how.get("share",.26)
		for s in [-1,1]:
			var st:=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var cols:=26
			for j in 2:
				for i in cols+1:
					var u:=float(i)/cols
					st.set_uv(Vector2(u,j))
					st.add_vertex(Vector3(-o*(.13+.022*sin(u*26.+s)+.008*sin(u*61.)),(j-.5)*(tall+.14),s*(wide*.5+.06-u*wide*share)))
			for i in cols:
				for e in [i,i+1,i+cols+1,i+1,i+cols+2,i+cols+1]:st.add_index(e)
			st.generate_normals()
			var c:=Forms.put(w,st.commit(),_two_sided(cl,"cloth"+str(how.get("cloth","d8d2c4"))))
			c.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	if how.get("shutters",false):
		for s in [-1,1]:box(w,Vector3(o*.11,0,s*(wide*.5+.30)),Vector3(.035,tall+.05,.36),mat("siding",how.get("shutter","34465a"),"808080",{"scale":2.2,"dirt":0.}))
	return w

func _two_sided(_m:Material,id:String)->Material:
	if not _mats.has("2"+id):
		var s:=StandardMaterial3D.new()
		s.albedo_color=Color(id.trim_prefix("cloth"))
		s.cull_mode=BaseMaterial3D.CULL_DISABLED
		s.roughness=1.
		s.backlight_enabled=true
		s.backlight=Color(id.trim_prefix("cloth"))*.55
		_mats["2"+id]=s
	return _mats["2"+id]

## A door that turns on its hinge. Local: the opening lies along `along`, hinge at -wide/2.
func door(n:Node3D,along:String,at:Vector3,wide:float,tone:String,name_:String,way:=1.,front:=false)->Dictionary:
	var hinge:=node(n,at+(Vector3(0,0,-wide*.5) if along=="z" else Vector3(-wide*.5,0,0)),0. if along=="z" else PI*.5)
	var leaf:=node(hinge,Vector3.ZERO)
	leaf.set_meta("moves",true)
	var m:=mat("paint",tone,"808080",{"still":true,"rough":.45,"dirt":.0})
	var tall:=2.04
	box(leaf,Vector3(0,tall*.5+.01,wide*.5),Vector3(.042,tall,wide-.012),m,.004)
	for q in [[.30,.52],[.98,.62],[1.62,.52]]:
		for s in [-1,1]:
			for side in [-1,1]:box(leaf,Vector3(side*.0215,q[0]+.02,wide*.5+s*wide*.215),Vector3(.010,q[1]*.86 if q[0]<1.6 else .50,wide*.30),m,.004)
	var brass:=plain("b59a5a" if front else "a9a9a4",.28,.9)
	for side in [-1,1]:
		rod(leaf,[Vector3(side*.02,1.0,wide-.075),Vector3(side*.062,1.0,wide-.075)],.009,brass)
		turned(leaf,[Vector2(.0,.0),Vector2(.020,.004),Vector2(.029,.016),Vector2(.026,.030),Vector2(.0,.038)],brass,Vector3(side*.050,1.0,wide-.075),Vector3(0,0,-side*PI*.5))
		turned(leaf,[Vector2(.0,.006),Vector2(.028,.005),Vector2(.030,.0)],brass,Vector3(side*.021,1.0,wide-.075),Vector3(0,0,-side*PI*.5))
	var trim:=mat("paint","eeece4","808080",{"dirt":.1})
	for s in [-1,1]:box(hinge,Vector3(0,1.04,wide*.5+s*(wide*.5+.031)),Vector3(.20,2.12,.07),trim,.006)
	box(hinge,Vector3(0,2.10,wide*.5),Vector3(.20,.08,wide+.14),trim,.006)
	var r:=solid(n,at,Vector3(.10,1,wide) if along=="z" else Vector3(wide,1,.10))
	solids.erase(r)
	var d:={"leaf":leaf,"at":n.global_transform*(at+Vector3(0,1.,0)),"open":0.,"to":0.,"v":0.,"rect":r,"way":way,"name":name_}
	doors.append(d)
	return d

func roof(n:Node3D,x0:float,x1:float,z0:float,z1:float,y:float,rise:float,m:Material,gable:Material,ridge:="z")->void:
	var trim:=mat("paint","ecebe4","808080",{"dirt":.2})
	var over:=.45
	var half:=(x1-x0)*.5 if ridge=="z" else (z1-z0)*.5
	var long_:=(z1-z0) if ridge=="z" else (x1-x0)
	var r:=node(n,Vector3((x0+x1)*.5,y,(z0+z1)*.5),0. if ridge=="z" else PI*.5)
	var a:=atan2(rise,half)
	var slope:=Vector2(half+over,(half+over)*tan(a)).length()
	for s in [-1,1]:
		var c:=Vector3(s*(half+over)*.5,rise-(half+over)*.5*tan(a)+.07,0)
		box(r,c,Vector3(slope,.10,long_+over*2.),m,0.,Vector3(0,0,-s*a))
		box(r,Vector3(s*(half+over),rise-(half+over)*tan(a)+.02,0),Vector3(.03,.17,long_+over*2.),trim)
		rod(r,[Vector3(s*(half+over+.05),rise-(half+over)*tan(a)+.04,-long_*.5-over),Vector3(s*(half+over+.05),rise-(half+over)*tan(a)+.02,long_*.5+over)],.055,trim,8)
		for e in [-1,1]:box(r,Vector3(s*(half+over)*.5,rise-(half+over)*.5*tan(a)+.02,e*(long_*.5+over)),Vector3(slope,.20,.03),trim,0.,Vector3(0,0,-s*a))
	for e in [-1,1]:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v in ([Vector3(-half,0,0),Vector3(0,rise,0),Vector3(half,0,0)] if e>0 else [Vector3(half,0,0),Vector3(0,rise,0),Vector3(-half,0,0)]):
			st.set_normal(Vector3(0,0,e))
			st.add_vertex(v)
		Forms.put(r,st.commit(),gable,Vector3(0,0,e*long_*.5))

## A two-storey house nobody can enter. Local: the front is at x 0 and looks to +x, 11 wide along z, 8 deep. face: turn in quarter turns.
func big_house(at:Vector3,turn:float,how:={})->Node3D:
	var n:=node(view,at,turn)
	var skin:=mat(how.get("wall","siding"),how.get("tone","c9d2d6"),how.get("second","6a4a3a"))
	var low:=mat("brick","8c5444","5a4038") if how.get("base",false) else skin
	var tiles:=mat("shingles",how.get("roof","4b4a4c"))
	var trim:=mat("paint",how.get("trim","efede6"),"808080",{"dirt":.2})
	var inner:=plain("8a8478",1.)
	var ups:=[[-2.6,1.2,3.75,5.05],[0.,.9,3.75,5.05],[2.6,1.2,3.75,5.05]]
	wall(n,"z",0.,-4.,4.,.35,2.95,[[-.2,1.0,.35,2.45],[-2.5,1.7,1.0,2.45]],low,inner)
	wall(n,"z",0.,-4.,4.,2.95,5.7,ups,skin,inner,.16,1.,false)
	for s in [-1,1]:
		wall(n,"x",s*4.,-8.,0.,.35,5.7,[[-5.6,1.1,3.75,5.05],[-2.6,1.1,1.2,2.4]],skin,inner,.16,s)
	wall(n,"z",-8.,-4.,4.,.35,5.7,[],skin,inner,.16,-1.)
	box(n,Vector3(-4,.17,0),Vector3(8.1,.36,8.1),mat("slabs","8a8780"))
	box(n,Vector3(-4,2.95,0),Vector3(7.8,.2,7.8),plain("756f66",1.))
	box(n,Vector3(-4,.36,0),Vector3(7.8,.05,7.8),plain("5d5046",1.))
	for s in [-1,1]:
		for x in [0.,-8.]:box(n,Vector3(x,3.02,s*4.),Vector3(.20,5.35,.20),trim)
	box(n,Vector3(.09,2.95,0),Vector3(.05,.16,8.2),trim)
	var glassy:={"cloth":how.get("cloth","d8d2c4"),"shutters":how.get("shutters",true),"shutter":how.get("shutter","34465a"),"share":.3}
	for q in ups:window(n,"z",Vector3(0,4.4,q[0]),q[1],1.3,trim,1.,glassy)
	var plain_:=glassy.duplicate()
	plain_.shutters=false
	window(n,"z",Vector3(0,1.72,-2.5),1.7,1.45,trim,1.,plain_)
	for s in [-1,1]:
		window(n,"x",Vector3(-5.6,4.4,s*4.),1.1,1.3,trim,s,plain_)
		window(n,"x",Vector3(-2.6,1.8,s*4.),1.1,1.2,trim,s,plain_)
	var dn:=doors.size()
	door(n,"z",Vector3(0,.37,-.2),1.0,how.get("door","7a2f2a"),"",1.,true)
	doors.resize(dn)
	roof(n,-8.,0.,-4.,4.,5.7,2.3,tiles,skin)
	# the garage
	var gz:=6.4
	wall(n,"z",-.6,4.05,8.8,.05,2.75,[[6.45,3.0,.05,2.25]],skin,inner)
	wall(n,"x",8.8,-7.,-.6,.05,2.75,[],skin,inner)
	wall(n,"z",-7.,4.05,8.8,.05,2.75,[],skin,inner,.16,-1.)
	roof(n,-7.,-.6,4.0,8.8,2.75,1.3,tiles,skin,"x")
	var gate:=mat("paint",how.get("garage","e4e2da"),"808080",{"dirt":.4})
	for k in 4:
		box(n,Vector3(-.62,.33+k*.55,6.45),Vector3(.05,.54,2.98),gate,.01)
		for z in 4:box(n,Vector3(-.592,.33+k*.55,6.45-1.11+z*.74),Vector3(.02,.34,.60),gate if k<3 else plain("1a2126",.08,.3),.008)
	solid(n,Vector3(-.62,0,6.45),Vector3(.1,1,3.))
	# the porch
	var deck:=mat("boards","8d8375","6c6358",{"rough":.7})
	box(n,Vector3(.95,.25,-.4),Vector3(1.9,.14,4.6),deck)
	box(n,Vector3(.95,.10,-.4),Vector3(1.8,.2,4.5),trim)
	for k in 2:box(n,Vector3(2.05+k*.28,.17-.10*k,-.2),Vector3(.30,.10,1.5),deck)
	for z in [-2.55,-1.05,.65,1.75]:
		box(n,Vector3(1.78,1.42,z),Vector3(.13,2.24,.13),trim,.01)
		box(n,Vector3(1.78,2.50,z),Vector3(.22,.10,.22),trim,.01)
		box(n,Vector3(1.78,.40,z),Vector3(.20,.14,.20),trim,.01)
	for q in [[-1.8,1.4],[1.2,1.0]]:
		for y in [.48,1.12]:box(n,Vector3(1.78,y,q[0]),Vector3(.05,.05,q[1]),trim)
		for k in int(q[1]/.12):box(n,Vector3(1.78,.80,q[0]-q[1]*.5+.06+k*.12),Vector3(.025,.62,.025),trim)
	box(n,Vector3(.95,2.68,-.4),Vector3(2.1,.12,4.8),tiles,0.,Vector3(0,0,-.13))
	box(n,Vector3(1.86,2.60,-.4),Vector3(.10,.20,4.8),trim)
	solid(n,Vector3(1.0,0,-1.75),Vector3(1.9,1,1.8))
	solid(n,Vector3(1.0,0,1.2),Vector3(1.9,1,1.3))
	# a drive and a path
	var c:=mat("slabs","a8a49a","808080",{"dirt":.5})
	box(n,Vector3(3.55,.012,6.45),Vector3(8.2,.05,3.3),c)
	box(n,Vector3(4.9,.012,-.2),Vector3(5.6,.05,1.2),c)
	return n

## A bungalow one can walk through. Front at x 0 looking to +x, z -5..5, x -8..0. Returns the node; doors are in `doors`.
func home(at:Vector3,turn:float,how:={})->Node3D:
	var n:=node(view,at,turn)
	var name_:String=how.get("name","home")
	var skin:=mat(how.get("wall","siding"),how.get("tone","dcd8c6"),"6a4a3a")
	var trim:=mat("paint","efede6","808080",{"dirt":.15})
	var paper:=mat("plaster",how.get("inside","d6cfbf"),"808080",{"dirt":.12})
	var paper2:=mat("plaster",how.get("inside2","b9c4c2"),"808080",{"dirt":.12})
	var tiles:=mat("shingles",how.get("roof","5b4a40"))
	var H:=2.55
	box(n,Vector3(-4,-.05,0),Vector3(8.1,.14,10.1),mat("slabs","8a8780"))
	wall(n,"z",0.,-5.,5.,.0,H,[[0.,1.,.0,2.08],[-2.9,1.9,.85,2.1],[2.9,1.9,.85,2.1]],skin,paper)
	wall(n,"z",-8.,-5.,5.,.0,H,[[3.,1.,.0,2.08],[-2.9,1.5,.95,2.1]],skin,paper2,.16,-1.)
	wall(n,"x",-5.,-8.,0.,.0,H,[[-6.2,1.2,.95,2.1],[-2.,1.2,.95,2.1]],skin,paper,.16,-1.)
	wall(n,"x",5.,-8.,0.,.0,H,[[-6.2,1.2,1.05,2.1],[-2.,1.2,.95,2.1]],skin,paper,.16,1.)
	wall(n,"z",-4.2,-5.,5.,.0,H,[[.2,1.2,.0,2.2],[3.,1.,.0,2.08]],paper,paper2,.12)
	wall(n,"x",-.6,-8.,-4.26,.0,H,[[-5.4,.9,.0,2.08]],paper2,paper,.12,-1.)
	wall(n,"x",1.,-8.,-4.26,.0,H,[],paper,paper2,.12,-1.)
	box(n,Vector3(-4,H+.05,0),Vector3(8.1,.1,10.1),mat("plaster","e9e6de","808080",{"dirt":.05}))
	var wood:=mat("boards",how.get("floor","8a5f3a"),"5a3a22",{"rough":.32})
	box(n,Vector3(-4,.022,0),Vector3(7.9,.02,9.9),wood)
	box(n,Vector3(-6.1,.030,-2.8),Vector3(3.7,.02,4.3),mat("carpet",how.get("carpet","8c8a86")))
	box(n,Vector3(-6.1,.030,3.),Vector3(3.7,.02,3.9),mat("lino","cfcabc","a39a86",{"scale":2.,"rough":.25}))
	roof(n,-8.,0.,-5.,5.,H+.05,1.9,tiles,skin)
	var g:={"cloth":how.get("cloth","e4dcc8"),"share":.24,"shutters":how.get("shutters",false),"blind":how.get("blind",false)}
	for z in [-2.9,2.9]:window(n,"z",Vector3(0,1.475,z),1.9,1.25,trim,1.,g)
	window(n,"z",Vector3(-8,1.525,-2.9),1.5,1.15,trim,-1.,g)
	for s in [-1,1]:
		window(n,"x",Vector3(-6.2,1.525 if s<0 else 1.575,s*5.),1.2,1.15 if s<0 else 1.05,trim,s,g)
		window(n,"x",Vector3(-2.,1.525,s*5.),1.2,1.15,trim,s,g)
	door(n,"z",Vector3(0,.03,0),1.,how.get("door","2f4f4a"),name_+" front",-1.,true)
	door(n,"z",Vector3(-8,.03,3.),1.,"e2e0d8",name_+" back",1.,true)
	door(n,"x",Vector3(-5.4,.03,-.6),.9,"e2e0d8",name_+" bedroom",1.)
	door(n,"z",Vector3(-4.2,.03,3.),1.,"e2e0d8",name_+" kitchen",-1.)
	for q in [["z",-.085,-5.,-.55],["z",-.085,.55,5.],["z",-4.12,-5.,-.42],["z",-4.12,.82,2.45],["z",-4.12,3.55,5.]]:box(n,Vector3(q[1],.075,(q[2]+q[3])*.5),Vector3(.02,.10,q[3]-q[2]),trim)
	for s in [-1,1]:box(n,Vector3(-2.1,.075,s*4.91),Vector3(4.,.10,.02),trim)
	# a step, a path and a lamp by the door
	var c:=mat("slabs","a8a49a","808080",{"dirt":.5})
	box(n,Vector3(.75,-.03,0),Vector3(1.4,.10,1.9),c)
	box(n,Vector3(4.2,.012,0),Vector3(6.6,.05,1.2),c)
	turned(n,[Vector2(.03,0),Vector2(.06,.02),Vector2(.075,.16),Vector2(.03,.20)],glass("f2e6c4",.7),Vector3(.18,1.85,.78))
	_furnish(n,how)
	return n

func cushion(n:Node,at:Vector3,s:Vector3,tone:String,turn:=Vector3.ZERO):
	var m:=mat("cloth",tone,"808080",{"still":true})
	return box(n,at,s,m,minf(s.x,minf(s.y,s.z))*.42,turn)

func _furnish(n:Node3D,how:Dictionary):
	var oak:=mat("boards","7a5638","4e3422",{"rough":.38,"still":true,"scale":.9})
	var white:=mat("paint","e8e5dc","808080",{"dirt":0.,"rough":.4})
	var sofa:String=how.get("sofa","5f7080")
	# the living room
	var s:=node(n,Vector3(-2.2,.03,-4.28),0.)
	cushion(s,Vector3(0,.26,0),Vector3(2.1,.30,.88),sofa)
	cushion(s,Vector3(0,.58,-.36),Vector3(2.1,.66,.24),sofa,Vector3(-.12,0,0))
	for x in [-1.,1.]:cushion(s,Vector3(x,.40,.02),Vector3(.22,.42,.90),sofa)
	for x in [-.46,.46]:cushion(s,Vector3(x,.47,.06),Vector3(.90,.17,.70),sofa)
	cushion(s,Vector3(-.68,.70,-.14),Vector3(.42,.40,.16),"c8a45a",Vector3(-.35,.2,.1))
	solid(s,Vector3.ZERO,Vector3(2.3,1,.95))
	box(n,Vector3(-2.2,.036,-2.6),Vector3(2.6,.012,1.9),mat("carpet",how.get("rug","7a4a42")))
	var t:=node(n,Vector3(-2.2,.03,-2.9),0.)
	box(t,Vector3(0,.40,0),Vector3(1.15,.04,.58),oak,.012)
	for x in [-1,1]:
		for z in [-1,1]:box(t,Vector3(x*.50,.19,z*.23),Vector3(.05,.38,.05),oak,.006)
	solid(t,Vector3.ZERO,Vector3(1.15,1,.58))
	var paper:=mat("paint","dcd8cc","808080",{"dirt":0.,"still":true})
	box(t,Vector3(-.28,.425,.05),Vector3(.21,.006,.29),paper,0.,Vector3(0,.3,0))
	turned(t,[Vector2(0,0),Vector2(.036,0),Vector2(.041,.09),Vector2(.036,.09),Vector2(.031,.012),Vector2(0,.012)],plain("4c6d8a",.3),Vector3(.30,.42,-.08))
	var shelf:=node(n,Vector3(-3.92,.03,-3.6),0.)
	for y in [.02,.42,.82,1.22,1.62]:box(shelf,Vector3(0,y+.02,0),Vector3(.30,.035,1.3),oak)
	for z in [-1,1]:box(shelf,Vector3(0,.83,z*.65),Vector3(.30,1.68,.035),oak)
	for y in 4:
		var z:=-.60
		while z<.45:
			var w:=rng.randf_range(.018,.05)
			var h:=rng.randf_range(.19,.30)
			box(shelf,Vector3(-.01,.055+y*.4+h*.5,z+w*.5),Vector3(.18,h,w*.94),plain(["7a3b32","34506a","5d6b45","b59a5a","3a3a42","a8785a"][rng.randi()%6],.8),0.,Vector3(rng.randf_range(-.03,.03),0,0))
			z+=w
	solid(shelf,Vector3.ZERO,Vector3(.32,1,1.35))
	var tv:=node(n,Vector3(-2.2,.03,4.62),0.)
	box(tv,Vector3(0,.25,0),Vector3(1.5,.46,.42),oak,.01)
	box(tv,Vector3(0,.86,.02),Vector3(1.15,.68,.05),plain("15171a",.25),.012)
	box(tv,Vector3(0,.86,-.008),Vector3(1.09,.61,.006),plain("07090b",.06,.2))
	solid(tv,Vector3.ZERO,Vector3(1.5,1,.45))
	var arm:=node(n,Vector3(-.95,.03,3.7),PI*1.12)
	cushion(arm,Vector3(0,.28,0),Vector3(.80,.30,.78),how.get("chair","8a6a4a"))
	cushion(arm,Vector3(0,.62,-.32),Vector3(.80,.72,.20),how.get("chair","8a6a4a"),Vector3(-.16,0,0))
	for x in [-1,1]:cushion(arm,Vector3(x*.40,.42,0),Vector3(.18,.40,.78),how.get("chair","8a6a4a"))
	solids.append(_around(n,Vector3(-.95,0,3.7),.95))
	# the bedroom: the head of the bed is at the back wall
	var b:=node(n,Vector3(-6.75,.03,-2.9),0.)
	box(b,Vector3(-1.10,.55,0),Vector3(.06,1.05,1.65),oak,.015)
	box(b,Vector3(0,.20,0),Vector3(2.1,.18,1.55),oak,.012)
	cushion(b,Vector3(0,.38,0),Vector3(2.05,.26,1.5),"e6e2d8")
	for z in [-1,1]:cushion(b,Vector3(-.78,.55,z*.37),Vector3(.44,.15,.64),"ece9e0",Vector3(0,0,.16))
	var quilt:=mat("cloth",how.get("quilt","6f86a0"),"808080",{"still":true})
	box(b,Vector3(.28,.49,0),Vector3(1.52,.11,1.62),quilt,.05)
	for z in [-1,1]:box(b,Vector3(.28,.34,z*.79),Vector3(1.50,.34,.05),quilt,.022)
	solid(b,Vector3.ZERO,Vector3(2.2,1,1.62))
	var side:=node(n,Vector3(-7.7,.03,-1.72),0.)
	box(side,Vector3(0,.27,0),Vector3(.42,.52,.44),oak,.01)
	turned(side,[Vector2(.0,.0),Vector2(.07,.0),Vector2(.05,.03),Vector2(.018,.06),Vector2(.018,.22)],plain("a09070",.4,.5),Vector3(-.05,.53,0))
	turned(side,[Vector2(.13,.20),Vector2(.085,.37)],mat("cloth","ece2c8"),Vector3(-.05,.53,0))
	solid(side,Vector3.ZERO,Vector3(.44,1,.46))
	var robe:=node(n,Vector3(-4.66,.03,-4.2),0.)
	box(robe,Vector3(.295,1.0,0),Vector3(.03,2.0,1.35),oak)          # hollow: scopo_town._robe hangs the doors
	for z in [-1,1]:box(robe,Vector3(0,1.0,z*.665),Vector3(.62,2.0,.03),oak)
	for y in [.04,1.98]:box(robe,Vector3(0,y,0),Vector3(.61,.05,1.32),oak)
	solid(robe,Vector3.ZERO,Vector3(.64,1,1.36))
	# the kitchen
	var k:=node(n,Vector3(-6.1,.03,4.62),0.)
	box(k,Vector3(0,.44,0),Vector3(3.6,.86,.58),white,.008)
	box(k,Vector3(0,.89,-.01),Vector3(3.64,.04,.63),plain("3a3b3d",.25),.01)
	for i in 6:
		box(k,Vector3(-1.5+i*.6,.46,-.30),Vector3(.56,.74,.02),white,.006)
		rod(k,[Vector3(-1.5+i*.6-.08,.74,-.325),Vector3(-1.5+i*.6+.08,.74,-.325)],.006,plain("a9a9a4",.3,.8),8)
	for i in [0,1,4,5]:box(k,Vector3(-1.5+i*.6,1.88,.12),Vector3(.58,.66,.33),white,.006)
	rod(k,[Vector3(-.1,.90,.16),Vector3(-.1,1.14,.16),Vector3(-.1,1.20,.10),Vector3(-.1,1.18,-.02),Vector3(-.1,1.13,-.03)],.011,plain("c9cbcb",.15,.95))
	box(k,Vector3(-.1,.906,-.02),Vector3(.56,.012,.40),plain("8d9294",.3,.8),.004)
	solid(k,Vector3.ZERO,Vector3(3.64,1,.64))
	box(n,Vector3(-4.62,.90,1.42),Vector3(.68,1.74,.70),plain("d9dbd9",.3),.03)
	solid(n,Vector3(-4.62,0,1.42),Vector3(.70,1,.72))
	var d:=node(n,Vector3(-6.55,.03,2.35),0.)
	turned(d,[Vector2(0,.70),Vector2(.42,.70),Vector2(.43,.72),Vector2(.42,.74),Vector2(0,.74)],oak)
	turned(d,[Vector2(.24,0),Vector2(.20,.03),Vector2(.045,.08),Vector2(.04,.70)],oak)
	solid(d,Vector3.ZERO,Vector3(.8,1,.8))
	turned(d,[Vector2(0,0),Vector2(.06,.0),Vector2(.13,.06),Vector2(.125,.06),Vector2(.05,.01),Vector2(0,.01)],plain("dfe3e2",.2),Vector3(.05,.74,0))

func _around(n:Node3D,at:Vector3,size:float)->Rect2:
	var c:Vector3=n.global_transform*at
	return Rect2(c.x-size*.5,c.z-size*.5,size,size)

# ---------------------------------------------------------------- things

## Returns {node, front, back, crank, pedals[-1,1], grips[-1,1], seat, turn(metres)}. It faces +Z and stands on y 0.
func bicycle(parent:Node,tone:="2f5d86")->Dictionary:
	var n:=node(parent,Vector3.ZERO)
	var paint:=plain(tone,.22,.35)
	var steel:=plain("b9bcbd",.22,.95)
	var rubber:=plain("17181a",.85)
	var R:=.335
	var wheels:=[]
	for z in [.54,-.50]:
		var w:=node(n,Vector3(0,R,z))
		for q in [[R-.018,.018,rubber],[R-.043,.011,steel]]:
			var ring:=TorusMesh.new()
			ring.inner_radius=q[0]-q[1]
			ring.outer_radius=q[0]+q[1]
			ring.rings=40
			ring.ring_segments=8
			Forms.put(w,ring,q[2],Vector3.ZERO,Vector3(0,0,PI*.5))
		for k in 28:
			var a:=TAU*k/28.
			var b:=a+(.42 if k%2==0 else -.42)
			var s:=.022 if k%4<2 else -.022
			rod(w,[Vector3(s,sin(b)*.018,cos(b)*.018),Vector3(0,sin(a)*(R-.045),cos(a)*(R-.045))],.0011,steel,4)
		rod(w,[Vector3(-.045,0,0),Vector3(.045,0,0)],.017,steel)
		wheels.append(w)
	var hub:=Vector3(0,R,-.50)
	var bb:=Vector3(0,.285,-.06)
	var top:=Vector3(0,.80,-.24)
	var head:=Vector3(0,.82,.36)
	var headl:=Vector3(0,.70,.395)
	for q in [[bb,top,.016],[bb,headl,.018],[top+Vector3(0,-.04,.0),head+Vector3(0,-.03,0),.015],[headl+Vector3(0,-.02,.005),head+Vector3(0,.03,-.01),.021]]:rod(n,[q[0],q[1]],q[2],paint,12)
	for s in [-1,1]:
		rod(n,[bb+Vector3(s*.03,0,0),hub+Vector3(s*.058,0,0)],.0085,paint,8)
		rod(n,[top+Vector3(s*.012,-.03,0),hub+Vector3(s*.058,0,0)],.007,paint,8)
	var fork:=node(n,Vector3(0,0,0))
	for s in [-1,1]:rod(fork,[headl+Vector3(s*.045,-.03,.01),headl+Vector3(s*.055,-.14,.03),Vector3(s*.055,R,.54)],.0105,paint,8)
	rod(fork,[headl+Vector3(-.05,-.03,.01),headl+Vector3(.05,-.03,.01)],.014,paint,8)
	rod(fork,[head,head+Vector3(0,.14,-.035)],.013,steel)
	rod(fork,[Vector3(-.29,1.01,.21),Vector3(-.17,1.01,.31),Vector3(-.05,.965,.34),Vector3(.05,.965,.34),Vector3(.17,1.01,.31),Vector3(.29,1.01,.21)],.011,steel)
	var grips:={}
	for s in [-1,1]:
		rod(fork,[Vector3(s*.29,1.01,.21),Vector3(s*.205,1.01,.281)],.0165,rubber)
		grips[s]=Vector3(s*.25,1.01,.243)
	rod(n,[top+Vector3(0,.0,0),top+Vector3(0,.13,-.045)],.0125,steel)
	var sd:=node(n,top+Vector3(0,.155,-.05))
	box(sd,Vector3(0,0,-.05),Vector3(.15,.05,.14),rubber,.024)
	box(sd,Vector3(0,.004,.07),Vector3(.055,.040,.17),rubber,.019)
	var crank:=node(n,bb)
	turned(crank,[Vector2(0,-.004),Vector2(.088,-.003),Vector2(.092,0),Vector2(.088,.003),Vector2(0,.004)],steel,Vector3(-.045,0,0),Vector3(0,0,PI*.5),28)
	var pedals:={}
	for s in [-1,1]:
		rod(crank,[Vector3(s*.055,0,0),Vector3(s*.075,s*.170,0)],.0085,steel)
		var p:=node(crank,Vector3(s*.125,s*.170,0))
		box(p,Vector3.ZERO,Vector3(.09,.018,.07),rubber,.005)
		pedals[s]=p
	for q in [.045,-.045]:rod(n,[bb+Vector3(-.045,q*1.9,0),hub+Vector3(-.045,q*.75,0)],.003,plain("3a3a3a",.4,.8),5)
	turned(n,[Vector2(0,-.003),Vector2(.036,-.002),Vector2(.036,.002),Vector2(0,.003)],steel,hub+Vector3(-.045,0,0),Vector3(0,0,PI*.5),18)
	return {"node":n,"wheels":wheels,"crank":crank,"pedals":pedals,"grips":grips,"seat":top+Vector3(0,.18,-.10),"fork":fork,"radius":R,"gone":0.}

## Someone rides it. The wheels turn by the way gone, the legs by the gearing, the hands stay on the bar.
func ride(b:Dictionary,who,dt:float,speed:float,pedal:=true):
	b.gone+=speed*dt
	for w in b.wheels:w.rotation.x=b.gone/b.radius
	if pedal:b.push=b.get("push",0.)+speed*dt/b.radius*.40
	b.crank.rotation.x=b.get("push",0.)
	var tilt:=.035*sin(b.get("push",0.))*(1. if pedal else .2)
	b.node.rotation.z=tilt
	var w:Transform3D=b.node.global_transform
	who.global_transform=w
	who.seat=w*(b.seat as Vector3)
	for s in [-1,1]:
		var p:Node3D=b.pedals[s]
		p.rotation.x=-b.crank.rotation.x
		var a:float=b.crank.rotation.x+(0. if s>0 else PI)
		who.feet[s]={"at":Transform3D(w.basis*Basis(Vector3.RIGHT,.18+.22*sin(a)),p.global_position+w.basis*Vector3(0,.092,-.095)),"pole":Vector3(.10*s,.15,1.)}
		who.hands[s]={"at":Transform3D(w.basis*Basis(Vector3.UP,-s*.62+PI)*Basis(Vector3.RIGHT,-.35),w*(b.grips[s]+Vector3(s*.004,.032,-.075))),"grip":.86,"pole":Vector3(.8*s,-.6,-.4)}

func car(at:Vector3,turn:float,tone:="7d1f22")->Node3D:
	var n:=node(view,at,turn)
	var paint:=mat("paint",tone,"808080",{"still":true,"rough":.25,"gloss":1.,"dirt":.15})
	# rings from back to front: z, half width, bottom, belt, roof (roof 0: no cabin here), tuck of the roof
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows:=[[-2.22,.72,.40,.78],[-2.16,.80,.30,.90],[-1.75,.86,.24,.96],[-1.1,.88,.22,.95],[0.,.89,.22,.93],[.75,.89,.22,.92],[1.3,.87,.23,.86],[1.9,.82,.27,.77],[2.16,.74,.34,.66],[2.22,.66,.40,.58]]
	var n_:=12
	for r in rows:
		for i in n_+1:
			var u:=float(i)/n_
			var prof:=[Vector2(1.,r[2]),Vector2(1.03,lerpf(r[2],r[3],.35)),Vector2(1.02,lerpf(r[2],r[3],.72)),Vector2(.95,r[3]-.015),Vector2(.80,r[3]+.02),Vector2(.4,r[3]+.045),Vector2(0,r[3]+.05)]
			var k:=absf(u*2.-1.)
			var q:=(1.-k)*6.
			var a:Vector2=prof[int(minf(q,5.))].lerp(prof[int(minf(q,5.))+1],q-minf(floorf(q),5.))
			st.set_uv(Vector2(u,r[0]))
			st.add_vertex(Vector3(a.x*r[1]*(1. if u<.5 else -1.),a.y,r[0]))
	for j in rows.size()-1:
		for i in n_:
			var q:=j*(n_+1)+i
			for e in [q,q+n_+1,q+1,q+1,q+n_+1,q+n_+2]:st.add_index(e)
	st.generate_normals()
	Forms.put(n,st.commit(),paint)
	box(n,Vector3(0,.60,-2.19),Vector3(1.40,.36,.06),paint,.025)
	box(n,Vector3(0,.50,2.19),Vector3(1.30,.26,.06),paint,.025)
	# the cabin: dark glass between painted posts
	var dark:=plain("0c1114",.05,.35)
	var cab:=SurfaceTool.new()
	cab.begin(Mesh.PRIMITIVE_TRIANGLES)
	var low:=[Vector3(.80,.93,-1.70),Vector3(.80,.93,1.02)]
	var high:=[Vector3(.60,1.40,-1.12),Vector3(.60,1.41,.18)]
	for s in [1.,-1.]:
		var q:=[low[0],low[1],high[1],high[0]].map(func(v):return Vector3(v.x*s,v.y,v.z))
		for e in ([0,2,1,0,3,2] if s>0 else [0,1,2,0,2,3]):cab.add_vertex(q[e])
	for e in [[low[1],high[1],1.],[low[0],high[0],-1.]]:
		var q:=[e[0],Vector3(-e[0].x,e[0].y,e[0].z),Vector3(-e[1].x,e[1].y,e[1].z),e[1]]
		for i in ([0,2,1,0,3,2] if e[2]<0 else [0,1,2,0,2,3]):cab.add_vertex(q[i])
	cab.generate_normals()
	Forms.put(n,cab.commit(),dark).material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
	box(n,Vector3(0,1.42,-.47),Vector3(1.24,.05,1.34),paint,.024)
	for s in [-1,1]:
		for q in [[Vector3(.80,.93,1.02),Vector3(.61,1.41,.18)],[Vector3(.80,.93,-1.70),Vector3(.61,1.41,-1.12)],[Vector3(.82,.93,-.42),Vector3(.62,1.41,-.42)]]:rod(n,q.map(func(v):return Vector3(v.x*s,v.y,v.z)),.030,paint,8)
		box(n,Vector3(s*.95,.98,.72),Vector3(.18,.11,.08),paint,.03)
		for z in [1.38,-1.38]:
			var w:=node(n,Vector3(s*.80,.31,z))
			turned(w,[Vector2(.20,-.10),Vector2(.30,-.10),Vector2(.315,-.07),Vector2(.315,.07),Vector2(.30,.10),Vector2(.20,.10)],plain("151617",.9),Vector3.ZERO,Vector3(0,0,PI*.5),26)
			turned(w,[Vector2(.0,.07),Vector2(.05,.075),Vector2(.17,.055),Vector2(.205,.095)],plain("a4a8aa",.3,.85),Vector3.ZERO,Vector3(0,0,-s*PI*.5),26)
			turned(n,[Vector2(.36,-.02),Vector2(.36,.03)],plain("0a0a0b",1.),Vector3(s*.86,.33,z),Vector3(0,0,PI*.5),26)
		box(n,Vector3(s*.56,.66,2.17),Vector3(.30,.13,.08),plain("dfe6e8",.05,.3),.03)
		box(n,Vector3(s*.60,.74,-2.19),Vector3(.26,.14,.07),plain("8a1512",.15),.03)
	box(n,Vector3(0,.42,2.215),Vector3(.9,.10,.03),plain("16181a",.5),.01)
	box(n,Vector3(0,.55,-2.225),Vector3(.50,.11,.01),plain("e8e6da",.5),.004)
	solid(n,Vector3.ZERO,Vector3(1.85,1,4.5))
	return n

func mailbox(at:Vector3,turn:=0.):
	var n:=node(view,at,turn)
	box(n,Vector3(0,.5,0),Vector3(.09,1.,.09),mat("paint","e6e3da","808080",{"dirt":.5}),.008)
	box(n,Vector3(0,1.08,.05),Vector3(.17,.17,.44),plain("32373b",.4,.5),.05)
	box(n,Vector3(.095,1.12,.0),Vector3(.01,.10,.03),plain("a8231c",.5))
	solid(n,Vector3.ZERO,Vector3(.2,1,.2))

func bench(at:Vector3,turn:=0.,quarter:=true)->Node3D:
	var n:=node(view,at,turn)
	var wood:=mat("boards","8a6844","5e4228",{"still":true,"rough":.6})
	var iron:=plain("1d2224",.5,.6)
	for k in 4:box(n,Vector3(0,.44,-.16+k*.115),Vector3(1.6,.032,.095),wood,.008)
	for k in 3:box(n,Vector3(0,.58+k*.125,-.245-.035*k),Vector3(1.6,.095,.028),wood,.008,Vector3(-.25,0,0))
	for s in [-1,1]:
		rod(n,[Vector3(s*.66,0,.20),Vector3(s*.66,.41,.20),Vector3(s*.66,.41,-.20),Vector3(s*.66,.92,-.36)],.018,iron)
		rod(n,[Vector3(s*.66,.41,-.20),Vector3(s*.66,0,-.26)],.018,iron)
		rod(n,[Vector3(s*.66,.41,.20),Vector3(s*.66,.64,.20),Vector3(s*.66,.66,.10),Vector3(s*.66,.64,-.27)],.013,iron)
	if quarter:solid(n,Vector3(0,0,-.04),Vector3(1.6,1,.55))
	return n
