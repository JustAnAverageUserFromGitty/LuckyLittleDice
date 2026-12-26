extends "res://scripts/rooms/house.gd"
## F002, Borrowed Shade. A lamp repair shop, one work lamp, and a wall where someone chalked round every shadow.
## There is a sixth outline. What fills it stands in the room, throws a shadow and is never drawn (SHADOWS_ONLY), so its shadow obeys
## the lamp: when it grows, the thing has come closer to the lamp, and the player is between the lamp and the wall.
## It wants his shadow. The cord is in the middle of the light, and whoever stands there throws his own on the wall, where it can be reached.
## Beside the light he has none, and is safe. What it gets hold of is missing from his shadow afterwards. See _hunts().
const Shock:=preload("res://scripts/rooms/shock.gd")
const People:=preload("res://scripts/rooms/people.gd")
const WALL_Z:=-3.
const LAMP_Z:=2.10
const SIDE:=4.6                      # how far the side walls are from the middle
const BACK:=5.8                      # and the wall behind the lamp from it
const LAMP_Y:=1.50
const NOTCH:=[-1.45,-.55,.35]
const MARK:=Vector3(-.28,0,.28)
const CORD_AT:=Vector3(-.02,1.52,-.12)
const THIN:=Vector3(.80,1.26,.88)          # what it is, next to him
const BLACK:=1.8
var shock
var phase:="slide"
var since:=0.
var done_:={}
var sun:SpotLight3D
var fill:OmniLight3D
var bulb:StandardMaterial3D
var stand:Node3D
var notch:=0
var slid:=0.
var mine:Node3D                            # his own body, for its shadow
var it:Node3D
var it_box:Node3D
var it_at:=Vector3(1.45,0,-1.72)
var it_yaw:=PI*.5
var it_low:=2.02
var stage:=0
var unseen:=0.
var seen_for:=0.
var glow:=1.
var glow_to:=1.
var crack:OmniLight3D
var cord:Node3D
var things:=[]
var outlines:=[]
var leaper:Node3D                          # the only time any of it is really there: black, and in front of him
var leap_box:Node3D
var leapt:=0.
var own_at:=Vector3.ZERO
var ended:=false
# On the wall, in metres from its middle: where its shadow is, and where it last saw his.
var sx:=0.
var seen_at:=0.
var lost:=9.
var tugs:=0                                  # how often he has pulled the cord while it was after him
var takes:=0                                 # how often it has had him
var touching:=0.
var taken:=-1.
var taken_from:=[]
var arms_up:=0.
var side_:=1.                                # it stands on the right of the wall, or on the left
var gone_at:=-1.
var slides:=false
var log_lines:=[]
var crowd:=[]                                # shadows with nobody to throw them: [person, where to, when]

func _way_in()->String:return "shadows"

func _title()->Array:return ["Sciophobia","Fear of shadows"]

