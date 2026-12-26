extends RefCounted
## The third floor of a hotel at night (F081), and the fire in it. What happens there is in f081.gd.
## Corridor A goes along -z from his own room (z 0) to the lift (z -27), corridor B from there along +x to the way out (x 22).
## s is how far something is from room 314 along the corridors, metres: s_of(). The fire, the smoke and he are all measured by that.
const FLAME:=preload("res://scripts/rooms/f081_flame.gdshader")
const ROLL:=preload("res://scripts/rooms/f081_roll.gdshader")
const SMOKE:=preload("res://scripts/rooms/f081_smoke.gdshader")
const W:=1.1                                  # half a corridor
const H:=2.5
const Z0:=1.6
const Z1:=-27.1
const X1:=22.
const HOT:=Vector3(-1.1,0,-12.)               # 314
const FIRE_DOOR:=11.                          # x of the doors in the middle of corridor B
const ICE:=Vector3(2.30,0,-21.)
const LIFT:=Vector3(0,0,-27.1)
const S_DOOR:=25.
var r
var kit
var n:Node3D
var lamps:=[]                                 # [light, its material, s]
var hot:Node3D                                # the leaf of 314
var hot_light:OmniLight3D
var knob:StandardMaterial3D
var lift:=[]                                  # its two doors
var lift_light:OmniLight3D
var pair:=[]                                  # the fire doors: [hinge, side]
var wired:StandardMaterial3D
var way_out:Node3D                            # the leaf of the way out
var cart:Node3D
var licks:MultiMeshInstance3D
var balls:MultiMeshInstance3D
var flame_mat:ShaderMaterial
var ball_mat:ShaderMaterial
var rolls:=[]
var smokes:=[]
var fire_lights:=[]
var snow_:GPUParticles3D
var embers:GPUParticles3D
var puffs:=[]
var ice_bits:Node3D
var bucket:Node3D
var front:=-99.
var heat:=1.
var low:=2.7                                  # the underside of the smoke
var much:=0.
var gone:=0.
var flow:=1.1
var swallows=null                             # his eyes, then
var packed:=0.                                # at the end: all of it through one door
var rng:=RandomNumberGenerator.new()

static func s_of(p:Vector3)->float:return 14.+p.x if p.x>W and p.z<Z1+2.2 else -12.-p.z
static func at_s(s:float)->Vector3:return Vector3(0,0,-12.-s) if s<14. else Vector3(s-14.,0,Z1+W)

func _init(room):
	r=room
	kit=r.kit
	n=kit.node(r.view,Vector3.ZERO)
	rng.seed=81

func build():
	var paper:Material=kit.mat("damask","7c342d","a4584a",{"dirt":.35})
	var below:Material=kit.mat("boards","4a2f20","2c1b12")
	var carpet:Material=kit.mat("hotel","4b2026","26120f")
	var ceiling:Material=kit.mat("ceiling","cfc8ba")
	var rail:Material=kit.plain("3a2418",.5)
	# [middle, size] of every piece of wall
	var za:=Z1+2.*W
	for q in [[Vector3(-W-.06,0,(Z0+HOT.z+.47)*.5),.12,Z0-HOT.z-.47],[Vector3(-W-.06,0,(HOT.z-.47+Z1)*.5),.12,HOT.z-.47-Z1],[Vector3(W+.06,0,(Z0-20.)*.5),.12,Z0+20.],[Vector3(W+.06,0,(-22.+za)*.5),.12,-22.-za]]:
		_wall(q[0],Vector3(q[1],H,q[2]),paper,below,rail,true)
	for z in [Z1-.06,za+.06]:_wall(Vector3((W+X1)*.5,0,z),Vector3(X1-W,H,.12),paper,below,rail,false)
	_wall(Vector3(0,0,Z0+.06),Vector3(2.4,H,.12),paper,below,rail,false)
	for s in [-1,1]:_wall(Vector3(s*.86,0,Z1-.06),Vector3(.50,H,.12),paper,below,rail,false)
	kit.box(n,Vector3(0,2.32,Z1-.06),Vector3(1.3,.38,.12),paper)
	for s in [-1,1]:_wall(Vector3(X1+.06,0,Z1+W+s*.80),Vector3(.12,H,.62),paper,below,rail,true)
	kit.box(n,Vector3(X1+.06,2.32,Z1+W),Vector3(.12,.38,1.0),paper)
	kit.box(n,Vector3(-W-.06,2.30,HOT.z),Vector3(.12,.40,.96),paper)
	await r.breathe()
	kit.box(n,Vector3(0,-.05,(Z0+Z1)*.5),Vector3(2.*W,.10,Z0-Z1),carpet)
	kit.box(n,Vector3((W+X1)*.5,-.05,Z1+W),Vector3(X1-W,.10,2.*W),carpet)
	kit.box(n,Vector3(0,H+.05,(Z0+Z1)*.5),Vector3(2.*W,.10,Z0-Z1),ceiling)
	kit.box(n,Vector3((W+X1)*.5,H+.05,Z1+W),Vector3(X1-W,.10,2.*W),ceiling)
	# a border in the carpet
	var gold:Material=kit.mat("carpet","7a5a34","4b3218")
	for s in [-1,1]:
		kit.box(n,Vector3(s*.92,.002,(Z0+za)*.5),Vector3(.06,.006,Z0-za),gold)
		kit.box(n,Vector3((W+X1)*.5,.002,Z1+W+s*.92),Vector3(X1-W-.3,.006,.06),gold)
	await r.breathe()
	var no:=301
	for z in [-.4,-3.6,-6.8,-15.2,-18.4,-23.4]:
		_room_door(Vector3(-W,0,z),PI*.5,str(no))
		no+=2
	no=302
	for z in [-2.0,-5.2,-8.4,-11.6,-14.8,-17.9]:
		_room_door(Vector3(W,0,z),-PI*.5,str(no))
		no+=2
		await r.breathe()
	for x in [3.2,6.4,9.4,13.6,16.8,19.8]:
		_room_door(Vector3(x,0,Z1),0.,str(300+int(x*3)))
		_room_door(Vector3(x-.9,0,za),PI,str(330+int(x*3)))
		await r.breathe()
	_hot()
	_alcove()
	await r.breathe()
	_lamps()
	_lift()
	await r.breathe()
	_middle()
	_way_out()
	await r.breathe()
	_cap()
	_bucket()
	await _fire()

