extends "res://scripts/rooms/worker.gd"
## F094, Before the Bell. A theatre after hours, and a card that says something will jump out at the bell.
## Nothing does. Not the first time, not in the trunk, not behind the curtain, and not at the end. Every time nothing happens, a few more
## seats have been folded down. An empty seat in here folds itself up. docs/core/Claude-false-security.md
## Until the light goes. When it is back every seat but his has somebody in it, and they are all looking at him (f094_house.gd).
## The only thing that can go wrong is he himself: whoever flinches has a louder heart and more of them watching. Nothing is done twice. See _nerves().
const FOLDED:=-1.20                            # an empty seat stands up against its back, not in it
const Shock:=preload("res://scripts/rooms/shock.gd")
const Lunge:=preload("res://scripts/rooms/lunge.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const ROWS:=10                              # 25 December: a real house, 150 seats instead of 54 (the user: larger)
const ACROSS:=15
const HALL:=6.6                             # half as wide as the house. The stage keeps its size, and there is an arch between them
const ARCH:=-2.72
const HIGH:=7.7
const PITCH:=.58                            # from seat to seat
const FRONT:=-3.55                          # the first row
const BACK:=.98                             # from row to row
const RISE:=.26
const GHOST:=Vector3(.35,0,.15)             # the light they leave on
const CARD:=Vector3(.35,1.19,.24)
const TRUNK:=Vector3(-2.55,.0,.75)
const TURN:=1.0
const ROPE:=Vector3(2.72,1.35,1.42)
const CURTAIN:=1.72
const BOX:=Vector3(.42,5.15,0)               # behind that glass
const MINE:=Vector2i(7,0)                   # the seat that is left: across, row
const CROSS:=Vector3(-.55,0,-.55)           # two strips of tape: stand here
const BAG:=Vector3(-.98,0,-1.72)            # an arm's length and a half before the cross
var shock
var phase:="enter"
var since:=0.
var done_:={}
var seats:={}                               # Vector2i -> {pan, down, to, v, at, node}
var cues:=[]                                # the three lamps beside the stage
var ghost:OmniLight3D
var bulb:StandardMaterial3D
var bulb_k:=1.
var bulb_to:=1.
var house:SpotLight3D
var trunk_lid:Node3D
var halves:=[]                              # the curtain
var parted:=0.
var card:Label3D
var card_node:Node3D
var rope:Node3D
var loops:={}
var people:=0.
var sitting:=0.
var ended:=false
var log_lines:=[]
var folk                                    # f094_house.gd: whoever was sitting there all the time
var mark:Node3D
var from_:=[]
var narrow:=0.
var spot:SpotLight3D                         # the lamp in the box at the back. Somebody is working it
var lens_:StandardMaterial3D
var spot_k:=0.
var spot_soft:=1.
var spot_to:=0.
var spot_at:=Vector3(0,1.6,-7.6)
var spot_v:=Vector3.ZERO
var spot_goal:=Vector3(0,1.6,-7.6)

func _way_in()->String:return "seats"

func _title()->Array:return ["Phobophobia","Fear of being afraid"]

func _build():
	setup("6a6f86",.010)
	eye=1.62
	speed=1.35
	ground="wood"
	own_body=true
	own_shadow=false                         # nobody is ever seen in here, not even him
	torch.light_energy=0.
	shade.light_energy=0.
	var env:=cam.environment
	env.ambient_light_energy=.34
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=2.4
	env.ssao_enabled=true
	env.ssao_radius=.45
	env.ssao_intensity=2.
	cam.near=.03
	lens.material.set_shader_parameter("clean",1.4)
	bounds=Rect2(-3.3,FRONT+.62,6.6,1.42-FRONT-.62)
	await breathe()
	_shell()
	await breathe()
	_seats()
	await breathe()
	_curtain()
	await breathe()
	_props()
	await breathe()
	preload("res://scripts/rooms/on_the_walls.gd").theatre(self)
	await breathe()
	make_arms()
	await breathe()
	shock=Shock.new(self)
	if not soft:folk=preload("res://scripts/rooms/f094_house.gd").new(self)
	cam.position=Vector3(-.9,eye,1.05)
	yaw=.10
	pitch=-.10
	controls_at=1.
	title_out=4.2

# ---------------------------------------------------------------- the place

func _cloth(tone:String,size:=3.)->StandardMaterial3D:
	var m:=Forms.stuff(tone,.96)
	const V:="res://assets/ph/velour_velvet/velour_velvet_"
	m.albedo_texture=load(V+"diff_2k.jpg")
	m.normal_enabled=true
	m.normal_texture=load(V+"nor_gl_2k.jpg")
	m.roughness_texture=load(V+"rough_2k.jpg")
	m.uv1_triplanar=true
	m.uv1_scale=Vector3.ONE*size
	m.rim_enabled=true                      # the pile catches light along its edges
	m.rim=.32
	m.rim_tint=.8
	return m

func _shell():
	var boards:=Forms.stuff("5b4c40",.62,0.,"planks",.55)
	var black:=Forms.stuff("35333a",.93,0.,"brick",.45,1.3)
	var step_:=Forms.stuff("3d3530",.8,0.,"planks",.6)
	block(Vector3(0,-.1,-.6),Vector3(HALL*2.,.2,6.2),"5b4c40").material_override=boards
	for r in ROWS:
		var top:=RISE*r
		block(Vector3(0,top-.4+.0,FRONT-BACK*r-.12),Vector3(HALL*2.,.8,BACK),"3d3530").material_override=step_
		block(Vector3(0,top-.012,FRONT-BACK*r+BACK*.5-.13),Vector3(HALL*2.,.026,.03),"8a7a5a").material_override=Forms.stuff("8a7a5a",.45,.6)
	var far:=FRONT-BACK*ROWS-.35
	var deep_:=ARCH-far
	var paint:=Forms.stuff("6d3a33",.86,0.,"concrete",.33,.8)
	var paint_low:=Forms.stuff("3b2320",.70,0.,"concrete",.33,.6)
	# the stage: brick, as it was
	for w in [[Vector3(-4.35,2.4,(ARCH+2.4)*.5),Vector3(.3,4.9,2.7-ARCH)],[Vector3(4.35,2.4,(ARCH+2.4)*.5),Vector3(.3,4.9,2.7-ARCH)],[Vector3(0,2.4,2.55),Vector3(9.,4.9,.3)]]:
		block(w[0],w[1],"35333a").material_override=black
	block(Vector3(0,4.75,(ARCH+2.4)*.5),Vector3(9.,.2,2.7-ARCH),"17161a").material_override=Forms.stuff("17161a",1.)
	# the house: plaster, and a dark dado as high as a shoulder that climbs with the rows
	for s_ in [-1.,1.]:
		block(Vector3(s_*(HALL+.15),HIGH*.5,(ARCH+far)*.5),Vector3(.3,HIGH+.6,deep_+.3),"6d3a33").material_override=paint
		block(Vector3(s_*(4.2+HALL)*.5,HIGH*.5,ARCH-.10),Vector3(HALL-4.2,HIGH,.24),"6d3a33").material_override=paint
	block(Vector3(0,HIGH*.5,far),Vector3(HALL*2.,HIGH+.6,.3),"6d3a33").material_override=paint
	block(Vector3(0,(4.42+HIGH)*.5,ARCH-.10),Vector3(8.5,HIGH-4.42,.24),"6d3a33").material_override=paint
	block(Vector3(0,HIGH+.1,(ARCH+far)*.5),Vector3(HALL*2.+.4,.2,deep_+.4),"2c2222").material_override=Forms.stuff("3a2b2a",1.,0.,"concrete",.33,.5)
	var gilt:=Forms.stuff("8d7038",.46,.55,"painted",1.1,.5)
	for r in ROWS:
		for s_ in [-1.,1.]:
			block(Vector3(s_*(HALL-.02),RISE*r+.55,FRONT-BACK*r-.12),Vector3(.05,1.1,BACK),"3b2320").material_override=paint_low
			Forms.put(view,Forms.block(Vector3(.09,.05,BACK),.012),gilt,Vector3(s_*(HALL-.035),RISE*r+1.12,FRONT-BACK*r-.12))
	_arch(gilt,paint)
	for s_ in [-1.,1.]:
		for z in [-5.6,-8.6]:_loge(s_,z,gilt,paint)
	# The window of the lighting box, up at the back. Nobody has worked in there tonight.
	var trim:=Forms.stuff("241f1f",.6)
	Forms.put(view,Forms.block(Vector3(1.7,.80,.10),.012),trim,Vector3(0,BOX.y,far+.17))
	var glass:=Forms.stuff("06080b",.08,.3)
	Forms.put(view,Forms.block(Vector3(1.54,.64,.02),.004,1),glass,Vector3(0,BOX.y,far+.225))
	lens_=Forms.stuff("0c0e12",.2)
	lens_.emission_enabled=true
	lens_.emission=Color("ffe9c4")
	lens_.emission_energy_multiplier=0.
	Forms.put(view,Forms.pipe([Vector3(BOX.x,BOX.y,far+.23),Vector3(BOX.x,BOX.y,far+.25)],.085,22),lens_)
	spot=SpotLight3D.new()
	view.add_child(spot)
	spot.position=Vector3(BOX.x,BOX.y,far+.34)
	spot.light_color=Color("ffe6bd")
	spot.spot_range=26.
	spot.spot_angle=3.9
	spot.spot_angle_attenuation=.22
	spot.spot_attenuation=.35
	spot.light_energy=0.
	spot.shadow_enabled=true
	spot.shadow_bias=.04
	spot.light_cull_mask=0xFFFFF&~8          # the audience only when it is meant for them (RING)
	# Bars with lamps on them, all of them cold.
	var iron:=Forms.stuff("202225",.45,.6)
	for z in [-1.6,-6.2]:
		Forms.put(view,Forms.pipe([Vector3(-4.2 if z>-2. else -HALL,(4.02 if z>-2. else 6.42),z),Vector3(4.2 if z>-2. else HALL,(4.02 if z>-2. else 6.42),z)],.024),iron)
		for k in 5:
			var x:=-3.+k*1.5+.2*sin(k*3.+z)
			# clamped to the bar, a fork down from the clamp, and the lamp tips between its two bolts
			var fork:=Node3D.new()
			view.add_child(fork)
			fork.position=Vector3(x*(1. if z>-2. else 1.5),3.80 if z>-2. else 6.20,z)
			fork.rotation.y=.3*sin(k*2.)
			Forms.put(fork,Forms.block(Vector3(.058,.082,.070),.010),iron,Vector3(0,.218,0))
			Forms.put(fork,Forms.pipe([Vector3(0,.19,0),Vector3(0,.148,0)],.010,8),iron)
			Forms.put(fork,Forms.pipe([Vector3(-.112,0,0),Vector3(-.112,.15,0),Vector3(.112,.15,0),Vector3(.112,0,0)],.008,6),iron)
			Forms.put(fork,Forms.pipe([Vector3(-.124,0,0),Vector3(.124,0,0)],.013,8),iron)
			var can:=Node3D.new()
			fork.add_child(can)
			can.rotation.x=-.75 if z>-2. else .75
			Forms.put(can,Forms.pipe([Vector3(0,0,.16),Vector3(0,0,-.17)],.085,18),iron)
			Forms.put(can,Forms.pipe([Vector3(0,0,-.155),Vector3(0,0,-.20)],.098,18),iron)
	# Three cue lamps in a box on the wall. They count down.
	Forms.put(view,Forms.block(Vector3(.09,.62,.20),.014),iron,Vector3(-4.16,1.95,-1.9))
	for i in 3:
		var m:=Forms.stuff("2a0806",.25)
		m.emission_enabled=true
		m.emission=Color("ff2a14")
		m.emission_energy_multiplier=0.
		Forms.put(view,Forms.pipe([Vector3(-4.12,2.13-.18*i,-1.9),Vector3(-4.085,2.13-.18*i,-1.9)],.055,18),iron)
		Forms.put(view,Forms.block(Vector3(.05,.085,.085),.040,5),m,Vector3(-4.085,2.13-.18*i,-1.9))
		var l:=_lamp(Vector3(-3.9,2.13-.18*i,-1.9),"ff3a20",4.,0.)
		cues.append({"m":m,"l":l,"to":0.,"k":0.})
	# and the bell over them, a thing for a school or a fire
	Forms.put(view,Forms.block(Vector3(.10,.24,.24),.045,5),Forms.stuff("5d1c16",.4,.4,"painted",1.2,.4),Vector3(-4.14,2.56,-1.9))
	Forms.put(view,Forms.block(Vector3(.05,.05,.05),.024,4),iron,Vector3(-4.07,2.56,-1.9))
	house=SpotLight3D.new()
	view.add_child(house)
	house.position=Vector3(.6,4.4,1.1)
	house.look_at_from_position(house.position,Vector3(0,.9,-7.4))
	house.light_color=Color("8f9dc8")
	house.spot_range=26.
	house.spot_angle=52.
	house.light_energy=5.2
	house.shadow_enabled=true
	house.shadow_bias=.05

## The arch between the stage and the house: three steps of gilded plaster, a shield in the middle, and two heavy side cloths.
func _arch(gilt:Material,paint:Material):
	for q in [[4.22,4.40,.085,-.24],[4.42,4.60,.050,-.25],[4.58,4.76,.030,-.24]]:
		var way:=[Vector3(-q[0],0,ARCH+q[3])]
		for i in 9:way.append(Vector3(-q[0]+.34*(1.-cos(i/8.*PI*.5)),q[1]-.34+.34*sin(i/8.*PI*.5),ARCH+q[3]))
		for i in 9:way.append(Vector3(q[0]-.34*(1.-sin(i/8.*PI*.5)),q[1]-.34+.34*cos(i/8.*PI*.5),ARCH+q[3]))
		way.append(Vector3(q[0],0,ARCH+q[3]))
		Forms.put(view,Forms.pipe(way,q[2],12),gilt)
	Forms.put(view,Forms.block(Vector3(.95,.72,.16),.075,5),paint,Vector3(0,4.72,ARCH-.28))
	Forms.put(view,Forms.block(Vector3(.70,.50,.20),.09,5),gilt,Vector3(0,4.72,ARCH-.29))
	for k in 5:
		for s_ in [-1.,1.]:Forms.put(view,Forms.pipe([Vector3(s_*(.40+.10*k),4.70,ARCH-.27),Vector3(s_*(.62+.18*k),4.86-.05*k,ARCH-.30),Vector3(s_*(.80+.27*k),4.70-.02*k,ARCH-.27)],.022,8),gilt)
	for s_ in [-1.,1.]:_drape(Vector3(s_*3.98,0,ARCH+.22),.62,4.55,0.,6.)

## A cloth that hangs and is never moved.
func _drape(foot:Vector3,wide:float,high:float,turn:float,folds:float,tie:=0.):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx:=int(folds*12.)
	var ny:=18
	for j in ny+1:
		var v:=j/float(ny)
		for i in nx+1:
			var u:=i/float(nx)
			var a:=u*TAU*folds
			# tied back at two thirds of the way down: it runs together there
			var held:=tie*exp(-pow((v-.62)/.20,2.))
			var x:=(u-.5)*wide
			x=lerpf(x,signf(tie+.001)*-wide*.40+x*.16,held)
			st.add_vertex(Vector3(x,high*(1.-v)+.015*sin(a*.5)*v,(.062+.03*v)*sin(a+.6*sin(a*.37))*(.75+.25*sin(u*7.+foot.z))))
	for j in ny:
		for i in nx:
			var q:=j*(nx+1)+i
			for e in [q,q+1,q+nx+1,q+1,q+nx+2,q+nx+1]:st.add_index(e)
	st.generate_normals()
	var m:=_cloth("b8504e",1.9)
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	var n:=Forms.put(view,st.commit(),m,foot)
	n.rotation.y=turn

## A box in the side wall: nobody ever sat in those tonight either.
func _loge(s_:float,z:float,gilt:Material,paint:Material):
	var y:=2.75
	var x:=s_*HALL
	Forms.put(view,Forms.block(Vector3(.90,.16,2.1),.04),paint,Vector3(x-s_*.42,y-.08,z))
	Forms.put(view,Forms.block(Vector3(.12,.84,2.1),.05,4),paint,Vector3(x-s_*.83,y+.42,z))
	for e in [-1.,1.]:Forms.put(view,Forms.block(Vector3(.84,.84,.12),.05,4),paint,Vector3(x-s_*.42,y+.42,z+e*1.0))
	for h in [[.86,.050],[.70,.018],[.06,.032]]:
		Forms.put(view,Forms.pipe([Vector3(x,y+h[0],z-1.04),Vector3(x-s_*.80,y+h[0],z-1.04),Vector3(x-s_*.90,y+h[0],z-.94),Vector3(x-s_*.90,y+h[0],z+.94),Vector3(x-s_*.80,y+h[0],z+1.04),Vector3(x,y+h[0],z+1.04)],h[1],10),gilt)
	for k in 5:Forms.put(view,Forms.block(Vector3(.05,.34,.24),.022,4),gilt,Vector3(x-s_*.895,y+.40,z-.78+.39*k))
	# it is dark in there
	Forms.put(view,Forms.block(Vector3(.03,2.0,1.9),.004,1),Forms.stuff("050405",1.),Vector3(x-s_*.004,y+1.0,z))
	for e in [-1.,1.]:_drape(Vector3(x-s_*.12,y,z+e*.74),.62,2.15,PI*.5*-s_,5.,e*s_*.9)
	Forms.put(view,Forms.block(Vector3(.26,.24,2.2),.06,4),_cloth("b8504e",1.9),Vector3(x-s_*.11,y+2.16,z))

func _seats():
	var wood:=Forms.stuff("4a2f22",.42,0.,"planks",1.5,.3)
	var iron:=Forms.stuff("1f2022",.42,.65,"painted",1.4,.4)
	var red:=_cloth("cf6a5c",2.4)
	var back_pad:=Forms.block(Vector3(.47,.56,.085),.040,5)
	var back_shell:=Forms.block(Vector3(.50,.60,.022),.010,3)
	var pan_pad:=Forms.block(Vector3(.455,.095,.43),.044,5)
	var pan_shell:=Forms.block(Vector3(.47,.018,.44),.008,2)
	var post:=Forms.block(Vector3(.034,.62,.30),.012,2)
	var rest:=Forms.block(Vector3(.052,.030,.36),.014,3)
	var foot:=Forms.block(Vector3(.06,.02,.36),.006,1)
	var hinge:=Forms.pipe([Vector3(-.262,0,0),Vector3(.262,0,0)],.014,10)
	var pads:=[]
	var shells:=[]
	var posts:=[]
	var rests:=[]
	var feet:=[]
	for r in ROWS:
		for i in ACROSS:
			var at:=_seat_at(Vector2i(i,r))
			var lean_:=Basis(Vector3.RIGHT,-.20)               # they look toward the stage, which is +z
			pads.append(Transform3D(lean_,at+Vector3(0,.735,-.20)))
			shells.append(Transform3D(lean_,at+Vector3(0,.735,-.253)))
			for s in ([-1,1] if i==0 else [1]):
				posts.append(Transform3D(Basis(),at+Vector3(s*PITCH*.5,.31,-.02)))
				rests.append(Transform3D(Basis(),at+Vector3(s*PITCH*.5,.635,.01)))
				feet.append(Transform3D(Basis(),at+Vector3(s*PITCH*.5,.01,-.01)))
			seats[Vector2i(i,r)]={"n":seats.size(),"at_":at+Vector3(0,.42,-.16),"down":0.,"to":0.,"v":0.,"at":0.,"loud":true}
	for q in [[pan_pad,red,Vector3(0,.030,.225)],[pan_shell,wood,Vector3(0,-.022,.225)],[hinge,iron,Vector3.ZERO]]:
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=q[0]
		mm.instance_count=seats.size()
		var mi:=MultiMeshInstance3D.new()
		mi.multimesh=mm
		mi.material_override=q[1]
		mi.set_meta("moves",true)
		view.add_child(mi)
		pans.append([mm,q[2]])
	for s in seats:_tips(seats[s],FOLDED)
	for q in [[back_pad,red,pads],[back_shell,wood,shells],[post,iron,posts],[rest,wood,rests],[foot,iron,feet]]:
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=q[0]
		mm.instance_count=q[2].size()
		for i in q[2].size():mm.set_instance_transform(i,q[2][i])
		var mi:=MultiMeshInstance3D.new()
		mi.multimesh=mm
		mi.material_override=q[1]
		view.add_child(mi)

var pans:=[]
func _tips(q:Dictionary,a:float):
	var b:=Basis(Vector3.RIGHT,a)
	for p in pans:p[0].set_instance_transform(q.n,Transform3D(b,q.at_+b*p[1]))

func _seat_at(s:Vector2i)->Vector3:return Vector3((s.x-(ACROSS-1)*.5)*PITCH,RISE*s.y,FRONT-BACK*s.y)

## Somebody sits down, or gets up. wait: in how many seconds.
func seat(s:Vector2i,down:bool,wait:=0.,loud:=true):
	_later(wait,func():
		var q:Dictionary=seats[s]
		if q.to==float(down):return
		q.to=float(down)
		q.at=t
		if loud:_at(load("res://audio/theatre/%s%d.wav"%["down" if down else "up",ear.randi_range(0,2)]),_seat_at(s)+Vector3(0,.5,0),-9. if s.y<2 else -4.,ear.randf_range(.92,1.06)))

## A whole row at once, against the wood behind it. WHAM.
func slam(row:int,down:bool,but:=[]):
	for i in ACROSS:
		var s:=Vector2i(i,row)
		if s in but:continue
		var q:Dictionary=seats[s]
		q.to=float(down)
		q.at=t
		q.hard=true
		q.v=(1. if down else -1.)*ear.randf_range(15.,22.)
	var p:=_seat_at(Vector2i(4,row))+Vector3(0,.6,0)
	_at(load("res://audio/theatre/slam%d.wav"%(row%3)),p,4.-row*.45,lerpf(1.06,.90,row/float(ROWS-1)))
	if shock.calm():return
	bearing.startle(lerpf(.55,.16,row/float(ROWS-1)))
	shock.kick=maxf(shock.kick,lerpf(.42,.10,row/float(ROWS-1)))
	shock.age=0.
	if shock.fov==0.:shock.fov=cam.fov-tempo.wide

func taken()->int:
	var n:=0
	for s in seats:n+=int(seats[s].to>.5)
	return n

func _springs(dt:float):
	for s in seats:
		var q:Dictionary=seats[s]
		if q.down==q.to and absf(q.v)<.001:
			# whoever it is breathes. You would have to look for a long time.
			if q.to>.5 and s!=MINE:_tips(q,.045+.0022*sin(t*1.5+s.x*2.1+s.y))
			continue
		var stiff:=34. if q.to>.5 else 62.
		if q.get("hard",false):
			# Nothing slows it but the back of the seat.
			q.down+=q.v*dt
			if q.down>1. or q.down<0.:
				q.down=clampf(q.down,0.,1.)
				q.v*=-.22
				if absf(q.v)<2.:
					q.hard=false
					q.v=0.
			_tips(q,lerpf(FOLDED,.045,q.down))
			continue
		q.v+=((q.to-q.down)*stiff-q.v*(8.5 if q.to>.5 else 9.5))*dt
		q.down+=q.v*dt
		if q.down>1.03 or q.down<0.:
			q.down=clampf(q.down,0.,1.03)
			q.v*=-.18
		if absf(q.down-q.to)<.004 and absf(q.v)<.02:
			q.down=q.to
			q.v=0.
		_tips(q,lerpf(FOLDED,.045,q.down))

func _curtain():
	var red:=_cloth("c25a56",1.9)
	red.cull_mode=BaseMaterial3D.CULL_DISABLED
	for side in [-1,1]:
		var n:=MeshInstance3D.new()
		n.material_override=red
		view.add_child(n)
		halves.append({"node":n,"side":side,"drawn":-1.})
	Forms.put(view,Forms.pipe([Vector3(-3.4,3.42,CURTAIN),Vector3(3.4,3.42,CURTAIN)],.022),Forms.stuff("202225",.45,.6))
	_hang()

## The cloth, gathered to `parted`. Heavy folds that get deeper as it is pushed together.
func _hang():
	for h in halves:
		if absf(h.drawn-parted)<.004:continue
		h.drawn=parted
		var wide:=lerpf(3.25,.85,parted)
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var nx:=150
		var ny:=14
		var deep:=lerpf(.075,.16,parted)
		for j in ny+1:
			var v:=j/float(ny)
			for i in nx+1:
				var u:=i/float(nx)
				var a:=u*TAU*13.
				var fold:=sin(a+.5*sin(a*.31+h.side))*(.72+.28*sin(u*9.+h.side*2.))
				var x:float=h.side*(3.3-wide*(1.-u))
				var z:=CURTAIN+deep*fold*(.55+.45*v)+.03*sin(u*7.+v*3.)*v
				# the edge he pulls trails behind the rail
				x+=h.side*-.10*parted*(1.-parted)*4.*v*(1.-u)
				st.set_uv(Vector2(u*3.,v*3.))
				st.add_vertex(Vector3(x,3.40-3.385*v+.012*sin(a*.5)*v,z))
		for j in ny:
			for i in nx:
				var q:=j*(nx+1)+i
				for e in [q,q+1,q+nx+1,q+1,q+nx+2,q+nx+1]:st.add_index(e)
		st.generate_normals()
		h.node.mesh=st.commit()

func _props():
	var iron:=Forms.stuff("26282b",.42,.6,"painted",1.4,.4)
	# The ghost light: a stand, a cage, and a bulb that is never switched off.
	var g:=Node3D.new()
	view.add_child(g)
	g.position=GHOST
	Forms.put(g,Forms.pipe([Vector3(0,.02,0),Vector3(0,1.46,0)],.013),iron)
	for k in 3:
		var a:=TAU*k/3.+.4
		Forms.put(g,Forms.pipe([Vector3(0,.16,0),Vector3(cos(a)*.24,.018,sin(a)*.24)],.010),iron)
	Forms.put(g,Forms.pipe([Vector3(0,1.45,0),Vector3(0,1.548,0)],.022,14),Forms.stuff("a58a4c",.35,.8))
	bulb=Forms.stuff("ffe9b8",.2)
	bulb.emission_enabled=true
	bulb.emission=Color("ffc878")
	Forms.put(g,Forms.block(Vector3(.062,.092,.062),.030,6),bulb,Vector3(0,1.585,0))
	for k in 6:
		var a:=TAU*k/6.
		var wire:=[]
		for i in 9:
			var v:=i/8.
			wire.append(Vector3(cos(a)*.062*sin(PI*(.12+.88*v)),1.52+.155*v,sin(a)*.062*sin(PI*(.12+.88*v))))
		Forms.put(g,Forms.pipe(wire,.0018,5),iron)
	ghost=_lamp(GHOST+Vector3(0,1.585,0),"ffbf78",10.5,3.6)
	ghost.shadow_enabled=true
	ghost.shadow_bias=.03
	ghost.shadow_normal_bias=.6
	ghost.omni_attenuation=1.2
	ghost.light_size=.03
	# its lead, running off to wherever it goes
	var lead:=[]
	for i in 28:lead.append(GHOST+Vector3(.05+i*.135,.008,.05+.16*sin(i*.55)+.02*i))
	Forms.put(view,Forms.pipe(lead,.006,6),Forms.stuff("151515",.8))
	card_node=Node3D.new()
	view.add_child(card_node)
	card_node.position=CARD
	card_node.rotation=Vector3(-.62,.0,.02)
	Forms.put(card_node,Forms.block(Vector3(.23,.15,.003),.001,1),Forms.stuff("d9cfb2",.92))
	Forms.put(card_node,Forms.pipe([Vector3(-.09,.07,-.004),Vector3(0,.12,-.035),Vector3(.09,.07,-.004)],.0012,5),Forms.stuff("6b5a3f",.9))
	card=sign_at(Vector3.ZERO,"",.00046)
	card.reparent(card_node,false)
	card.position=Vector3(0,0,.0028)
	card.rotation=Vector3.ZERO
	card.modulate=Color("2b1d1a")
	card.outline_size=0
	card.shaded=false
	_write("SOMETHING WILL\nJUMP OUT AT YOU\nAT THE BELL" if soft else "SOMETHING WILL\nJUMP OUT AT YOU.\nDON'T FLINCH.")
	if not soft:_sandbag()
	# The trunk.
	var hide:=Forms.stuff("463327",.7,0.,"planks",1.2,.35)
	var brass:=Forms.stuff("8d7440",.38,.8)
	var tr:=Node3D.new()
	view.add_child(tr)
	tr.position=TRUNK
	tr.rotation.y=TURN
	var inside:=Forms.stuff("0b0908",1.)
	for w in [[Vector3(.92,.44,.025),Vector3(0,.23,.27)],[Vector3(.92,.44,.025),Vector3(0,.23,-.27)],[Vector3(.025,.44,.54),Vector3(.448,.23,0)],[Vector3(.025,.44,.54),Vector3(-.448,.23,0)],[Vector3(.92,.02,.54),Vector3(0,.03,0)]]:
		Forms.put(tr,Forms.block(w[0],.006,1),hide,w[1])
	Forms.put(tr,Forms.block(Vector3(.87,.004,.50),.001,1),inside,Vector3(0,.045,0))
	for x in [-.44,.44]:
		for z in [-.265,.265]:Forms.put(tr,Forms.block(Vector3(.06,.44,.05),.010,2),brass,Vector3(x,.23,z))
	trunk_lid=Node3D.new()
	tr.add_child(trunk_lid)
	trunk_lid.position=Vector3(0,.455,-.27)
	Forms.put(trunk_lid,Forms.block(Vector3(.95,.10,.57),.022,3),hide,Vector3(0,.05,.27))
	for x in [-.30,.30]:Forms.put(trunk_lid,Forms.block(Vector3(.05,.106,.58),.012,2),brass,Vector3(x,.05,.27))
	Forms.put(trunk_lid,Forms.block(Vector3(.10,.10,.02),.006,2),brass,Vector3(0,-.01,.56))
	var note:=Node3D.new()
	tr.add_child(note)
	note.position=Vector3(.03,.17,-.17)
	note.rotation=Vector3(-.62,.10,.05)
	var paper:=Forms.stuff("d9cfb2",.92)
	paper.emission_enabled=true
	paper.emission=Color("d9b98a")
	paper.emission_energy_multiplier=.10
	Forms.put(note,Forms.block(Vector3(.23,.15,.003),.001,1),paper)
	var l:=sign_at(Vector3.ZERO,"NOT YET",.0008)
	l.reparent(note,false)
	note.scale=Vector3.ONE*1.45
	l.position=Vector3(0,0,.0028)
	l.rotation=Vector3.ZERO
	l.modulate=Color("2b1d1a")
	l.outline_size=0
	l.shaded=false
	# The rope that draws the curtain, on its pulley.
	rope=Node3D.new()
	view.add_child(rope)
	rope.position=Vector3(ROPE.x,0,ROPE.z)
	var hemp:=Forms.stuff("8f7a55",.95)
	for x in [-.035,.15]:Forms.put(rope,Forms.pipe([Vector3(x,3.4,0),Vector3(x,.35,0)],.011,8),hemp)
	Forms.put(rope,Forms.pipe([Vector3(-.035,.35,0),Vector3(.01,.27,0),Vector3(.058,.245,0),Vector3(.105,.27,0),Vector3(.15,.35,0)],.011,8),hemp)
	Forms.put(rope,Forms.pipe([Vector3(-.035,1.32,0),Vector3(-.035,1.40,0)],.017,10),Forms.stuff("6e1c22",.9))
	# A strip of tape on the boards: stand here.
	mark=Node3D.new()
	view.add_child(mark)
	mark.position=Vector3(-.55,.003,-.55)
	for a in [.75,-.75]:Forms.put(mark,Forms.block(Vector3(.30,.002,.045),.0008,1),Forms.stuff("c9c2a8",.9),Vector3.ZERO,Vector3(0,a,0))
	# Behind the curtain: a wall. A broom.
	Forms.put(view,Forms.pipe([Vector3(-.5,.1,2.28),Vector3(-.42,1.4,2.36)],.013),hemp)
	Forms.put(view,Forms.block(Vector3(.34,.12,.07),.02,3),Forms.stuff("7d6540",1.),Vector3(-.5,.06,2.27))

func _write(words:String):card.text=words

# ---------------------------------------------------------------- sound

func _begin():
	if folk:folk.root.hide()                  # until now they were there to be made ready
	for q in [["people","theatre/people",-13.],["room","archive/tubes",-46.]]:
		var p:=AudioStreamPlayer.new()
		p.stream=load("res://audio/%s.wav"%q[1])
		p.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		p.stream.loop_end=int(p.stream.get_length()*p.stream.mix_rate)
		p.bus=sound_bus
		p.volume_db=-80.
		add_child(p)
		p.play()
		loops[q[0]]={"p":p,"db":q[2],"k":0.}

func _silence():
	for n in loops:loops[n].p.stop()

func level(n:String,k:float,dt:float,quick:=1.5):
	var l:Dictionary=loops[n]
	l.k=lerpf(l.k,k,1.-exp(-dt*quick))
	l.p.volume_db=l.db+linear_to_db(maxf(l.k*game.sfx.sfx_vol,.0001))

func _acoustics(bus:int):
	var r:=AudioEffectReverb.new()
	r.room_size=.66
	r.damping=.62
	r.wet=.24
	r.dry=.9
	AudioServer.add_bus_effect(bus,r)

func near_sound(file:String,db:float,speed:=1.):
	if game.sfx.sfx_vol<=0.:return
	var p:=AudioStreamPlayer.new()
	add_child(p)
	p.bus=sound_bus
	p.stream=load("res://audio/%s.wav"%file)
	p.volume_db=db+linear_to_db(game.sfx.sfx_vol)
	p.pitch_scale=speed
	p.finished.connect(p.queue_free)
	p.play()

# ---------------------------------------------------------------- what happens

func to(what:String):
	phase=what
	since=t
	log_lines.append([snappedf(t,.1),what,taken()])

func once(id:String,at_:float)->bool:
	if done_.has(id) or t-since<at_:return false
	done_[id]=true
	return true

func _sees(p:Vector3,wide:=.72)->bool:return (p-cam.position).normalized().dot(-cam.global_basis.z)>wide
func _near(p:Vector3,far:=1.,wide:=.6)->bool:return Vector2(p.x-cam.position.x,p.z-cam.position.z).length()<far and _sees(p,wide)

func cue(n:int,on:bool):
	cues[n].to=float(on)
	_at(load("res://audio/theatre/cue.wav"),Vector3(-4.1,2.,-1.9),-9.,1. if on else .86)

func bell():_at(load("res://audio/theatre/bell.wav"),Vector3(-4.1,2.5,-1.9),-9. if not soft else -17.)

## Where whoever is up there points it. They look for him, and they are always a little late.
func light(on:bool,at_:=Vector3.INF):
	if soft and not on and spot_to==0.:return
	if on!=(spot_to>0.):_at(load("res://audio/theatre/cue.wav"),spot.position,-3. if not soft else -10.,.62 if on else .52)
	spot_to=1. if on else 0.
	if at_!=Vector3.INF:
		spot_goal=at_
		if spot_k<.02:spot_at=at_

func _follow(dt:float):
	var u:=t-since
	match phase:
		"creak":
			# along the last row, to the seats that went down
			if u>1.6:light(true,_seat_at(Vector2i(9,9))+Vector3(0,.5,0))
			if u>3.:light(true,_seat_at(Vector2i(5,9))+Vector3(0,.5,0))
		"trunk":light(true,TRUNK+Vector3(0,.35,0))
		"notice":
			if u>.3:light(true,[_seat_at(Vector2i(11,8)),_seat_at(Vector2i(8,8)),_seat_at(Vector2i(6,8)),_seat_at(Vector2i(7,7))][int(u/1.15)%4]+Vector3(0,.5,0))
		"rope":light(true,ROPE+Vector3(-.3,.1,.2))
		"dim":
			if u>2.6:light(true,cam.position-Vector3(0,.45,0))
			if u>4.4:light(false)
		"one":
			if u>.9:light(true,_seat_at(MINE)+Vector3(0,.55,0))
		"show":
			if u<15.:light(true,Vector3(sin(u*.5)*.5,1.5,CURTAIN))
			elif u<27.:light(true,Vector3(.6*sin(u*.45),.05,1.0) if u<21. else (mark.global_position if mark else Vector3(0,0,.6)))
		"leave_":
			# There is nothing on the stage. So it comes to look at him.
			if u>9.6:light(true,Vector3(lerpf(0.,_seat_at(MINE).x,smoothstep(9.6,12.,u)),lerpf(.05,.75,smoothstep(9.6,12.,u)),lerpf(.8,_seat_at(MINE).z+.35,smoothstep(9.6,12.,u))))
			if u>15.6 and u<RING:light(false)
	# A heavy thing on a pivot, and a hand on it.
	spot_v+=((spot_goal-spot_at)*16.-spot_v*6.2)*dt
	spot_at+=spot_v*dt
	spot_k=lerpf(spot_k,spot_to,1.-exp(-dt*(11. if spot_to>spot_k else 6.)))
	var shake:=Vector3(sin(t*1.9)+.5*sin(t*4.3),sin(t*1.5+1.),0)*.022
	spot.look_at(spot_at+shake,Vector3.UP)
	spot.light_energy=24.*spot_k*(.55 if soft else 1.)*spot_soft
	spot.visible=spot_k>.01
	lens_.emission_energy_multiplier=5.*spot_k

func _frame(dt:float):
	if exiting>=0:return
	shock.before()
	_moves()
	_springs(dt)
	if folk:folk.step(dt)
	_follow(dt)
	_hang()
	for q in cues:
		q.k=lerpf(q.k,q.to,1.-exp(-dt*(16. if q.to>q.k else 7.)))
		q.m.emission_energy_multiplier=3.*q.k
		q.l.light_energy=.55*q.k
		q.l.visible=q.k>.01
	bulb_k=lerpf(bulb_k,bulb_to,1.-exp(-dt*(9. if bulb_to>bulb_k else 4.)))
	var wavers:=1. if soft else 1.-.05*absf(sin(t*2.7)*sin(t*7.9))
	ghost.light_energy=3.6*bulb_k*wavers
	bulb.emission_energy_multiplier=5.*bulb_k
	level("room",.6+.4*bulb_k,dt)
	level("people",people,dt,1.2)
	_expose(1.10,dt)
	if phase in ["sit","show","leave_"]:_seated(dt)
	elif fainted>=0.:_faint(dt)
	elif not job.is_empty():work(dt)
	elif t>=controls_at:walk(dt)
	else:cam.rotation=Vector3(pitch,yaw,0)
	if closed:return
	_heart(dt)
	if job.is_empty() and fainted<0.:call("_"+phase,t-since,dt)
	hand(dt)
	if figure_below:figure_below.visible=not phase in ["sit","show","leave_"]
	shock.frame(dt)

func _collide(_prev:Vector3,to_:Vector2)->Vector2:
	for q in [[Vector2(GHOST.x,GHOST.z),.30],[Vector2(TRUNK.x,TRUNK.z),.62],[Vector2(BAG.x,BAG.z),.34 if bag_y<1. else 0.]]:
		var d:Vector2=to_-q[0]
		if d.length()<q[1]:to_=q[0]+d.normalized()*q[1]
	if parted<.9:to_.y=minf(to_.y,CURTAIN-.42)
	return to_

func _enter(u:float,_dt:float):
	if once("one",1.):say("They always leave one light on.",3.)
	if u>2.6:to("card")

func _card(_u:float,_dt:float):
	if _near(CARD,1.15,.80):offer("Read the card")

func _read():
	to("wait")
	reach_for(1,CARD+Vector3(.101,-.043,.031),Vector3(CARD.x+.02,1.50,CARD.z+.52),{"hold":2.6,"look":CARD,"rise":-.05,"face":.0,"shape":{"pinch":Vector3(.88,-.42,.12),"wrist":Vector3(.25,-.30,.90)},"on":func():
		say("\"Something will jump out at you at the bell.\"" if soft else "\"Something will jump out at you. Don't flinch.\"",4.),
		"off":func():
			to("count")
			_later(.6,say.bind("Funny.",1.6))})

func _wait(_u:float,_dt:float):pass

## Three lamps, one after the other. A bell. And then he waits for it, and so do you.
func _countdown(u:float,first:float,each:float,name_:String)->bool:
	for i in 3:
		if once("%s_on"%name_,first-1.2):
			for k in 3:cue(k,true)
			shock.build(first+each*3.)
		if once("%s_%d"%[name_,i],first+each*(i+1)):cue(i,false)
	if once(name_+"_bell",first+each*3.+.5):
		shock.hush()
		_later(.12,func():
			shock.release()
			bell())
	return u>first+each*3.+.5+4.6

func _count(u:float,_dt:float):
	if not soft and not done_.has("a_bell"):
		if u>1.2 and on_cross() and once("eyes_up",0.) and (cos(yaw)<.9 or pitch<-.3):shock.look(Vector3(-.4,1.5,-6.),1.1)
		if u>1.2 and _nerves(["rows","steps","bag"]):
			done_.a_bell=true
			since=t
			shock.hush()
			_later(.5,func():
				shock.release()
				bell())
		return
	if (_countdown(u,2.4,2.5,"a") if soft else u>5.0):
		if once("nothing",0.):
			say("...Nothing.",2.4)
			# At the back, where it's dark.
			seat(Vector2i(9,9),true,1.9)
			seat(Vector2i(5,9),true,3.1)
			_later(3.6,func():
				_write("NOT THAT BELL")
				to("creak"))

# ---------------------------------------------------------------- his nerve

## Three red lamps, and for each of them something that frightens him and does nothing. A lamp goes out when he has stood it.
## Looking about is allowed, slowly. Whipping round is not, and neither is stepping off the cross.
const LASTS:={"rows":2.6,"steps":7.4,"bag":2.8,"spot":2.6,"gasp":3.0,"breath":3.4,"kick":2.4}
const AGAIN:=["spot","gasp","rows","steps"]
var nerve:={}
var flinched:=0
var dread:=0.                               # how loud his heart is. At 1 his knees go
var beat_at:=0.
var beat_u:=9.
var fainted:=-1.
var faint_from:=[]
var eyes_was:=Vector2.ZERO
var eyes_v:=0.
var shoved:=0.
var shoved_v:=0.
var bag:Node3D
var bag_y:=7.2
var bag_v:=-1.

func on_cross(far:=.62)->bool:return Vector2(cam.position.x-CROSS.x,cam.position.z-CROSS.z).length()<far

func _nerves(list:Array)->bool:
	var seated:=phase=="show"
	if nerve.is_empty():nerve={"list":list.duplicate(),"n":0,"at":INF,"kind":"","wait":0.,"ev":-1.,"start":t,"lit":false}
	if nerve.at==INF:
		if not seated and not (on_cross() and cos(yaw)>.72):return false
		_next_one(.9)
	if not nerve.lit and t>nerve.at-.4:
		nerve.lit=true
		for k in 3:
			if k>=nerve.n:cue(k,true)
		if not seated:people=.25
		shock.build(16.)
	var u:float=t-nerve.at
	# Until something happens it waits for him: nobody flinches at nothing.
	if nerve.ev<0. and u>nerve.wait-.7 and not seated and not (on_cross() and cos(yaw)>.6):
		nerve.at+=u-(nerve.wait-.7)
		u=t-nerve.at
	if nerve.ev<0. and u>nerve.wait:
		nerve.ev=t
		nerve.calm=eyes_v
		call("_do_"+nerve.kind)
	if nerve.ev>0. and nerve.lit:
		var what:=_gives_way(seated)
		if what!="":
			_flinch(what)
			return false
	if nerve.ev>0. and t-nerve.ev>LASTS[nerve.kind] or nerve.get("late",false):
		if not nerve.get("late",false):
			cue(nerve.n,false)
			nerve.n+=1
		else:
			nerve.late=false
			if nerve.n<3:return false
		if nerve.n>=3:
			nerve={}
			people=0.
			return true
		_next_one(.2)
	return false

func _next_one(wait_:float):
	nerve.kind=nerve.list.pop_front() if not nerve.list.is_empty() else (["breath","kick","gasp"] if phase=="show" else AGAIN)[flinched%(3 if phase=="show" else 4)]
	nerve.at=t+wait_
	nerve.wait=ear.randf_range(1.3,3.4)
	nerve.ev=-1.

## "" as long as he keeps still.
func _gives_way(seated:bool)->String:
	# Whoever can't do it isn't kept here for ever.
	if flinched>=4 or t-float(nerve.start)>60.:return ""
	var brave:=1.+.35*flinched
	if absf(angle_difference(PI if seated else 0.,yaw))>minf(1.15*brave,2.4):return "turned"
	if not seated and not on_cross(minf(.8*brave,1.4)):return "left"
	# To look about is no flinch. To whip round when it comes is.
	if nerve.ev>0. and t-nerve.ev>.10 and eyes_v>maxf(5.,2.2*float(nerve.get("calm",0.)))*brave:return "jumped"
	return ""

func _flinch(what:String):
	flinched+=1
	log_lines.append([snappedf(t,.1),"flinch",what,nerve.kind])
	dread=minf(1.,dread+.37)
	near_sound("theatre/gasp",-7.,ear.randf_range(.94,1.04))
	people=.9
	_later(2.6,func():people=.25)
	_write("YOU FLINCHED")
	shock.hush()
	_later(.6,shock.release)
	# They like it. A few more of them come to see.
	var n:=0
	for r in [9,8,7]:
		for i in [5,9,7,2,12]:
			var s:=Vector2i(i,r)
			if n<4 and seats[s].to<.5:
				seat(s,true,.7+n*.33,true)
				n+=1
	# He had it, all the same. The next one.
	cue(nerve.n,false)
	nerve.n+=1
	nerve.ev=-1.
	nerve.late=true
	_next_one(2.6)
	if dread>=1.:
		fainted=0.
		faint_from=[cam.position,yaw,pitch]
	elif flinched==1:_later(1.1,say.bind("It's nothing. It's nothing.",2.4))
	elif flinched==2:_later(1.1,say.bind("Stop it.",1.8))

## His heart. It is all of it his own doing.
func _heart(dt:float):
	var now_:=Vector2(yaw,pitch)
	# Where the room itself turns his eyes (shock.look), that is not him flinching.
	if shock.eyes_for>0.:eyes_was=now_
	eyes_v=lerpf(eyes_v,Vector2(angle_difference(eyes_was.x,yaw),pitch-eyes_was.y).length()/maxf(dt,.001),1.-exp(-dt*30.))
	eyes_was=now_
	shoved_v+=(-shoved*150.-shoved_v*15.)*dt
	shoved+=shoved_v*dt
	if bag!=null and bag_v>=0.:
		bag_v+=9.8*dt
		bag_y=maxf(0.,bag_y-bag_v*dt)
		if bag_y<=0.:
			bag_v=-1.
			_lands()
	if bag!=null:
		bag.position=BAG+Vector3(0,bag_y,0)
		bag.visible=bag_y<7.
	if soft:return
	dread=maxf(0.,dread-dt*.010)
	var loud:=maxf(dread,.32 if not nerve.is_empty() and nerve.lit else 0.)
	beat_u+=dt
	if loud>.12 and t>beat_at and scare<0.:
		beat_at=t+lerpf(1.02,.46,loud)
		beat_u=0.
		near_sound("theatre/heart",lerpf(-22.,-4.,loud),lerpf(.94,1.10,loud))
	if loud>.12 and phase!="show":cam.fov=lerpf(cam.fov,63.-7.*dread,.03)
	if dread>.2:cam.fov-=.55*dread*exp(-beat_u*9.)

func _faint(dt:float):
	fainted+=dt
	var k:=smoothstep(.15,1.35,fainted)
	k=k*k
	cam.position=faint_from[0]+Vector3(.22*k,(.40-eye)*k if phase!="show" else -.25*k,.16*k)
	cam.rotation=Vector3(faint_from[2]-.35*sin(PI*k)*.6,faint_from[1]+.25*k,.95*k)
	last_view=Vector2(pitch,yaw)
	veil.modulate.a=smoothstep(1.05,1.6,fainted)
	if once("down%d"%flinched,0.) or not done_.has("falls%d"%flinched):
		done_["falls%d"%flinched]=true
		_later(1.22,func():
			_at(load("res://audio/night/thud2.wav"),cam.position-Vector3(0,.3,0),-2.,.8)
			people=0.)
	if fainted>4.6:
		fainted=-1.
		dread=.40
		veil.modulate.a=0.
		cam.position=Vector3(CROSS.x,eye,CROSS.z) if phase!="show" else faint_from[0]
		yaw=0. if phase!="show" else PI
		pitch=0.
		eyes_v=0.
		eyes_was=Vector2(yaw,pitch)
		_write("AGAIN")
		if not nerve.is_empty():nerve.at=t+2.4
		_later(.8,say.bind("...How long was I down there?",2.8))

func _do_rows():
	slam(5,true)
	_later(.85,slam.bind(5,false))

## Somebody comes across the stage behind him, and stops where one feels it.
func _do_steps():
	for i in 5:_later(.05+.92*i,func():_at(steps.pick("res://audio/boots/wood"),Vector3(cam.position.x+.35,.05,lerpf(1.35,cam.position.z+.55,i/4.)),-9.+i*1.2,.86))
	_later(5.0,func():_at(load("res://audio/theatre/exhale.wav"),cam.position+Vector3(.18,-.02,.34),-3.,1.05))

func _do_bag():
	_at(load("res://audio/foley/rope_creak6.wav"),BAG+Vector3(0,5.,0),2.,1.2)
	bag_y=7.
	bag_v=0.
	shock.hush()
	_later(1.7,shock.release)

func _lands():
	_at(load("res://audio/theatre/slam0.wav"),BAG+Vector3(0,.2,0),9.,.62)
	_at(load("res://audio/night/thud3.wav"),BAG+Vector3(0,.2,0),8.,.55)
	if not soft:shock.look(BAG+Vector3(0,.3,0),.8)
	_bag_dust()
	bearing.startle(.4 if soft else 1.)
	shock.kick=maxf(shock.kick,.3 if soft else .95)
	shock.age=0.
	if shock.fov==0.:shock.fov=cam.fov-tempo.wide

## Years of it, out of the sacking and off the boards.
func _bag_dust():
	var c:=CPUParticles3D.new()
	view.add_child(c)
	c.position=BAG+Vector3(0,.05,0)
	c.one_shot=true
	c.explosiveness=.95
	c.amount=110
	c.lifetime=2.6
	c.emission_shape=CPUParticles3D.EMISSION_SHAPE_RING
	c.emission_ring_axis=Vector3.UP
	c.emission_ring_radius=.20
	c.emission_ring_inner_radius=.12
	c.emission_ring_height=.05
	c.direction=Vector3.UP
	c.spread=80.
	c.initial_velocity_min=.4
	c.initial_velocity_max=1.7
	c.damping_min=1.4
	c.damping_max=2.6
	c.gravity=Vector3(0,-.12,0)
	c.scale_amount_min=1.4
	c.scale_amount_max=3.6
	var q:=QuadMesh.new()
	q.size=Vector2(.16,.16)
	var m:=StandardMaterial3D.new()
	m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo=true
	m.albedo_color=Color(.62,.54,.42,.055)
	var g:=GradientTexture2D.new()
	g.fill=GradientTexture2D.FILL_RADIAL
	g.fill_from=Vector2(.5,.5)
	g.fill_to=Vector2(.5,.0)
	g.gradient=Gradient.new()
	g.gradient.offsets=PackedFloat32Array([0.,.35,.7,1.])
	g.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.52),Color(1,1,1,.12),Color(1,1,1,0)])
	m.albedo_texture=g
	q.material=m
	c.mesh=q
	var fade:=Gradient.new()
	fade.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	c.color_ramp=fade
	c.emitting=true
	_later(4.,c.queue_free)