func _build():
	setup("8c8a84",.004)
	torch.light_energy=0.
	shade.light_energy=0.
	eye=Maker.STAND
	own_body=true
	own_shadow=false              # the lamp already has one of his: `mine`
	speed=1.35
	ground="wood"
	var env:=cam.environment
	env.ambient_light_color=Color("8a8378")
	env.ambient_light_energy=.045
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.6
	env.ssao_enabled=true
	env.ssao_radius=.5
	env.ssao_intensity=1.6
	env.fog_enabled=false
	lens.material.set_shader_parameter("clean",1.5)
	lens.material.set_shader_parameter("edge",.46)
	cam.near=.025
	bounds=Rect2(-SIDE+.52,-2.2,SIDE*2.-1.04,BACK+1.62)
	solid=[Rect2(-1.85,1.72,2.75,1.25)]          # the bench with the lamp on it. He can go round it
	await breathe()
	make_arms()
	await breathe()
	shock=Shock.new(self)
	# One lamp matters here, so it gets the whole shadow map.
	view.positional_shadow_atlas_size=maxi(view.positional_shadow_atlas_size,4096)
	# Every quarter whole: Godot gives a lamp less when he has his back to it, and then the shadow before him had steps a finger wide.
	for q in 4:view.set_positional_shadow_atlas_quadrant_subdiv(q,Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
	await breathe()
	await _shop()
	await breathe()
	_work_lamp()
	_things()
	await breathe()
	mine=_caster(Vector3.ONE)
	await breathe()
	it=_caster(THIN)
	it_box=it.get_parent()
	it_box.hide()
	await breathe()
	await _chalk()
	await breathe()
	leap_box=Node3D.new()
	view.add_child(leap_box)
	leaper=Maker.new()
	leaper.body=BLANK
	leap_box.add_child(leaper)
	var ink:=StandardMaterial3D.new()
	ink.albedo_color=Color("020202")
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.cull_mode=BaseMaterial3D.CULL_DISABLED
	for part in leaper.find_children("*","MeshInstance3D",true,false):
		part.material_override=ink
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.extra_cull_margin=4.
	leap_box.hide()
	for i in GUESTS.size() if not soft else 3:
		await breathe()
		_guest(i)
	cam.position=Vector3(.9,eye,-.1)
	yaw=.15
	pitch=-.06
	controls_at=1.
	title_out=4.2

func _caster(size:Vector3)->Node3D:
	var box:=Node3D.new()
	view.add_child(box)
	box.scale=size
	var man:Node3D=Maker.new()
	if size!=Vector3.ONE:man.body=BLANK
	box.add_child(man)
	for part in man.find_children("*","MeshInstance3D",true,false):
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		part.extra_cull_margin=4.
	return man

func _plaster(tone:String,kind:=4)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=WALL
	m.set_shader_parameter("tone",Color(tone))
	m.set_shader_parameter("under",Color("6b6250"))
	m.set_shader_parameter("kind",kind)
	m.set_shader_parameter("cracked",0.)       # he has to read outlines on it
	return m

func _slab(p:Vector3,s:Vector3,m:Material)->MeshInstance3D:
	var b:=block(p,s,"808080")
	b.material_override=m
	return b

func _shop():
	props=load("res://assets/house/house.glb").instantiate()
	view.add_child(props)
	await breathe()
	_dress(props)
	await breathe()
	for n in props.get_children():n.hide()
	var pale:=_plaster("9c917b")
	var side:=_plaster("77705f")
	var mid:=(WALL_Z+BACK)*.5
	var long_:=BACK-WALL_Z
	_slab(Vector3(0,1.4,WALL_Z-.05),Vector3(SIDE*2.+.2,2.8,.1),pale)
	for s in [-1,1]:_slab(Vector3(s*(SIDE+.05),1.4,mid),Vector3(.1,2.8,long_+.2),side)
	_slab(Vector3(0,1.4,BACK+.05),Vector3(SIDE*2.+.2,2.8,.1),side)
	_slab(Vector3(0,2.83,mid),Vector3(SIDE*2.+.2,.06,long_+.2),_plaster("9a927f"))
	for i in 126:
		# every board is two, and they don't meet in a line
		var cut:=mid+1.7*sin(int(i/2)*2.3)
		var a_:=WALL_Z if i%2==0 else cut+.002
		var b_:=cut if i%2==0 else BACK
		var b:=block(Vector3(-SIDE+.073+int(i/2)*.146,-.02,(a_+b_)*.5),Vector3(.143,.04,b_-a_),"808080")
		var m:ShaderMaterial=_stuff("floor").duplicate()
		m.set_shader_parameter("tone",Color("4a3423").lerp(Color("5d4530"),ear.randf()))
		b.material_override=m
		await breathe()
	_slab(Vector3(0,.07,WALL_Z+.012),Vector3(SIDE*2.,.14,.024),_stuff("varnish"))
	for s in [-1,1]:_slab(Vector3(s*(SIDE-.012),.07,mid),Vector3(.024,.14,long_),_stuff("varnish"))
	# The door, and the light of a landing under it. It is the only light he doesn't own.
	var door:=piece("DoorBed")
	door.show()
	door.position=Vector3(SIDE-.02,0,-2.35)
	door.rotation.y=0.
	crack=_lamp(Vector3(SIDE-.15,.05,-1.95),"ffcf97",1.5,.10)
	block(Vector3(SIDE-.012,.006,-1.94),Vector3(.02,.010,.74),"ffcf97","",.8)
	await breathe()
	# Shades, waiting for somebody to come back for them. Along both walls and across the back.
	for q in [[-1.,1.62],[-1.,1.18],[-1.,2.06],[1.,1.62],[1.,1.18],[1.,2.06]]:
		_slab(Vector3(q[0]*(SIDE-.19),q[1],2.05),Vector3(.32,.026,6.3),_stuff("varnish"))
		for k in 9:
			if ear.randf()<.22:continue
			await _spare(Vector3(q[0]*(SIDE-.19)+ear.randf_range(-.02,.02),q[1]+.014,-.75+k*.70+ear.randf_range(-.08,.08)))
	for x in [-1.,1.]:for z in [-1.05,1.,3.1,5.15]:_slab(Vector3(x*(SIDE-.19),1.07,z),Vector3(.30,2.14,.026),_stuff("varnish"))
	for y in [.46,1.10,1.74]:
		_slab(Vector3(0,y,BACK-.20),Vector3(5.2,.026,.34),_stuff("varnish"))
		for k in 8:
			if ear.randf()<.15:continue
			await _spare(Vector3(-2.28+k*.65+ear.randf_range(-.06,.06),y+.014,BACK-.20))
	for x in [-2.6,-.87,.87,2.6]:_slab(Vector3(x,1.1,BACK-.20),Vector3(.026,2.2,.32),_stuff("varnish"))
	# Two low windows under the ceiling, and what a street lamp sends through dirty glass. It doesn't reach the wall he looks at.
	for x in [-1.75,1.75]:
		block(Vector3(x,2.50,BACK-.004),Vector3(1.5,.30,.012),"2c3a4a","",.55)
		for q in [[Vector3(x,2.67,BACK-.02),Vector3(1.62,.05,.05)],[Vector3(x,2.33,BACK-.02),Vector3(1.62,.05,.05)],[Vector3(x-.78,2.50,BACK-.02),Vector3(.05,.36,.05)],[Vector3(x+.78,2.50,BACK-.02),Vector3(.05,.36,.05)],[Vector3(x,2.50,BACK-.02),Vector3(.035,.32,.04)]]:_slab(q[0],q[1],_stuff("varnish"))
		var street:=_lamp(Vector3(x,2.35,BACK-.75),"7d92b0",4.6,.30)
		street.shadow_enabled=x<0.
	# And over the back half of the shop the ones that hang. None of them is lit.
	for k in 15:
		var at_:=Vector3(-3.1+(k%5)*1.55+ear.randf_range(-.25,.25),ear.randf_range(1.98,2.34),3.35+.75*(k/5)+ear.randf_range(-.15,.15))
		_pipe(view,Vector3(at_.x,(at_.y+2.95)*.5,at_.z),.0035,2.65-at_.y,"dark")
		var one:=await _spare(at_)
		one.scale*=1.15
	_model("metal_office_desk",view,Vector3(0,0,2.52))
	_slab(Vector3(-.5,.712,2.24),Vector3(2.5,.022,.05),_stuff("brass"))
	for x in [-1.70,.70]:_slab(Vector3(x,.70,2.24),Vector3(.03,.05,.08),_stuff("dark"))
	var spare:=_model("lamp",view,Vector3(-.95,.73,2.72))
	spare.rotation=Vector3(0,.7,0)
	# A cross of tape on the boards: stand here.
	for a in [.78,-.78]:
		var tape_:=_slab(Vector3(MARK.x,.002,MARK.z),Vector3(.34,.004,.045),_chalk_stuff(.75))
		tape_.rotation.y=a
		tape_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _spare(at_:Vector3)->Node3D:
	var src:="LampShade" if ear.randf()<.66 else "FloorShade"
	var one:=piece(src).duplicate()
	view.add_child(one)
	one.show()
	one.scale=Vector3.ONE*(ear.randf_range(.72,1.) if src=="LampShade" else ear.randf_range(.55,.68))
	one.position=at_
	one.rotation.y=ear.randf()*TAU
	_paint(one,["8d7f63","6e5f4c","7b7468","8a6f52","5f6558"][ear.randi()%5])
	await breathe()
	return one

func _paint(n:Node,tone:String):
	for m in n.find_children("*","MeshInstance3D",true,false)+([n] if n is MeshInstance3D else []):
		var s:=StandardMaterial3D.new()
		s.albedo_color=Color(tone)
		s.roughness=.9
		s.cull_mode=BaseMaterial3D.CULL_DISABLED
		m.material_override=s

func _pipe(parent:Node,p:Vector3,r:float,h:float,id:String,top:=-1.)->MeshInstance3D:
	var c:=MeshInstance3D.new()
	c.mesh=CylinderMesh.new()
	c.mesh.bottom_radius=r
	c.mesh.top_radius=r if top<0. else top
	c.mesh.height=h
	c.mesh.radial_segments=28
	c.material_override=_stuff(id)
	parent.add_child(c)
	c.position=p
	return c

func _work_lamp():
	stand=Node3D.new()
	view.add_child(stand)
	stand.position=Vector3(NOTCH[0],0,LAMP_Z)
	_pipe(stand,Vector3(0,.735,.14),.085,.026,"dark")
	_pipe(stand,Vector3(0,1.07,.14),.011,.66,"chrome")
	_pipe(stand,Vector3(0,1.02,.14),.017,.13,"red")                  # where it is held
	_pipe(stand,Vector3(0,1.40,.14),.022,.035,"dark")
	var hood:=_pipe(stand,Vector3(0,LAMP_Y,.075),.105,.17,"chrome",.045)
	hood.rotation.x=-PI/2
	hood.mesh.cap_bottom=false
	hood.material_override=hood.material_override.duplicate()
	hood.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
	hood.material_override.albedo_color=Color("3d4a41")
	var neck:=_pipe(stand,Vector3(0,1.45,.14),.009,.10,"chrome")
	neck.rotation.x=0.
	var glass_:=MeshInstance3D.new()
	glass_.mesh=SphereMesh.new()
	glass_.mesh.radius=.032
	glass_.mesh.height=.064
	bulb=StandardMaterial3D.new()
	bulb.albedo_color=Color("fff0d0")
	bulb.emission_enabled=true
	bulb.emission=Color("ffd9a0")
	glass_.material_override=bulb
	stand.add_child(glass_)
	glass_.position=Vector3(0,LAMP_Y,.045)
	for m in stand.find_children("*","MeshInstance3D",true,false):m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sun=SpotLight3D.new()
	stand.add_child(sun)
	sun.position=Vector3(0,LAMP_Y,0)
	sun.light_color=Color("ffd6a0")
	sun.spot_range=13.
	sun.spot_attenuation=.55
	sun.spot_angle=47.
	sun.spot_angle_attenuation=.45
	sun.shadow_enabled=true
	sun.shadow_bias=.03
	sun.shadow_normal_bias=.6
	sun.shadow_blur=1.7
	sun.light_size=0.              # with a size, what hangs close to the wall gets no soft edge at all, only the squares of the shadow map
	sun.light_specular=.3

	# What the bench and the ceiling give back, so his hands can be seen at the lamp.
	fill=_lamp(Vector3(0,1.75,-.45),"ffc88c",3.1,0.)
	fill.reparent(stand,false)
	fill.shadow_enabled=false
	fill.light_specular=.1

func _things():
	var chair:=_model("chair",view,Vector3(.43,0,-1.9))
	chair.rotation.y=2.5
	var floor_:=Node3D.new()
	view.add_child(floor_)
	floor_.position=Vector3(-.22,0,-1.95)
	_pipe(floor_,Vector3(0,.015,0),.15,.03,"brass")
	_pipe(floor_,Vector3(0,.72,0),.012,1.42,"brass")
	var hat:=piece("FloorShade").duplicate()
	floor_.add_child(hat)
	hat.show()
	hat.position=Vector3(0,1.36,0)
	_paint(hat,"8a7452")
	var crate:=Node3D.new()
	view.add_child(crate)
	crate.position=Vector3(1.02,0,-1.95)
	var wood_:=_model("wooden_crate_01",crate)
	var box:=_bounds(wood_)
	wood_.scale=Vector3.ONE*(.46/maxf(box.size.x,.01))
	wood_.position=Vector3(0,-box.position.y*wood_.scale.y,0)
	var high:float=box.size.y*wood_.scale.y
	_pipe(crate,Vector3(0,high+.09,0),.055,.18,"clay",.03)
	_pipe(crate,Vector3(0,high+.21,0),.008,.10,"brass")
	var small:=piece("LampShade").duplicate()
	crate.add_child(small)
	small.show()
	small.position=Vector3(0,high+.22,0)
	_paint(small,"7d6a50")
	var stool:=Node3D.new()
	view.add_child(stool)
	stool.position=Vector3(-1.92,0,-1.95)
	_pipe(stool,Vector3(0,.57,0),.17,.035,"varnish")
	for i in 4:
		var a:=PI/4+i*PI/2
		var leg:=_pipe(stool,Vector3(cos(a)*.145,.28,sin(a)*.145),.013,.57,"varnish")
		leg.rotation=Vector3(-sin(a)*.10,0,cos(a)*.10)
	for y in [.20,.34]:_slab(stool.position+Vector3(0,y,0),Vector3(.27,.016,.016),_stuff("varnish"))
	things=[stool,floor_,chair,crate]
	for r in [Rect2(.13,-2.2,.6,.62),Rect2(-.40,-2.1,.36,.32),Rect2(.78,-2.2,.48,.5),Rect2(-2.12,-2.15,.4,.4)]:solid.append(r)
	# The light over the middle of the shop doesn't work. Its cord still does something.
	cord=Node3D.new()
	view.add_child(cord)
	cord.position=Vector3(CORD_AT.x,2.8,CORD_AT.z)
	_pipe(cord,Vector3(0,-.635,0),.0022,1.27,"ivory")
	_pipe(cord,Vector3(0,CORD_AT.y-2.8,0),.013,.05,"varnish",.008)

func _bounds(n:Node3D)->AABB:
	var out:=AABB()
	var first:=true
	for m in n.find_children("*","MeshInstance3D",true,false):
		var a:AABB=n.global_transform.affine_inverse()*m.global_transform*m.get_aabb()
		out=a if first else out.merge(a)
		first=false
	return out

# ---------------------------------------------------------------- the chalk

func _chalk_stuff(alpha:float)->StandardMaterial3D:
	var s:=StandardMaterial3D.new()
	s.albedo_color=Color(.93,.92,.86,alpha)
	s.vertex_color_use_as_albedo=true
	s.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	s.roughness=1.
	s.cull_mode=BaseMaterial3D.CULL_DISABLED
	return s

## Where the lamp puts a point, on the wall. With the lamp in its last notch.
func thrown(p:Vector3)->Vector2:
	var from:=Vector3(NOTCH[2],LAMP_Y,LAMP_Z)
	var k:=(WALL_Z-from.z)/(p.z-from.z)
	return Vector2(from.x+(p.x-from.x)*k,from.y+(p.y-from.y)*k)

## Round the real shadow of a real thing: its edges thrown on the wall, then the outermost left and right on every height.
func _round(n:Node3D)->PackedVector2Array:
	var left:={}
	var right:={}
	for m in n.find_children("*","MeshInstance3D",true,false):
		var faces:PackedVector3Array=m.mesh.get_faces()
		for i in range(0,faces.size(),3):
			var q:=[]
			for j in 3:q.append(thrown(m.global_transform*faces[i+j]))
			for j in 3:
				var a:Vector2=q[j]
				var b:Vector2=q[(j+1)%3]
				var n_:=int(ceilf(absf(a.y-b.y)/.03))+1
				for s in n_+1:
					var c:=a.lerp(b,s/float(n_))
					var row:=roundi(c.y/.03)
					left[row]=minf(left.get(row,9.),c.x)
					right[row]=maxf(right.get(row,-9.),c.x)
	var rows:=left.keys().filter(func(r):return r>=5)
	rows.sort()
	var out:=PackedVector2Array()
	for r in rows:out.append(Vector2(left[r]-.035,r*.03))
	if rows.is_empty():return out
	var top:float=rows[-1]*.03+.04
	out.append(Vector2(lerpf(left[rows[-1]],right[rows[-1]],.3),top))
	out.append(Vector2(lerpf(left[rows[-1]],right[rows[-1]],.7),top))
	rows.reverse()
	for r in rows:out.append(Vector2(right[r]+.035,r*.03))
	return out

## Nobody's. Too tall, and the arms go down past the knees.
func _nobody()->PackedVector2Array:
	var half:=[[.13,.14],[.12,.62],[.135,.95],[.20,.80],[.245,.70],[.285,.74],[.275,.90],[.235,1.25],[.235,1.62],[.225,1.92],[.165,2.01],[.062,2.05],[.055,2.10],[.088,2.18],[.095,2.29],[.060,2.39]]
	var at_:=thrown(it_at).x
	var out:=PackedVector2Array()
	for q in half:out.append(Vector2(at_-q[0]-.02,q[1]))
	half.reverse()
	for q in half:out.append(Vector2(at_+q[0]+.02,q[1]))
	return out

func _draw(line_:PackedVector2Array,seed_:int):
	if line_.size()<3:return
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_
	# Even steps, and a hand that isn't steady.
	var pts:=PackedVector2Array()
	for i in line_.size()-1:
		var n:=maxi(1,int(line_[i].distance_to(line_[i+1])/.028))
		for k in n:pts.append(line_[i].lerp(line_[i+1],k/float(n)))
	for pass_ in 3:
		var soft_:=pts.duplicate()
		for i in range(1,pts.size()-1):soft_[i]=(pts[i-1]+pts[i]*2.+pts[i+1])/4.
		pts=soft_
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last_:=[]
	for i in pts.size():
		var d:=(pts[mini(i+1,pts.size()-1)]-pts[maxi(i-1,0)]).normalized()
		var side:=Vector2(-d.y,d.x)*(.0055+.0035*rng.randf())
		var c:=pts[i]+Vector2(sin(i*.31+seed_),cos(i*.23))*.005
		var a:=clampf(.55+.4*sin(i*.17+seed_*2.)+rng.randf_range(-.45,.25),.04,.9)
		var now:=[Vector3(c.x-side.x,c.y-side.y,WALL_Z+.004),Vector3(c.x+side.x,c.y+side.y,WALL_Z+.004),Color(1,1,1,a)]
		if not last_.is_empty():
			for v in [[last_,0],[last_,1],[now,0],[last_,1],[now,1],[now,0]]:
				st.set_color(v[0][2])
				st.set_normal(Vector3.BACK)
				st.add_vertex(v[0][v[1]])
		last_=now
	var m:=MeshInstance3D.new()
	m.mesh=st.commit()
	m.material_override=_chalk_stuff(1.)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(m)
	outlines.append(m)

func _chalk():
	for i in things.size():
		_draw(_round(things[i]),i+3)
		await breathe()
	# His own: a man on the cross, arms at his sides.
	var him:=PackedVector2Array()
	var half:=[[.17,.10],[.17,.45],[.20,.80],[.27,.86],[.29,1.05],[.26,1.30],[.215,1.44],[.09,1.50],[.075,1.55],[.095,1.62],[.09,1.70],[.05,1.76]]
	for q in half:him.append(thrown(Vector3(MARK.x-q[0],q[1],MARK.z)))
	half.reverse()
	for q in half:him.append(thrown(Vector3(MARK.x+q[0],q[1],MARK.z)))
	var up:=PackedVector2Array()
	for p in him:
		if p.y>.14:up.append(p)
	_draw(up,11)
	_draw(_nobody(),12)

# ---------------------------------------------------------------- what happens

func _begin():
	for q in crowd:q[0].hide()                   # until they come. While the room is made they are there, so the card knows them
	hum("lamp","res://audio/shock/lamp.wav",-24.,Vector3(NOTCH[0],LAMP_Y,LAMP_Z))
	hum("air","res://audio/night/fridge.wav",-40.)
	loops.air.k=1.
	loops.lamp.k=1.

func _acoustics(bus:int):
	super(bus)
	AudioServer.set_bus_effect_enabled(bus,1,false)

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what])