func _wall(at:Vector3,size:Vector3,paper:Material,below:Material,rail:Material,along_z:bool):
	kit.box(n,at+Vector3(0,.45,0),Vector3(size.x,.90,size.z),below)
	kit.box(n,at+Vector3(0,.90+(H-.90)*.5,0),Vector3(size.x,H-.90,size.z),paper)
	var more:=Vector3(.036,0,0) if along_z else Vector3(0,0,.036)
	kit.box(n,at+Vector3(0,.92,0),Vector3(size.x,.05,size.z)+more,rail)
	kit.box(n,at+Vector3(0,.06,0),Vector3(size.x,.12,size.z)+more*.7,rail)
	kit.box(n,at+Vector3(0,H-.03,0),Vector3(size.x,.06,size.z)+more*.8,rail)
	kit.solid(n,at,Vector3(size.x,1,size.z))

## Shut. Faces +z before it is turned.
func _room_door(at:Vector3,turn:float,no:String,open_:=0.)->Node3D:
	var d:Node3D=kit.node(n,at,turn)
	var trim:Material=kit.plain("2e1c12",.5)
	for s in [-1,1]:kit.box(d,Vector3(s*.49,1.05,.01),Vector3(.08,2.12,.07),trim,.006)
	kit.box(d,Vector3(0,2.12,.01),Vector3(1.06,.09,.07),trim,.006)
	var leaf:Node3D=kit.node(d,Vector3(-.45,0,.012))
	kit.box(leaf,Vector3(.45,1.04,0),Vector3(.90,2.06,.036),kit.mat("veneer","5b3420","371d10",{"still":true,"dirt":.5,"rough":.34}),.004)
	for y in [.55,1.45]:kit.box(leaf,Vector3(.45,y,.016),Vector3(.62,.70 if y<1. else .82,.014),kit.mat("veneer","6c4128","432414",{"still":true,"dirt":.5,"rough":.34}),.006)
	var brass:Material=kit.plain("b5965a",.3,.9)
	kit.box(leaf,Vector3(.82,1.02,.022),Vector3(.045,.17,.010),brass,.004)
	kit.rod(leaf,[Vector3(.82,1.04,.02),Vector3(.82,1.04,.060),Vector3(.71,1.04,.064)],.009,brass)
	kit.turned(leaf,[Vector2(0,.008),Vector2(.008,.008),Vector2(.010,0)],brass,Vector3(.45,1.50,.024),Vector3(PI*.5,0,0),12)
	var l:=Label3D.new()
	l.text=no
	l.font_size=64
	l.outline_size=0
	l.pixel_size=.0011
	l.modulate=Color("d8b878")
	l.shaded=true
	l.position=Vector3(.45,1.66,.027)
	leaf.add_child(l)
	leaf.rotation.y=open_
	return leaf

