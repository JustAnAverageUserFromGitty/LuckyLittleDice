extends RefCounted
## What happens after he steps off the stern: the white water and the dark, the boat's bottom over him, the gasp when his head
## comes out, June at the back of the boat, and the way down the line. Nothing here has a clock of its own: it all follows the
## film's, so Esc holds it and Enter skips it. Places are the boat's (boat_take.gd); the sea is what moves (storm.gd).
##
## Taken from what people really do: one gasp that cannot be held back, then a minute of breathing far too fast; a hand over the
## mask on the way in; a signal to the boat that all is well; then down the line hand under hand.
const Seq:=preload("res://scripts/cinema/sequence.gd")
const PH:="res://assets/ph/"
const IN:=125.2                               # he hits the water
const UP:=129.95                              # his head comes out
const SLAP:=134.0                             # a small wave in the face
const UNDER:=139.15                           # he lets himself sink
const LAST:=144.7
const LINE:=Vector3(.42,0,-11.35)             # where the shot line goes down
const TORCH:=143.45
const PULLS:=[140.0,141.15,142.35,143.5]      # one hand after the other on the line
var take
var hull:=Node3D.new()
var line:=Node3D.new()
var fizz:=MultiMeshInstance3D.new()
var froth:=MultiMeshInstance3D.new()
var bounce:=OmniLight3D.new()                # the deck lamp, thrown back at the transom by the foam
var torch:=SpotLight3D.new()
var bed:=AudioStreamPlayer.new()
var wet:=false
var _lag:=0.

func build(t):
	take=t
	take.stage.add_child(hull)
	take.stage.add_child(line)
	take.stage.add_child(fizz)
	_hull()
	_line()
	var one:=SphereMesh.new()
	one.radius=1.
	one.height=2.
	one.radial_segments=10
	one.rings=5
	var many:=MultiMesh.new()
	many.transform_format=MultiMesh.TRANSFORM_3D
	many.mesh=one
	many.instance_count=620
	for i in many.instance_count:many.set_instance_transform(i,Transform3D.IDENTITY)
	fizz.multimesh=many
	var air:=ShaderMaterial.new()
	air.shader=preload("res://scripts/cinema/fizz.gdshader")
	fizz.material_override=air
	fizz.custom_aabb=AABB(Vector3(-4,-4,-4),Vector3(8,12,8))
	fizz.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var puff:=QuadMesh.new()
	var clouds:=MultiMesh.new()
	clouds.transform_format=MultiMesh.TRANSFORM_3D
	clouds.mesh=puff
	clouds.instance_count=70
	for i in clouds.instance_count:clouds.set_instance_transform(i,Transform3D.IDENTITY)
	froth.multimesh=clouds
	var white:=ShaderMaterial.new()
	white.shader=preload("res://scripts/cinema/froth.gdshader")
	froth.material_override=white
	froth.custom_aabb=fizz.custom_aabb
	froth.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	take.stage.add_child(froth)
	take.stage.add_child(bounce)
	bounce.light_color=Color("b9c8cc")
	bounce.omni_range=4.6
	bounce.light_specular=.6
	bounce.position=Vector3(.3,-.15,-10.6)
	take.cam.add_child(torch)
	torch.position=Vector3(.16,-.20,-.05)
	torch.light_color=Color("ffeccb")
	torch.spot_range=9.
	torch.spot_angle=27.
	torch.spot_attenuation=.7
	for n in [hull,line,fizz,froth,bounce,torch]:n.visible=false
	bed.stream=load("res://audio/dive/bed.wav")
	bed.volume_db=-80.
	take.stage.add_child(bed)
	take.q.players.append(bed)
	_script()