func once(id:String,at_:float)->bool:
	if done_.has(id) or t-since<at_:return false
	done_[id]=true
	return true

func _before_him()->bool:return (CORD_AT-cam.position).normalized().dot(-cam.global_basis.z)>.35 or flat(cam.position,CORD_AT)<.35
func facing_wall()->bool:return -cam.global_basis.z.z<-.22
func flat(a:Vector3,b:Vector3)->float:return Vector2(a.x-b.x,a.z-b.z).length()

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_expose(1.04,dt)
	_moves()
	if scare>=0.:_end(dt)
	elif taken>=0.:_taken(dt)
	elif not job.is_empty():work(dt)
	elif t>=controls_at:walk(dt)
	else:cam.rotation=Vector3(pitch,yaw,0)
	if closed:return
	if phase=="hunt":_hunts(dt)
	if scare<0. and taken<0. and job.is_empty():call("_"+phase,t-since,dt)
	# First the lamp and then the hand on it.
	stand.position.x=move_toward(stand.position.x,NOTCH[notch],dt*.95)
	loops.lamp.p.position.x=stand.position.x
	hand(dt)
	glow=move_toward(glow,glow_to,dt*(22. if glow_to<glow else 9.))
	sun.light_energy=2.0*glow
	fill.light_energy=.34*glow
	bulb.emission_energy_multiplier=3.*glow
	level("lamp",glow,dt,20.)
	level("air",1.,dt)
	_bodies(dt)
	shock.frame(dt)