func _hot():
	hot=_room_door(HOT,PI*.5,"314")
	hot.set_meta("moves",true)
	# what one sees of the room: nothing, and then only fire
	var black:Material=kit.plain("120c08",1.)
	kit.box(n,HOT+Vector3(-1.6,1.2,0),Vector3(.1,2.6,3.),black)
	for s in [-1,1]:kit.box(n,HOT+Vector3(-.85,1.2,s*1.3),Vector3(1.5,2.6,.1),black)
	kit.box(n,HOT+Vector3(-.85,-.05,0),Vector3(1.5,.1,2.6),black)
	kit.box(n,HOT+Vector3(-.85,H,0),Vector3(1.5,.1,2.6),black)
	hot_light=OmniLight3D.new()
	hot_light.position=HOT+Vector3(.10,.03,0)
	hot_light.light_color=Color("ff7a24")
	hot_light.omni_range=1.3
	hot_light.light_energy=0.
	n.add_child(hot_light)

## The machine for ice, in a corner without a door.
func _alcove():
	var tile:Material=kit.mat("tiles","b9b6a8","5e5a4e",{"dirt":.7,"rough":.22})
	kit.box(n,Vector3(2.75,H*.5,-21.),Vector3(.1,H,2.1),tile)
	for z in [-19.95,-22.05]:
		kit.box(n,Vector3(1.95,H*.5,z),Vector3(1.6,H,.1),tile)
		kit.solid(n,Vector3(1.95,0,z),Vector3(1.6,1,.1))
	kit.box(n,Vector3(1.95,-.05,-21.),Vector3(1.7,.1,2.1),kit.mat("lino","a9a493"))
	kit.box(n,Vector3(1.95,H+.05,-21.),Vector3(1.7,.1,2.1),tile)
	var m:Node3D=kit.node(n,ICE,-PI*.5)
	var steel:Material=kit.mat("brushed","9da2a5","808080",{"still":true,"rough":.36})
	var dark:Material=kit.plain("14161a",.6)
	kit.box(m,Vector3(0,.42,0),Vector3(.76,.84,.70),steel,.012)
	kit.box(m,Vector3(0,1.48,0),Vector3(.76,.76,.70),steel,.012)
	kit.box(m,Vector3(0,.97,-.12),Vector3(.76,.28,.46),dark)
	for s in [-1,1]:kit.box(m,Vector3(s*.35,.97,.10),Vector3(.06,.28,.50),steel)
	kit.box(m,Vector3(0,.835,.181),Vector3(.60,.02,.32),kit.plain("3c4044",.4,.7))
	kit.box(m,Vector3(0,1.06,.12),Vector3(.14,.10,.14),kit.plain("2a2d31",.4),.01)
	kit.box(m,Vector3(.24,1.30,.353),Vector3(.09,.07,.012),kit.plain("a82a1c",.35),.004)
	var lit:=StandardMaterial3D.new()
	lit.albedo_color=Color("bfe0ee")
	lit.emission_enabled=true
	lit.emission=Color("bfe4ff")
	lit.emission_energy_multiplier=1.5
	kit.box(m,Vector3(0,1.62,.352),Vector3(.62,.30,.01),lit)
	var l:=Label3D.new()
	l.text="ICE"
	l.font_size=120
	l.pixel_size=.0018
	l.outline_size=0
	l.modulate=Color("1c4a78")
	l.position=Vector3(0,1.62,.360)
	m.add_child(l)
	kit.solid(n,ICE,Vector3(.72,1,.80))
	var o:=OmniLight3D.new()
	o.position=Vector3(1.75,1.75,-21.)
	o.light_color=Color("cfe6ff")
	o.light_energy=.75
	o.omni_range=2.6
	n.add_child(o)

