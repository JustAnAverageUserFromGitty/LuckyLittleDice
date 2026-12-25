extends "res://scripts/rooms/house.gd"
## F041, Trypophobia. "Three Times Round": his morning run in the park, round the pond, past the same four people. (The user, 2026-12-25:
## something simple like a jog in the park, and the people there have it too.) Every time round there is more of it in them, and in the end
## in his own hand. Then the one who always comes the other way turns round.
##   holes.gd: where every hole is and what lives in it. holes_body.gdshader: holes in anybody. assets/holes/face.glb: the runner's head.
##   The way is an ellipse. turn_ is how far along it he is, in turns; the gate is at 0, and it grows the way he runs.
const Holes:=preload("res://scripts/rooms/holes.gd")
const Shock:=preload("res://scripts/rooms/shock.gd")
const Kit:=preload("res://scripts/rooms/scopo_kit.gd")
const Things:=preload("res://scripts/rooms/scopo_things.gd")
const Folk:=preload("res://scripts/rooms/scopo_folk.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const People:=preload("res://scripts/rooms/people.gd")
const BODY:=preload("res://scripts/rooms/holes_body.gdshader")
const RELIEF:=preload("res://assets/holes/relief.res")
const A:=15.                                   # the middle of the path, x and z
const B:=10.5
const WIDE:=1.15
const HIT:=8.6
const RUB:=6.7                                 # when he begins to rub it off his hand
const READER:=.135                             # who sits and stands where, in turns
const FOUNTAIN:=.50
const FEEDER:=.665
const NAPE:=.845
var holes_
var kit
var things
var site:Node3D
var shock
var phase:="round"
var since:=0.
var done_:={}
var log_lines:=[]
var turn_:=0.                                  # how often he has been round, and how far now
var last_a:=0.
var sun:DirectionalLight3D
var grey:=0.                                   # the mist, and the light going out of the morning
var grey_to:=0.
var reader
var feeder
var looker                                       # he stands with his back to the path
var folk:=[]
var skins:={}                                  # person -> the holes in them (ShaderMaterial)
var it                                         # the one who runs the other way
var its_turn:=.5
var its_pace:=2.5
var met:=0
var passing:=false
var its_worms:MultiMeshInstance3D
var face_:Node3D                               # his head (assets/holes/face.glb)
var face_at:Vector3                            # where it sits, from head()
var flesh:ShaderMaterial
var its_brood
var its_ooze:MeshInstance3D
var nape_on:Node3D
var nape_brood
var nape_worms:MultiMeshInstance3D
var nape_at:=-1.
var hand_on:Node3D
var hand_brood
var hand_worm:MultiMeshInstance3D
var in_hand:ShaderMaterial
var hand_at:=-1.
var stands:=Vector3.ZERO
var turned_:=0.
var from_:=[]
var glass_:ColorRect
var gate:=[]                                   # its two leaves
var last_tick:=0.
var ended:=false
var ducks:=[]

func _way_in()->String:return "knocks"
func _title()->Array:return ["Trypophobia","Fear of small holes"]

# ---------------------------------------------------------------- the way round

## off: metres outwards from the middle of the path.
func way(u:float,off:=0.)->Vector3:
	var a:=u*TAU-PI*.5
	var n:=Vector3(cos(a)/A,0,sin(a)/B).normalized()
	return Vector3(cos(a)*A,0,sin(a)*B)+n*off
func along(u:float)->Vector3:return (way(u+.002)-way(u-.002)).normalized()
func out_(u:float)->Vector3:return (way(u,1.)-way(u)).normalized()
func turn_of(p:Vector3)->float:return fposmod((atan2(p.z/B,p.x/A)+PI*.5)/TAU,1.)
## 0 the first time round, 1 the second, 2 the third
func lap()->int:return clampi(floori(turn_),0,2)

func _build():
	setup("b9c6cc",.004)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=1.62
	lens.material.set_shader_parameter("clean",1.8)
	lens.material.set_shader_parameter("edge",.36)      # morning light: nothing hides in the corners
	speed=1.5
	ground="gravel"
	own_body=true
	bounds=Rect2(-19.,-14.2,38.,28.4)
	holes_=Holes.new()
	People.real(BODY)
	await breathe()
	kit=Kit.new(view,23)
	kit.rest=breathe
	things=Things.new(kit)
	site=kit.node(view,Vector3.ZERO)
	shock=Shock.new(self)
	_morning()
	await breathe()
	await _ground()
	await breathe()
	await _round_about()
	await breathe()
	await _pond()
	await breathe()
	_fountain()
	_gate()
	await breathe()
	make_arms()
	await breathe()
	await _people()
	glass_=ColorRect.new()
	glass_.size=lens.size
	glass_.mouse_filter=Control.MOUSE_FILTER_IGNORE
	glass_.material=holes_.stuff(Holes.LENS,{"cell":.200,"eyes":1.,"eye_share":.85,"him":Vector3(0,0,1),"strain":1.})
	glass_.hide()
	add_child(glass_)
	move_child(glass_,lens.get_index())
	hum("birds","res://audio/scopo/birds.wav",-17.)
	hum("leaves","res://audio/scopo/leaves.wav",-23.)
	hum("crawl","res://audio/holes/crawl.wav",-13.)
	hum("pant","res://audio/scopo/pant0.wav",-9.,Vector3(0,1.6,0))
	cam.position=way(.004)+Vector3(0,eye,0)
	var d:=along(.004)
	yaw=atan2(-d.x,-d.z)
	pitch=-.04
	last_a=turn_of(cam.position)
	turn_=.004
	controls_at=1.
	title_out=4.4

func _morning():
	sun=kit.daylight(cam)
	sun.rotation=Vector3(-.36,2.35,0)              # it has only just come up
	sun.light_color=Color("ffdcae")
	sun.light_energy=1.5
	sun.directional_shadow_max_distance=42.
	var e:=cam.environment
	e.ambient_light_energy=.8
	e.fog_light_color=Color("c3cdd0")
	e.fog_density=.012
	e.fog_sky_affect=.55
	e.fog_sun_scatter=.18
	e.adjustment_saturation=.94
	cam.near=.03

func _ground():
	kit.lawn(Rect2(-44,-40,88,80))
	await breathe()
	# the path: gravel, with a kerb of boards along both sides
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 97:
		for s in [-1,1]:
			var p:=way(i/96.,s*WIDE)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(p.x,p.z))
			st.add_vertex(p+Vector3(0,.022,0))
	for i in 96:for v in [0,1,2,1,3,2]:st.add_index(i*2+v)
	Forms.put(site,st.commit(),kit.mat("chips","a39a86","6f6858"))
	Forms.put(site,_ring(1.),kit.mat("boards","5e4a36","3f3024"))
	Forms.put(site,_ring(-1.),kit.mat("boards","5e4a36","3f3024"))
	kit.box(site,way(0.)+Vector3(0,.012,-2.6),Vector3(1.7,.03,3.4),kit.mat("chips","a39a86","6f6858"))
	await breathe()
	for q in [Rect2(-18,-14,9,9),Rect2(9,-14,9,9),Rect2(-18,5,9,9),Rect2(9,5,9,9)]:
		kit.blades(q,[],9.)
		await breathe()

