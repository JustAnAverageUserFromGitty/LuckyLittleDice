extends RefCounted
## The one from the road crew (F013). On the ground it is a man in a vest who holds the ladder. Later there are only the strips of the vest.
## He is as good as black: what one sees of him is what a truck's headlights bring back from the strips, and that is a little too far apart.
const People:=preload("res://scripts/rooms/people.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
var who
var strips:StandardMaterial3D
var beacon:OmniLight3D
var on_ground:=true
var at:=Vector3.ZERO
var t:=0.
var wire:=Vector3.ZERO
var bent:=0.
var seen:=0.                                  # as bright as they are without a lamp
var vest:StandardMaterial3D

func _init(view:Node):
	who=People.new()
	view.add_child(who)
	who.make("man_coat",{"seed":13,"hair":"#0c0a08","skin":"#6a625b","pale":.9,"bone":1.9})
	var black:=Forms.stuff("101214",.95)
	vest=Forms.stuff("5a3410",.9)
	# Black, all but his skin. There is nothing on it, as with everybody.
	for m in who.find_children("*","MeshInstance3D",true,false):
		var is_:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else ""
		if not is_ in ["skin","skin_l"]:m.material_override=black
	strips=StandardMaterial3D.new()
	strips.albedo_color=Color("8c9194")
	strips.roughness=.5
	strips.emission_enabled=true
	strips.emission=Color("e9f0f2")
	strips.emission_energy_multiplier=0.
	strips.cull_mode=BaseMaterial3D.CULL_DISABLED
	for q in [["spine_02",.0,.185,.135,.055],["spine_03",.07,.200,.140,.055],["upperarm_l",.13,.066,.066,.045],["upperarm_r",.13,.066,.066,.045],["lowerarm_l",.16,.052,.052,.040],["lowerarm_r",.16,.052,.052,.040],
			["calf_l",.10,.078,.078,.045],["calf_r",.10,.078,.078,.045]]:_strip(q)
	# A hard hat. He is longer than he should be, his hat is not.
	var cap:=SphereMesh.new()
	cap.radius=.128
	cap.height=.108
	cap.is_hemisphere=true
	var brim:=CylinderMesh.new()
	brim.top_radius=.146
	brim.bottom_radius=.150
	brim.height=.009
	var peak:=CylinderMesh.new()
	peak.top_radius=.088
	peak.bottom_radius=.092
	peak.height=.008
	var shell_:=Forms.stuff("3b3423",.42)
	var h:=BoneAttachment3D.new()
	who.bones.add_child(h)
	h.bone_name="Head"
	Forms.put(h,cap,shell_,Vector3(0,.118,.012))
	Forms.put(h,brim,shell_,Vector3(0,.118,.012))
	Forms.put(h,peak,shell_,Vector3(0,.113,.105))
	beacon=OmniLight3D.new()
	view.add_child(beacon)
	beacon.light_color=Color("ff9a30")
	beacon.omni_range=7.
	beacon.light_energy=0.

func _strip(q:Array):
	var b:=BoneAttachment3D.new()
	who.bones.add_child(b)
	b.bone_name=q[0]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 21:
		var a:=TAU*i/20.
		for y in [q[1]-q[4]*.5,q[1]+q[4]*.5]:
			st.set_normal(Vector3(cos(a),0,sin(a)))
			st.add_vertex(Vector3(cos(a)*q[2],y,sin(a)*q[3]))
	for i in 20:
		var k:=i*2
		for e in [k,k+1,k+2,k+1,k+3,k+2]:st.add_index(e)
	var m:=MeshInstance3D.new()
	m.mesh=st.commit()
	m.material_override=strips
	b.add_child(m)

## On the ground, looking up, a hand on the ladder.
func stand(p:Vector3,yaw:float):
	at=p
	who.position=p
	who.rotation.y=yaw
	who.watch=Vector3(91.8,0,-10)
	beacon.position=p+Vector3(-.4,.35,1.7)

func off():
	on_ground=false
	who.hide()

## Up here he is taller than there is room for, and he goes bent.
func climb_on(x:float):
	who.show()
	who.position=Vector3(x+.32,0,-10.02)
	who.rotation.y=-PI*.5
	who.scale=Vector3(1.,1.22,1.)
	who.watch=null
	who.play("Crouch_Idle",0.)
	bent=1.

func along(x:float,w:Vector3):
	wire=w
	var before:float=who.position.x
	who.position.x=x+.34
	var v:=absf(before-who.position.x)
	who.play("Crouch_Fwd" if v>.004 else "Crouch_Idle",.25,.8)
	who.hands[-1]={"at":Transform3D(Basis(Vector3(0,0,1),Vector3(0,1,0),Vector3(-1,0,0)),w+Vector3(.04,.01,0)),"w":1.,"grip":.9}

## Over the edge at the top of the ladder: the cap, the shoulders, and then the rest of him. k 0..1
func rises(x:float,k:float):
	if bent<1. or not who.visible:climb_on(x)
	var j:=smoothstep(.45,1.,k)
	who.position=Vector3(lerpf(x+.62,x+.32,j),lerpf(-1.55,0.,1.-pow(1.-k,1.6)),-10.02)
	for s in [-1,1]:
		var w:=1.-smoothstep(.78,.98,k)
		who.hands[s]={"at":Transform3D(Basis(Vector3(0,0,1),Vector3(0,1,0),Vector3(-1,0,0)),Vector3(x+.16,.05,-10.02-s*.27)),"w":w,"grip":.85}

# ---------------------------------------------------------------- under the deck
# Hand over hand along the grating, on the side where nobody walks. His fingers come up between the bars.
const HANG:=Basis(Vector3(0,0,1),Vector3(-1,0,0),Vector3(0,-1,0))
const PULL:=.40                               # from one grip to the next
const TAKES:=.50
var under:=false
var grips:={}                                 # side -> {x, from, to, u}
var turn_:=1                                  # whose hand it is
var body:=Vector3.ZERO
var body_v:=0.
var took:=0                                   # how often a hand has closed: for the sound
var eyes=null                                 # where his face goes

func hang_under(x:float):
	who.show()
	who.scale=Vector3(1.,1.15,1.)
	who.rotation=Vector3(0,PI*.5,0)               # with his face to the boots he is after
	who.hands.clear()
	who.play("Jump",0.)
	who.turning=false
	bent=1.
	under=true
	grips={-1:{"x":x-.20,"from":x-.20,"to":x-.20,"u":1.},1:{"x":x+.20,"from":x+.20,"to":x+.20,"u":1.}}
	body=Vector3(x,0,-10.)
	body_v=0.

func let_go():
	under=false
	who.rotation=Vector3.ZERO
	who.nod=Vector3.ZERO
	off()

func _under(dt:float,to_x:float):
	var a:Dictionary=grips[turn_]
	var b:Dictionary=grips[-turn_]
	if a.u>=1.:
		var mid:float=(a.x+b.x)*.5
		if absf(to_x-mid)>.26:
			# the one that is behind goes past the other
			var way:=signf(to_x-mid)
			if (a.x-b.x)*way>0.:
				turn_=-turn_
				a=grips[turn_]
				b=grips[-turn_]
			a.from=a.x
			a.to=b.x+way*PULL
			a.u=0.
	for s in grips:
		var g:Dictionary=grips[s]
		if g.u<1.:
			g.u=minf(1.,g.u+dt/TAKES)
			g.x=lerpf(g.from,g.to,smoothstep(.12,.86,g.u))
			if g.u>=1.:took+=1
		var off_:float=sin(PI*clampf((g.u-.08)/.84,0.,1.)) if g.u<1. else 0.
		who.hands[s]={"at":Transform3D(HANG*Basis(Vector3.RIGHT,.25*off_),Vector3(g.x,-.128-.10*off_,-10.-s*.15)),"w":1.,"grip":.92*(1.-smoothstep(0.,.5,off_)),"pole":Vector3(.6*s,-.8,.2)}
	# All of him hangs from that, and comes after it.
	var goal_:float=(grips[1].x+grips[-1].x)*.5
	body_v+=((goal_-body.x)*30.-body_v*5.)*dt
	body.x+=body_v*dt
	who.position=Vector3(body.x,-2.33+.012*sin(t*1.7),-10.)
	who.rotation.x=clampf(body_v*.16,-.22,.22)+.02*sin(t*1.1)
	who.rotation.z=.05*sin(t*.83)
	who.nod=Vector3(-.45,0,.16+.10*sin(t*.6))
	who.watch=eyes

func crouch(p:Vector3):
	under=false
	who.rotation=Vector3.ZERO
	who.nod=Vector3.ZERO
	who.show()
	who.position=p
	who.rotation.y=.35
	who.scale=Vector3(1.,1.15,1.)
	who.hands.clear()
	who.play("Crouch_Idle",0.)
	bent=1.

## Below, on the line that is hooked to him: both hands on it at p, one over the other, and his weight under them.
func hangs(p:Vector3):
	who.show()
	who.position=p+Vector3(.03,-2.03,.30)        # he hangs back from it, and nothing is before his face
	who.rotation.y=PI+.35
	who.scale=Vector3(1.,1.15,1.)
	who.hands.clear()
	who.play("Jump",0.)
	for s in [-1,1]:who.hands[s]={"at":Transform3D(Basis(Vector3(0,1,0),Vector3(-s,0,0),Vector3(0,0,1)),p+Vector3(-s*.012,.10 if s<0 else -.06,0)),"w":1.,"grip":1.}
	who.watch=p+Vector3(0,4.,-.3)
	who.nod=Vector3(-.75,0,.12)                   # he looks up at him, as far back as a neck goes
	beacon.position=p+Vector3(.62,.50,-.05)
	seen=1.
	bent=1.

## The strips send light back to where it came from: a truck's (flash), and that of the lamp on his forehead (lamp) as long as he looks this way.
func lit(flash:float,cam:Camera3D,lamp:float):
	var d:Vector3=who.position+Vector3(0,1,0)-cam.global_position
	var far:=d.length()
	var on_him:=smoothstep(.80,.97,d.normalized().dot(-cam.global_basis.z))*lamp/(1.+far*.10)
	strips.emission_energy_multiplier=(.02 if not on_ground else .10)+(.55 if under else 2.6)*flash*clampf(far/3.,.25,1.)+(.35 if under else 1.5)*on_him+.9*seen

func step(dt:float):
	t+=dt
	if not who.visible:return
	who.step(dt)
	beacon.light_energy=1.6*pow(maxf(0.,sin(t*2.6)),3.) if on_ground else beacon.light_energy
	if not on_ground:beacon.light_energy=1.6*pow(maxf(0.,sin(t*2.6)),3.) if seen<=0. else 1.3