func _lamps():
	var brass:Material=kit.plain("a88a52",.35,.85)
	var places:=[]
	for z in [-1.9,-7.5,-13.6,-19.2,-24.6]:places.append([Vector3(-W+.09,1.78,z),PI*.5])
	for x in [4.8,10.,15.2,20.6]:places.append([Vector3(x,1.78,Z1+.09),0.])
	for q in places:
		var h:Node3D=kit.node(n,q[0],q[1])
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color("e8cfa0")
		m.emission_enabled=true
		m.emission=Color("ffbe74")
		m.emission_energy_multiplier=1.3
		kit.turned(h,[Vector2(.050,-.07),Vector2(.085,.08)],m,Vector3(0,.04,.03),Vector3.ZERO,18)
		kit.rod(h,[Vector3(0,-.06,-.08),Vector3(0,-.06,.03),Vector3(0,0,.03)],.010,brass)
		var l:=OmniLight3D.new()
		l.position=Vector3(0,.12,.22)
		l.light_color=Color("ffc383")
		l.light_energy=.62
		l.omni_range=4.6
		l.light_specular=.2
		h.add_child(l)
		lamps.append([l,m,s_of(q[0]*Vector3(1,1,1))])
	# green signs: over the corner, over the doors, over the way out
	for q in [[Vector3(.75,2.22,Z1+.05),0.],[Vector3(FIRE_DOOR-.12,2.30,Z1+W),-PI*.5],[Vector3(X1-.06,2.30,Z1+W),-PI*.5]]:
		var s:Node3D=kit.node(n,q[0],q[1])
		var g:=StandardMaterial3D.new()
		g.albedo_color=Color("0b5a34")
		g.emission_enabled=true
		g.emission=Color("12c46a")
		g.emission_energy_multiplier=.8
		kit.box(s,Vector3.ZERO,Vector3(.46,.17,.05),g,.004)
		var l:=Label3D.new()
		l.text="EXIT  >" if q[1]==0. else "EXIT"
		l.font_size=80
		l.outline_size=0
		l.pixel_size=.0013
		l.position=Vector3(0,0,.028)
		s.add_child(l)

func _lift():
	var steel:Material=kit.plain("9a9da0",.30,.85)
	var inside:Material=kit.mat("paint","b59a72","808080",{"dirt":.1})
	var c:=LIFT+Vector3(0,0,-.85)
	kit.box(n,c+Vector3(0,1.1,-.80),Vector3(1.5,2.3,.06),inside)
	for s in [-1,1]:kit.box(n,c+Vector3(s*.75,1.1,0),Vector3(.06,2.3,1.6),inside)
	kit.box(n,c+Vector3(0,-.03,0),Vector3(1.5,.06,1.7),kit.mat("lino","6a6258"))
	kit.box(n,c+Vector3(0,2.2,0),Vector3(1.5,.06,1.7),inside)
	for s in [-1,1]:
		var d:MeshInstance3D=kit.box(n,LIFT+Vector3(s*.92,1.06,-.10),Vector3(.62,2.12,.04),steel,.003)
		d.set_meta("moves",true)
		lift.append(d)
	kit.box(n,LIFT+Vector3(.86,1.1,.012),Vector3(.09,.20,.02),steel,.004)
	lift_light=OmniLight3D.new()
	lift_light.position=c+Vector3(0,1.95,0)
	lift_light.light_color=Color("fff0d8")
	lift_light.light_energy=1.0
	lift_light.omni_range=2.6
	n.add_child(lift_light)
	kit.solid(n,LIFT+Vector3(0,0,-.10),Vector3(1.6,1,.2))

## k 0 open, 1 shut.
func lift_shuts(k:float):
	for i in 2:lift[i].position.x=(-1. if i==0 else 1.)*lerpf(.92,.312,k)
	lift_light.light_energy=1.-.98*smoothstep(.75,1.,k)

## The fire doors stand open, one against each wall.
func _middle():
	var frame_:Material=kit.plain("5d2320",.45)
	for s in [-1,1]:kit.box(n,Vector3(FIRE_DOOR,1.12,Z1+W+s*1.03),Vector3(.12,2.24,.14),frame_)
	kit.box(n,Vector3(FIRE_DOOR,2.36,Z1+W),Vector3(.12,.28,2.2),frame_)
	wired=StandardMaterial3D.new()
	wired.albedo_color=Color(.30,.32,.30,.35)
	wired.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	wired.roughness=.25
	wired.emission_enabled=true
	wired.emission=Color("ff7a20")
	wired.emission_energy_multiplier=0.
	for s in [-1,1]:
		var h:Node3D=kit.node(n,Vector3(FIRE_DOOR+.04,0,Z1+W+s*.96))
		h.set_meta("moves",true)
		var red:Material=kit.mat("paint","7c2f28","808080",{"still":true,"dirt":.1})
		for q in [[Vector3(0,.55,-s*.475),Vector3(.045,1.08,.945)],[Vector3(0,2.02,-s*.475),Vector3(.045,.42,.945)],[Vector3(0,1.45,-s*.16),Vector3(.045,.74,.31)],[Vector3(0,1.45,-s*.79),Vector3(.045,.74,.31)]]:kit.box(h,q[0],q[1],red,.003)
		kit.box(h,Vector3(0,1.45,-s*.475),Vector3(.010,.72,.32),wired)
		for side in [-1,1]:kit.box(h,Vector3(side*.040,1.05,-s*.84),Vector3(.030,.26,.030),kit.plain("9a9da0",.3,.85),.006)
		pair.append([h,s])
	doors_shut(0.)