func _ring(s:float)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 97:
		for q in [[WIDE,-.02],[WIDE,.055],[WIDE+.05,.055],[WIDE+.05,-.02]]:st.add_vertex(way(i/96.,s*q[0])+Vector3(0,q[1],0))
	for i in 96:
		for k in 3:
			var v:=i*4+k
			for w in ([v,v+4,v+1,v+1,v+4,v+5] if s<0. else [v,v+1,v+4,v+1,v+5,v+4]):st.add_index(w)
	st.generate_normals()
	return st.commit()

func _round_about():
	# Hedge all the way round, and trees behind it: there is one way in.
	for i in 22:
		var a:=.030+.94*i/22.
		var b:=.030+.94*(i+1)/22.
		var p:=way(a,4.6)
		var q:=way(b,4.6)
		kit.hedge(p,q,1.75,.9)
		kit.box(site,(p+q)*.5+Vector3(0,.88,0),Vector3(.80,1.74,p.distance_to(q)+.10),kit.plain("223210",1.),.10,Vector3(0,atan2((q-p).x,(q-p).z),0))
		if i%4==3:await breathe()
	for q in [[.07,7.6,0,1.5],[.16,8.4,1,1.7],[.24,7.4,2,1.4],[.33,8.6,3,1.6],[.42,7.6,0,1.7],[.52,8.8,2,1.6],[.60,7.6,1,1.5],[.69,8.6,3,1.7],[.77,7.4,0,1.4],[.86,8.2,2,1.6],[.94,7.8,1,1.5],[.205,3.0,1,1.1],[.40,3.1,0,1.0],[.76,3.1,2,1.05]]:
		var p:=way(q[0],q[1])
		kit.tree(p,q[2],q[3],.35 if q[2]==1 else 0.)
		if q[1]<4.:solid.append(Rect2(p.x-.22,p.z-.22,.44,.44))
		await breathe()
	for u in [READER,FEEDER]:
		var p:=way(u,WIDE+.75)
		var d:=-out_(u)
		kit.bench(p,atan2(d.x,d.z))
		solid.append(Rect2(p.x-.62,p.z-.62,1.24,1.24))
		await breathe()

func _pond():
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	st.add_vertex(Vector3(0,-.03,0))
	for i in 65:st.add_vertex(way(i/64.,-3.1-.35*sin(i*.9)*sin(i*.37)*(0. if i in [0,64] else 1.))+Vector3(0,-.03,0))
	for i in 64:for v in [0,i+1,i+2]:st.add_index(v)
	var w:=StandardMaterial3D.new()
	w.albedo_color=Color("1f2a22")
	w.roughness=.06
	w.metallic_specular=.6
	var n:=NoiseTexture2D.new()
	n.as_normal_map=true
	n.seamless=true
	n.bump_strength=2.
	n.width=256
	n.height=256
	n.noise=FastNoiseLite.new()
	n.noise.frequency=.02
	w.normal_enabled=true
	w.normal_texture=n
	w.normal_scale=.16
	w.uv1_triplanar=true
	w.uv1_world_triplanar=true
	w.uv1_scale=Vector3.ONE*.35
	var water_:=Forms.put(site,st.commit(),w)
	water_.position.y=.05
	water_.set_meta("water",w)
	await breathe()
	# the bank
	# It goes down to the water in one soft edge, wet at the foot, with rushes in it.
	var edge_:=SurfaceTool.new()
	edge_.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 193:
		var u:=i/192.
		var off:=-3.02-.35*sin(u*57.6)*sin(u*23.7)*(0. if i in [0,192] else 1.)
		var rough_:=.05*sin(i*2.3)+.04*sin(i*5.1)
		for q in [[.62+rough_,.004,.0],[.34+rough_*.6,.075,.35],[.08,.050,.8],[-.22,-.06,1.]]:
			edge_.set_color(Color(q[2],0,0))
			edge_.add_vertex(way(u,off+q[0])+Vector3(0,q[1]+.012*sin(i*1.7),0))
	for i in 192:
		for k in 3:
			var v:=i*4+k
			for w_ in [v,v+1,v+4,v+1,v+5,v+4]:edge_.add_index(w_)
	edge_.generate_normals()
	Forms.put(site,edge_.commit(),kit.mat("chips","4d4a34","2c2a1c"))
	await breathe()
	var rush:Material=kit.plain("55632f",.85)
	var old_:Material=kit.plain("7d7345",.9)
	for i in 34:
		var u:=fmod(i*.6180,1.)
		if absf(u-NAPE)<.06:continue
		var foot:=way(u,-3.05-.35*sin(u*57.6)*sin(u*23.7)-.12)
		for k in 7:
			var a:=k*2.4+i
			var tall:=.32+.42*fmod(k*.37+i*.21,1.)
			var at_:=foot+Vector3(cos(a),0,sin(a))*.05*(k%4)
			kit.rod(site,[at_-Vector3(0,.05,0),at_+Vector3(cos(a)*.02,tall*.6,sin(a)*.02),at_+Vector3(cos(a)*.09,tall,sin(a)*.09)],.0032,rush if k%3 else old_,4)
		if i%6==5:await breathe()
	# where she stands: a rail
	var iron:Material=kit.plain("23302c",.5,.5)
	var top:=[]
	var low:=[]
	for i in 9:
		var p:=way(NAPE-.045+.09*i/8.,-WIDE-.55)
		top.append(p+Vector3(0,1.02,0))
		low.append(p+Vector3(0,.55,0))
		kit.rod(site,[p,p+Vector3(0,1.02,0)],.020,iron)
	kit.rod(site,top,.024,iron)
	kit.rod(site,low,.013,iron)
	await breathe()
	# Things that are allowed to have holes in them: what is left of the lotus.
	for u in [.055,.062,.30,.315,.565,.575,.80,.888,.897]:
		var p:=way(u,-WIDE-.55-1.1*fmod(u*37.,1.)*.4)
		var pod:Node3D=kit.node(site,p,u*40.)
		for q in [[.00,.0,.62,.062],[-.12,.35,.45,.050],[.13,-.4,.52,.054]]:
			var head:Node3D=kit.node(pod,Vector3(q[0],.17+q[2],.02),q[1]*3.)
			head.rotation=Vector3(.75,q[1],q[1])
			kit.rod(pod,[Vector3(q[0]*.2,-.1,0),Vector3(q[0]*.6,.17+q[2]*.5,.0),head.position-head.basis.y*.045],.0045,kit.plain("5b4a30",.9))
			kit.turned(head,[Vector2(.004,-.05),Vector2(q[3]*.55,-.035),Vector2(q[3]*.98,-.004),Vector2(q[3],.0),Vector2(q[3]*.96,.003)],kit.mat("bark","6a5334","43331f"))
			_holed(head,Vector3(0,.003,0),Vector3(-PI*.5,0,0),q[3]*.97,"8a6d45",.0190)
		await breathe()