func _bodies(dt:float):
	if scare<0.:own_at=cam.position
	var will:={}
	if not job.is_empty() and job.raise>.05:will={"aim":job.aim,"hand":job.side,"raise":job.raise,"grip":job.grip}
	mine.step(dt,own_at if fright==null else fright.mine.place(own_at),yaw,cam.rotation.x if scare<0. else 0.,will)
	if not it_box.visible:return
	var into:=Vector3.ONE/it_box.scale
	var plan:={"tilt":.16*sin(t*.31)+.12*stage,"watch":cam.position*into}
	if phase=="hunt":
		_reaches(into,plan)
	elif stage>=1:plan.merge({"look":(cam.position-Vector3(0,.1,0))*into,"turn":smoothstep(1.2,3.8,seen_for) if stage<3 else 1.})
	if stage==3:
		# It has no need to do anything. It stands there, too close, and that is all.
		plan.tilt=0.
	it.step(dt,Vector3(it_at.x,it_low+.004*sin(t*.9),it_at.z)*into,it_yaw,-.05*stage,plan)

func _slide(u:float,_dt:float):
	if once("s1",4.9):say("Somebody's chalked round the shadows.",3.)
	if once("s2",8.4):say("The lamp was further along when they did it.",3.2)
	if u>1. and notch<2 and flat(cam.position,Vector3(stand.position.x,0,LAMP_Z))<1.35:offer("Slide the lamp")
	if notch==2 and is_equal_approx(stand.position.x,NOTCH[2]):
		to("count")

