extends "res://scripts/rooms/house.gd"
## F041, Something Underneath. The fear of small holes. June's old room has to be papered again, and the old paper has dots on it.
## He wets it with a sponge, he pulls off the first strip, and the dots are deep. Disgust before fright: first a sponge, a peg board and a
## seed pod, which are allowed to have holes; then the wall; then the back of his own hand; and last somebody who has stood against that
## wall all the time, papered over like it (holes_paper.gdshader). Nothing touches him and nothing bleeds.
## The scare: every hole has an eye and all of them look at him. Then they look at what is behind him.
## Gentle: the dots are small triangles and stay flat (Astra's rule in docs/phobia-design-bible.md: no cluster imagery at all).
const Holes:=preload("res://scripts/rooms/holes.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const People:=preload("res://scripts/rooms/people.gd")
const W:=1.9                                  # half as wide as the room is
const D:=2.1
const TALL:=2.5
const STOOL:=Vector3(-.95,0,-.62)
const DOOR:=Vector3(.95,0,D)
const WETS:=Rect2(-.92,.92,2.04,.92)          # what he has to wet, on the wall (x and height)
const STRIP:=Rect2(-1.46,.96,.47,1.02)
const ITS:=Vector3(.90,0,-D+.115)             # where it stands, and stood before he came in
var CHEST:=Vector3(.90,1.33,-D+.305)        # measured on whoever it is, in _somebody()
var chest_out:=.245
const MARKS:=[["June 4",1.03],["June 5",1.10],["June 6",1.17],["June 7",1.235]]
const HIGH:=1.885
const HIT:=5.15
var holes_
var kit
var site:Node3D
var shock
var phase:="sponge"
var since:=0.
var done_:={}
var log_lines:=[]
var sides:=[]                                 # the four papered walls: {n, m}
var north:ShaderMaterial
var wetted:Image
var wet_tex:ImageTexture
var columns:=PackedFloat32Array()
var sponge:Node3D
var lying_at:Transform3D                      # the sponge in its bucket
var has_sponge:=false
var on_wall:=0.
var wiping:=Vector3.ZERO
var last_wipe:=Vector3.ZERO
var rubbed:=0.
var drops_at:=0.
var opened_:=[0.,0.]                          # how far each of the two openings has come
var opened_to:=[0.,0.]
var first_:=Vector2.ZERO                      # where the first ones are
var it                                        # who stands there
var its_paper:ShaderMaterial
var its_face:ShaderMaterial
var its_face_mesh:MeshInstance3D
var its_worms:MultiMeshInstance3D
var stands:=ITS
var turned_:=0.
var in_hand:ShaderMaterial
var hand_at:=-1.
var ribbon:MeshInstance3D
var ribbon_end:=0.                            # how far down its loose end hangs. 0: it is still on the wall
var falling_:=-1.
var eyes_:=0.
var eyes_to:=0.
var gaze:=0.                                  # 0 at him, 1 at what is behind him
var lamp:OmniLight3D
var lamp_to:=.62
var door:Dictionary
var ended:=false
var from_:=[]
var glass_:ColorRect
var last_tick:=0.
var rocks:=-9.
var chair:Node3D

func _way_in()->String:return "knocks"
func _title()->Array:return ["Trypophobia","Fear of small holes"]

func _build():
	setup("8d8a7c",.004)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	speed=1.25
	ground="carpet"
	own_body=true
	bounds=Rect2(-W+.24,-D+.42,W*2.-.48,D*2.-.70)
	var env:=cam.environment
	env.ambient_light_color=Color("9a9684")
	env.ambient_light_energy=.13
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.6
	env.ssao_enabled=true
	env.ssao_radius=.35
	env.ssao_intensity=1.8
	env.fog_enabled=false
	lens.material.set_shader_parameter("clean",1.4)
	cam.near=.025
	holes_=Holes.new()
	await breathe()
	kit=Kit.new(view,5)
	site=Node3D.new()
	view.add_child(site)
	shock=Shock.new(self)
	await breathe()
	await _walls()
	await breathe()
	await _furniture()
	await breathe()
	_bucket()
	await breathe()
	_marks()
	await breathe()
	make_arms()
	await breathe()
	if not soft:await _somebody()
	lamp=_lamp(Vector3(-1.52,1.40,-1.28),"ffd9a6",6.5,lamp_to)
	lamp.shadow_enabled=true
	lamp.shadow_bias=.04
	lamp.light_size=.03
	lamp.light_specular=.55
	kin=_lamp(Vector3(1.1,2.1,1.3),"a9b6cf",4.8,.30)
	kin.light_specular=.1
	glass_=ColorRect.new()
	glass_.size=lens.size
	glass_.mouse_filter=Control.MOUSE_FILTER_IGNORE
	glass_.material=holes_.stuff(Holes.LENS,{"cell":.150,"wide":.050,"eyes":1.,"him":Vector3(0,0,1),"strain":1.})
	glass_.hide()
	add_child(glass_)
	move_child(glass_,lens.get_index())
	cam.position=Vector3(.62,eye,1.22)
	yaw=.42
	pitch=-.06
	controls_at=1.
	title_out=4.4

# ---------------------------------------------------------------- the room

## A papered piece of wall. at: the middle of its foot, turn: which way it looks (0 is towards +z).
func _papered(at:Vector3,turn:float,x0:float,x1:float,y0:float,y1:float,m:ShaderMaterial):
	var p:=PlaneMesh.new()
	p.orientation=PlaneMesh.FACE_Z
	p.size=Vector2(x1-x0,y1-y0)
	p.center_offset=Vector3((x0+x1)*.5,(y0+y1)*.5,0)
	p.subdivide_width=int((x1-x0)/.06)
	p.subdivide_depth=int((y1-y0)/.06)
	p.custom_aabb=AABB(Vector3(x0,y0,-.1),Vector3(x1-x0,y1-y0,.4))
	var n:=MeshInstance3D.new()
	n.mesh=p
	n.material_override=m
	n.position=at
	n.rotation.y=turn
	view.add_child(n)
	return n

func _walls():
	var how:={"flat_":1. if soft else 0.}
	for q in [[Vector3(0,0,-D),0.,W],[Vector3(-W,0,0),PI*.5,D],[Vector3(W,0,0),-PI*.5,D],[Vector3(0,0,D),PI,W]]:
		var m:ShaderMaterial=holes_.stuff(Holes.WALL,how)
		var n
		if q[1]==PI:
			# The door is in this one, and here x runs the other way.
			var a:=-DOOR.x-.42
			var b:=-DOOR.x+.42
			for r in [[-W,a,.09,TALL],[b,W,.09,TALL],[a,b,2.10,TALL]]:n=_papered(q[0],q[1],r[0],r[1],r[2],r[3],m)
		else:n=_papered(q[0],q[1],-q[2],q[2],.09,TALL,m)
		sides.append({"n":n,"m":m,"to":n.global_transform.affine_inverse()})
	await breathe()
	north=sides[0].m
	wetted=Image.create_empty(128,64,false,Image.FORMAT_R8)
	wet_tex=ImageTexture.create_from_image(wetted)
	columns.resize(10)
	_wet_uniforms(north)
	var trim:Material=kit.mat("paint","dcd7c6","808080",{"dirt":.25})
	var white:Material=kit.mat("plaster","b9b4a4")
	kit.box(site,Vector3(0,TALL+.05,0),Vector3(W*2.,.1,D*2.),white)
	kit.box(site,Vector3(0,-.05,0),Vector3(W*2.,.1,D*2.),kit.mat("carpet","6d6250","5a503f"))
	for s in [-1,1]:
		kit.box(site,Vector3(s*(W-.009),.05,0),Vector3(.018,.10,D*2.),trim,.004)
		kit.box(site,Vector3(0,.05,s*(D-.009)) if s<0 else Vector3(DOOR.x*.5-.21-W*.5,.05,D-.009),Vector3(W*2.,.10,.018) if s<0 else Vector3(W+DOOR.x-.42,.10,.018),trim,.004)
	door=kit.door(site,"x",Vector3(DOOR.x,0,D+.03),.82,"d6d0bd","out")
	kit.box(site,Vector3(DOOR.x,1.0,D+.30),Vector3(1.1,2.1,.05),kit.plain("0a0b0d",1.))
	await breathe()
	# The street, behind a blind that is down.
	kit.window(site,"z",Vector3(-W,1.45,.75),1.0,1.05,trim,-1.,{"open":false})
	kit.box(site,Vector3(-W+.055,1.47,.75),Vector3(.006,1.08,.98),kit.mat("cloth","a69a7e"))

func _wet_uniforms(m:ShaderMaterial):
	m.set_shader_parameter("wet",wet_tex)
	m.set_shader_parameter("wet_at",Vector4(WETS.position.x-.15,WETS.position.y-.15,WETS.end.x+.15,WETS.end.y+.15))

func _set_down(id:String,at:Vector3,turn:float,high:float,solid_:=true)->Node3D:
	var n:Node3D=load("res://assets/ph/%s/%s_1k.gltf"%[id,id]).instantiate()
	var hold:=Node3D.new()
	view.add_child(hold)
	hold.add_child(n)
	var box:=AABB()
	for m in n.find_children("*","MeshInstance3D",true,false):
		var b:AABB=hold.global_transform.affine_inverse()*m.global_transform*m.get_aabb()
		box=b if box.size==Vector3.ZERO else box.merge(b)
	var k:=high/box.size.y
	n.scale*=k
	n.position=-Vector3(box.get_center().x,box.position.y,box.get_center().z)*k
	hold.position=at
	hold.rotation.y=turn
	if solid_:
		var c:=absf(cos(turn))
		var s:=absf(sin(turn))
		var w:=Vector2(box.size.x*c+box.size.z*s,box.size.x*s+box.size.z*c)*k
		solid.append(Rect2(at.x-w.x*.5,at.z-w.y*.5,w.x,w.y))
	return hold

func _furniture():
	_set_down("wooden_stool_01",STOOL,.4,.46)
	chair=_set_down("Rockingchair_01",Vector3(1.32,0,.10),-2.1,1.02)
	await breathe()
	_set_down("vintage_wooden_drawer_01",Vector3(-1.62,0,-1.42),PI*.5,.78)
	_set_down("wicker_basket_01",Vector3(-1.52,0,1.62),.3,.30)
	await breathe()
	# The lamp has no shade any more. One takes it off when one papers.
	var foot:Node3D=kit.node(site,Vector3(-1.62,.78,-1.30))
	kit.turned(foot,[Vector2(0,0),Vector2(.075,0),Vector2(.078,.012),Vector2(.028,.03),Vector2(.014,.10),Vector2(.020,.24),Vector2(.012,.30),Vector2(.017,.31),Vector2(.017,.36),Vector2(0,.36)],kit.mat("paint","7c5a44"))
	var bulb:MeshInstance3D=kit.turned(foot,[Vector2(0,.36),Vector2(.013,.37),Vector2(.030,.42),Vector2(.026,.455),Vector2(0,.47)],Forms.stuff("ffe6bd",.4))
	bulb.material_override=bulb.material_override.duplicate() if bulb.material_override else StandardMaterial3D.new()
	bulb.material_override.emission_enabled=true
	bulb.material_override.emission=Color("ffd39a")
	bulb.material_override.emission_energy_multiplier=3.2
	bulb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Things that are allowed to have holes in them.
	var pod:Node3D=kit.node(site,Vector3(-1.60,.78,-1.60))
	kit.turned(pod,[Vector2(0,0),Vector2(.034,0),Vector2(.046,.05),Vector2(.034,.12),Vector2(.020,.15),Vector2(.026,.17)],kit.mat("paint","5e6b66"))
	for q in [[.00,.0,.19,.050],[-.05,.35,.13,.040],[.05,-.4,.10,.043]]:
		var head:Node3D=kit.node(pod,Vector3(q[0],.17+q[2],.02),q[1]*3.)
		head.rotation=Vector3(.55,q[1],q[1])
		kit.rod(pod,[Vector3(q[0]*.2,.10,0),Vector3(q[0]*.6,.17+q[2]*.5,.0),head.position-head.basis.y*.045],.0035,kit.plain("5b4a30",.9))
		kit.turned(head,[Vector2(.004,-.05),Vector2(q[3]*.55,-.035),Vector2(q[3]*.98,-.004),Vector2(q[3],.0),Vector2(q[3]*.96,.003)],kit.mat("bark","6a5334","43331f"))
		_holed(head,Vector3(0,.003,0),Vector3(-PI*.5,0,0),q[3]*.97,"8a6d45",.0165,.0054)
	var board:Node3D=kit.node(site,Vector3(1.60,0,1.02),-PI*.5-.25)
	board.rotation.x=-.18
	kit.box(board,Vector3(0,.19,-.012),Vector3(.40,.38,.022),kit.mat("paint","a9803f"),.004)
	_holed(board,Vector3(0,.19,.0),Vector3.ZERO,.0,"b98f4c",.030,.0085,Vector2(.385,.365))
	for q in [["b8433a",-.06,.05],["3f6f8d",.06,.07],["d0a63a",.0,.02]]:
		var peg:MeshInstance3D=kit.turned(site,[Vector2(0,0),Vector2(.008,0),Vector2(.008,.05),Vector2(.014,.052),Vector2(.012,.07),Vector2(0,.075)],kit.mat("paint",q[0]),Vector3(1.40+q[1],.012,1.02+q[2]*2.),Vector3(PI*.5,q[1]*30.,0))
		peg.name="Peg"
	await breathe()
	# A roll of the new paper, and a dust sheet for the floor.
	kit.rod(site,[Vector3(-.35,.035,-1.93),Vector3(.18,.035,-1.90)],.033,kit.mat("paint","cfd6d2"),16)
	kit.lies(Vector3(-.2,.004,-1.35),.05,Vector2(2.9,1.25))

## A flat thing with holes in it, round (r) or not.
func _holed(on:Node3D,at:Vector3,turn:Vector3,r:float,tone:String,cell:float,wide:float,size:=Vector2.ZERO):
	var p:=PlaneMesh.new()
	p.orientation=PlaneMesh.FACE_Z
	p.size=size if r<=0. else Vector2(r,r)*2.
	var mesh:Mesh=p
	if r>0.:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 28:
			for a in [-1.,TAU*(i+1)/28.,TAU*i/28.]:
				st.set_normal(Vector3(0,0,1))
				st.add_vertex(Vector3.ZERO if a<0. else Vector3(cos(a),sin(a),0)*r)
		mesh=st.commit()
	var n:=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=holes_.stuff(Holes.WALL,{"printed":0.,"paper":Color(tone),"cell":cell,"wide":wide,"from_a":Vector4(0,0,9.,.1),"flat_":1. if soft else 0.})
	n.set_meta("stays",true)
	on.add_child(n)
	n.position=at
	n.rotation=turn
	holes_.all.erase(n.material_override)

func _bucket():
	var n:Node3D=kit.node(site,STOOL+Vector3(0,.46,0))
	kit.turned(n,[Vector2(0,.004),Vector2(.092,.0),Vector2(.128,.215),Vector2(.134,.218),Vector2(.134,.226),Vector2(.122,.226),Vector2(.088,.012),Vector2(0,.012)],kit.mat("paint","56707f","404040",{"rough":.4}),Vector3.ZERO,Vector3.ZERO,28)
	var water_:MeshInstance3D=kit.turned(n,[Vector2(0,.150),Vector2(.110,.150)],Forms.stuff("5c5a4c",.05),Vector3.ZERO,Vector3.ZERO,28)
	water_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sponge=Node3D.new()
	view.add_child(sponge)
	kit.box(sponge,Vector3.ZERO,Vector3(.115,.075,.038),kit.mat("cloth","b8963f"),.010)
	if not soft:_holed(sponge,Vector3(0,0,.0195),Vector3.ZERO,.0,"b8963f",.0085,.0026,Vector2(.098,.058))
	lying_at=Transform3D(Basis(Vector3.RIGHT,-PI*.5+.12).rotated(Vector3.UP,.5),STOOL+Vector3(.01,.626,0))
	sponge.global_transform=lying_at

## What is under the paper: how tall she was. And one more.
func _marks():
	var lead:Material=Forms.stuff("4a4845",.9)
	for q in MARKS+[["",HIGH]]:
		var up:=float(q[1])
		var n:=MeshInstance3D.new()
		var b:=BoxMesh.new()
		b.size=Vector3(.115 if q[0]!="" else .19,.0022,.0006)
		n.mesh=b
		n.material_override=lead
		n.position=Vector3(-1.30,up,-D+.0011)
		n.rotation.z=.03*sin(up*37.)
		n.set_meta("no_touch",true)
		view.add_child(n)
		n.hide()
		marks_.append(n)
		if q[0]=="":continue
		var l:=Label3D.new()
		l.text=q[0]
		l.font=preload("res://assets/fonts/DroidSerif-Regular.ttf")
		l.font_size=40
		l.pixel_size=.00075
		l.modulate=Color("4a4845")
		l.outline_size=0
		l.shaded=true
		l.position=Vector3(-1.155,up+.012,-D+.0014)
		l.rotation.z=.05*sin(up*51.)
		view.add_child(l)
		l.hide()
		marks_.append(l)
var marks_:=[]

# ---------------------------------------------------------------- who stands there

func _somebody():
	it=People.new()
	view.add_child(it)
	it.make("man_still",{"seed":41,"pale":1.})
	await breathe()
	its_paper=holes_.stuff(Holes.PAPER)
	its_face=holes_.stuff(Holes.PAPER,{"only":Vector4(-.12,-.20,.12,.16)})
	for m in [its_paper,its_face]:_wet_uniforms(m)
	for m in it.find_children("*","MeshInstance3D",true,false):
		var kind:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else str(m.name)
		if kind in ["hair","braid"]:m.hide()
		elif kind.begins_with("skin"):
			m.material_override=its_face
			its_face_mesh=m
		else:m.material_override=its_paper
	# What comes out of its face
	var places:=[]
	var front:Dictionary=await _front()
	await breathe()
	for q in holes_.middles(Vector2(-.066,-.105)+Vector2(ITS.x,1.62),Vector2(.066,.085)+Vector2(ITS.x,1.62)):
		var p:=Vector2(q[0]-ITS.x,q[1]-1.62)
		var cell_:=Vector2i((p/.008).round())
		if not front.has(cell_):continue
		var out:=Vector3(p.x/.080*.55,(p.y+.01)/.125*.35,1.).normalized()
		var side_:=Vector3.UP.cross(out).normalized()
		var r:float=q[2]*.74
		places.append([Transform3D(Basis(side_*r,out.cross(side_)*r,out*(.045+.050*q[3])),Vector3(p.x,p.y,front[cell_]-.003)),q[3]])
	for m in it.find_children("*","MeshInstance3D",true,false):m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for m in [its_paper,its_face]:m.set_shader_parameter("hidden",.94)
	await breathe()
	its_worms=holes_.grubs(view,places)
	its_worms.hide()
	_its(0.)
	await breathe()

## Where its face is, as the eye sees it from in front: for every 8 mm how far out the skin lies.
func _front()->Dictionary:
	var out:={}
	var to_:Transform3D=(it.bones.get_bone_global_rest(it._id.Head)*Transform3D(Basis(),Vector3(0,.07,.09))).affine_inverse()
	# And how far its chest stands out of the wall: that is where his hand and the sponge come to lie.
	var most:=0.
	for m in it.find_children("*","MeshInstance3D",true,false):
		if m==its_face_mesh or not m.visible:continue
		await breathe()
		for v in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:if absf(v.x)<.14 and absf(v.y-CHEST.y)<.09:most=maxf(most,v.z)
	chest_out=ITS.z+D+most
	CHEST.z=-D+chest_out+.012
	await breathe()
	var n_:=0
	for v in its_face_mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		n_+=1
		if n_%2500==0:await breathe()
		var p:Vector3=to_*v
		if absf(p.x)>.10 or absf(p.y)>.14 or p.z<-.09:continue
		var c:=Vector2i((Vector2(p.x,p.y)/.008).round())
		for x in [-1,0,1]:
			for y in [-1,0,1]:
				var q:=c+Vector2i(x,y)
				if not out.has(q) or x==0 and y==0 and p.z>out[q]:out[q]=p.z
	return out

func _its_eyes()->Transform3D:
	var b:Transform3D=it.bones.global_transform*it.bones.get_bone_global_pose(it._id.Head)
	return Transform3D(b.basis.orthonormalized(),it.head())

func _its(dt:float):
	if it==null or not it.visible:return
	if it.global_position.distance_to(stands)>.0004 or absf(angle_difference(it.rotation.y,turned_))>.01:it.planted.clear()     # nobody sees it walk
	it.global_position=stands
	it.rotation.y=turned_
	it.step(dt,false)
	var f:=_its_eyes()
	its_face.set_shader_parameter("frame",f.affine_inverse())
	its_face.set_shader_parameter("off",Vector2(ITS.x,1.62))
	its_face.set_shader_parameter("him",f.affine_inverse()*cam.global_position+Vector3(ITS.x,1.62,0))
	var g:=Transform3D(Basis(Vector3.UP,turned_),stands)
	its_paper.set_shader_parameter("frame",g.affine_inverse())
	its_paper.set_shader_parameter("off",Vector2(ITS.x,0.))
	its_paper.set_shader_parameter("him",g.affine_inverse()*cam.global_position+Vector3(ITS.x,0,0))
	its_worms.global_transform=f

func _begin():
	hum("air","res://audio/night/fridge.wav",-40.)
	hum("crawl","res://audio/holes/crawl.wav",-9.)
	hum("inside","res://audio/dive/hum.wav",-25.)
	loops.air.k=1.
	_foley("timber",Vector3(1.2,.3,.1),-26)

func here()->String:return "bedroom"
func ground_at(_p:Vector3)->String:return "carpet"
func hushed()->bool:return false

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func once(id:String,at_:=0.)->bool:
	if done_.has(id) or t-since<at_:return false
	done_[id]=true
	return true

func cue(what:String,seconds:=2.2):
	if game.sfx.sfx_vol<.1 or said()=="" and mild:say("[ "+what+" ]",seconds)

func wet(n:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/holes/"+n+".wav"),p,db,pace*randf_range(.94,1.06))

func _ticks(p:Vector3,db:float):
	if soft or t-last_tick<.035:return
	last_tick=t
	wet("tick%d"%(randi()%6),p,db)

# ---------------------------------------------------------------- the frame

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.12,dt)
	_moves()
	if phase=="end":_end(dt)
	elif not job.is_empty():work(dt)
	else:walk(dt)
	if closed:return
	match phase:
		"wet":_wipe(dt)
		"hand":_his_hand(dt)
		"marks":_reads()
		"watched":_watched(dt)
	_paper_hangs(dt)
	_rocking(dt)
	for i in 2:
		var was:float=opened_[i]
		opened_[i]=move_toward(was,opened_to[i],dt*[.16,1.55][i])
		if not soft and opened_[i]>was and opened_[i]<4.:
			if randf()<dt*(9. if i==0 else 26.):
				var a:=randf()*TAU
				_ticks(Vector3(first_.x,first_.y,-D)+Vector3(cos(a),sin(a),0)*opened_[i]*.6,-15. if i==0 else -11.)
	eyes_=move_toward(eyes_,eyes_to,dt*.55)
	_look_out(dt)
	_its(dt)
	lamp.light_energy=lerpf(lamp.light_energy,lamp_to,1.-exp(-dt*5.))*(1.+(.0 if soft else .012*sin(t*31.)))
	hand(dt)
	if phase=="hand":_mark_hand()
	_offers()
	level("air",1.,dt)
	level("crawl",0. if soft else clampf(eyes_*.8+opened_[1]*.10,0.,1.)*(0. if phase=="end" and done_.has("hush") else 1.),dt,4.)
	level("inside",clampf(eyes_,0.,1.),dt,2.)
	shock.frame(dt)

## Every wall, every hole: how far it is open, and where it looks.
func _look_out(_dt:float):
	var at:=cam.global_position
	if it!=null and gaze>0.:at=at.lerp(stands+Vector3(0,1.62,0),gaze)
	for s in sides:
		var m:ShaderMaterial=s.m
		m.set_shader_parameter("him",(s.to as Transform3D)*at)
		m.set_shader_parameter("eyes",eyes_ if not soft else 0.)
		if s.m==north:m.set_shader_parameter("from_a",Vector4(first_.x,first_.y,opened_[0],.14))
		# It comes out of that wall and goes round the room.
		var c:Vector3=(s.to as Transform3D)*Vector3(ITS.x,1.35,-D)
		m.set_shader_parameter("from_b",Vector4(c.x,c.y,maxf(0.,opened_[1]-absf(c.z)*.75) if not soft else 0.,.45))
	holes_.each("now",t)

func _rocking(dt:float):
	# The chair has been left moving. Nobody asks by whom.
	var a:=.05*exp(-t*.055)*sin(t*2.5)
	if t-rocks<9.:a+=.05*exp(-(t-rocks)*.4)*sin((t-rocks)*2.5)
	chair.rotation.x=a
	if t<30. and absf(a)>.004 and signf(cos(t*2.5))!=signf(cos((t-dt)*2.5)):_foley("creak",chair.position,-31)

# ---------------------------------------------------------------- the wall is wet

func _take_sponge():
	reach_for(1,lying_at.origin+Vector3(0,.012,0),Vector3(STOOL.x+.10,eye-.34,STOOL.z+.52),{"hold":.75,"rise":-.10,"with":sponge,"look":lying_at.origin,
		"shape":{"hold":["pads",.036],"x":Vector3(1,0,.3),"y":Vector3(.1,.9,.35),"ease":.4},
		"follow":func(u):
			var k:=smoothstep(.10,.70,u)
			sponge.position=lying_at.origin+Vector3(.02,.24,.05)*k
			return sponge.position+Vector3(0,.012,0),
		"on":func():
			wet("wet0",lying_at.origin,-13.)
			_later(.5,func():wet("wet3",lying_at.origin,-17.)),
		"off":func():
			has_sponge=true
			to("wet")})

## Where he looks on the wall, if his arm is long enough for it.
func _aimed()->Vector3:
	var way:=-cam.global_basis.z
	if way.z>-.2:return Vector3.INF
	var p:=cam.global_position+way*((-D-cam.global_position.z)/way.z)
	if cam.global_position.z>-D+1.02 or p.x<-W+.1 or p.x>W-.25 or p.y<.75 or p.y>2.05:return Vector3.INF
	return p

## The wall has somebody standing in front of it. The sponge finds that out.
func _bulge(p:Vector3)->float:
	if it==null:return .0
	var x:=(p.x-ITS.x)/.215
	var y:=clampf((p.y-1.52)/.18,0.,1.)
	return chest_out*sqrt(maxf(0.,1.-x*x))*(1.-y*.55)

func _wipe(dt:float):
	if not has_sponge:return
	var p:=_aimed()
	var want:=0. if p==Vector3.INF else 1.
	on_wall=move_toward(on_wall,want,dt*3.2)
	if want>0.:
		if on_wall<.15:wiping=p
		wiping=wiping.lerp(p,1.-exp(-dt*9.))
	var out:=_bulge(wiping)
	var rub:=Vector3(cos(t*6.4),sin(t*6.4)*.8,0)*.022*on_wall if rubbed>.01 else Vector3.ZERO
	var touch_:=Vector3(wiping.x,wiping.y,-D+.022+out)+rub
	# His palm on the back of it, fingers up and a little inwards.
	var tips:=Vector3(-.30,.95,-.08).normalized()
	var back:=Vector3(0,0,1.).slide(tips).normalized()
	var flat_:=Transform3D(Basis(back.cross(-tips),back,-tips),touch_+Vector3(0,-.005,.043))
	var carry_tips:=Vector3(-.34,.36,-.87).normalized()
	var carry_back:=Vector3(.45,.85,.2).slide(carry_tips).normalized()
	var bob:=Vector3(sin(tread)*.006,absf(cos(tread))*.006,0)*clampf(going,0.,1.)
	var carry:=cam.global_transform*Transform3D(Basis(carry_back.cross(-carry_tips),carry_back,-carry_tips),Vector3(.20,-.235,-.40)+bob)
	var k:=smoothstep(0.,1.,on_wall)
	var h:=Transform3D(carry.basis.get_rotation_quaternion().slerp(flat_.basis.get_rotation_quaternion(),k),carry.origin.lerp(flat_.origin,k))
	holds[1]={"cam":cam.global_transform.affine_inverse()*h,"raise":1.,"fingers":lerpf(.55,.22,k),"thumb":lerpf(.5,.25,k),"spread":.12,"grip":0.}
	sponge.global_transform=h*Transform3D(Basis(Vector3.RIGHT,-PI*.5),Vector3(0,-.040,-.012))
	rubbed=lerpf(rubbed,clampf(wiping.distance_to(last_wipe)/maxf(dt,.001)*1.4,0.,1.) if on_wall>.9 else 0.,1.-exp(-dt*6.))
	last_wipe=wiping
	if on_wall>.9:_paint(touch_,dt)

func _paint(p:Vector3,dt:float):
	var area:=WETS.grow(.15)
	var c:=Vector2((p.x-area.position.x)/area.size.x*128.,(p.y-area.position.y)/area.size.y*64.)
	for y in range(maxi(0,int(c.y)-5),mini(64,int(c.y)+6)):
		for x in range(maxi(0,int(c.x)-5),mini(128,int(c.x)+6)):
			var d:=Vector2((x-c.x)*area.size.x/128.,(y-c.y)*area.size.y/64.).length()
			var v:=wetted.get_pixel(x,y).r
			wetted.set_pixel(x,y,Color(minf(1.,v+dt*9.*clampf(1.-d/.085,0.,1.)),0,0))
	wet_tex.update(wetted)
	var i:=int((p.x-WETS.position.x)/WETS.size.x*10.)
	if i>=0 and i<10:columns[i]=minf(1.,columns[i]+dt*(1.6+1.6*rubbed))
	if t-drops_at>.42 and rubbed>.12:
		drops_at=t
		wet("wet%d"%(1+randi()%4),p,-20.+4.*rubbed)
	var done:=_wetted()
	if done>.34 and once("holes"):
		# The dots under his hand, once he has gone on.
		first_=Vector2(p.x,p.y)
		opened_to[0]=.20
		if not soft:_later(1.5,func():say("...Woodworm.",2.2))
	if it!=null and _bulge(p)>.12 and once("soft_place"):
		wet("wet0",p,-9.,.7)
		shock.look(CHEST,.7)
		_later(.5,func():say("It's come away from the wall here.",2.6))
	if done>=.86 and (it==null or done_.has("soft_place")) and once("wet_enough"):_drop_sponge()

## Where somebody has stood in front of it, the wall has stayed dry.
func _dry_shape():
	var area:=WETS.grow(.15)
	for y in 64:
		for x in 128:
			var p:=Vector3(area.position.x+(x+.5)*area.size.x/128.,area.position.y+(y+.5)*area.size.y/64.,0)
			if _bulge(p)>.05 and p.y<1.50 or Vector2(p.x-ITS.x,(p.y-1.66)*.8).length()<.095:wetted.set_pixel(x,y,Color(0,0,0))

func _wetted()->float:
	var n:=0.
	for c in columns:n+=smoothstep(.05,.40,c)
	return n/columns.size()

func _dry()->int:
	var best:=-1
	for i in columns.size():if columns[i]<.40 and (best<0 or absf(WETS.position.x+(i+.5)*.204-cam.position.x)<absf(WETS.position.x+(best+.5)*.204-cam.position.x)):best=i
	return best

func _drop_sponge():
	has_sponge=false
	holds.erase(1)
	var a:=sponge.global_transform
	var floor_:=Transform3D(Basis(Vector3.RIGHT,-PI*.5).rotated(Vector3.UP,1.1),Vector3(clampf(a.origin.x-.10,-1.2,1.2),.021,-D+.38))
	_move(.42,func(k):sponge.global_transform=Transform3D(a.basis.get_rotation_quaternion().slerp(floor_.basis.get_rotation_quaternion(),k),a.origin.lerp(floor_.origin,k)*Vector3(1,0,1)+Vector3(0,lerpf(a.origin.y,.021,k*k),0)))
	_later(.42,func():wet("wet2",floor_.origin,-10.))
	to("feel" if it!=null else "peel")

# ---------------------------------------------------------------- it is warm

func _feel():
	var at:=CHEST
	reach_for(1,at,Vector3(CHEST.x-.20,eye-.05,-D+.86),{"hold":2.5,"rise":-.42,"look":CHEST+Vector3(0,.05,0),"shape":{"tips":Vector3(-.25,.97,0),"top":Vector3(0,0,1),"fingers":.14,"thumb":.16,"spread":.3},
		"follow":func(u):return at+Vector3(0,0,.012*_swells(u)),
		"on":func():
			wet("wet4",at,-17.,.8)
			_later(.55,func():shock.hush())
			_later(.95,func():_at(load("res://audio/breath/in0.wav") if ResourceLoader.exists("res://audio/breath/in0.wav") else load("res://audio/holes/wet1.wav"),at+Vector3(0,.3,0),-15.,.72))
			_later(1.25,func():say("...It's warm.",2.)),
		"off":func():
			to("hand")
			hand_at=t+.5})

func _swells(u:float)->float:return smoothstep(.85,1.7,u)*(1.-smoothstep(2.0,2.5,u))

## The back of his own hand. There was a pattern on that wall, and he has leant on it.
func _his_hand(dt:float):
	var u:=t-hand_at
	if u<0.:return
	var k:=smoothstep(0.,.55,u)*(1.-smoothstep(6.5,7.1,u))
	var tips:=Vector3(-.36,.91,-.20).normalized()
	var back:=Vector3(.10,.16,1.).slide(tips).normalized()
	var shake:=Vector3(sin(t*23.),sin(t*19.+1.),0)*.0012*smoothstep(1.6,3.4,u)
	holds[1]={"cam":Transform3D(Basis(back.cross(-tips),back,-tips),Vector3(.045,-.055,lerpf(-.40,-.245,smoothstep(.4,3.6,u)))+shake),"raise":k,"fingers":lerpf(.10,.26,smoothstep(2.2,4.2,u)),"thumb":.2,"spread":.22,"grip":0.}
	pitch=lerpf(pitch,-.10,1.-exp(-dt*2.))
	if u>1.1 and once("skin"):wet("tick0",cam.position,-16.)
	if u>1.4 and u<4.6 and randf()<dt*7.:_ticks(cam.position-cam.global_basis.z*.25,-15.)
	if u>1.9 and once("no"):say("No...",1.4)
	if u>5.0:
		# He rubs it off with the other one.
		var v:=u-5.0
		var there:=smoothstep(0.,.35,v)*(1.-smoothstep(1.35,1.8,v))
		var t2:=Vector3(.86,.42,-.28).normalized()
		var b2:=Vector3(.0,.15,1.).slide(t2).normalized()
		holds[-1]={"cam":Transform3D(Basis(b2.cross(-t2),b2,-t2),Vector3(.010+.030*sin(v*13.),-.045+.012*sin(v*9.),-.205)),"raise":there,"fingers":.22,"thumb":.3,"spread":.06,"grip":0.}
		if once("rub"):
			breathe_out()
			for i in 4:_later(.25+.24*i,func():_foley("cloth",cam.position-cam.global_basis.z*.25,-20))
	if u>7.2:
		holds.erase(1)
		holds.erase(-1)
		in_hand.set_shader_parameter("from_a",Vector4(0,0,0,.02))
		say("It's come off on me. That's all.",2.4)
		to("peel")

func breathe_out():
	if ResourceLoader.exists("res://audio/breath/out0.wav"):_at(load("res://audio/breath/out0.wav"),cam.position,-12.)

func _mark_hand():
	if soft or not felt.has(1) and hand_at<0.:return
	var arm=arms[1].arm if "arm" in arms[1] else null
	if arm==null:return
	if in_hand==null:
		in_hand=holes_.stuff(Holes.SKIN,{"cell":.0118,"wide":.0036,"only":Vector4(-.055,-.055,.055,.115),"inside":Color(.16,.05,.045),"lid":Color(.50,.31,.25),"skin":Color(.60,.40,.31)})
		for n in arm.find_children("*","MeshInstance3D",true,false):if str(n.name).begins_with("Hand"):n.material_overlay=in_hand
	var h:Transform3D=cam.global_transform*(holds[1].cam as Transform3D) if holds.has(1) else arm.global_transform
	var f:=Transform3D(Basis(h.basis.x,-h.basis.z,h.basis.y),h.origin).affine_inverse()
	var u:=t-hand_at
	in_hand.set_shader_parameter("frame",f)
	in_hand.set_shader_parameter("him",f*cam.global_position)
	in_hand.set_shader_parameter("crawl",smoothstep(.7,1.6,u)*(1.-smoothstep(5.6,6.0,u)))
	in_hand.set_shader_parameter("from_a",Vector4(.012,-.02,.15*smoothstep(1.3,3.5,u)*(1.-smoothstep(5.5,6.0,u)),.03))
	in_hand.set_shader_parameter("eyes",smoothstep(3.1,4.3,u))

# ---------------------------------------------------------------- the first strip

func _ribbon_mesh()->ArrayMesh:
	# Down from where it still sticks: up, over a small bend, and down to his hand.
	var top:=STRIP.end.y
	var line:=STRIP.position.y
	var r:=.034
	var total:=top-line
	# e: how far the loose end has come down. Half of that is off the wall.
	var y:=maxf(line,top-(ribbon_end+PI*r)*.5) if ribbon_end>0. else top
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var free_:=top-y
	var pts:=[]
	for i in 29:
		var s:=free_*i/28.
		var a:=minf(s/r,PI)
		var p:=Vector3(0,y+r*sin(a)-(maxf(0.,s-PI*r)),r-r*cos(a))
		var n:=Vector3(0,-sin(a),cos(a))
		if a>=PI:p.z+=.02*sin((s-PI*r)*7.+t*1.3)
		pts.append([p,n,y+s])
	for i in 29:
		for j in 7:
			var x:=STRIP.position.x+STRIP.size.x*j/6.
			st.set_uv(Vector2(x,pts[i][2]))
			st.set_normal(pts[i][1])
			st.add_vertex(Vector3(x,pts[i][0].y,-D+.002+pts[i][0].z*(1.+.25*sin(j*1.3))))
	for i in 28:
		for j in 6:
			var q:=i*7+j
			for v in [q,q+7,q+1,q+1,q+7,q+8]:st.add_index(v)
	north.set_shader_parameter("gone",Vector4(STRIP.position.x,y,STRIP.end.x,top+.006) if ribbon_end>0. else Vector4.ZERO)
	for n in marks_:n.visible=n.position.y>y+.012
	return st.commit()

func _peel():
	ribbon=MeshInstance3D.new()
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color("6a6250")
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.roughness=.95
	ribbon.material_override=m
	ribbon.set_meta("no_touch",true)
	view.add_child(ribbon)
	var x:=STRIP.end.x-.10
	var top:=STRIP.end.y
	var goes:=func(u:float)->float:return 1.30*(.16*smoothstep(.15,.7,u)+.40*smoothstep(.9,1.7,u)+.44*smoothstep(2.0,2.75,u))
	reach_for(-1,Vector3(x,top-.015,-D+.045),Vector3(-1.12,eye,-D+.74),{"hold":2.95,"rise":.03,"look":Vector3(-1.22,1.80,-D),
		"shape":{"hold":["pads",.006],"x":Vector3(0,-.2,-1.),"y":Vector3(.15,.55,.8),"ease":.4},
		"follow":func(u):
			ribbon_end=goes.call(u)
			return Vector3(x,top-.015-ribbon_end,-D+.045+.075*smoothstep(.1,.6,u)),
		"watch":func(u):return Vector3(-1.22,1.82,-D).lerp(Vector3(-1.24,1.30,-D),smoothstep(1.6,2.7,u)),
		"on":func():
			for q in [[.15,.8],[.9,.9],[2.0,1.05]]:_later(q[0],func():_foley("paper",Vector3(x,1.7,-D),-6)),
		"off":func():
			falling_=t
			_foley("paper",Vector3(x,.5,-D+.1),-10)
			to("marks")})

func _paper_hangs(_dt:float):
	if ribbon==null:return
	if falling_<0.:
		ribbon.mesh=_ribbon_mesh()
		return
	var u:=t-falling_
	if u<.9:
		# The rest of it comes with its own weight.
		ribbon.position=Vector3(.02*sin(u*7.),-.55*u*u*2.2,.03+.26*u)
		var y:=lerpf(STRIP.end.y-(1.30+PI*.034)*.5,STRIP.position.y,smoothstep(0.,.25,u))
		north.set_shader_parameter("gone",Vector4(STRIP.position.x,y,STRIP.end.x,STRIP.end.y+.006))
		for n in marks_:n.visible=n.position.y>y+.012
	elif ribbon.visible and once("down"):
		ribbon.hide()
		kit.lies(Vector3(-1.18,.012,-1.72),.35,Vector2(.46,.60))

func _reads():
	if once("low",.05):shock.look(Vector3(-1.24,1.16,-D),2.4)
	if once("june",.7):say("Four. Five. Six. Seven.",2.4)
	if t-since>2.9 and once("up"):shock.look(Vector3(-1.30,HIGH,-D),1.3)
	if once("whose",3.7):say("...Who's that one?",2.2)
	if t-since>5.4:
		if it!=null:
			it.hide()
			_dry_shape()
			wet_tex.update(wetted)
			lamp_to=.34
		else:lamp_to=.22
		opened_to[1]=9.
		eyes_to=1.
		if not soft:
			wet("open",Vector3(ITS.x,1.4,-D),0.)
			shock.look(Vector3(ITS.x-.1,1.5,-D),1.7)
		else:_foley("timber",Vector3(1.2,1.,-D),-14)
		cue("the walls tick" if not soft else "the lamp goes down")
		to("watched")

# ---------------------------------------------------------------- they look at him, and then they do not

func _watched(dt:float):
	var u:=t-since
	if soft:
		if once("softly",2.2):say("I'll do the rest by day.",2.4)
		return
	if once("out",1.9):say("No. No, no, no.",1.8)
	if once("behind",2.5):
		# Between him and the door, against paper that looks the same.
		stands=Vector3(clampf(lerpf(cam.position.x,DOOR.x,.45),-1.,1.),0,D-.42)
		if cam.position.z>.2:stands=Vector3(-1.05,0,D-.42)
		it.show()
		for m in it.find_children("*","MeshInstance3D",true,false):m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for m in [its_paper,its_face]:m.set_shader_parameter("hidden",.0)
		_face_him()
	if u<2.5:return
	gaze=move_toward(gaze,1. if u>3.1 else 0.,dt*2.6)
	if gaze>.5 and once("look_there"):
		shock.hush()
		wet("wet1",cam.position-cam.global_basis.z*.6,-19.,.8)
	_face_him()
	var d:=Vector2(stands.x-cam.position.x,stands.z-cam.position.z)
	# It comes on while he looks at the wall, and stands when he looks at it.
	var seen_:bool=shock.seen(stands+Vector3(0,1.45,0),.86)
	if not seen_ and d.length()>.80 and u>3.8:
		var step_:=d.normalized()*minf(dt*.55,d.length()-.80)
		stands-=Vector3(step_.x,0,step_.y)
	if seen_:seen_for+=dt
	if (seen_for>.55 or u>9.5) and job.is_empty():
		from_=[cam.position,yaw,pitch,stands]
		eyes_to=1.
		to("end")
var seen_for:=0.

func _face_him():
	var d:=cam.position-stands
	turned_=atan2(d.x,d.z)

func _end(dt:float):
	var u:=t-since
	going=0.
	holds.clear()
	var a:Vector3=from_[0]
	var b:Vector3=from_[3]
	var way:=((b-a)*Vector3(1,0,1)).normalized()
	# It has come as near as it wants to before he has turned round.
	var near:=lerpf(minf(((b-a)*Vector3(1,0,1)).length(),1.15),.62,smoothstep(.2,1.6,u))
	near=lerpf(near,.335,smoothstep(1.9,4.3,u))
	cam.position=a+Vector3(0,.004*sin(t*2.6),0)
	stands=Vector3(a.x,0,a.z)+way*near
	_face_him()
	it.watch=cam.position
	it.lean=Vector3(.10*smoothstep(1.9,4.3,u),0,0)
	it.nod=Vector3(-.05*smoothstep(1.9,4.3,u),0,.16*smoothstep(1.2,2.6,u))
	_its(0.)
	var d:Vector3=it.head()-cam.position
	var k:=smoothstep(0.,.45,u)
	yaw=lerp_angle(from_[1],atan2(-d.x,-d.z),k)
	pitch=lerpf(from_[2],atan2(d.y,Vector2(d.x,d.z).length()),k)
	cam.rotation=Vector3(pitch,yaw,.01*sin(t*1.7))
	cam.fov=lerpf(63.,52.,smoothstep(1.4,4.6,u))
	shade.position=Vector3(-.10,.10,.02)
	shade.omni_range=1.5
	shade.light_color=Color("ffe2b8")
	shade.light_energy=.060*smoothstep(.2,1.2,u)
	lamp_to=.26
	# The dots go in. Then something is in there, and it looks. Then it wants to come out.
	its_face.set_shader_parameter("from_a",Vector4(ITS.x+.01,1.60,.26*smoothstep(.75,2.3,u),.07))
	its_paper.set_shader_parameter("from_a",Vector4(ITS.x,1.45,1.1*smoothstep(1.4,3.4,u),.3))
	its_face.set_shader_parameter("crawl",smoothstep(.4,1.0,u))
	its_face.set_shader_parameter("eyes",smoothstep(1.9,3.0,u))
	its_paper.set_shader_parameter("eyes",smoothstep(2.4,3.4,u))
	var press_:=smoothstep(3.2,4.4,u)
	its_face.set_shader_parameter("strain",press_*(.8+.2*sin(t*8.)))
	if u>.75 and u<4.2 and randf()<dt*20.:_ticks(it.head(),-9.)
	if once("deep",.8):wet("open",it.head(),-3.)
	for q in [[1.9,0],[2.8,3],[3.4,1]]:if once("slip%d"%q[1],q[0]):wet("wet%d"%q[1],it.head(),-9.,.8)
	var out:=.42*smoothstep(3.45,HIT-.1,u)+.58*smoothstep(HIT,HIT+.16,u)
	its_worms.visible=out>.001
	its_worms.material_override.set_shader_parameter("out_",out)
	if once("hush",4.35):shock.hush()
	if u>HIT:
		var v:=u-HIT
		if once("hit",HIT):
			shock.strike("holes",0.,true)
			glass_.show()
		stands-=way*0.
		cam.position+=way*.085*smoothstep(0.,.10,v)+Vector3(sin(t*97.),sin(t*83.),0)*.005
		# and then it is all there is
		glass_.material.set_shader_parameter("wide_",glass_.size.x/maxf(1.,glass_.size.y))
		glass_.material.set_shader_parameter("from_a",Vector4(.02,.0,1.75*smoothstep(.10,.62,v),.30))
		glass_.material.set_shader_parameter("him",Vector3(.02,0,1.))
		if v>.98:
			veil.modulate.a=1.
			move_child(veil,-1)
			glass_.hide()
		if v>2.7:_over()

func _over():
	if ended:return
	ended=true
	leave("completed")

# ---------------------------------------------------------------- what he can do

func _offers():
	var is_:=""
	if job.is_empty():
		match phase:
			"sponge":if _near(lying_at.origin,1.15,.5):is_="Take the sponge"
			"feel":if _near(CHEST,1.15,.6):is_="Feel it"
			"peel":if _near(Vector3(-1.2,1.55,-D),1.35,.55):is_="Pull it off"
			"watched":if soft and _near(DOOR+Vector3(0,1.1,0),1.1,.5):is_="Leave it"
	offer(is_)

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty() or phase=="end":return
	match offered:
		"Take the sponge":_take_sponge()
		"Feel it":_feel()
		"Pull it off":_peel()
		"Leave it":
			to("gone")
			lamp_to=0.
			shock.strike("soft",0.,true)
			_move(1.4,func(k):veil.modulate.a=k,.5)
			_later(2.4,_over)
	offered=""

func task()->Dictionary:
	if phase=="wet" and has_sponge and _wetted()<.9:return {"words":"Wet the paper. Look where the sponge should go.","bar":_wetted()/.86}
	return {}

func goal()->Dictionary:
	match phase:
		"sponge":return {"at":lying_at.origin,"say":"The sponge. It only comes off wet."}
		"wet":
			var i:=_dry()
			if i<0 and it!=null and not done_.has("soft_place"):return {"at":Vector3(ITS.x,1.35,-D+.1),"light":.15}
			return {"at":Vector3(WETS.position.x+(i+.5)*.204,1.38,-D),"say":"The wall. All the way along.","light":.2} if i>=0 else {}
		"feel":return {"at":CHEST,"say":"What is that?","light":.15}
		"peel":return {"at":Vector3(-1.2,1.6,-D),"say":"The loose corner, by the lamp.","light":.3}
		"watched" when soft or t-since>3.:return {"at":DOOR+Vector3(0,1.1,0),"say":"Out."}
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.rects(solid,1.0)
	loose.fence(bounds.grow(.25))
	loose.put("ball",Vector3(-.55,.12,1.55))
	loose.put("block",Vector3(1.55,.05,-.75),.4,"8f4f3c")
	loose.put("book",Vector3(-1.45,.05,.35),.6)

## The street. Nobody else is at home.
func _life()->Array:
	return [{"s":["res://audio/place/car_pass.wav"],"at":[Vector3(-14,0.6,8),Vector3(-10,0.6,-9)],"every":[22.0,50.0],"db":-18.0,"pace":0.06,"if":func():return phase in ["sponge","wet"]}]

func _frights()->Dictionary:return {}