func _do_spot():
	light(true,cam.position)
	_later(1.1,light.bind(false))

func _do_gasp():
	near_sound("theatre/gasp",0.,.92)
	bulb_to=.35
	_later(1.6,func():bulb_to=1.)

func _do_breath():
	_at(load("res://audio/theatre/exhale.wav"),cam.position+Vector3(-.16,.02,-.26),-1.,1.1)

## A knee, in his back. The rows are narrow.
func _do_kick():
	_at(load("res://audio/theatre/down1.wav"),cam.position+Vector3(0,-.5,-.5),2.,.8)
	shoved_v=5.4

func _sandbag():
	bag=Node3D.new()
	view.add_child(bag)
	bag.position=BAG+Vector3(0,bag_y,0)
	var burlap:=Forms.stuff("8d7a58",.96)
	burlap.normal_enabled=true
	burlap.normal_texture=load("res://assets/ph/rough_linen/rough_linen_nor_gl_2k.jpg")
	burlap.normal_scale=1.6
	burlap.uv1_triplanar=true
	burlap.uv1_scale=Vector3.ONE*6.
	var prof:=[[0.,.0],[.115,.004],[.158,.045],[.172,.13],[.160,.24],[.122,.33],[.066,.385],[.034,.405],[.030,.425],[.056,.455],[.040,.470],[0.,.472]]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var na:=28
	for j in prof.size():
		for i in na+1:
			var a:=TAU*(i%na)/na
			# It is full of sand, and has stood on one side for years.
			var w:float=prof[j][0]*(1.+.045*sin(a*3.+j*.7)+.03*sin(a*7.+j))
			st.set_uv(Vector2(float(i)/na,float(j)/prof.size()))
			st.add_vertex(Vector3(cos(a)*w,prof[j][1],sin(a)*w*.93))
	for j in prof.size()-1:
		for i in na:
			var q:=j*(na+1)+i
			for e in [q,q+na+1,q+1,q+1,q+na+1,q+na+2]:st.add_index(e)
	st.generate_normals()
	Forms.put(bag,st.commit(),burlap)
	var hemp:=Forms.stuff("8f7a55",.95)
	Forms.put(bag,Forms.pipe([Vector3(-.034,.413,0),Vector3(0,.413,.034),Vector3(.034,.413,0),Vector3(0,.413,-.034),Vector3(-.034,.413,0)],.007,8),hemp)
	Forms.put(bag,Forms.pipe([Vector3(0,.46,0),Vector3(0,7.4,0)],.009,8),hemp)
	bag.hide()