func _script():
	var q=take.q
	var hear:=func(when:float,file:String,db:float,pitch:float,where:=Vector3.ZERO,on_him:=true):
		q.at(when,func():
			var p=q.sound(take.cam if on_him else take.stage,load("res://audio/"+file+".wav"),db,pitch,where)
			if not on_him:p.unit_size=5.)
	q.dialogue(IN,"","")
	hear.call(IN+.05,"dive/stroke_1",-5.,.62)
	hear.call(IN+1.5,"dive/creak_2",-9.,.72,Vector3(0,-1,-6),false)
	hear.call(IN+2.7,"dive/stroke_2",-9.,.9)
	hear.call(IN+3.7,"dive/stroke_3",-8.,1.)
	hear.call(UP-.05,"ambience/kit_water_02",-9.,1.05)
	# The gasp is not his to decide. After it, breath after breath, and only slowly longer ones.
	hear.call(UP+.12,"breath/in4",3.,1.12)
	var at:=UP+1.05
	var i:=0
	while at<UNDER-.5:
		var each:=lerpf(.40,.78,clampf((at-UP)/8.5,0.,1.))
		if i%2==0:hear.call(at,"breath/out%d"%[3,1,5,0,9,6,7,2][(i/2)%8],-3.-.35*i*.5,1.16-.012*i)
		else:hear.call(at,"breath/in%d"%[1,6,8,0,3,9,5,2][(i/2)%8],-2.-.35*i*.5,1.18-.012*i)
		at+=each
		i+=1
	hear.call(UNDER-.30,"breath/in2",2.,.95)
	for s in [[131.2,"kit_water_01",-15.,1.],[SLAP,"kit_water_02",-8.,.86],[136.3,"kit_water_01",-14.,.9],[138.0,"kit_water_02",-15.,1.1]]:hear.call(s[0],"ambience/"+s[1],s[2],s[3],Vector3(.3,-.2,-.4))
	hear.call(132.5,"ambience/kit_water_impact",-14.,.7,Vector3(-1.6,-.4,-8.8),false)
	hear.call(UNDER+.05,"dive/stroke_1",-9.,.75)
	hear.call(UNDER+1.3,"dive/breath_1",-9.,1.)
	q.at(TORCH,func():q.sound(take.cam,load("res://audio/dive/switch.wav"),-13.,1.,Vector3(.16,-.2,-.05)))
	for p in PULLS:hear.call(p+.1,"dive/stroke_%d"%(1+PULLS.find(p)%3),-17.,1.15)
	# Proposed lines (2026-12-23): June came back out, as children do.
	q.dialogue(131.0,"June","Dad?!")
	q.dialogue(132.6,"June","Is it cold?")
	q.dialogue(134.75,"Dad","...No.")
	q.dialogue(136.4,"Dad","Inside, June. Now.")
	q.dialogue(138.6,"","")

## How far his eyes are under the water: down with the fall, two kicks up, treading water, and down again.
func depth(t:float)->float:
	return Seq.route([[IN,Vector3(0,.02,0)],[IN+.85,Vector3(0,1.62,0)],[IN+2.05,Vector3(0,2.12,0)],[IN+3.25,Vector3(0,1.35,0)],[UP-.12,Vector3(0,.10,0)],[UP+.35,Vector3(0,-.22,0)],[UP+1.2,Vector3(0,-.13,0)],[SLAP-.35,Vector3(0,-.13,0)],[SLAP+.12,Vector3(0,.07,0)],[SLAP+.6,Vector3(0,-.16,0)],[UNDER-.4,Vector3(0,-.19,0)],[UNDER+.35,Vector3(0,.32,0)],[PULLS[0],Vector3(0,.62,0)],[PULLS[1],Vector3(0,1.05,0)],[PULLS[2],Vector3(0,1.6,0)],[PULLS[3],Vector3(0,2.10,0)],[LAST+.3,Vector3(0,2.42,0)]],t).y

## Where his eyes are, on the boat's own map.
func eyes(t:float,dt:float,from:Vector3)->Vector3:
	var way:=Seq.route([[IN,Vector3(-.15,0,-9.55)],[IN+1.6,Vector3(-.17,0,-10.1)],[UP,Vector3(-.28,0,-10.30)],[SLAP,Vector3(-.34,0,-10.62)],[137.0,Vector3(-.10,0,-10.80)],[138.6,Vector3(.36,0,-10.92)],[LAST,Vector3(.38,0,-10.93)]],t)
	var d:=depth(t)
	var top:float=take.storm.surface(way,t)
	# Near the top he goes up and down with the sea, a little late. Deep down the waves are only a push.
	_lag=lerpf(_lag,top,1.-exp(-dt*5.5)) if absf(_lag-top)<3. and t>IN+.1 else top
	var sea:=lerpf(_lag,-.45+.3*(_lag+.45),smoothstep(.5,1.6,d))
	way.y=sea-d
	if t<UP or t>UNDER:pass
	else:way.y=maxf(way.y,top+.045) if absf(t-SLAP-.12)>.32 else way.y
	return from.lerp(way,smoothstep(IN-.12,IN+.18,t))