## k 0: open. 1: shut, across the corridor.
func doors_shut(k:float):
	for q in pair:q[0].rotation.y=q[1]*lerpf(-PI*.5+.06,0.,k)*-1.

func _way_out():
	var grey:Material=kit.mat("paint","6b7270","808080",{"dirt":.35})
	way_out=kit.node(n,Vector3(X1+.05,0,Z1+W-.49))
	way_out.set_meta("moves",true)
	kit.box(way_out,Vector3(0,1.05,.49),Vector3(.05,2.08,.97),kit.mat("paint","8a8f8c","808080",{"still":true,"dirt":.3}),.004)
	kit.box(way_out,Vector3(-.055,1.02,.49),Vector3(.035,.07,.78),kit.plain("b1b5b7",.3,.85),.01)
	for z in [.14,.84]:kit.box(way_out,Vector3(-.035,1.02,z),Vector3(.05,.10,.05),kit.plain("3a3d40",.5),.006)
	# outside: iron, snow on it, and the dark
	var iron:Material=kit.plain("2a2d30",.6,.5)
	var white:Material=kit.plain("dfe6ee",.85)
	var c:=Vector3(X1+1.75,0,Z1+W)
	kit.box(n,c+Vector3(0,-.06,0),Vector3(3.3,.06,2.6),iron)
	kit.box(n,c+Vector3(.1,-.022,0),Vector3(3.1,.03,2.5),white,.012)
	for z in [-1.25,1.25]:
		for y in [.55,1.05]:kit.rod(n,[c+Vector3(-1.6,y,z),c+Vector3(1.6,y,z)],.018,iron)
		for x in [-1.6,-.8,0.,.8,1.6]:kit.rod(n,[c+Vector3(x,-.05,z),c+Vector3(x,1.05,z)],.014,iron)
		kit.box(n,c+Vector3(0,1.076,z),Vector3(3.1,.022,.045),white,.008)
	kit.rod(n,[c+Vector3(1.6,1.05,-1.25),c+Vector3(1.6,1.05,.2)],.018,iron)
	kit.box(n,Vector3(X1+.17,1.6,Z1+W-3.6),Vector3(.1,9.,5.),kit.mat("brick","6a3b30","4a2a22"))
	kit.box(n,Vector3(X1+.17,1.6,Z1+W+3.6),Vector3(.1,9.,5.),kit.mat("brick","6a3b30","4a2a22"))
	kit.box(n,Vector3(X1+.17,4.4,Z1+W),Vector3(.1,3.7,2.3),kit.mat("brick","6a3b30","4a2a22"))
	var brick:Material=kit.mat("brick","6a3b30","4a2a22")
	for s in [-1,1]:kit.box(n,Vector3(X1+.17,1.,Z1+W+s*.85),Vector3(.1,3.2,.62),brick)
	# other houses, a street a long way down, and it snows
	var house:Material=kit.plain("0b0e16",1.)
	var lit:=StandardMaterial3D.new()
	lit.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	lit.albedo_color=Color("d9a45a")
	for i in 7:
		var at:=Vector3(X1+26.+9.*(i%3),-9.,Z1-22.+8.5*i)
		var tall:=rng.randf_range(13.,24.)
		kit.box(n,at+Vector3(0,tall*.5,0),Vector3(6.,tall,7.6),house)
		for y in int(tall/2.6)-1:
			for z in 4:
				if rng.randf()>.16:continue
				kit.box(n,at+Vector3(-3.02,1.9+2.6*y,-2.7+1.8*z),Vector3(.04,1.15,.85),lit)
	snow_=GPUParticles3D.new()
	snow_.amount=260
	snow_.lifetime=6.
	snow_.preprocess=6.
	var pm:=ParticleProcessMaterial.new()
	pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents=Vector3(5.,.2,6.)
	pm.gravity=Vector3.ZERO
	pm.direction=Vector3(.15,-1,.1)
	pm.spread=9.
	pm.initial_velocity_min=.9
	pm.initial_velocity_max=1.4
	snow_.process_material=pm
	var flake:=QuadMesh.new()
	flake.size=Vector2(.018,.018)
	var fm:=StandardMaterial3D.new()
	fm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	fm.albedo_color=Color(.62,.70,.86)
	flake.material=fm
	snow_.draw_pass_1=flake
	snow_.position=Vector3(X1+5.6,5.,Z1+W)
	snow_.visibility_aabb=AABB(Vector3(-7,-9,-8),Vector3(14,12,16))
	n.add_child(snow_)
	var moon:=OmniLight3D.new()
	moon.position=c+Vector3(1.8,3.4,1.5)
	moon.light_color=Color("a9c2ff")
	moon.light_energy=1.6
	moon.omni_range=7.5
	n.add_child(moon)
	# the cart of the cleaners stands before it, as it does every night
	cart=kit.node(n,Vector3(X1-1.0,0,Z1+W-.05))
	cart.set_meta("moves",true)
	var blue:Material=kit.plain("38506a",.6)
	var linen:Material=kit.plain("d6d2c6",.95)
	for y in [.22,.60,.98]:kit.box(cart,Vector3(0,y,0),Vector3(.50,.03,1.02),kit.plain("9a9da0",.35,.8),.004)
	for x in [-.23,.23]:for z in [-.49,.49]:
		kit.rod(cart,[Vector3(x,.10,z),Vector3(x,1.06,z)],.012,kit.plain("9a9da0",.35,.8))
		kit.turned(cart,[Vector2(0,-.015),Vector2(.045,-.012),Vector2(.045,.012),Vector2(0,.015)],kit.plain("17181a",.7),Vector3(x,.045,z),Vector3(0,0,PI*.5),14)
	for i in 7:kit.box(cart,Vector3(rng.randf_range(-.02,.02),.27+.045*i,-.22),Vector3(.38,.042,.40),linen,.014,Vector3(0,rng.randf_range(-.06,.06),0))
	for i in 5:kit.box(cart,Vector3(0,.65+.045*i,-.20),Vector3(.36,.042,.44),linen,.014,Vector3(0,rng.randf_range(-.06,.06),0))
	kit.box(cart,Vector3(0,.55,.30),Vector3(.42,.66,.34),blue,.03)
	for i in 4:kit.turned(cart,[Vector2(0,0),Vector2(.032,0),Vector2(.034,.13),Vector2(.014,.17),Vector2(.014,.20),Vector2(0,.20)],kit.plain(["c9b24a","4a8fb0","b9bcc0","a34a4a"][i],.35),Vector3(-.12+.08*i,.995,-.30),Vector3.ZERO,14)