## A flat round thing with holes in it.
func _holed(on:Node3D,at:Vector3,turn:Vector3,r:float,tone:String,cell:float):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 28:
		for a in [-1.,TAU*(i+1)/28.,TAU*i/28.]:
			st.set_normal(Vector3(0,0,1))
			st.add_vertex(Vector3.ZERO if a<0. else Vector3(cos(a),sin(a),0)*r)
	var n:=MeshInstance3D.new()
	n.mesh=st.commit()
	n.material_override=holes_.stuff(Holes.WALL,{"printed":0.,"paper":Color(tone),"cell":cell,"from_a":Vector4(0,0,9.,.1),"flat_":1. if soft else 0.})
	n.set_meta("stays",true)
	on.add_child(n)
	n.position=at
	n.rotation=turn
	holes_.all.erase(n.material_override)

var spout:Vector3
var jet:MeshInstance3D
func _fountain():
	var at:=way(FOUNTAIN,WIDE+.62)
	var d:=-out_(FOUNTAIN)
	var n:Node3D=kit.node(site,at,atan2(d.x,d.z))
	var stone:Material=kit.mat("slabs","a39f94")
	kit.turned(n,[Vector2(.23,0),Vector2(.23,.06),Vector2(.15,.10),Vector2(.13,.70),Vector2(.20,.78),Vector2(.27,.84),Vector2(.28,.90),Vector2(.25,.90),Vector2(.20,.845),Vector2(0,.83)],stone)
	var iron:Material=kit.plain("b59a5a",.3,.9)
	kit.rod(n,[Vector3(0,.88,-.23),Vector3(0,1.08,-.22),Vector3(0,1.13,-.14),Vector3(0,1.10,-.07)],.014,iron)
	jet=kit.rod(n,[Vector3(0,1.095,-.065),Vector3(0,1.0,-.045),Vector3(0,.84,-.035)],.006,kit.plain("dfe8ea",.03))
	jet.material_override=StandardMaterial3D.new()
	jet.material_override.albedo_color=Color(.86,.93,.95,.45)
	jet.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	jet.material_override.roughness=.03
	jet.hide()
	spout=n.to_global(Vector3(0,1.02,-.03))
	solid.append(Rect2(at.x-.25,at.z-.25,.50,.50))

func _gate():
	var p:=way(0.,3.35)
	for s in [-1,1]:
		kit.box(site,p+Vector3(s*1.02,.85,0),Vector3(.26,1.7,.26),kit.mat("brick","8c5444","5a4038"))
		kit.box(site,p+Vector3(s*1.02,1.73,0),Vector3(.34,.07,.34),kit.mat("slabs","a8a49a"))
		solid.append(Rect2(p.x+s*1.02-.16,p.z-.16,.32,.32))
		kit.hedge(p+Vector3(s*1.2,0,0),way(.030 if s>0 else .970,4.6),1.75,.9)
		var leaf:Node3D=kit.node(site,p+Vector3(s*.89,0,0))
		var iron:Material=kit.plain("23302c",.5,.5)
		for k in 7:kit.rod(leaf,[Vector3(-s*(.03+.135*k),.08,0),Vector3(-s*(.03+.135*k),1.32+.10*sin(k*.5),0)],.010,iron)
		for y in [.16,1.18]:kit.rod(leaf,[Vector3(0,y,0),Vector3(-s*.86,y,0)],.016,iron)
		if s<0:kit.rod(leaf,[Vector3(.80,.98,.03),Vector3(.88,.98,.03)],.012,kit.plain("b59a5a",.3,.9))
		gate.append(leaf)
	solid.append(Rect2(p.x-.9,p.z-.06,1.8,.12))
func latch()->Vector3:return way(0.,3.35)+Vector3(-.05,.98,.05)

# ---------------------------------------------------------------- who is out as early as he is

func _person(who:String,at:Vector3,yaw_:float,how:Dictionary):
	var p=People.new()
	view.add_child(p)
	p.make(who,how)
	p.position=at
	p.rotation.y=yaw_
	return p

## Holes in somebody: where (up to two places on the body they were made after, with how far round; none: everywhere).
func _pits(p,cell:float,spots:Array,tone:String,more:={}):
	if soft:return
	var m:ShaderMaterial=holes_.stuff(BODY,{"cell":cell,"tone":Color(tone),"eye_share":0.,"bead_share":.30})
	for i in spots.size():m.set_shader_parameter(["spot_a","spot_b"][i],spots[i])
	for k in more:m.set_shader_parameter(k,more[k])
	for n in p.find_children("*","MeshInstance3D",true,false):
		var kind:=str(n.mesh.surface_get_material(0).resource_name) if n.mesh.surface_get_material(0) else str(n.name)
		if kind.begins_with("skin"):n.material_overlay=m
	skins[p]=m

func _people():
	# With the newspaper.
	var p:=way(READER,WIDE+.75)
	var d:=-out_(READER)
	var y_:=atan2(d.x,d.z)
	reader=Folk.new(_person("man_shirt",p,y_,{"seed":3,"top":"#6d7a68","second":"#dfe0d4","weave":1,"bottom":"#5a5348","hair":"#77716a","grey":.7,"skin":"#d0a68b"}),"read",{"seat":p-d*.04+Vector3(0,.555,0),"yaw":y_,"slow":.3,"over":1.6},things)
	_pits(reader.p,.0100,[Vector4(0,1.57,.10,.16),Vector4(0,1.42,.05,.12)],"#d0a68b",{"eye_share":.30})
	await breathe()
	# She feeds the ducks, and there are none.
	p=way(FEEDER,WIDE+.75)
	d=-out_(FEEDER)
	y_=atan2(d.x,d.z)
	feeder=Folk.new(_person("woman_old",p,y_,{"seed":11,"top":"#8a6f86","weave":3,"bottom":"#4e4a42","bottom_weave":1,"hair":"#8d8880","skin":"#d9b09a"}),"sit",{"seat":p-d*.04+Vector3(0,.555,0),"yaw":y_},things)
	_pits(feeder.p,.0085,[],"#d9b09a")
	await breathe()
	# He looks at the water, with his back to the path. His hair is short: one sees his neck.
	p=way(NAPE,-WIDE-.16)
	d=-out_(NAPE)
	looker=Folk.new(_person("man_jog",p,atan2(d.x,d.z),{"seed":5,"top":"#3f5f78","bottom":"#2a2d33","hair":"#2a1a12","skin":"#dcb196","restless":0.}),"stand",{"rooted":true},things)
	looker.p.turning=false
	_pits(looker.p,.0090,[Vector4(0,1.47,-.06,.17)],"#dcb196")
	folk=[reader,feeder,looker]
	await breathe()
	await _the_runner()
	if not soft:
		await breathe()
		await _the_neck()