func _creak(u:float,_dt:float):
	if once("what",.9):say("Hello? We're closed.",2.6)
	if u>4.2:to("trunk")

func _trunk(u:float,_dt:float):
	if once("slam0",.05) and not soft:slam(ROWS-1,true)
	if once("bump",1.4):_at(load("res://audio/table/box_move.wav"),TRUNK+Vector3(0,.3,0),-3.,.62)
	if once("hm",1.6):say("In the trunk, then.",2.4)
	if _near(TRUNK+Vector3(0,.45,0),1.25,.72):offer("Open the trunk")

func _open_trunk():
	to("wait")
	shock.build(5.5)
	var along:=Basis(Vector3.UP,TURN)
	var lip:=TRUNK+along*Vector3(.16,.557,.255)
	var stand_:=TRUNK+along*Vector3(.02,0,.80)
	reach_for(1,lip,Vector3(stand_.x,eye-.34,stand_.z),{"hold":5.4,"with":trunk_lid,"look":lip,"rise":-.1,"shape":{"fingers":.28,"thumb":.8,"spread":.06,"back":.030,"over":.030,"tips":along*Vector3(-.25,-.10,-.95),"top":along*Vector3(.0,.98,-.10)},
		"watch":func(u):return lip.lerp(TRUNK+along*Vector3(.03,.10,.03),smoothstep(1.2,3.,u)),
		"on":func():
			_at(load("res://audio/theatre/trunk.wav"),TRUNK+Vector3(0,.4,0),-7.)
			_move(5.4,func(k):trunk_lid.rotation.x=-_lid_angle(k*5.4))
			_later(2.6,shock.hush)
			_later(3.1,shock.release)
			_later(3.9,say.bind("\"Not yet.\"",2.2))
			# While his back is turned.
			var n:=0
			for s in [Vector2i(2,9),Vector2i(8,8),Vector2i(11,8),Vector2i(6,8),Vector2i(12,9),Vector2i(7,7),Vector2i(3,8)]:
				seat(s,true,1.2+n*.62,n in [2,5])
				n+=1,
		"off":func():
			_at(load("res://audio/table/box_shut.wav"),TRUNK+Vector3(0,.4,0),-3.,.7)
			to("notice")})