## What he looks at.
func gaze(t:float,body:Vector3,june_at:Vector3)->Vector3:
	var to:=body+Vector3(.12,-1.,-.55)
	to=to.lerp(Vector3(.05,-1.2,-7.9),smoothstep(IN+.35,IN+1.05,t))
	to=to.lerp(Vector3(.05,.4,-8.5),smoothstep(IN+1.1,IN+2.2,t))
	to=to.lerp(Vector3(.05,1.9,-8.4),smoothstep(IN+2.9,UP-.4,t))
	to=to.lerp(june_at,smoothstep(UP+.3,UP+1.3,t))
	to=to.lerp(Vector3(LINE.x,body.y-.28,LINE.z),smoothstep(137.1,138.2,t))
	to=to.lerp(body+Vector3(.03,-.80,-.62),smoothstep(UNDER-.2,UNDER+.9,t))
	to=to.lerp(Vector3(.05,.9,-8.3),Seq.weight(t,141.25,143.35,.55))
	return to.lerp(body+Vector3(.0,-.58,-1.),smoothstep(143.6,LAST,t))

## Upright to the sea and not to the deck; thrown over by the fall.
func tilt(t:float)->float:
	return .62*Seq.weight(t,IN-.1,IN+2.7,1.1)-.20*Seq.weight(t,IN+1.9,UP+.4,.9)+.05*sin(t*1.7)*smoothstep(UP,UP+1.,t)*(1.-smoothstep(UNDER,UNDER+1.,t))

func on_line(down:float)->Vector3:return line.transform*Vector3(0,-down,0)

func frame(t:float,dt:float):
	var on:=t>123.2
	hull.visible=on
	line.visible=t>IN-.6
	fizz.visible=t>IN-.05 and t<IN+6.
	froth.visible=t>IN-.05 and t<IN+3.6
	torch.visible=t>TORCH
	torch.light_energy=2.6*(1. if t>TORCH+.16 else .35)
	bounce.visible=on
	bounce.light_energy=.12 if wet else .8
	if not on:return
	var storm=take.storm
	var up:Basis=storm.basis.orthonormalized()
	line.position=Vector3(LINE.x,storm.surface(LINE,t),LINE.z)
	line.basis=up*Basis.from_euler(Vector3(.10*sin(t*1.3),0,.12*sin(t*1.7+1.)))
	if t<IN+.2:fizz.position=take.cam.position*Vector3(1,0,1)+Vector3(0,storm.surface(take.cam.position,t),0)
	fizz.basis=up
	froth.transform=fizz.transform
	var air:ShaderMaterial=fizz.material_override
	for paint in [air,froth.material_override]:
		paint.set_shader_parameter("since",t-IN)
		paint.set_shader_parameter("thin",1. if wet else 0.)
	storm.rain.visible=not wet
	for puffs in storm.spray:puffs.visible=not wet and t<IN
	storm.drowned=lerpf(storm.drowned,1. if wet else 0.,1.-exp(-dt*(30. if wet else 14.)))
	var g:float=take.q.level
	if t>IN and not bed.playing:bed.play()
	bed.volume_db=linear_to_db(maxf(.0001,g*.55*storm.drowned*smoothstep(IN,IN+.3,t)))

## His hands. Each asks for a pose only while it has something to do.
func hands(i:int,t:float,arm,into:Transform3D):
	var side:=i*2.-1.
	var turned:=into.basis
	# Thrown up by the water as he drops through it.
	arm.aim(Seq.weight(t,IN+.05,IN+1.9,.5),Vector3(side*(.33+.05*sin(t*2.+i)),.10+.05*sin(t*2.7+i*2.),-.40),Basis.from_euler(Vector3(1.0,side*.35,-side*.5)),.16,.12,.9)
	# Two pulls up to the light.
	for k in 2:
		var a:=IN+2.15+k*1.02+i*.12
		var w:=Seq.weight(t,a,a+1.05,.28)
		var stroke:=smoothstep(a+.22,a+.95,t)
		arm.aim(w,Vector3(side*lerpf(.13,.42,sin(stroke*PI*.6)),lerpf(.26,-.34,stroke),lerpf(-.47,-.27,stroke)),Basis.from_euler(Vector3(lerpf(1.15,-.35,stroke),side*lerpf(-.1,.5,stroke),-side*lerpf(.15,.9,stroke))),.12,.25,.15)
	# Treading water: the palms press down and out, in and down, just below the surface.
	var tread:=Seq.weight(t,UP+.1,137.9,.5)
	var beat:=t*6.4+i*.35
	arm.aim(tread,Vector3(side*(.30+.075*sin(beat)),-.255+.025*cos(beat*2.),-.40+.05*cos(beat)),Basis.from_euler(Vector3(-.12+.12*cos(beat),side*.25,-side*(.10+.38*cos(beat)))),.14,.2,.35)
	if i==1:
		# Water off the glass, with the flat of the fingers.
		var k:=smoothstep(UP+.75,UP+1.35,t)
		arm.aim(Seq.weight(t,UP+.45,UP+1.65,.32),Vector3(lerpf(-.10,.17,k),lerpf(.045,-.035,k),-.200),Basis(Vector3(-.45,-.89,0),Vector3(0,0,-1),Vector3(.89,-.45,0)),.15,.3,.1)
		# A hand up to June: open, still, all right.
		arm.aim(Seq.weight(t,134.7,136.35,.42),Vector3(.175+.012*sin(t*5.),.015,-.46),Basis(Vector3(.98,-.17,0),Vector3(.04,.24,.97),Vector3(-.17,-.955,.24)),.10,.28,.65)
		# And then the way she is to go.
		arm.aim(Seq.weight(t,136.3,137.7,.36),Vector3(.20,-.02,-.47),Basis.from_euler(Vector3(.42,.05,-.35)),.12,.55,.1)
	# Hand under hand down the line. The hand stays where it took hold: he moves, it does not.
	for k in PULLS.size()+1:
		if (k+1)%2!=i:continue
		var from:float=137.75 if k==0 else PULLS[k-1]-.05
		var to:float=PULLS[k]+.50 if k<PULLS.size() else LAST+2.
		var held:=Seq.weight(t,from,to,.40)
		if held<=.0005:continue
		var down:float=.30 if k==0 else depth(PULLS[k-1]+.35)+.55
		var place:Vector3=on_line(down)
		var along:Vector3=line.basis.y
		var out_:Vector3=(place-take.cam.position).slide(along).normalized()
		if out_.length()<.5:out_=Vector3(0,0,-1)
		var fingers:Vector3=(out_.rotated(along,-side*.55)).normalized()
		var x:Vector3=along*-side
		var z:Vector3=-fingers
		var how:=Basis(x,z.cross(x),z)
		arm.aim(held,into*(place+how.y*.030+how.z*.012),turned*how,.35+.62*smoothstep(.55,1.,held),.80,0.,smoothstep(.75,1.,held))