func _the_runner():
	its_turn=.50
	it=_person("man_tee",way(its_turn,.55),0.,{"seed":41,"top":"#c9c4b4","bottom":"#23262b","bottom_weave":0,"skin":"#a87a60"})
	it.pose="stand"
	# He is the only one here with a face. With eyes.
	face_=preload("res://assets/holes/face.glb").instantiate()
	view.add_child(face_)
	face_at=it.bones.get_bone_global_rest(it._id.Head).affine_inverse()*FACE-Vector3(0,.07,.09)
	flesh=holes_.stuff(Holes.FLESH,{"cell":.0105,"least":0.,"eye_share":.16,"bead_share":.34,"skin":preload("res://assets/holes/skin.jpg"),"pores":preload("res://assets/people/real/skin_n.png")})
	for m in face_.find_children("*","MeshInstance3D",true,false):
		m.set_meta("no_touch",true)
		m.extra_cull_margin=.3
		var n:=str(m.name)
		if n.begins_with("skin"):m.material_override=flesh
		elif n.begins_with("eye"):
			m.material_override=ShaderMaterial.new()
			m.material_override.shader=preload("res://scripts/rooms/holes_eye.gdshader")
			m.material_override.set_shader_parameter("eye",preload("res://assets/holes/eyes.jpg"))
		else:
			var h:=StandardMaterial3D.new()
			h.albedo_texture=load("res://assets/holes/%s.png"%("brows" if n.begins_with("brow") else "lashes"))
			h.albedo_color=Color(.35,.28,.24)
			h.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
			h.cull_mode=BaseMaterial3D.CULL_DISABLED
			h.roughness=.7
			m.material_override=h
			m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for m in it.find_children("*","MeshInstance3D",true,false):
		var kind:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else str(m.name)
		if kind in ["hair","braid"]:m.hide()
		elif kind.begins_with("skin"):m.material_override.set_shader_parameter("cut",1.)
	await breathe()
	if not soft:await _what_lives_in_him()
const FACE:=Vector3(0,1.592,.096)

## What sits in the back of that neck. The holes there are painted by where a point was on the first body; here is where it is on this one.
func _the_neck():
	var mesh:MeshInstance3D
	for n in looker.p.find_children("*","MeshInstance3D",true,false):
		if n.material_overlay==skins[looker.p]:mesh=n
	var a:Array=mesh.mesh.surface_get_arrays(0)
	var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var uv:PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
	var uv2:PackedVector2Array=a[Mesh.ARRAY_TEX_UV2]
	var back:=[]
	for i in v.size():
		if absf(uv[i].x)<.075 and uv[i].y>1.38 and uv[i].y<1.56 and uv2[i].x<-.005:back.append(i)
		if i%4000==0:await breathe()
	var spots:=[]
	for q in holes_.middles(Vector2(-.055,1.405),Vector2(.055,1.525),.0090,1):
		var sum:=Vector3.ZERO
		var w:=0.
		for i in back:
			var d:float=uv[i].distance_squared_to(Vector2(q[0],q[1]))
			if d>.0004:continue
			var k:=1./(d+1e-7)
			sum+=v[i]*k
			w+=k
		if w>0.:
			sum/=w
			spots.append([-sum.x,sum.y,q[2],q[3]])
	await breathe()
	var look_:=Transform3D(Basis(Vector3(-1,0,0),Vector3.UP,Vector3(0,0,-1)),Vector3.ZERO)
	var skin_:Dictionary=Holes.measured(v,a[Mesh.ARRAY_INDEX],look_.affine_inverse(),Rect2(-.08,1.36,.16,.22),.003)
	await breathe()
	spots=spots.filter(func(q):return Holes.height(skin_,Vector2(q[0],q[1]))>-1. and Holes.leans(skin_,Vector2(q[0],q[1])).z>.35)
	if spots.size()<12:
		push_warning("f041: no holes in the neck")
		return
	nape_on=Node3D.new()
	view.add_child(nape_on)
	nape_on.set_meta("look",look_)
	var places:=[]
	for q in spots:
		if q[3]<.70:continue
		var c:=Vector2(q[0],q[1])
		var out:Vector3=(Holes.leans(skin_,c)+Vector3(0,.0,.3)).normalized()
		var side_:=Vector3.UP.cross(out).normalized()
		places.append([Transform3D(Basis(side_*q[2]*.62,out.cross(side_)*q[2]*.62,out*(.030+.030*fmod(q[3]*7.,1.))),Vector3(c.x,c.y,Holes.height(skin_,c)-.0015)),(1.-q[3])/.3])
	nape_worms=holes_.grubs(nape_on,places)
	var free:=[]
	for i in spots.size():if spots[i][3]<.62:free.append(i)
	var routes:=[]
	var births:=[]
	for i in mini(5,free.size()/4):routes.append([free[i*3],free[free.size()-1-i*2],.2+.5*i,.0065])
	for i in mini(8,free.size()/3):births.append([free[(i*3+1)%free.size()],.6+.38*i])
	nape_brood=Holes.Brood.new()
	nape_brood.set_up(nape_on,holes_,skin_,spots,Vector2.ZERO,routes,births)
	nape_brood.popped=func(i):wet("wet%d"%[1,2,4,0][i%4],nape_on.global_transform*Vector3(0,1.47,.06),-10.,1.2+.1*(i%3))