func _lid_angle(u:float)->float:
	# Slowly. It sticks halfway, and he looks in under it first.
	return 1.25*(.36*smoothstep(.1,1.5,u)+.64*smoothstep(2.3,3.3,u))*(1.-smoothstep(4.9,5.4,u))

func _notice(u:float,_dt:float):
	if (_sees(Vector3(0,2.2,-11.),.80) or u>9.) and once("saw",0.):
		done_.saw_at=t
		say("Those seats were up.",3.)
	if done_.has("saw_at") and t-float(done_.saw_at)>4.2:to("rope")

func _rope(u:float,_dt:float):
	if once("moves",.5):
		_at(load("res://audio/theatre/curtain.wav"),Vector3(-1.2,1.2,CURTAIN),-13.,1.25)
	if once("behind",1.6):say("There's something behind the curtain.",3.)
	if u>1.6 and _near(ROPE,1.15,.72):offer("Pull the rope")

func _pull():
	to("wait")
	shock.build(6.5)
	# Hand over hand: one pulls down while the other lets go and climbs.
	var dir:=Vector3(.42,0,.62).normalized()
	var right:=dir.cross(Vector3.UP)
	var low:=func(u:float,s:int)->float:return .16-.34*(pow(sin(u*PI/1.4),2.) if s>0 else pow(cos(u*PI/1.4),2.))
	var firm:=func(u:float,s:int)->float:
		var k:=fposmod(u/1.4+(0. if s>0 else .5),1.)
		return smoothstep(-.02,.06,k)*(1.-smoothstep(.46,.54,k)) if u>.05 or s<0 else 1.
	var held:=func(s:int)->Dictionary:return {"fingers":.85,"thumb":.75,"back":.052,"over":.026,"tips":dir*.80-right*.42*s+Vector3(0,.18,0),"top":right*.92*s+dir*.25+Vector3(0,.12,0)}
	reach_for(1,ROPE+Vector3(-.035,.16,0),Vector3(ROPE.x-.36,eye,ROPE.z-.50),{"hold":4.2,"look":ROPE,"rise":-.05,"face":PI+.0,"shape":held.call(1),
		"follow":func(u):return ROPE+Vector3(-.035,low.call(u,1),0),
		"clutch":func(u):return firm.call(u,1),
		"other":func(u):return held.call(-1).merged({"aim":ROPE+Vector3(-.035,low.call(u,-1),0),"grip":firm.call(u,-1)}),
		"watch":func(u):return ROPE.lerp(Vector3(0,1.3,CURTAIN+.3),smoothstep(.5,1.4,u)),
		"on":func():
			_at(load("res://audio/theatre/curtain.wav"),Vector3(0,1.6,CURTAIN),-5.)
			_move(3.9,func(k):parted=.18*smoothstep(0.,.22,k)+.32*smoothstep(.33,.56,k)+.5*smoothstep(.66,1.,k))
			_later(2.8,shock.hush)
			_later(3.6,shock.release)
			_later(4.4,say.bind("A wall. And a broom.",2.6))
			var n:=0
			for r in range(ROWS-1,3,-1):
				for i in ACROSS:
					var s:=Vector2i(i,r)
					if seats[s].to<.5 and (r>6 or (i+r)%2==0):
						seat(s,true,1.5+n*.085,n%7==0)
						n+=1,
		"off":func():to("dim")})

