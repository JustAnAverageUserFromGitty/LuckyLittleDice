extends "res://scripts/rooms/maker.gd"
## The man on the landing in f014.gd, seen from far above. The father's body and hands with another man's clothes on.
## Who he is has not been decided. `down` is how far he has climbed; his hands and feet stay on the rungs.
const RUNG:=.28
const LADDER:=Vector3(1.15,0,2.86)      # in the landing's space; rungs run along x
var down:=0.
var climbing:=false
var hat:=Node3D.new()
var lamp:=SpotLight3D.new()
var near:=OmniLight3D.new()

func _ready():
	super()
	for part in find_children("*","MeshInstance3D",true,false):
		var m=part.material_override
		if m is ShaderMaterial and m.shader.resource_path.ends_with("wool.gdshader"):
			m.set_shader_parameter("tone",Color("2a2c31") if m.get_shader_parameter("tone")==Color("2b2620") else Color("c4511a"))
	add_child(hat)
	var shell:=StandardMaterial3D.new()
	shell.albedo_color=Color("d9c24a")
	shell.roughness=.45
	for p in [[.118,.225,Vector3(0,.085,.075)],[.150,.022,Vector3(0,.075,.055)]]:
		var n:=MeshInstance3D.new()
		var s:=SphereMesh.new()
		s.radius=p[0]
		s.height=p[1]
		n.mesh=s
		n.material_override=shell
		n.position=p[2]
		hat.add_child(n)
	hat.add_child(lamp)
	lamp.position=Vector3(0,.10,-.09)
	lamp.light_color=Color("ffe2b0")
	lamp.light_energy=5.
	lamp.spot_range=16.
	lamp.spot_angle=34.
	hat.add_child(near)
	near.position=Vector3(0,.25,-.35)
	near.light_color=Color("ffdca8")
	near.light_energy=.9
	near.omni_range=2.6

## Alternate limbs, two rungs at a time: one holds while the other goes.
func rung(which:int)->float:
	var s:=(down/RUNG+which)*.5
	return -RUNG*2.*(floorf(s)+smoothstep(.45,1.,s-floorf(s)))+RUNG*which+down

func _walk(dt:float,ground:Vector3,_will:={}):
	if not climbing:
		super(dt,ground)
		return
	for i in 2:
		feet[i].u=1.
		feet[i].yaw=0.
		feet[i].at=Vector3(LADDER.x+(i*2-1)*.11,rung(i)+.30,LADDER.z+.13)

func climb(dt:float,look_down:float):
	if not climbing:
		climbing=true
		body_yaw=0.
	var hold:={}
	for i in 2:hold[i*2-1]={"aim":Vector3(LADDER.x+(i*2-1)*.17,rung(1-i)+1.46,LADDER.z),"raise":1.,"grip":1.}
	step(dt,Vector3(LADDER.x+.02*sin(down/RUNG*PI),STAND+.16,LADDER.z+.46),0.,look_down,{"hands":hold})

func step(dt:float,eye:Vector3,yaw:float,pitch:float,will:={}):
	super(dt,eye,yaw,pitch,will)
	hat.transform=_pose("Head")*rests["Head"].affine_inverse()