## Which hole each of them comes out of, and which it goes into.
func _what_lives_in_him():
	var skin_:={"rect":Rect2(-.0855,-.171,.171,.288),"step":.0015,"w":RELIEF.get_width(),"h":RELIEF.get_height(),"z":RELIEF.get_data().to_float32_array()}
	var free:=func(p:Vector2)->bool:
		for q in [[Vector2(-.032,0),Vector2(.025,.018)],[Vector2(.032,0),Vector2(.025,.018)],[Vector2(0,-.073),Vector2(.036,.019)]]:if ((p-q[0])/q[1]).length()<1.:return false
		return Holes.leans(skin_,p).z>.52
	var spots:Array=holes_.middles(Vector2(-.066,-.118),Vector2(.066,.082),.0105,2).filter(func(q):return q[2]>.0014 and free.call(Vector2(q[0],q[1])))
	var big:=[]
	for i in spots.size():if spots[i][2]>.0027:big.append(i)
	var rng:=RandomNumberGenerator.new()
	rng.seed=7
	await breathe()
	# The beads are the ends of these. In and out, in and out.
	var places:=[]
	for i in big:
		var q:Array=spots[i]
		if q[3]<1.-.34:continue
		var p:=Vector2(q[0],q[1])
		var out:Vector3=(Holes.leans(skin_,p)+Vector3(0,0,.35)).normalized()
		var side_:=Vector3.UP.cross(out).normalized()
		var r:float=q[2]*.62
		places.append([Transform3D(Basis(side_*r,out.cross(side_)*r,out*rng.randf_range(.028,.062)),Vector3(p.x,p.y,Holes.height(skin_,p)-.0015)),(1.-q[3])/.34])
	its_worms=holes_.grubs(face_,places)
	await breathe()
	var some:=big.filter(func(i):return spots[i][3]<.62 and spots[i][3]>.16)
	some.sort_custom(func(a,b):return fmod(spots[a][3]*97.,1.)<fmod(spots[b][3]*97.,1.))
	# The first one where he cannot miss it: out beside the nose, and away over the cheek.
	var near_:=func(p:Vector2)->int:
		var best:int=some[0]
		for i in some:if Vector2(spots[i][0],spots[i][1]).distance_to(p)<Vector2(spots[best][0],spots[best][1]).distance_to(p):best=i
		some.erase(best)
		return best
	var routes:=[[near_.call(Vector2(.020,-.028)),near_.call(Vector2(.048,-.050)),2.3,.0062],[near_.call(Vector2(-.012,.040)),near_.call(Vector2(-.038,.030)),3.1,.0055],[near_.call(Vector2(-.040,-.040)),near_.call(Vector2(-.030,-.092)),3.6,.0066]]
	for i in 9:routes.append([near_.call(Vector2(rng.randf_range(-.05,.05),rng.randf_range(-.10,.07))),near_.call(Vector2(rng.randf_range(-.05,.05),rng.randf_range(-.10,.07))),4.0+.36*i,rng.randf_range(.0048,.0066)])
	var births:=[]
	for q in [[.034,-.034,4.3],[.0,.052,5.2],[-.036,-.050,5.75],[.030,.040,6.2],[-.026,.050,6.55],[.044,-.075,6.8],[.012,-.104,7.0],[-.050,-.022,7.15],[-.012,.070,7.3],[.024,-.060,7.4]]:births.append([near_.call(Vector2(q[0],q[1])),q[2]])
	await breathe()
	its_brood=Holes.Brood.new()
	its_brood.set_up(face_,holes_,skin_,spots,Vector2.ZERO,routes,births)
	its_brood.popped=func(i):
		wet("wet%d"%[1,2,4,0][i%4],face_.global_position,-6. if i==0 else -10.,1.25+.1*(i%3))
	await breathe()
	var runs:=[]
	for q in [[.046,-.020,.040,2.7,.0011],[-.030,.030,.022,3.3,.0008],[-.044,-.030,.050,3.7,.0013],[.022,.048,.030,4.1,.0010],[.010,-.098,.034,4.4,.0012],[-.014,.058,.035,4.9,.0009],[.036,-.058,.045,5.2,.0012],[-.024,-.100,.030,5.6,.0012],[.050,.020,.030,6.0,.0010]]:runs.append([near_.call(Vector2(q[0],q[1])),q[2],q[3],q[4]])
	its_ooze=holes_.ooze(face_,skin_,spots,Vector2.ZERO,runs)

# ---------------------------------------------------------------- how it goes

func here()->String:return "bedroom"
func ground_at(p:Vector3)->String:
	var u:=turn_of(p)
	return "gravel" if absf((p-way(u)).dot(out_(u)))<WIDE+.05 or p.z<-B-WIDE else "grass"
func hushed()->bool:return false
func open_air()->float:return 1.

func to(what:String):
	phase=what
	since=t

## True once, and only when this phase is at_ seconds old.
func once(id:String,at_:=0.)->bool:
	if done_.has(id) or t-since<at_:return false
	done_[id]=true
	return true

func cue(what:String,seconds:=2.2):
	if game.sfx.sfx_vol<.1 or said()=="" and mild:say("[ "+what+" ]",seconds)

func wet(n:String,p:Vector3,db:float,pace:=1.):_at(load("res://audio/holes/"+n+".wav"),p,db,pace*randf_range(.94,1.06))

func _ticks(p:Vector3,db:float):
	if t-last_tick<.035:return
	last_tick=t
	wet("tick%d"%(randi()%6),p+Vector3(randf_range(-.1,.1),randf_range(-.1,.1),randf_range(-.1,.1)),db+randf_range(-4.,0.),1.)

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(lerpf(.80,.92,grey),dt)
	_moves()
	if phase=="end":_end(dt)
	elif not job.is_empty():work(dt)
	elif phase=="hand":
		holds_still()
	else:walk(dt)
	if closed:return
	_counts()
	match phase:
		"round":_rounds()
		"hand":_his_hand(dt)
		"away":_runs_for_it(dt)
	_weather(dt)
	_others(dt)
	if phase!="end":_he_comes(dt)
	_its(dt)
	_neck_lives(dt)
	hand(dt)
	if phase=="hand":_mark_hand()
	holes_.each("now",t)
	_offers()
	level("birds",1.-smoothstep(.15,.7,grey),dt,1.)
	level("leaves",1.,dt)
	level("crawl",0. if soft else smoothstep(.55,1.,grey)*(0. if done_.has("hush") else 1.),dt,2.)
	loops.pant.p.position=it.head()
	loops.pant.at=it.head()
	level("pant",.9 if it.velocity>1. and not soft and phase=="away" else (.25 if it.velocity>1. else 0.),dt,4.)
	shock.frame(dt)

func holds_still():
	going=0.
	cam.position.y=lerpf(cam.position.y,eye,.1)
	cam.rotation=Vector3(pitch,yaw,0)

## Forwards counts, back takes it off again: nobody gets round by standing at the gate.
func _counts():
	var a:=turn_of(cam.position)
	var d:=a-last_a
	if d>.5:d-=1.
	if d<-.5:d+=1.
	last_a=a
	turn_=maxf(turn_+d,-.2)

func _weather(dt:float):
	grey_to=0. if soft else [0.,.30,.62][lap()]
	if phase in ["hand","away","end"]:grey_to=1.
	grey=move_toward(grey,grey_to,dt*.10)
	var e:=cam.environment
	e.fog_density=lerpf(.012,.050,grey)
	e.fog_light_color=Color("c3cdd0").lerp(Color("8f9a98"),grey)
	e.fog_sky_affect=lerpf(.55,1.,grey)
	e.ambient_light_energy=lerpf(.80,.62,grey)
	sun.light_energy=lerpf(1.5,.45,grey)

## How much of it there is in each of them. It never grows while he can see it grow: it goes by the round he is on.
func _others(dt:float):
	for f in folk:f.frame(dt,cam.position,shock.seen(f.p.global_position+Vector3.UP,.5))
	if soft:return
	var n:=lap()
	var far:=func(f)->bool:return cam.position.distance_to(f.p.global_position)>7.
	for q in [[reader,[0.,.34,1.]],[feeder,[0.,.30,.85]],[looker,[0.,.45,1.]]]:
		var m:ShaderMaterial=skins[q[0].p]
		if far.call(q[0]):m.set_shader_parameter("least",q[1][n] if phase=="round" else 1.)
	skins[looker.p].set_shader_parameter("beads",1. if n>1 else 0.)
	skins[feeder.p].set_shader_parameter("beads",1. if n>1 else 0.)
	skins[reader.p].set_shader_parameter("him_w",cam.global_position)