## The light they always leave on.
func _dim(u:float,_dt:float):
	people=.55
	if once("d0",1.6):say("What do you want?",2.4)
	if once("d1",4.4):
		bulb_to=.12 if soft else 0.
		_at(load("res://audio/theatre/cue.wav"),GHOST+Vector3(0,1.5,0),-8.,.7)
		house.light_energy=.9 if soft else .16
		_later(.1,func():people=1.)
		# In the dark, all the rest. Nearer and nearer.
		var n:=0
		if not soft:
			for q in [[6,.7],[5,1.3],[4,1.8],[3,2.3],[2,2.75],[1,3.15],[0,3.5]]:_later(q[1],slam.bind(q[0],true,[MINE]))
		for r in range(6,-1,-1):
			for i in ACROSS:
				var s:=Vector2i(i,r)
				if soft and s!=MINE and seats[s].to<.5:
					seat(s,true,1.0+n*.085,n%4==0)
					n+=1
	if once("d2",8.4):
		people=0.
		shock.build(5.)
	if once("d3",12.):shock.hush()
	if u>13.8:
		shock.release()
		bulb_to=1.
		house.light_energy=4.2
		if folk:
			# He need not look for them.
			folk.fill()
			_later(.10,func():
				shock.strike("seats",-5.)
				shock.look(Vector3(_seat_at(MINE).x*.5,1.15,FRONT-1.1),2.6))
		_write("ONE LEFT")
		_at(load("res://audio/theatre/cue.wav"),GHOST+Vector3(0,1.5,0),-8.)
		to("one")