func _push():
	var a:float=NOTCH[notch]
	var b:float=NOTCH[notch+1]
	var y:=1.03
	reach_for(-1,Vector3(a,y,LAMP_Z+.14),Vector3((a+b)*.5-.12,eye-.16,1.74),{"hold":1.05,"with":stand,"face":.12,"rise":-.04,"shape":{"fingers":.95,"thumb":.8,"back":.050,"over":.036,"tips":Vector3(-.30,.10,.95),"top":Vector3(.94,.12,.30)},
		"follow":func(_u):return Vector3(stand.position.x,y,LAMP_Z+.14),
		"on":func():
			notch+=1
			_foley("drawer_open",stand.position+Vector3(0,.8,0),-24)
			_later(.92,func():_foley("wood_tap",stand.position+Vector3(0,.8,0),-23))})

## On the cross, or as good as on it. Whoever stands beside it for a while and does not know what is missing has it right as well.
func _wide_enough()->float:return clampf(.36+.022*(t-since-12.),.36,.72)

func _count(u:float,_dt:float):
	if once("c1",1.4):say("There. Stool, lamp, chair, crate.",3.)
	if once("c2",4.6):say("And one for whoever stands on the cross.",3.)
	# Once on the cross, he may lean and shift a little while he looks up at the wall.
	if flat(cam.position,MARK)<_wide_enough():done_.crossed=true
	elif flat(cam.position,MARK)>.85:done_.erase("crossed")
	var on:bool=done_.has("crossed")
	if not on or not facing_wall():
		done_.on=t
	elif t-done_.get("on",t)>1.2 and u>3.:to("fits")

func _fits(u:float,_dt:float):
	if once("f1",.2):say("That's me.",2.)
	if once("f2",3.):
		say("...So who's the sixth one?",3.2)
		shock.build(16.)
	if once("f3",6.4):_foley("lean",Vector3(2.3,1.1,1.2),-9)
	if u>6.4:
		# It comes in behind his back if he looks round. If he won't, the lamp blinks for it.
		if not facing_wall():unseen+=_dt
		if unseen>.55:_arrive()
		elif u>11.5 and once("blink",0.):
			glow_to=0.
			_foley("switch_off",stand.position+Vector3(0,1.5,0),-13)
			_later(.42,func():
				_arrive()
				glow_to=1.)

func _arrive():
	if it_box.visible:return
	it_box.show()
	it.place()
	unseen=0.
	seen_for=0.
	stage=0
	to("with")

# Where, how high its eyes are, and its size. It is tallest when it is furthest away; close to the lamp it has to stoop.
const PLACES:=[[Vector3(1.45,0,-1.72),2.02,THIN],[Vector3(1.05,0,-.95),1.83,Vector3(.84,1.17,.90)],[Vector3(.66,0,-.25),1.72,Vector3(.88,1.09,.95)],[Vector3(.10,0,-.12),1.50,Vector3(.92,1.0,1.)]]

func _with(u:float,dt:float):
	if facing_wall():
		unseen=0.
		seen_for+=dt
	else:unseen+=dt
	if stage==0 and seen_for>1.3 and once("w1",0.):say("There's nobody standing there.",3.)
	if stage>=1 and not soft:
		it_at=PLACES[1][0]
		if seen_for>2.2:_starts()
		return
	if stage>0 and seen_for>1.0 and once("w2",0.):say("It gets bigger when it comes nearer the lamp.",3.4)
	if stage>1 and once("w3",0.):_later(1.6,say.bind("Turn it off. No lamp, no shadow.",3.4))
	var wait:=[4.6,5.2,5.0,99.][stage] as float
	if stage<3 and (unseen>.75 and u>2.5 or seen_for>wait+3.):
		if unseen<=0. and not soft:
			# He never looked away. It doesn't need him to.
			glow_to=.0
			_foley("switch_off",stand.position+Vector3(0,1.5,0),-15)
			_later(.26,func():glow_to=1.)
			_later(.16,_nearer)
			seen_for=-9.
		elif unseen>0.:_nearer()
		else:
			seen_for=0.
			_nearer()
	if stage==3:
		var back:=Vector3(stand.position.x,0,LAMP_Z)-cam.position*Vector3(1,0,1)
		var goal:=cam.position*Vector3(1,0,1)+back.normalized()*minf(.62,back.length()*.42)+Vector3(.24,0,0)
		if not facing_wall() or it_at.distance_to(goal)>1.4:it_at=goal
		else:it_at=it_at.lerp(goal,1.-exp(-dt*1.6))
		if once("breath",0.):_later(2.2,func():_at(load("res://audio/shock/at_ear.wav"),cam.position+cam.global_basis.x*.34+cam.global_basis.z*.18,-16.))
	else:it_at=PLACES[stage][0]
	var d:=cam.position-it_at
	it_yaw=lerp_angle(it_yaw,atan2(-d.x,-d.z),1.-exp(-dt*(.5 if stage<3 else 3.)))
	if stage>=2 and flat(cam.position,CORD_AT)<1.05 and _before_him():offer("Pull the cord")
	elif stage==3 and t-done_.get("behind",t)>9. and once("cord",0.):say("The cord. In the middle of the room.",3.)