func _rounds():
	if once("three",1.6):say("Three times round. Then home.",2.4)
	var u:=fposmod(turn_,1.)
	if turn_>.045 and once("june"):say("June hates those.",2.)
	if turn_>1. and once("one_"):say("One.",1.2)
	if turn_>2. and once("two_"):say("Two.",1.2)
	if soft:
		if turn_>2.97:
			say("Three.",1.4)
			to("home")
		return
	# The second time: there is something on his neck.
	if turn_>1.+NAPE-.022 and once("see_neck"):shock.look(looker.p.global_position+Vector3(0,1.47,0),1.1)
	if turn_>1.+NAPE+.03 and once("rash"):say("...Must be the pollen.",2.2)
	# The third time he puts down his paper.
	if turn_>2.+READER-.050 and once("paper"):
		reader.notice()
		foley("cloth",reader.p.head(),-12)
	if turn_>2.+READER-.028 and once("see_him"):
		skins[reader.p].set_shader_parameter("eyes",1.)
		shock.hush()
		shock.look(reader.p.head(),1.3)
		wet("open",reader.p.head(),-9.)
	if turn_>2.+READER+.03 and once("dont"):say("Don't look. Keep running.",2.)
	if turn_>2.30 and once("itch"):say("My hand. It itches.",2.2)

## After that: everybody who sat is standing.
func _runs_for_it(dt:float):
	var u:=t-since
	if once("morning",.5):
		shock.look(it.head(),1.5)
		say("...Morning?",1.6)
	if u>.4 and once("up_"):
		for f in [feeder,reader]:
			var v:=FEEDER if f==feeder else .93
			var d:=way(v-.03,-.2)-way(v,WIDE*.75)
			f.stand_at(way(v,WIDE*.75),atan2(d.x,d.z))
	if nape_brood!=null and nape_at<0. and turn_>2.+NAPE-.055:
		nape_at=t
		shock.look(looker.p.global_position+Vector3(0,1.47,0),1.2)
	# He runs a little faster than one can. He does not get there: that is for the gate.
	var gap:=(turn_-its_turn)*78.
	its_pace=clampf(2.6+(gap-2.6)*.55,2.4,4.6) if u>2.1 else 0.
	if u>2.1 and once("comes"):
		cue("somebody runs behind you")
		wet("wet3",it.head(),-6.)
	if u>3.5 and gap<1.25 or u>60.:_caught()

func _caught():
	job={}
	holds.clear()
	stands=it.global_position
	from_=[cam.position,yaw,pitch,stands]
	to("end")

## The one who runs the other way. In the end he runs this way.
func _he_comes(dt:float):
	if phase=="away" or phase=="gate":
		if its_pace>0.:
			its_turn+=its_pace*dt/78.
			it.walk_to(way(its_turn+.02,.1 if phase=="away" else 0.),its_pace)
		else:it.walk_to(it.global_position,.5)
	elif phase=="hand":
		# He has come nearer while nobody looked, and stands.
		if hand_at>0. and t-hand_at>1. and once("behind"):
			its_turn=2.+FOUNTAIN-.115
			it.global_position=way(its_turn,.1)
			it.velocity=0.
			it.there=true
			it.play("Idle",0.)
			it.watch=cam.position
		var d:Vector3=cam.position-it.global_position
		if done_.has("behind"):it.rotation.y=atan2(d.x,d.z)
	else:
		its_turn-=its_pace*dt/78.
		it.walk_to(way(its_turn-.02,.55),its_pace)
		var d:=cam.position.distance_to(it.global_position)
		its_pace=lerpf(its_pace,2.6,dt)
		if d<5. and not passing:
			passing=true
			met+=1
			if met==1:say("Morning.",1.3)
			if met==3 and not soft:say("He ought to see somebody about that.",2.4)
			it.watch=cam.position
		if d>8. and passing:
			passing=false
			it.watch=null
			if not soft:flesh.set_shader_parameter("least",[0.,.0,.30,.42,.55,.62][mini(met+1,5)])
		if passing:it.watch=cam.position
	if phase!="hand" or not done_.has("behind"):it.step(dt)
	else:it.step(dt,false)

func _its_eyes()->Transform3D:
	var b:Transform3D=it.bones.global_transform*it.bones.get_bone_global_pose(it._id.Head)
	return Transform3D(b.basis.orthonormalized(),it.head())

func _its(dt:float):
	if phase=="end":
		it.walk_to(stands,0.)                       # he has arrived: nothing turns him any more but this
		it.there=true
		it.velocity=0.
		if it.clip!="Idle":it.play("Idle",.30)
		if it.global_position.distance_to(stands)>.0004 or absf(angle_difference(it.rotation.y,turned_))>.01:it.planted.clear()
		it.global_position=stands
		it.rotation.y=turned_
		it.step(dt,false)
	face_.global_transform=_its_eyes()*Transform3D(Basis(),face_at)
	var g_:=face_.global_transform.affine_inverse()
	flesh.set_shader_parameter("frame",g_)
	flesh.set_shader_parameter("him",g_*cam.global_position)
	# He looks at him. Both eyes, and they stay on him whatever the head does.
	for m in face_.find_children("eye*","MeshInstance3D",true,false):
		var d:Vector3=(g_*cam.global_position-m.position).normalized()
		d=Vector3(clampf(d.x/maxf(d.z,.25),-.55,.55),clampf(d.y/maxf(d.z,.25),-.35,.35),1.).normalized() if cam.position.distance_to(it.global_position)<9. else Vector3(0,0,1)
		var jump:=Vector3(sin(floor(t*1.7)*12.9),sin(floor(t*1.7)*7.3),0.)*.010
		m.basis=Basis.looking_at(-(d+jump).normalized(),Vector3.UP)

## The back of the neck, once he has to go past it.
func _neck_lives(dt:float):
	if nape_brood==null:return
	var b:int=looker.p._id.neck_01
	var s:Skeleton3D=looker.p.bones
	nape_on.global_transform=s.global_transform*s.get_bone_global_pose(b)*s.get_bone_global_rest(b).affine_inverse()*(nape_on.get_meta("look") as Transform3D)
	nape_on.visible=lap()>1
	nape_worms.material_override.set_shader_parameter("out_",.55 if nape_at<0. else 1.)
	if nape_at>=0.:
		nape_brood.fall=nape_on.global_basis.inverse()*Vector3.DOWN
		nape_brood.step(t-nape_at,dt)

func _face_him():
	var d:=cam.position-stands
	turned_=atan2(d.x,d.z)

# ---------------------------------------------------------------- his own