## Every seat is down but one.
func _one(u:float,_dt:float):
	people=.8 if u>3. else 0.
	if once("o1",1.5):say("There's one left.",2.6)
	if once("o2",9.):say("...It's for me.",2.6)
	if _near(_seat_at(MINE)+Vector3(0,.5,0),1.35,.66):offer("Sit down")

func _sit_down():
	to("sit")
	from_=[cam.position,yaw,pitch]
	seat(MINE,true,.75)
	people=0.
	# They have seen him sit down. Now they look where he looks.
	if folk:_later(2.6,func():folk.heed_to=0.)

## In the front row, between them. He sees what they have been looking at the whole time: a stage with nobody on it.
func _seated(_dt:float):
	var s:=_seat_at(MINE)
	var u:=t-since if phase=="sit" else 9.
	var there:=Vector3(s.x,1.17,s.z-.02)
	var before:=Vector3(s.x,eye,s.z+.62)
	var k:=smoothstep(0.,.9,u)
	var d:=smoothstep(1.,2.,u)
	var p:Vector3=from_[0].lerp(before,k).lerp(there,d)
	p.y+=-.03*sin(PI*smoothstep(1.8,2.3,u))
	cam.position=p+Vector3(0,.0025*sin(t*1.4)-.02*absf(shoved),.55*shoved)
	var straight:=PI
	if u<2.4:
		yaw=lerp_angle(from_[1],straight,smoothstep(.2,1.4,u))
		pitch=lerpf(from_[2],-.25*(1.-d)+.03,smoothstep(0.,1.,u))
	else:
		# He can look to both sides. Down, too.
		yaw=straight+clampf(angle_difference(straight,yaw),-1.75,1.75)
		pitch=clampf(pitch,-1.,.5)
	cam.rotation=Vector3(pitch,yaw,0)
	last_view=Vector2(pitch,yaw)
	cam.fov=lerpf(cam.fov,63.-7.*narrow,.03)