## A bathing cap of the hotel, over the thing that should smell the smoke.
func _cap():
	var at:=Vector3(0,H,-9.2)
	kit.turned(n,[Vector2(0,-.034),Vector2(.045,-.034),Vector2(.058,-.018),Vector2(.060,0.)],kit.plain("e6e4da",.5),at)
	var film:=StandardMaterial3D.new()
	film.albedo_color=Color(.86,.93,.98,.42)
	film.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	film.roughness=.08
	film.cull_mode=BaseMaterial3D.CULL_DISABLED
	kit.turned(n,[Vector2(0,-.082),Vector2(.05,-.078),Vector2(.092,-.052),Vector2(.088,-.020),Vector2(.066,-.008)],film,at,Vector3(.10,0,.06),13)
	kit.turned(n,[Vector2(.066,-.012),Vector2(.072,-.007),Vector2(.066,-.002)],kit.plain("f2f5f8",.7),at,Vector3.ZERO,22)

## Its handle is its origin: it hangs from his hand.
func _bucket():
	bucket=Node3D.new()
	r.view.add_child(bucket)
	bucket.set_meta("moves",true)
	var steel:Material=kit.plain("b4b8bb",.24,.9)
	kit.turned(bucket,[Vector2(0,-.300),Vector2(.072,-.300),Vector2(.078,-.292),Vector2(.095,-.130),Vector2(.100,-.126),Vector2(.096,-.122),Vector2(.090,-.130),Vector2(.072,-.288),Vector2(0,-.288)],steel,Vector3.ZERO,Vector3.ZERO,30)
	var arc:=[]
	for i in 13:
		var a:=PI*i/12.
		arc.append(Vector3(-cos(a)*.098,-.130+sin(a)*.128,0))
	kit.rod(bucket,arc,.0045,steel,8)
	kit.rod(bucket,[Vector3(-.040,0,0),Vector3(.040,0,0)],.0085,kit.plain("2a2018",.6),10)
	ice_bits=Node3D.new()
	bucket.add_child(ice_bits)
	var ice:=StandardMaterial3D.new()
	ice.albedo_color=Color(.86,.94,1.,.62)
	ice.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ice.roughness=.06
	for i in 26:
		var a:=rng.randf()*TAU
		var d:=sqrt(rng.randf())*.066
		kit.box(ice_bits,Vector3(cos(a)*d,-.165+rng.randf_range(-.012,.022),sin(a)*d),Vector3.ONE*.026,ice,.004,Vector3(rng.randf(),rng.randf(),rng.randf())*3.)
	ice_bits.scale=Vector3.ONE*.001