## The back of his hand, wet, and what is in it.
func _his_hand(dt:float):
	var u:=t-hand_at
	if u<0.:return
	var k:=smoothstep(0.,.55,u)*(1.-smoothstep(RUB+1.5,RUB+2.1,u))
	var tips:=Vector3(-.36,.91,-.20).normalized()
	var back:=Vector3(.10,.16,1.).slide(tips).normalized()
	var shake:=Vector3(sin(t*23.),sin(t*19.+1.),0)*.0012*smoothstep(1.6,3.4,u)
	holds[1]={"cam":Transform3D(Basis(back.cross(-tips),back,-tips),Vector3(.045,-.055,lerpf(-.40,-.215,smoothstep(.4,3.4,u)))+shake),"raise":k,"fingers":lerpf(.10,.26,smoothstep(2.2,4.2,u)),"thumb":.2,"spread":.22,"grip":0.}
	pitch=lerpf(pitch,-.16,1.-exp(-dt*2.))
	if u>1.1 and once("skin"):wet("tick0",cam.position,-16.)
	if u>1.4 and u<4.6 and randf()<dt*7.:_ticks(cam.position-cam.global_basis.z*.25,-15.)
	if u>1.9 and once("no"):say("No...",1.4)
	if u>4.9 and once("off_"):say("Get off. Get off.",1.8)
	if u>RUB:
		# He rubs it off with the other one.
		var v:=u-RUB
		var there:=smoothstep(0.,.35,v)*(1.-smoothstep(1.35,1.8,v))
		var t2:=Vector3(.86,.42,-.28).normalized()
		var b2:=Vector3(.0,.15,1.).slide(t2).normalized()
		holds[-1]={"cam":Transform3D(Basis(b2.cross(-t2),b2,-t2),Vector3(.010+.030*sin(v*13.),-.045+.012*sin(v*9.),-.205)),"raise":there,"fingers":.22,"thumb":.3,"spread":.06,"grip":0.}
		if once("rub"):
			breathe_out()
			for i in 4:_later(.25+.24*i,func():_foley("cloth",cam.position-cam.global_basis.z*.25,-20))
	if u>RUB+2.2:
		holds.erase(1)
		holds.erase(-1)
		in_hand.set_shader_parameter("from_a",Vector4(0,0,0,.02))
		say("It's off. It's off.",2.)
		its_turn=turn_-.115
		to("away")

func breathe_out():
	if ResourceLoader.exists("res://audio/breath/out0.wav"):_at(load("res://audio/breath/out0.wav"),cam.position,-12.)

func _mark_hand():
	if soft or hand_at<0.:return
	var arm=arms[1].arm if "arm" in arms[1] else null
	if arm==null:return
	if in_hand==null:
		in_hand=holes_.stuff(Holes.SKIN,{"cell":.0088,"only":Vector4(-.055,-.060,.055,.115),"inside":Color(.12,.045,.035),"bead_share":.30,"eye_share":0.})
		for n in arm.find_children("*","MeshInstance3D",true,false):if str(n.name).begins_with("Hand"):n.material_overlay=in_hand
	var h:Transform3D=cam.global_transform*(holds[1].cam as Transform3D) if holds.has(1) else arm.global_transform
	var f:=Transform3D(Basis(h.basis.x,-h.basis.z,h.basis.y),h.origin).affine_inverse()
	var u:=t-hand_at
	in_hand.set_shader_parameter("frame",f)
	in_hand.set_shader_parameter("him",f*cam.global_position)
	var over:=1.-smoothstep(RUB+.5,RUB+1.0,u)
	in_hand.set_shader_parameter("crawl",smoothstep(.7,1.6,u)*over)
	in_hand.set_shader_parameter("from_a",Vector4(.012,-.02,.17*smoothstep(1.3,3.5,u)*over,.03))
	in_hand.set_shader_parameter("beads",smoothstep(2.8,4.4,u))
	if u<0. or hand_brood==null and u>RUB:return
	if hand_brood==null:
		if u<.1:return
		_hand_lives(arm)
	hand_on.global_transform=f.affine_inverse()
	hand_on.visible=u<RUB+.55
	hand_brood.step(u,get_process_delta_time())
	hand_worm.material_override.set_shader_parameter("out_",smoothstep(3.2,5.4,u)*(1.-smoothstep(RUB+.1,RUB+.4,u)))

## One comes out between his knuckles and goes up his sleeve. He sees it go.
func _hand_lives(arm):
	hand_on=Node3D.new()
	view.add_child(hand_on)
	var rect:=Rect2(-.045,-.085,.090,.135)
	var skin_:={}
	for n in arm.find_children("*","MeshInstance3D",true,false):
		if not str(n.name).begins_with("Hand"):continue
		var a:Array=n.mesh.surface_get_arrays(0)
		skin_=Holes.measured(a[Mesh.ARRAY_VERTEX],a[Mesh.ARRAY_INDEX],Transform3D(Basis(Vector3(1,0,0),Vector3(0,0,1),Vector3(0,-1,0)),Vector3.ZERO)*arm.global_transform.affine_inverse()*n.global_transform,rect,.002)
	var z:PackedFloat32Array=skin_.z
	for y in range(skin_.h-2,-1,-1):for x in skin_.w:if z[y*skin_.w+x]<-1.:z[y*skin_.w+x]=z[(y+1)*skin_.w+x]
	skin_.z=z
	var spots:Array=holes_.middles(rect.position,rect.end,.0088,2).filter(func(q):return q[2]>.0012 and Holes.height(skin_,Vector2(q[0],q[1]))>-.5)
	var near_:=func(p:Vector2)->int:
		var best:=0
		for i in spots.size():if spots[i][2]>.0021 and Vector2(spots[i][0],spots[i][1]).distance_to(p)<Vector2(spots[best][0],spots[best][1]).distance_to(p):best=i
		return best
	hand_brood=Holes.Brood.new()
	hand_brood.set_up(hand_on,holes_,skin_,spots,Vector2.ZERO,[[near_.call(Vector2(.004,.030)),near_.call(Vector2(.0,-.080)),2.9,.0066],[near_.call(Vector2(-.020,.012)),near_.call(Vector2(.016,-.020)),3.7,.0052],[near_.call(Vector2(.022,.018)),near_.call(Vector2(-.012,-.030)),4.4,.0056]],[])
	var places:=[]
	for q in spots:
		if q[3]<.80 or q[2]<.0021:continue
		var p:=Vector2(q[0],q[1])
		var out:Vector3=Holes.leans(skin_,p)
		if out.z<.6 or p.y<-.045:continue
		var side_:=Vector3.UP.cross(out).normalized()
		places.append([Transform3D(Basis(side_*q[2]*.60,out.cross(side_)*q[2]*.60,out*.026),Vector3(p.x,p.y,Holes.height(skin_,p)-.001)),(1.-q[3])/.2])
	hand_worm=holes_.grubs(hand_on,places)

# ---------------------------------------------------------------- face to face