func _sit(u:float,_dt:float):
	if u>4.2:to("show")

## They sit there together and wait for it.
func _show(u:float,_dt:float):
	narrow=smoothstep(2.,16.,u)
	people=.45*smoothstep(1.,4.,u) if u<11.8 else 0.
	if once("draw",1.2):
		parted_from=parted
		_at(load("res://audio/theatre/curtain.wav"),Vector3(0,1.6,CURTAIN),-6.,.9)
		_move(3.6,func(k):parted=lerpf(parted_from,0.,smoothstep(0.,1.,k)))
	if not soft and not done_.has("b_held"):
		if u<5.2:return
		since=t-5.2
		if not _nerves(["breath","kick","gasp"]):return
		done_.b_held=true
		for k in ["b_on","b_0","b_1","b_2"]:done_[k]=true
		since=t-13.8
		return
	if _countdown(u,5.2,2.8,"b"):
		pass
	# All but the one beside him.
	if folk and once("beside",10.5):folk.minds(MINE+Vector2i(1,0),2.)
	if once("open",15.2):
		_at(load("res://audio/theatre/curtain.wav"),Vector3(0,1.6,CURTAIN),-4.,.8)
		_move(4.4,func(k):parted=smoothstep(0.,1.,k))
	# There it is. The same wall. The same broom. Long enough to be sure.
	if once("exhale",23.4):
		near_sound("theatre/exhale",-7.)
		if not soft:near_sound("theatre/exhale",-14.,.8)
	if u>28.:
		narrow=0.
		to("leave_")