func _cloud(m:ShaderMaterial,places:Array,custom:Array)->MultiMeshInstance3D:
	var q:=QuadMesh.new()
	q.size=Vector2.ONE
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=q
	mm.instance_count=places.size()
	for i in places.size():
		mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,places[i]))
		mm.set_instance_custom_data(i,custom[i])
	var h:=MultiMeshInstance3D.new()
	h.multimesh=mm
	h.material_override=m
	h.custom_aabb=AABB(Vector3(-40,-3,-40),Vector3(90,12,60))
	h.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h.set_meta("no_touch",true)
	n.add_child(h)
	return h

func _fire():
	flame_mat=ShaderMaterial.new()
	flame_mat.shader=FLAME
	flame_mat.set_shader_parameter("flame",load("res://assets/fire/flame.png"))
	flame_mat.set_shader_parameter("ball",load("res://assets/fire/ball.png"))
	ball_mat=flame_mat.duplicate()
	var at:=[]
	var how:=[]
	# in the room itself
	for i in 14:
		at.append(HOT+Vector3(rng.randf_range(-1.35,-.35),0,rng.randf_range(-.9,.9)))
		how.append(Color(-1.5,rng.randf(),rng.randf_range(1.2,2.3),0.))
	var s:=-4.
	while s<35.5:
		for k in 5:
			var side:=rng.randf_range(-1.,1.)
			side=signf(side)*pow(absf(side),.45)*.98
			var s_:=s+rng.randf()*.6
			var p:=at_s(s_)
			p+=Vector3(side,0,0) if s_<14. else Vector3(0,0,side)
			at.append(p)
			how.append(Color(absf(s_) if s_<0. else s_,rng.randf(),rng.randf_range(.8,1.9)*(1. if absf(side)>.6 else .7),0.))
		s+=.6
	licks=_cloud(flame_mat,at,how)
	await r.breathe()
	at=[]
	how=[]
	for i in 7:
		at.append(Vector3.ZERO)
		how.append(Color(0,rng.randf(),rng.randf_range(1.5,2.3),1.))
	balls=_cloud(ball_mat,at,how)
	balls.hide()
	for i in 3:
		var m:=ShaderMaterial.new()
		m.shader=ROLL
		m.set_shader_parameter("deep",float(i))
		rolls.append(m)
		_sheets(m,H-.30+.10*i)
	for i in 6:
		var m:=ShaderMaterial.new()
		m.shader=SMOKE
		m.render_priority=1
		m.set_shader_parameter("layer",i/5.)
		smokes.append([m,_sheets(m,H)])
	for i in 3:
		var l:=OmniLight3D.new()
		l.light_color=Color("ff8a34")
		l.omni_range=7.5
		l.omni_attenuation=1.2
		l.light_energy=0.
		l.light_specular=.3
		n.add_child(l)
		fire_lights.append(l)
	await r.breathe()
	embers=GPUParticles3D.new()
	embers.amount=90
	embers.lifetime=2.2
	embers.local_coords=false
	embers.emitting=false
	var pm:=ParticleProcessMaterial.new()
	pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents=Vector3(.9,.9,.9)
	pm.gravity=Vector3(0,.35,0)
	pm.initial_velocity_min=.2
	pm.initial_velocity_max=.9
	pm.spread=180.
	pm.turbulence_enabled=true
	pm.turbulence_noise_strength=1.6
	embers.process_material=pm
	var dot:=QuadMesh.new()
	dot.size=Vector2(.007,.007)
	var glow:=StandardMaterial3D.new()
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	glow.albedo_color=Color(2.6,.9,.2)
	glow.distance_fade_mode=BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	glow.distance_fade_min_distance=.35
	glow.distance_fade_max_distance=1.1
	dot.material=glow
	embers.draw_pass_1=dot
	embers.visibility_aabb=AABB(Vector3(-6,-3,-6),Vector3(12,8,12))
	n.add_child(embers)
	# what comes out under 314
	var soot:Texture2D=load("res://assets/fire/smoke.png")
	for i in 12:
		var m:=StandardMaterial3D.new()
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale=true
		m.albedo_texture=soot
		m.uv1_scale=Vector3(.125,.125,1.)
		m.proximity_fade_enabled=true
		m.proximity_fade_distance=.12
		var p:=MeshInstance3D.new()
		p.mesh=QuadMesh.new()
		p.material_override=m
		p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.set_meta("no_touch",true)
		p.hide()
		n.add_child(p)
		puffs.append([p,m,rng.randf(),rng.randf_range(-.42,.42)])
	frame(0.,0.)