# ---------------------------------------------------------------- it wants his

const LIT:=4.0                              # as far as the lamp reaches on the wall, to both sides of the middle
const FAR_IN:=-1.72                          # where it stands between lamp and wall
func on_wall(p:Vector3)->float:return stand.position.x+(p.x-stand.position.x)*(WALL_Z-LAMP_Z)/(minf(p.z,LAMP_Z-.4)-LAMP_Z)
## Whoever stands beside the light throws no shadow on this wall.
func shadowless()->bool:return cam.position.z>LAMP_Z-.4 or absf(on_wall(cam.position))>LIT+.25*(WALL_Z-LAMP_Z)/(cam.position.z-LAMP_Z)

func _starts():
	to("hunt")
	sx=on_wall(it_at)
	seen_at=sx
	side_=1.
	lost=9.
	it.place()
	say("It's looking at mine.",2.8)

func _hunt(u:float,_dt:float):
	if u>3.4 and once("h1",0.):say("The cord. No lamp, no shadow.",3.2)
	if flat(cam.position,CORD_AT)<1.05 and _before_him() and glow_to>.5:offer("Pull the cord")
	if tugs==1 and gone_at>0. and t-gone_at>2.2 and not slides:
		# It has gone. And then the lamp goes along the bench, with nobody at it, and the dark side is the bright one.
		slides=true
		notch=1
		_foley("drawer_open",stand.position+Vector3(0,.8,0),-9.)
		_later(.9,func():_foley("wood_tap",stand.position+Vector3(0,.8,0),-10.))
		_later(1.5,say.bind("I didn't touch that.",2.6))
		side_=-1.
		sx=-LIT-1.5
		lost=9.

func _hunts(dt:float):
	if taken>=0.:
		sx=move_toward(sx,on_wall(cam.position)-signf(on_wall(cam.position)-sx)*.45,dt*1.2)
		_stands(dt)
		return
	var f:=(WALL_Z-LAMP_Z)/(minf(cam.position.z,LAMP_Z-.4)-LAMP_Z)
	var mine_at:=on_wall(cam.position)
	var lit:=not shadowless() and glow>.5
	var home:=side_*2.7
	var coming:bool=lit and (tugs==0 or gone_at<0. or slides and t-gone_at>4.4)
	if coming:
		seen_at=clampf(mine_at,-LIT,LIT)
		lost=0.
	else:lost+=dt
	# After the first pull it doesn't go back to where it was drawn. It leaves the wall.
	var want:=seen_at if lost<1.5 else (home if tugs==0 or slides else signf(seen_at)*(LIT+1.6))
	var far_:=want-sx
	var reach_:=.19*minf(f,3.2)+(.34 if tempo.squat>.25 else .74)
	# The first time it takes a moment to understand what it is looking at.
	var pace:=(.32+.20*tugs)*pow(.80,takes)*(smoothstep(.6,2.4,t-since) if tugs==0 and takes==0 else 1.)
	if not facing_wall():pace*=1.45
	if lost>=1.5:pace=1.05
	sx=move_toward(sx,want-(signf(far_)*reach_*.72 if coming else 0.),pace*dt)
	arms_up=move_toward(arms_up,1.-smoothstep(reach_*.9,reach_+1.05,absf(far_)) if coming else 0.,dt*1.6)
	if tugs==1 and gone_at<0. and lost>1.5 and absf(sx)>LIT+1.3:gone_at=t
	_stands(dt)
	touching=touching+dt if coming and absf(far_)<reach_ and arms_up>.6 else maxf(0.,touching-dt*2.)
	if touching>.28:_takes()

func _stands(dt:float):
	it_at.z=lerpf(it_at.z,FAR_IN+.35*tugs,1.-exp(-dt*.8))
	it_at.x=stand.position.x+(sx-stand.position.x)*(it_at.z-LAMP_Z)/(WALL_Z-LAMP_Z)
	it_low=lerpf(it_low,PLACES[tugs][1],1.-exp(-dt*.8))
	it_box.scale=it_box.scale.lerp(PLACES[tugs][2],1.-exp(-dt*.8))
	# From the side, the way one goes along a wall.
	var to_:=signf(on_wall(cam.position)-sx) if taken>=0. or lost<1.5 else signf(side_*2.7-sx) if absf(side_*2.7-sx)>.08 else -side_
	it_yaw=lerp_angle(it_yaw,-to_*(PI*.5-.12),1.-exp(-dt*3.2))
	it_gone+=absf(it_at.x-it_was)
	it_was=it_at.x
	if it_gone>.50:
		it_gone=0.
		_at(steps.pick("res://audio/boots/wood"),it_at,-14. if facing_wall() else -8.,.82)

var it_gone:=0.
var it_was:=0.
## Both arms out in front of it, the way one walks in the dark. Its hands are as long as anybody's.
func _reaches(into:Vector3,plan:Dictionary):
	plan.erase("watch")
	plan.tilt=.10*sin(t*.4)
	if arms_up<=.01:return
	var way:=Vector3(-sin(it_yaw),0,-cos(it_yaw))
	var right:=way.cross(Vector3.UP)
	var here_:=Vector3(it_at.x,0,it_at.z)*into
	var hands_:={}
	for s in [-1,1]:
		var out:Vector3=(way+Vector3(0,.10*s+.05*sin(t*2.1+s),0)).normalized()
		var top_:=Vector3.UP.slide(out).normalized()
		hands_[s]={"place":Transform3D(Basis(top_.cross(-out),top_,-out),here_+Vector3(0,1.40+.05*s,0)+right*s*.15+out*(.56+.03*sin(t*1.7+s*2.))),"raise":arms_up,"curls":[.30,.26,.30,.36,.25]}
	plan.hands=hands_

## It has hold of his shadow. He feels it where it holds him.
func _takes():
	if taken>=0.:return
	taken=0.
	job={}
	holds.clear()
	taken_from=[cam.position,yaw,pitch]
	takes+=1
	shock.hush()
	shock.release()
	shock.strike("shade",-5.)
	bearing.startle(.6)