var parted_from:=1.

## They get up and go, row by row, from the back. Only the one beside him stays.
const GO:=[[9,1.7],[8,2.6],[7,3.35],[6,3.95],[5,4.45],[4,4.85],[3,5.2],[2,5.5],[1,5.75],[0,5.98]]
const HIT:=20.2
const RING:=18.95
func _leave_(u:float,dt:float):
	if soft:
		_leave_softly(u)
		return
	var stays:=[MINE,MINE+Vector2i(1,0)]
	# Row after row behind him, and each one nearer. WHAM. WHAM. WHAM WHAM WHAM.
	for q in GO:
		if once("row%d"%q[0],q[1]):
			slam(q[0],false,stays)
			folk.stands(q[0],stays)                 # they have got up, and there they are
	if once("nothing",8.6):
		say("Nothing happened.",2.8)
		folk.heed_to=1.
	if once("still",12.2):say("...Who's working the light?",2.8)
	if once("off",15.6):
		bulb_to=0.
		house.light_energy=0.
		_at(load("res://audio/theatre/cue.wav"),GHOST+Vector3(0,1.5,0),-8.,.7)
	# The one beside him.
	if once("last",17.3):
		seats[MINE+Vector2i(1,0)].merge({"to":0.,"hard":true,"v":-20.},true)
		_at(load("res://audio/theatre/slam1.wav"),_seat_at(MINE+Vector2i(1,0))+Vector3(0,.5,0),3.,1.22)
		bearing.startle(.5)
	if once("hush",17.9):shock.hush()
	# One lamp, on him. They have come to have a closer look.
	if once("round",RING):
		folk.clear()
		folk.ring(_seat_at(MINE),.30)
		folk.heed=1.
		folk.fill()
		spot_k=1.
		spot.light_cull_mask=0xFFFFF
		light(true,cam.position+Vector3(0,.12,.5))
		spot_at=spot_goal
		spot_v=Vector3.ZERO
		spot_soft=.055
		spot.spot_angle=7.4
		near_sound("theatre/gasp",-3.,.80)
		shock.look(cam.position+Vector3(0,.24,1.),HIT-RING-.25)
		_later(HIT-RING-.22,func():shock.look(cam.position+Vector3(0,-.13,1.),1.2))
	# It never did come at the bell.
	if u>HIT-.3 and jumper==null:_make_jumper()
	if u>HIT:
		if once("hit",HIT):
			shock.strike("seats",2.,true)
			jumper.show()
			behind.show()
			under.position=cam.position+Vector3(.30,-.40,.10)
			under.show()
			spot_soft=.010
		Lunge.frame(jumper,cam,u-HIT,Vector3(-.04,0,1.),1.25,dt)
	if u-HIT>Lunge.SHUTS:
		veil.modulate.a=Lunge.dark(u-HIT)
		move_child(veil,-1)
	if u>HIT+2.1:_over()

var jumper
var behind:SpotLight3D
var under:OmniLight3D
func _make_jumper():
	jumper=preload("res://scripts/rooms/people.gd").new()
	view.add_child(jumper)
	# One of them. The same nothing where a face would be.
	jumper.make("man_still",{"seed":9,"skin":"#80695c","hair":"#140f0c","top":"#17181d","bottom":"#141519","pale":.30,"bone":2.5})
	jumper.rotation.y=PI
	jumper.turning=false
	jumper.play("Idle",0.)
	jumper.hide()
	# and a light in his back, so that he comes off the others
	behind=SpotLight3D.new()
	view.add_child(behind)
	behind.position=Vector3(_seat_at(MINE).x,2.6,-2.0)
	behind.look_at(Vector3(_seat_at(MINE).x,1.3,CURTAIN+.6))
	behind.spot_range=9.
	behind.spot_angle=52.
	behind.light_color=Color("ffd9a8")
	behind.light_energy=4.2
	behind.hide()
	# What the floor gives back of the lamp, from one side. It finds the bones and nothing else.
	under=OmniLight3D.new()
	view.add_child(under)
	under.omni_range=1.9
	under.omni_attenuation=1.3
	under.light_color=Color("ffc994")
	under.light_energy=.44
	under.shadow_enabled=false                       # his own arms would take it away
	under.hide()

func _leave_softly(u:float):
	if once("go",.6):
		var n:=0
		for r in range(ROWS-1,-1,-1):
			for i in ACROSS:
				var s:=Vector2i(i,r)
				if s==MINE or s==MINE+Vector2i(1,0):continue
				seat(s,false,.2+n*.045,n%5==1)
				n+=1
	if once("nothing",8.2):say("Nothing happened.",2.8)
	if once("still",12.2):say("It never does.",2.8)
	if once("off",15.6):
		bulb_to=0.
		house.light_energy=.4
		_at(load("res://audio/theatre/cue.wav"),GHOST+Vector3(0,1.5,0),-8.,.7)
	if u>17.:_over()

func _over():
	if ended:return
	ended=true
	leave("completed")

func _press(key:int):
	if key!=KEY_E or offered=="" or not job.is_empty():return
	match offered:
		"Read the card":_read()
		"Open the trunk":_open_trunk()
		"Pull the rope":_pull()
		"Sit down":_sit_down()
	offered=""

# ---------------------------------------------------------------- where to go, and what lies about

## How many of the three he has stood. The lamps say so too, but they hang behind his shoulder.
func _stood()->float:return 0. if nerve.is_empty() else nerve.n/3.

func task()->Dictionary:
	if soft or fainted>=0.:return {}
	if phase=="count" and not done_.has("a_bell") and t-since>1.2:return {"words":"Stand on the cross, facing the seats. Don't flinch.","bar":_stood()}
	if phase=="show" and not done_.has("b_held") and t-since>3.:return {"words":"Watch the curtain. Don't look round.","bar":_stood()}
	return {}

func goal()->Dictionary:
	match phase:
		"count":
			if soft or done_.has("a_bell") or t-since<1.2 or fainted>=0.:return {}
			if not on_cross():return {"at":CROSS+Vector3(0,.1,0),"say":"The cross on the boards.","wait":.8}
			if cos(yaw)<.75 or pitch<-.45:return {"at":Vector3(-.4,1.3,-5.),"say":"The seats.","light":0.}
			return {}
		"card":return {"at":CARD,"say":"There's a card on the light."}
		"trunk":return {"at":TRUNK+Vector3(0,.5,0),"say":"The trunk. Left of the light."} if t-since>1.6 else {}
		"notice":return {"at":Vector3(0,2.6,-10.5),"say":"Something is different about the seats."} if t-since>3. else {}
		"rope":return {"at":ROPE,"say":"The rope beside the curtain."} if t-since>1.6 else {}
		"one":return {"at":_seat_at(MINE)+Vector3(0,.62,.1),"say":"The one in the middle, at the front."} if t-since>3. else {}
	return {}

func _loose_things():
	loose=preload("res://scripts/rooms/loose.gd").new().build(self)
	loose.fence(bounds.grow(.2))
	loose.wall(TRUNK+Vector3(0,.25,0),Vector3(.95,.55,.57),Basis(Vector3.UP,TURN))
	loose.put("ball",Vector3(1.7,.12,.7))
	loose.put("book",Vector3(-.3,.05,.95),.6,"6b2b26")
	loose.put("book",Vector3(1.9,.05,-.8),1.9)
	loose.put("can",Vector3(2.3,.08,.2))
	loose.put("paper",Vector3(-1.4,.06,-.4))
	loose.put("paper",Vector3(.9,.06,-1.2))
	loose.put("tile",Vector3(-1.9,.04,-1.5),.4)

## An empty house is never quiet: ropes up in the flies, a seat that settles, the street behind the back door.
func _life()->Array:
	return [{"s":["res://audio/foley/rope_creak0.wav","res://audio/foley/rope_creak3.wav","res://audio/foley/rope_creak6.wav"],"at":[Vector3(-2,6.0,-3.0),Vector3(2.4,6.5,-3.6),Vector3(0,7,-4)],"every":[8.0, 21.0],"db":-10.0,"pace":0.1},
		{"s":["res://audio/foley/creak0.wav","res://audio/foley/creak3.wav","res://audio/foley/creak6.wav"],"at":[Vector3(-2.4,1.4,-6),Vector3(1.6,2.,-9),Vector3(3.8,2.8,-12)],"every":[9.0, 24.0],"db":-13.0,"pace":0.12},
		{"s":["res://audio/place/car_pass.wav"],"at":[Vector3(12,1,-9)],"every":[24.0, 55.0],"db":-17.0,"pace":0.06},
		{"s":["res://audio/place/door0.wav","res://audio/place/door1.wav","res://audio/place/door2.wav"],"at":[Vector3(0,1.4,17)],"every":[30.0, 66.0],"db":-10.0,"pace":0.06}]

## Nothing here ever hits before its time. But an audience knows when to hold its breath, and this one does. (Steps and a figure at the edge of
## what he sees were here too. The steps belong to the dark, and the figure could be in any room.)
func _frights()->Dictionary:return {"kinds":[],"own":preload("res://scripts/rooms/frights/stage.gd").new(self),"loud":1,"first":[10.,26.],"may":func():return phase in ["card","wait","creak","notice","rope"]}