## k: how much of it, b: 0 it has drawn it in, 1 it has let it out.
func puff(t:float,k:float,b:float):
	for i in puffs.size():
		var q:Array=puffs[i]
		var u:=(i+1.)/puffs.size()
		q[0].visible=k*b>.02
		q[0].position=HOT+Vector3(.02+.62*u*b,.05+.10*u*b+.05*sin(t*.9+i),q[3]*(1.+.3*b))
		q[0].scale=Vector3.ONE*(.22+.80*u*b)
		var c:=int(q[2]*64.+t*7.)%64
		q[1].uv1_offset=Vector3((c%8)*.125,(c/8)*.125,0)
		q[1].albedo_color=Color(.80,.74,.70,k*(.45+.5*b)*(1.-.40*u))

func _sheets(m:Material,y:float)->Array:
	var out:=[]
	for q in [[Vector3(0,y,(Z0+Z1)*.5),Vector2(2.*W,Z0-Z1)],[Vector3((W+X1)*.5,y,Z1+W),Vector2(X1-W,2.*W)]]:
		var p:=MeshInstance3D.new()
		var plane:=PlaneMesh.new()
		plane.size=q[1]
		p.mesh=plane
		p.material_override=m
		p.position=q[0]
		p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.set_meta("no_touch",true)
		n.add_child(p)
		out.append(p)
	return out

## Every frame.
func frame(t:float,dt:float):
	gone+=flow*dt
	for m in [flame_mat,ball_mat]+rolls:
		m.set_shader_parameter("front",front)
		m.set_shader_parameter("heat",heat)
	for i in smokes.size():
		var m:ShaderMaterial=smokes[i][0]
		m.set_shader_parameter("much",much)
		m.set_shader_parameter("front",front)
		m.set_shader_parameter("heat",heat if front>-50. else 0.)
		m.set_shader_parameter("gone",gone)
		for p in smokes[i][1]:
			p.position.y=lerpf(low,H-.02,pow(i/5.,1.3))
			p.visible=much>.01
	for m in rolls:pass
	var on:=front>-50.
	licks.visible=on and heat>.02
	for i in fire_lights.size():
		var l:OmniLight3D=fire_lights[i]
		var p:=at_s(maxf(-3.,front-.4-2.6*i))
		l.position=p+Vector3(0,1.35+.12*sin(t*9.+i*2.),0)
		l.light_energy=(2.4+.5*sin(t*13.+i*4.)+.4*sin(t*23.+i))*heat*(1. if on else 0.)*(1.-.22*i)
	if on:
		var mm:=balls.multimesh
		for i in mm.instance_count:
			var u:=fmod(t*(.7+.13*i)+i*.37,1.)
			var p:=at_s(maxf(-1.,front-1.2+1.5*u))
			var side:=lerpf(.75,.42,packed)*sin(i*2.4+floorf(t*(.7+.13*i)+i*.37)*1.7)
			p+=(Vector3(side,0,0) if front-1.2+1.5*u<14. else Vector3(0,0,side))+Vector3(0,.5+1.4*u,0)
			if swallows!=null and i<5:p=p.lerp(swallows+Vector3(-1.15+.2*i,.45*sin(i*2.1),.55*cos(i*2.1)),packed)
			mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
	embers.position=at_s(clampf(front+1.2,-3.,35.))+Vector3(0,1.2,0)
	# A lamp in the smoke is only a stain. When the fire is there it bursts.
	for q in lamps:
		var k:=1.-smoothstep(-1.,.6,front-q[2]) if on else 1.
		k*=lerpf(1.,.30,smoothstep(.3,1.,much))
		q[0].light_energy=.62*k
		q[1].emission_energy_multiplier=1.3*k
