extends RefCounted
## F094. The house is full. Nobody saw them come: the light went out, every seat but one went down, and when it is back they are sitting there.
##   They have no faces, and all of them have it turned to him. fill() · watch(k) · stands(row) · ring(at) · clear() · step(dt)
## A hundred and forty-nine people cost what one does: they are meshes without bones, a few of each (tests/bake_audience.gd), and their heads turn in
## audience.gdshader.
const WHO:=["man_shirt","man_coat","woman_blouse","woman_old","woman_dress"]
const HAIR:={"man_shirt":"short04","man_coat":"short02","woman_blouse":"long01","woman_old":"bob02","woman_dress":"bob01"}
const NEAR:=2                                     # so many rows are made of the better ones
var r
var mats:=[]
var sets:={}                                      # "who pose size" -> MultiMesh
var folk:={}                                      # Vector2i -> {who, own:Color, pose}
var heed:=1.
var heed_to:=1.
var him:=Vector3(0,1.6,0)
var late:=Vector3(0,1.6,0)
var there:=false
var root:=Node3D.new()
var rng:=RandomNumberGenerator.new()

func _init(room):
	r=room
	rng.seed=94
	r.view.add_child(root)
	preload("res://scripts/rooms/people.gd").real(preload("res://scripts/rooms/audience.gdshader"))
	var last:=-1
	for y in r.ROWS:
		for x in r.ACROSS:
			if Vector2i(x,y)==r.MINE:continue
			var w:=rng.randi_range(0,WHO.size()-1)
			if w==last:w=(w+1)%WHO.size()
			last=w
			folk[Vector2i(x,y)]={"who":WHO[w],"own":Color(rng.randf(),rng.randf(),rng.randf(),1.),"pose":"sits","size":"near" if y<NEAR else "far","turn":rng.randf_range(-.10,.10)}
	for w in WHO:
		for pose in ["sits","stands"]:
			for size in ["near","far"]:_group(w,pose,size,20 if size=="near" else 44)
		_group(w,"over","near",5)
	place()

func _group(who:String,pose:String,size:String,most:int):
	var mesh:ArrayMesh=load("res://assets/people/house/%s_%s_%s.res"%[who,pose,size]).duplicate()
	for k in 2:
		var m:=ShaderMaterial.new()
		m.shader=preload("res://scripts/rooms/audience.gdshader")
		m.set_shader_parameter("neck",mesh.get_meta("neck"))
		if k==1:
			m.set_shader_parameter("strands_",true)
			m.set_shader_parameter("strands",load("res://assets/people/hair/%s.png"%HAIR[who]))
		mesh.surface_set_material(k,m)
		mats.append(m)
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=mesh
	mm.instance_count=most
	mm.visible_instance_count=0
	var n:=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.extra_cull_margin=1.
	n.layers=8                               # so that the lamp in the box can go by them (f094.gd): a shoulder one metre from his eye burns out white
	root.add_child(n)
	sets[who+pose+size]=mm

func _put(q:Dictionary,at:Transform3D):
	var mm:MultiMesh=sets[q.who+q.pose+q.size]
	var i:=mm.visible_instance_count
	if i>=mm.instance_count:return
	mm.visible_instance_count=i+1
	mm.set_instance_transform(i,at)
	mm.set_instance_custom_data(i,q.own)

## Everybody where they are now.
func place():
	for k in sets:sets[k].visible_instance_count=0
	for s in folk:
		var q:Dictionary=folk[s]
		if q.pose=="":continue
		var at:Vector3=r._seat_at(s)
		if q.has("at"):_put(q,q.at)
		else:_put(q,Transform3D(Basis(Vector3.UP,q.turn),at+Vector3(0,0,.045 if q.pose=="sits" else .16)))

func fill():
	there=true
	root.show()
	him=r.cam.position
	late=him

func clear():
	there=false
	root.hide()

## Row y gets to its feet. The one beside him stays where they are.
func stands(y:int,but:=[]):
	for s in folk:
		if s.y==y and not s in but:folk[s].pose="stands"
	place()

## How much one of them minds him, whatever the others do. 2: turns to him while everybody looks at the stage.
func minds(s:Vector2i,much:float):
	folk[s].own.a=much
	place()

## The whole house, round one seat. Nobody is left in the rows.
func ring(at:Vector3,free:float):
	var all:=folk.keys()
	all.sort_custom(func(a,b):return r._seat_at(a).distance_to(at)<r._seat_at(b).distance_to(at))
	var n:=0
	# Half round before him, and then the ones who look between those. The middle is kept for one of them.
	for rank in [[1.02,7,"over"],[1.46,9,"stands"],[1.95,11,"stands"]]:
		for i in rank[1]:
			var a:float=lerpf(-1.95,1.95,(i+.5)/float(rank[1]))+rng.randf_range(-.05,.05)
			if rank[0]<1. and absf(a)<free:continue
			var q:Dictionary=folk[all[n]]
			n+=1
			var p:Vector3=at+Vector3(sin(a),0,cos(a))*(rank[0]+rng.randf_range(-.04,.05))
			p.y=0.
			q.pose=rank[2]
			q.size="near"
			q.own.a=1.
			var d:Vector3=at-p
			q.at=Transform3D(Basis(Vector3.UP,atan2(d.x,d.z)),p)
	for i in range(n,all.size()):folk[all[i]].pose=""
	place()

func step(dt:float):
	if not there:return
	heed=lerpf(heed,heed_to,1.-exp(-dt*1.6))
	him=him.lerp(r.cam.position,1.-exp(-dt*5.))
	late=late.lerp(r.cam.position,1.-exp(-dt*1.3))
	for m in mats:
		m.set_shader_parameter("him",him)
		m.set_shader_parameter("him_late",late)
		m.set_shader_parameter("heed",heed)