func _hull():
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const LONG:=34
	const ROUND:=14
	var rows:=[]
	for a in LONG+1:
		var k:=float(a)/LONG
		var z:=lerpf(-8.62,7.2,k)
		var fore:=clampf((z-1.7)/5.5,0.,1.)
		var beam:=3.03*pow(1.-fore*fore,.62)+.02
		var sheer:=.50+.75*fore*fore
		var keel:=lerpf(-1.02,-1.32,smoothstep(-8.6,-2.,z))+1.2*pow(fore,3.)
		var row:=[]
		var girth:=0.
		var last:=Vector3.ZERO
		for b in ROUND*2+1:
			var side:=-1. if b<ROUND else 1.
			var e:=absf(float(b-ROUND))/ROUND        # 0 at the keel, 1 at the rail
			var x:=beam*pow(sin(e*PI*.5),.62+.35*fore)
			var yy:=lerpf(keel,sheer,pow(e,2.3-.7*fore))
			var p:=Vector3(side*x,yy,z)
			girth+=0. if b==0 else p.distance_to(last)
			last=p
			row.append([p,Vector2(z,girth)])
		rows.append(row)
	for a in LONG:
		for b in ROUND*2:
			for c in [[a,b],[a+1,b],[a+1,b+1],[a,b],[a+1,b+1],[a,b+1]]:
				st.set_uv(rows[c[0]][c[1]][1])
				st.set_smooth_group(0)
				st.add_vertex(rows[c[0]][c[1]][0])
	# The transom: flat boards across.
	var top:=.50
	for b in ROUND*2:
		var p0:Vector3=rows[0][b][0]
		var p1:Vector3=rows[0][b+1][0]
		for p in [p0,p1,Vector3(p1.x,top,p1.z),p0,Vector3(p1.x,top,p1.z),Vector3(p0.x,top,p0.z)]:
			st.set_uv(Vector2(p.x,p.y))
			st.set_smooth_group(1)
			st.add_vertex(p)
	st.index()
	st.generate_normals()
	st.generate_tangents()
	var paint:=ShaderMaterial.new()
	paint.shader=preload("res://scripts/cinema/hull.gdshader")
	paint.set_shader_parameter("wood",load(PH+"wood_peeling_paint_weathered/wood_peeling_paint_weathered_diff_2k.jpg"))
	paint.set_shader_parameter("relief",load(PH+"wood_peeling_paint_weathered/wood_peeling_paint_weathered_nor_gl_2k.jpg"))
	var skin:=MeshInstance3D.new()
	skin.mesh=st.commit()
	skin.material_override=paint
	hull.add_child(skin)
	var iron:=StandardMaterial3D.new()
	iron.albedo_color=Color("3a3632")
	iron.metallic=.5
	iron.roughness=.45
	var bronze:=StandardMaterial3D.new()
	bronze.albedo_color=Color("6b5a34")
	bronze.metallic=.8
	bronze.roughness=.38
	var part:=func(mesh:Mesh,p:Vector3,turn:Vector3,mat:Material):
		var m:=MeshInstance3D.new()
		m.mesh=mesh
		m.position=p
		m.rotation=turn
		m.material_override=mat
		hull.add_child(m)
	var box:=func(s:Vector3)->BoxMesh:
		var b:=BoxMesh.new()
		b.size=s
		return b
	var rod:=func(r:float,l:float)->CylinderMesh:
		var c:=CylinderMesh.new()
		c.top_radius=r
		c.bottom_radius=r
		c.height=l
		c.radial_segments=14
		c.rings=1
		return c
	# Keel, skeg, rudder, shaft and screw. A rubbing strake and two scuppers at the back.
	part.call(box.call(Vector3(.13,.42,12.)),Vector3(0,-1.42,-1.2),Vector3.ZERO,paint)
	part.call(box.call(Vector3(.11,.95,1.1)),Vector3(0,-1.33,-6.6),Vector3(.10,0,0),paint)
	part.call(box.call(Vector3(.06,1.05,.52)),Vector3(0,-1.10,-8.35),Vector3.ZERO,paint)
	part.call(rod.call(.035,1.5),Vector3(0,-.65,-8.52),Vector3.ZERO,iron)
	part.call(rod.call(.04,1.1),Vector3(0,-1.22,-7.4),Vector3(PI*.5,0,0),iron)
	part.call(rod.call(.075,.20),Vector3(0,-1.22,-7.86),Vector3(PI*.5,0,0),bronze)
	for k in 3:
		var a:=TAU*k/3.+.4
		var blade:=SphereMesh.new()
		blade.radius=.5
		blade.height=1.
		blade.radial_segments=14
		blade.rings=7
		var m:=MeshInstance3D.new()
		m.mesh=blade
		m.material_override=bronze
		m.transform=Transform3D(Basis(Vector3.BACK,a)*Basis(Vector3.UP,.62)*Basis.from_scale(Vector3(.21,.31,.018)),Vector3(0,-1.22,-7.86)+Basis(Vector3.BACK,a)*Vector3(0,.18,0))
		hull.add_child(m)
	for p in [[Vector3(6.08,.07,.07),Vector3(0,.36,-8.66)],[Vector3(.30,.07,.02),Vector3(-1.7,.03,-8.63)],[Vector3(.30,.07,.02),Vector3(1.7,.03,-8.63)]]:part.call(box.call(p[0]),p[1],Vector3.ZERO,iron)
	for s in [-1,1]:part.call(box.call(Vector3(.07,.07,10.3)),Vector3(3.05*s,.36,-3.5),Vector3.ZERO,iron)