func _end(dt:float):
	var u:=t-since
	going=0.
	holds.clear()
	var a:Vector3=from_[0]
	var b:Vector3=from_[3]
	var way:=((b-a)*Vector3(1,0,1)).normalized()
	# It has come as near as it wants to before he has turned round.
	var near:=lerpf(minf(((b-a)*Vector3(1,0,1)).length(),1.15),.66,smoothstep(.2,1.6,u))
	near=lerpf(near,.40,smoothstep(1.9,4.2,u))
	near=lerpf(near,.335,smoothstep(5.0,8.2,u))
	cam.position=a+Vector3(0,.004*sin(t*2.6),0)
	stands=Vector3(a.x,0,a.z)+way*near
	_face_him()
	it.watch=cam.position
	it.lean=Vector3(.10*smoothstep(1.9,4.8,u),0,0)
	it.nod=Vector3(-.05*smoothstep(1.9,4.3,u)+.012*sin(t*1.3),0,.13*smoothstep(1.2,3.4,u)+.02*sin(t*.9))
	_its(0.)
	var d:Vector3=face_.global_transform*Vector3(0,-.030,.03)-cam.position
	var k:=smoothstep(0.,.45,u)
	yaw=lerp_angle(from_[1],atan2(-d.x,-d.z),k)
	pitch=lerpf(from_[2],atan2(d.y,Vector2(d.x,d.z).length()),k)
	cam.rotation=Vector3(pitch,yaw,.01*sin(t*1.7))
	cam.fov=lerpf(63.,47.,smoothstep(1.2,4.6,u))
	shade.position=Vector3(-.14,.10,.02)
	shade.omni_range=1.6
	shade.light_color=Color("fff0dc")
	shade.light_energy=.10*smoothstep(.2,1.2,u)
	# They were there all the time. They open. One small thing comes out of one, and goes into another. Then it runs out of them. Then they all come.
	flesh.set_shader_parameter("least",lerpf(.55,1.,smoothstep(.75,3.4,u)))
	flesh.set_shader_parameter("beads",smoothstep(1.5,3.6,u))
	flesh.set_shader_parameter("crawl",smoothstep(3.2,4.4,u)*.8)
	flesh.set_shader_parameter("eyes",smoothstep(5.4,7.6,u))
	flesh.set_shader_parameter("strain",smoothstep(6.4,8.2,u)*(.8+.2*sin(t*8.)))
	its_brood.fall=face_.global_basis.inverse()*Vector3.DOWN
	its_brood.step(u,dt)
	its_ooze.material_override.set_shader_parameter("run",u)
	if u>.75 and randf()<dt*lerpf(4.,24.,smoothstep(2.,7.,u)):_ticks(it.head(),lerpf(-17.,-8.,smoothstep(1.5,7.,u)))
	if once("deep",.8):wet("open",it.head(),-6.)
	for q in [[2.7,0,-12.],[3.7,3,-10.],[4.6,1,-9.],[6.0,2,-8.],[6.9,0,-7.]]:if once("slip%d"%int(q[0]*10),q[0]):wet("wet%d"%q[1],it.head(),q[2],.8)
	its_worms.material_override.set_shader_parameter("out_",smoothstep(3.3,7.0,u))
	its_worms.material_override.set_shader_parameter("all_",smoothstep(HIT,HIT+.16,u))
	if once("hush",HIT-.8):shock.hush()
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
	if not job.is_empty() or scare>=0. or exiting>=0.:return
	match phase:
		"round":if not soft and turn_>2.28 and _near(spout,1.95,.45):offer("Wash your hands")
		"away","home":if _near(latch(),1.45,.35):offer("Open the gate")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty():return
	match offered:
		"Wash your hands":_wash()
		"Open the gate":_opens()

func _wash():
	jet.show()
	_at(load("res://audio/night/sloshing.wav"),spout,-16.)
	var d:=-out_(FOUNTAIN)
	reach_for(1,spout,spout*Vector3(1,0,1)+d*.52+Vector3(0,eye-.14,0),{"hold":1.5,"rise":-.42,"look":spout-Vector3(0,.05,0),"shape":{"tips":-d,"top":Vector3.UP,"fingers":.22,"thumb":.2,"spread":.12},
		"follow":func(u):return spout+Vector3(sin(u*7.)*.02,0,cos(u*5.)*.012),
		"off":func():
			to("hand")
			_later(.6,func():jet.hide())
			hand_at=t+.3})

func _opens():
	var p:=latch()
	if soft:
		reach_for(1,p,p*Vector3(1,0,1)+Vector3(0,eye-.05,.62),{"hold":.7,"look":p,"on":func():foley("latch" if ResourceLoader.exists("res://audio/foley/latch0.wav") else "cloth",p,-9.),
			"off":func():
				to("gone")
				shock.strike("soft",0.,true)
				_move(1.6,func(k):
					gate[0].rotation.y=-1.2*k
					veil.modulate.a=k)
				_later(2.0,_over)})
		return
	to("gate")
	its_pace=3.4
	reach_for(1,p,p*Vector3(1,0,1)+Vector3(0,eye-.05,.62),{"hold":1.3,"look":p,"follow":func(u):return p+Vector3(0,.012*sin(u*31.)*smoothstep(.15,.4,u),0),
		"on":func():
			house_sound("cant_open",p,-5.)
			say("Come on. Come on.",1.4),
		"off":func():
			shock.hush()
			# He is there.
			stands=cam.position*Vector3(1,0,1)+Vector3(.15,0,1.25)
			from_=[cam.position,yaw,pitch,stands]
			to("end")})

func _collide(prev:Vector3,to:Vector2)->Vector2:
	to=super._collide(prev,to)
	for f in folk+[{"p":it}]:
		var c:Vector3=f.p.global_position
		var d:=to-Vector2(c.x,c.z)
		if d.length()<.42 and phase!="end":to=Vector2(c.x,c.z)+d.normalized()*.42
	# Not into the pond, and not into the hedge.
	var u:=turn_of(Vector3(to.x,0,to.y))
	var m:=way(u)
	var n:=out_(u)
	var off:=(Vector3(to.x,0,to.y)-m).dot(n)
	var most:=3.9 if u>.022 and u<.978 else 2.95
	if off<-WIDE-.35 or off>most:
		var q:=m+n*clampf(off,-WIDE-.35,most)
		to=Vector2(q.x,q.z)
	return to

func task()->Dictionary:
	if phase=="round" and turn_<2.28:return {"words":"Run round the pond. Shift to run.","bar":clampf(turn_/3.,0.,1.)}
	return {}

func goal()->Dictionary:
	match phase:
		"round":
			if not soft and turn_>2.28:return {"at":spout,"say":"The drinking fountain. Wash it off.","light":.1}
			return {"at":way(turn_+.06)+Vector3(0,1.2,0),"say":"Along the path."}
		"away" when t-since>1.6:return {"at":way(turn_+.05)+Vector3(0,1.3,0) if turn_<2.94 else latch(),"say":"The gate. All the way round."}
		"home":return {"at":latch(),"say":"The gate. Home."}
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.rects(solid,1.0)
	loose.fence(bounds.grow(.25))
	loose.put("ball",way(.24,.7)+Vector3(0,.12,0))

## A road, a good way off.
func _life()->Array:
	return [{"s":["res://audio/place/car_pass.wav"],"at":[Vector3(-24,0.6,-24),Vector3(22,0.6,-26)],"every":[22.0,50.0],"db":-26.0,"pace":0.06,"if":func():return phase=="round" and grey<.4}]

func _frights()->Dictionary:return {}