func _taken(dt:float):
	taken+=dt
	var u:=taken
	var k:=1.-exp(-u*2.6)
	var pull_:=signf(sx-on_wall(taken_from[0]))
	# To the wall, and to its side. His feet drag.
	var aim:=Vector3(pull_*.34,0,-.42)*k
	var room_:=_collide(taken_from[0],Vector2(taken_from[0].x+aim.x,taken_from[0].z+aim.z))
	cam.position=Vector3(room_.x,eye-.10*k+.012*sin(t*23.)*(1.-k*.6),room_.y)
	yaw=lerp_angle(taken_from[1],-.10*pull_,smoothstep(0.,.45,u))
	pitch=lerpf(taken_from[2],.10,smoothstep(0.,.5,u))
	cam.rotation=Vector3(pitch+.01*sin(t*17.),yaw+.012*sin(t*13.),-pull_*.17*k)
	last_view=Vector2(pitch,yaw)
	cam.fov=63.-9.*k
	own_at=cam.position
	if u>1.55:
		glow_to=0.
		glow=0.
	if u>1.6 and not done_.has("out%d"%takes):
		done_["out%d"%takes]=true
		_at(load("res://audio/shock/lamp_out.wav"),stand.position+Vector3(0,1.5,0),-5.)
		veil.modulate.a=1.
		# What it had hold of, it has kept.
		if takes<=2:
			for part in mine.hands[2-takes].find_children("*","VisualInstance3D",true,false):part.hide()
	if u>2.9:
		taken=-1.
		touching=0.
		arms_up=0.
		veil.modulate.a=0.
		cam.fov=63.
		cam.position=Vector3(-side_*1.75,eye,.95)
		yaw=side_*.45
		pitch=0.
		own_at=cam.position
		sx=side_*1.95
		lost=9.
		glow_to=1.
		mine.place()
		it.place()
		if takes==1:_later(1.1,say.bind("...My arm's gone cold.",2.8))

func _nearer():
	stage+=1
	seen_for=0.
	unseen=0.
	it_at=it_at if stage>2 else PLACES[stage][0]
	it_low=PLACES[stage][1]
	it_box.scale=PLACES[stage][2]
	if stage==3:done_.behind=t
	it.place()
	# A boot, set down where there is nobody.
	_at(steps.pick("res://audio/boots/wood"),it_at if stage<3 else cam.position+cam.global_basis.z*1.1+Vector3(0,-1.5,0),-13.,.82)
	log_lines.append([snappedf(t,.1),"stage",stage])

func _pull():
	reach_for(1,CORD_AT,Vector3(CORD_AT.x-.10,eye,CORD_AT.z+.50),{"hold":.5,"with":cord,"look":CORD_AT+Vector3(-.12,-.05,-.4),"face":0.,"rise":-.02,"shape":{"hold":["wrap",.0115],"x":Vector3.DOWN},
		"follow":func(u):
			var low:=.085*sin(PI*clampf(u/.42,0.,1.))
			cord.position.y=2.8-low
			return CORD_AT-Vector3(0,low,0),
		"on":func():_later(.2,_flip)})

func _flip():
	_foley("switch_on" if phase=="again" else "switch_off",Vector3(CORD_AT.x,2.6,CORD_AT.z),-6)
	if phase=="hunt" and tugs==0:
		# It goes off, and comes on again by itself.
		tugs=1
		glow_to=0.
		_later(.55,func():
			glow_to=1.
			_foley("switch_on",Vector3(CORD_AT.x,2.6,CORD_AT.z),-6))
		_later(1.0,say.bind("No. No, stay off.",2.2))
		return
	if phase in ["with","hunt"]:
		glow_to=0.
		it_box.hide()
		stage=0
		shock.hush()
		shock.release()
		to("dark")
	else:
		pulls+=1
		if pulls<2 and soft:
			_later(.9,say.bind("...Come on.",1.6))
			return
		glow_to=1.
		_later(.62,func():
			job={}
			scare=0.
			done_.from=[cam.position,yaw,cam.rotation.x]
			to("alone"))

var pulls:=0
func _dark(u:float,_dt:float):
	# No light, no shadow. It doesn't mean there's nobody.
	var back:=cam.position+Vector3(sin(yaw),0,cos(yaw))
	for q in [["k0",2.0,3.6,-15.],["k1",2.8,2.8,-14.],["k2",3.6,2.0,-13.],["k3",4.4,1.1,-12.]]:
		if once(q[0],q[1]):_at(steps.pick("res://audio/boots/wood"),cam.position*Vector3(1,0,1)+(back-cam.position).normalized()*q[2]+Vector3(0,.1,0),q[3],.80)
	if once("d1",6.2):
		_at(load("res://audio/shock/at_ear.wav"),cam.position-cam.global_basis.x*.30+cam.global_basis.z*.12,-13.,.94)
	if once("d2",8.4):
		say("...I can't see where it is.",3.)
		shock.build(10.)
	if u>9.6:to("again")

func _again(u:float,_dt:float):
	if flat(cam.position,CORD_AT)<1.25 and _before_him():offer("Pull the cord")
	elif once("ag",6.):say("The cord. It's in the middle.",3.)
	if u>25.:
		tempo.fresh()
		pulls=2
		_flip()

func _alone(_u:float,_dt:float):pass

const COME:=2.7
const GUESTS:=[["woman_dress",-1,-1.75,-1.1],["man_shirt",1,1.85,-1.5],["girl",-1,-1.05,-1.9],["man_coat",1,1.25,-.7],["woman_old",-1,-2.35,-1.7],["boy",1,.72,-2.1],["man_gown",-1,-1.45,.0],["woman_blouse",1,2.3,-1.0],["man_still",-1,-2.95,-2.0],["woman_old",1,3.05,-1.9]]

## Made with the room, because eight people at once are a standstill, and it came in the middle of the end.
func _guest(i:int):
	var g:Array=GUESTS[i]
	var p=People.new()
	view.add_child(p)
	p.make(g[0],{"seed":i*3})
	for part in p.find_children("*","MeshInstance3D",true,false):
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		part.extra_cull_margin=4.
	p.global_position=Vector3(g[1]*3.6,0,g[3])
	p.rotation.y=-g[1]*PI*.5
	crowd.append([p,Vector3(g[2],0,g[3]),.25+i*.42])

func _gather(u:float,dt:float):
	if u<=0.:return
	for q in crowd:
		if u<q[2]:continue
		if q.size()<4:
			q.append(true)
			q[0].show()
			q[0].walk_to(q[1],1.15)
		if q[0].there:
			q[0].watch=own_at          # all of them look at his
			q[0].turning=true
		if q[0].stepped or q[0].footfalls!=q[0].get_meta("heard",0):
			q[0].set_meta("heard",q[0].footfalls)
			_at(steps.pick("res://audio/boots/wood"),q[0].global_position,-21.,.9)
		q[0].step(dt)
	if u>1.2 and not done_.has("more"):
		done_.more=t
		say("...No. No, there were five.",2.6)

