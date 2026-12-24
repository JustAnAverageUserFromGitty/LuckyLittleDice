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
	who.make("man_coat",{"seed":13,"hair":"#0c0a08","skin":"#3a2f28"})
	var black:=Forms.stuff("101214",.95)
	vest=Forms.stuff("5a3410",.9)
	for m in who.find_children("*","MeshInstance3D",true,false):m.material_override=black
	strips=StandardMaterial3D.new()
	strips.albedo_color=Color("8c9194")
	strips.roughness=.5
	strips.emission_enabled=true
	strips.emission=Color("e9f0f2")
	strips.emission_energy_multiplier=0.
	strips.cull_mode=BaseMaterial3D.CULL_DISABLED
	for q in [["spine_02",.0,.185,.135,.055],["spine_03",.07,.200,.140,.055],["upperarm_l",.13,.066,.066,.045],["upperarm_r",.13,.066,.066,.045],["lowerarm_l",.16,.052,.052,.040],["lowerarm_r",.16,.052,.052,.040],
			["calf_l",.10,.078,.078,.045],["calf_r",.10,.078,.078,.045]]:_strip(q)
	var cap:=SphereMesh.new()
	cap.radius=.135
	cap.height=.20
	cap.is_hemisphere=true
	var h:=BoneAttachment3D.new()
	who.bones.add_child(h)
	h.bone_name="Head"
	Forms.put(h,cap,Forms.stuff("5d5a4c",.55),Vector3(0,.115,.015))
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

func crouch(p:Vector3):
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
	who.position=p+Vector3(0,-1.98,.06)
	who.rotation.y=.4
	who.scale=Vector3(1.,1.15,1.)
	who.hands.clear()
	who.play("Jump",0.)
	for s in [-1,1]:who.hands[s]={"at":Transform3D(Basis(Vector3(0,1,0),Vector3(-s,0,0),Vector3(0,0,1)),p+Vector3(-s*.012,.10 if s<0 else -.06,0)),"w":1.,"grip":1.}
	who.watch=p+Vector3(0,4.,0)
	beacon.position=p+Vector3(.75,-.35,.55)
	seen=1.
	bent=1.

## The strips send light back to where it came from: a truck's (flash), and that of the lamp on his forehead (lamp) as long as he looks this way.
func lit(flash:float,cam:Camera3D,lamp:float):
	var d:Vector3=who.position+Vector3(0,1,0)-cam.global_position
	var far:=d.length()
	var on_him:=smoothstep(.80,.97,d.normalized().dot(-cam.global_basis.z))*lamp/(1.+far*.10)
	strips.emission_energy_multiplier=(.02 if not on_ground else .10)+2.6*flash*clampf(far/3.,.25,1.)+1.5*on_him+.9*seen

func step(dt:float):
	t+=dt
	if not who.visible:return
	who.step(dt)
	beacon.light_energy=1.6*pow(maxf(0.,sin(t*2.6)),3.) if on_ground else beacon.light_energy
	if not on_ground:beacon.light_energy=1.6*pow(maxf(0.,sin(t*2.6)),3.) if seen<=0. else 1.3
