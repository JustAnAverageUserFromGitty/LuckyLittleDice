extends RefCounted
## Everybody on board (F083): the people of the theatre (tests/bake_audience.gd), sitting or bent over their knees. About a hundred of them cost what one does.
##   brace(row, on)     they bend down, row by row      look(at, much)    they turn their heads there      step(dt)
const WHO:=["man_shirt","man_coat","woman_blouse","woman_old","woman_dress"]
const HAIR:={"man_shirt":"short04","man_coat":"short02","woman_blouse":"long01","woman_old":"bob02","woman_dress":"bob01"}
var r
var mats:=[]
var sets:={}
var folk:={}                                  # Vector3i(row, side, place) -> {who, own, pose, size, turn}
var heed:=0.
var heed_to:=0.
var him:=Vector3.ZERO
var late:=Vector3.ZERO
var target:=Vector3.ZERO
var root:=Node3D.new()
var rng:=RandomNumberGenerator.new()
var stale:=false
var lift:=0.                                  # the floor drops away from under them, and only the belt keeps them down. Each by a different bit

func _init(room,empty:Array):
	r=room
	rng.seed=83
	r.view.add_child(root)
	preload("res://scripts/rooms/people.gd").real(preload("res://scripts/rooms/audience.gdshader"))
	var last:=-1
	for k in r.Cabin.ROWS:
		for s in [-1,1]:
			for i in 3:
				var at:=Vector3i(k,s,i)
				if at in empty or rng.randf()<(.16 if i!=1 else .34):continue
				var w:=rng.randi_range(0,WHO.size()-1)
				if w==last:w=(w+1)%WHO.size()
				last=w
				folk[at]={"who":WHO[w],"own":Color(rng.randf(),rng.randf(),rng.randf(),rng.randf_range(.75,1.)),"pose":"sits","size":"near" if i==0 or k>=6 and k<=10 else "far","turn":PI+rng.randf_range(-.09,.09)}
	for w in WHO:
		for pose in ["sits","brace"]:
			for size in ["near","far"]:_group(w,pose,size)
	place()

func _group(who:String,pose:String,size:String):
	var most:=folk.values().filter(func(q):return q.who==who and q.size==size).size()
	if most==0:return
	var mesh:ArrayMesh=load("res://assets/people/house/%s_%s_%s.res"%[who,pose,size]).duplicate()
	for k in 2:
		var m:=ShaderMaterial.new()
		m.shader=preload("res://scripts/rooms/audience.gdshader")
		m.set_shader_parameter("neck",mesh.get_meta("neck"))
		m.set_shader_parameter("day",1.)
		m.set_meta("bent",pose=="brace")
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
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(n)
	sets[who+pose+size]=mm

func place():
	stale=false
	for k in sets:sets[k].visible_instance_count=0
	for at in folk:
		var q:Dictionary=folk[at]
		var mm:MultiMesh=sets[q.who+q.pose+q.size]
		var i:=mm.visible_instance_count
		mm.visible_instance_count=i+1
		var p:Vector3=r.Cabin.seat(at.x,at.y,at.z)
		mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,q.turn),Vector3(p.x,lift*(.045+.065*q.own.r),p.z-.03*lift*q.own.g)))
		mm.set_instance_custom_data(i,q.own)

## 0 they sit, 1 they hang in their belts.
func rise(k:float):
	if is_equal_approx(k,lift):return
	lift=k
	stale=true

func brace(row:int,on:bool):
	for at in folk:if at.x==row:folk[at].pose="brace" if on else "sits"
	stale=true

func look(at:Vector3,much:float):
	target=at
	heed_to=much

func step(dt:float):
	if stale:place()
	heed=lerpf(heed,heed_to,1.-exp(-dt*1.5))
	him=him.lerp(target,1.-exp(-dt*4.))
	late=late.lerp(target,1.-exp(-dt*1.2))
	for m in mats:
		m.set_shader_parameter("him",him)
		m.set_shader_parameter("him_late",late)
		m.set_shader_parameter("heed",0. if m.get_meta("bent") else heed)