const STILL:=8.9                             # they have all come in, and nobody moves
const LEAP:=11.4
const FLIGHT:=.24

## They come in, one after another, from both sides of the light. They stand. He stands. Nothing happens for as long as one can bear.
## Then one of them isn't on the wall any more.
func _end(dt:float):
	scare+=dt
	var u:=scare
	_gather(clampf(u-COME,0.,99.),dt)
	var from:Array=done_.from
	var k:=smoothstep(0.,.7,u)
	yaw=lerp_angle(from[1],-.10,k)
	pitch=lerpf(from[2],.04,k)
	cam.position=Vector3(from[0].x,eye+.004*sin(t*2.4),from[0].z)
	cam.rotation=Vector3(pitch,yaw,.004*sin(t*1.1))
	own_at=cam.position
	if once("a1",.9):say("Five. Just the five of us.",2.4)
	if soft:
		if once("sa",STILL):shock.strike("soft")
		glow_to=1.-smoothstep(STILL,STILL+1.6,u)
		if u>STILL+2.4:_over()
		return
	if once("hush",STILL):
		shock.hush()
		# The sixth outline has somebody in it again. It isn't said, and it doesn't move.
		stage=0
		it_at=PLACES[0][0]
		it_low=PLACES[0][1]
		it_box.scale=PLACES[0][2]
		it_yaw=0.
		it_box.show()
		it.place()
	if u<LEAP:return
	if once("hit",LEAP):
		it_box.hide()
		leap_box.show()
		leaper.place()
		shock.strike("shade",2.,true)
	leapt=u-LEAP
	var q:=clampf(leapt/FLIGHT,0.,1.)
	var start:=Vector3(thrown(PLACES[0][0]).x*.72,0,WALL_Z+.25)
	var d:=(cam.position-start)*Vector3(1,0,1)
	var end_:=cam.position*Vector3(1,0,1)-d.normalized()*.27
	leap_box.position=start.lerp(end_,pow(q,1.7))+Vector3(0,.10*sin(q*PI)-.10*q,0)
	var way:=-d.normalized()
	leap_box.rotation.y=atan2(way.x,way.z)
	leap_box.scale=Vector3(1.02,1.05,1.02)
	var hands_:={}
	for s in [-1,1]:
		var out:=Vector3(s*lerpf(.10,.46,q),lerpf(-.35,.10,q),-1.).normalized()
		var top_:=Vector3.UP.slide(out).normalized()
		hands_[s]={"place":Transform3D(Basis(top_.cross(-out),top_,-out),Vector3(s*.19,1.45,0)+out*.60),"raise":smoothstep(0.,.45,q),"curls":[.35,.40,.45,.5,.3]}
	leaper.step(dt,Vector3(0,eye,0),0.,.12,{"hands":hands_})
	if leapt>FLIGHT+.34:
		glow_to=0.
		glow=0.
		veil.modulate.a=1.
		move_child(veil,-1)
	if leapt>FLIGHT+.34+BLACK:_over()

func _over():
	if ended:return
	ended=true
	leave("completed")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty() or scare>=0.:return
	match offered:
		"Slide the lamp":_push()
		"Pull the cord":_pull()
	offered=""

# ---------------------------------------------------------------- where to go, and what lies about

func task()->Dictionary:
	if phase=="hunt" and taken<0. and (tugs==0 or takes>0):return {"words":"Pull the cord. Don't let it reach my shadow."}
	return {}

func goal()->Dictionary:
	match phase:
		"slide":return {"at":Vector3(stand.position.x,1.1,LAMP_Z),"say":"The lamp slides. Behind me."} if notch<2 else {}
		"count":
			if done_.has("crossed") and not facing_wall():return {"at":Vector3(cam.position.x-.2,1.45,WALL_Z),"say":"The cross on the floor. Then the wall."}
			return {"at":MARK,"say":"The cross on the floor. Then the wall."}
		"hunt":
			if taken>=0. or not job.is_empty():return {}
			if arms_up>.35 and not shadowless():return {"at":Vector3(-side_*2.1,1.2,.9),"say":"Out of the light.","light":0.,"wait":.5}
			if tugs==1 and gone_at<0.:return {"at":Vector3(-side_*2.1,1.2,.9),"say":"Out of the light.","light":0.,"wait":1.}
			if tugs==1 and not slides:return {}
			return {"at":CORD_AT,"say":"The cord. It's in the middle.","wait":1.}
		"with":return {"at":CORD_AT,"say":"The cord. It's in the middle."} if stage>=2 else {}
		"again":return {"at":CORD_AT,"say":"The cord. It's in the middle.","light":.10,"wait":.4}
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.rects(solid,1.1)
	loose.fence(bounds.grow(.3))
	# All of it lies out of the lamp's way, so the chalk still fits.
	loose.put("bucket",Vector3(-2.2,.14,1.35))
	loose.put("can",Vector3(2.05,.07,1.35),.3,"6b5a36")
	loose.put("can",Vector3(2.2,.07,1.15),1.3,"47543e")
	loose.put("tile",Vector3(-2.15,.03,.75),1.2)
	loose.put("carton",Vector3(-3.6,.15,3.1),.5)
	loose.put("bucket",Vector3(3.3,.14,4.4))
	loose.put("can",Vector3(-2.9,.07,4.7),.7,"5a4a3a")
	loose.put("carton",Vector3(2.1,.15,.55),.35)
	loose.put("paper",Vector3(1.75,.05,1.4))

## A street outside, water in the wall, the building settling.
func _life()->Array:
	return [{"s":["res://audio/place/car_pass.wav"],"at":[Vector3(-9,0.6,-6),Vector3(9,0.6,-7)],"every":[16.0, 38.0],"db":-13.0,"pace":0.06},
		{"s":["res://audio/place/pipe0.wav","res://audio/place/pipe1.wav","res://audio/place/pipe2.wav"],"at":[Vector3(-2.3,2.3,-2.1),Vector3(2.3,2.2,0.8)],"every":[13.0, 30.0],"db":-17.0,"pace":0.06},
		{"s":["res://audio/place/dog0.wav","res://audio/place/dog1.wav"],"at":[Vector3(14,0.6,-16)],"every":[28.0, 70.0],"db":-17.0,"pace":0.06},
		{"s":["res://audio/foley/creak1.wav","res://audio/foley/creak4.wav"],"at":[Vector3(1.8,2.5,-2),Vector3(-2.1,2.5,1.2)],"every":[11.0, 27.0],"db":-20.0,"pace":0.06}]

func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/shade.gd").new(self),"may":func():return phase in ["with","count","fits","alone"]}