## The shot line and the float that carries it, with the boat's own rope to it.
func _line():
	var rope:=ShaderMaterial.new()
	rope.shader=Shader.new()
	rope.shader.code="shader_type spatial; varying vec3 p; void vertex(){p=VERTEX;} void fragment(){float a=atan(p.z,p.x); float s=fract(a/6.28318*3.+p.y*38.); float r=smoothstep(0.,.25,s)*smoothstep(1.,.75,s); ALBEDO=mix(vec3(.10,.075,.02),vec3(.50,.41,.15),r); ROUGHNESS=.6;}"
	var long_:=CylinderMesh.new()
	long_.top_radius=.0075
	long_.bottom_radius=.0075
	long_.height=2.
	long_.radial_segments=10
	long_.rings=8
	for k in 14:
		var m:=MeshInstance3D.new()
		m.mesh=long_
		m.material_override=rope
		m.position=Vector3(0,-1.-k*2.,0)
		line.add_child(m)
	var orange:=StandardMaterial3D.new()
	orange.albedo_color=Color("a8421a")
	orange.roughness=.34
	orange.normal_enabled=true
	orange.normal_texture=load(PH+"rusty_painted_metal/rusty_painted_metal_nor_gl_2k.jpg")
	orange.normal_scale=.25
	var ball:=SphereMesh.new()
	ball.radius=.15
	ball.height=.34
	var f:=MeshInstance3D.new()
	f.mesh=ball
	f.material_override=orange
	f.position.y=.10
	line.add_child(f)
	var neck:=CylinderMesh.new()
	neck.top_radius=.075
	neck.bottom_radius=.035
	neck.height=.12
	var n:=MeshInstance3D.new()
	n.mesh=neck
	n.material_override=orange
	n.position.y=-.14
	line.add_child(n)
