extends Node3D
## The sideshow stall in the arcade: five clown heads on posts that turn from side to side with their mouths open, and one puts a ball in.
##   sweep(true)    the drum behind them runs: left, right, left, all of them in step
##   stop_at(eye)   and it stops. All five of them are turned to him
## Nothing about them can move but the post they stand on. docs/scare-notes-by-fear.md
const Forms:=preload("res://scripts/rooms/forms.gd")
const PAINT:=preload("res://scripts/rooms/clown_head.gdshader")
const N:=5
const APART:=.40
const UP:=1.36
const SWING:=.85                                # as far as the pin on the drum lets them
const HAIR:=["7a2a18","234a52","8a6a1c","5a2444","2f5a2c"]
var posts:=[]
var want:=0.                                    # how fast the drum runs, 0 to 1
var runs:=0.
var drum:=0.
var held:=Vector3.INF
var yaw_:=[]
var bulb:StandardMaterial3D
var glow:=0.
var lamp:=OmniLight3D.new()
var hum:=0.

func sweep(on:bool):
	want=float(on)
	if on:held=Vector3.INF
func stop_at(eye:Vector3):
	want=0.
	runs=0.
	held=eye

func step(dt:float):
	runs=move_toward(runs,want,dt*.8)
	drum+=dt*runs
	for i in N:
		var to:=SWING*sin(drum*1.75)
		if held!=Vector3.INF:
			var q:Vector3=global_transform.affine_inverse()*held-posts[i].position
			to=clampf(atan2(q.x,q.z),-1.25,1.25)
			yaw_[i]=move_toward(yaw_[i],to,dt*7.5)
		elif runs>0.:yaw_[i]=to+.05*sin(i*3.)
		posts[i].rotation.y=yaw_[i]
		# on the stop they rock on their posts, as anything on a post does
		posts[i].rotation.x=.02*sin(drum*3.5+i)*runs
	glow=move_toward(glow,1. if want>0. or held!=Vector3.INF else 0.,dt*(6. if want>0. else .12))
	bulb.emission_energy_multiplier=1.7*glow*(.75+.25*sin(drum*9.))
	# one lamp under the roof has been left on for years, and it shivers
	hum+=dt
	var shiver:=1.-.55*smoothstep(.62,.9,sin(hum*1.7)*sin(hum*.61+1.))*(.5+.5*sin(hum*41.))
	lamp.light_energy=.34*shiver+.95*glow*(.8+.2*sin(drum*9.))

func _head()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var w:=88
	var h:=76
	for j in h+1:
		for i in w+1:
			var a:=TAU*i/w
			var b:=PI*j/h
			st.add_vertex(_skull(Vector3(sin(b)*sin(a),cos(b),sin(b)*cos(a))))
	for j in h:
		for i in w:
			var k:=j*(w+1)+i
			for v in [k,k+1,k+w+1,k+1,k+w+2,k+w+1]:st.add_index(v)
	st.generate_normals()
	return st.commit()

func _skull(d:Vector3)->Vector3:
	var v:=d*Vector3(.118,.158,.128)
	v.x*=1.-.22*pow(maxf(-d.y,0.),2.)
	if d.z>0.:
		var r:=Vector2(v.x/.060,(v.y+.062)/.050).length()
		var on:=smoothstep(0.,.3,d.z)
		v.z+=on*.012*exp(-pow((r-1.12)/.16,2.))                       # the lips
		v.z-=on*.105*(1.-smoothstep(.84,1.02,r))                       # and in between there is a hole
		v.z+=on*.010*exp(-(pow((absf(v.x)-.074)/.022,2.)+pow((v.y+.018)/.022,2.)))
		v.z-=on*.008*exp(-(pow((absf(v.x)-.040)/.024,2.)+pow((v.y-.040)/.030,2.)))
	return v

func _turned(rings:Array,sides:=36)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for q in rings:for i in sides:st.add_vertex(Vector3(sin(TAU*i/sides)*q.x,q.y,cos(TAU*i/sides)*q.x))
	for r in rings.size()-1:
		for i in sides:
			var j:=(i+1)%sides
			for k in [r*sides+i,(r+1)*sides+i,r*sides+j,r*sides+j,(r+1)*sides+i,(r+1)*sides+j]:st.add_index(k)
	st.generate_normals()
	return st.commit()

## A collar of folded, stiffened cloth.
func _ruff(m:Material)->MeshInstance3D:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=64
	for i in n:
		var pts:=[]
		for j:int in [i,i+1]:
			var a:=TAU*(j%n)/n
			var up:=.022*(1. if j%2==0 else -1.)
			var out:=.158*(.92+.10*sin((j%n)*2.3))
			pts.append(Vector3(sin(a)*.062,up*.4,cos(a)*.062))
			pts.append(Vector3(sin(a)*out,up-.012,cos(a)*out))
		for k in [0,2,1,2,3,1]:st.add_vertex(pts[k])
	st.generate_normals()
	return Forms.put(self,st.commit(),m)

func build():
	var rng:=RandomNumberGenerator.new()
	rng.seed=55
	var wide:=APART*N+.20
	var red:=Forms.stuff("6b1e20",.5,0.,"painted",1.3,.4)
	var cream:=Forms.stuff("a8987a",.55,0.,"painted",1.3,.4)
	var dark:=Forms.stuff("1c1518",.8)
	var iron:=Forms.stuff("6d6a66",.38,.8)
	var wood:=Forms.stuff("4a3527",.7,0.,"planks",.8)
	# the counter: striped boards below, a trough where the balls come out again, a shelf over them
	Forms.put(self,Forms.block(Vector3(wide,.90,.50),.012),dark,Vector3(0,.45,.27))
	var slats:=11
	for i in slats:Forms.put(self,Forms.block(Vector3(wide/slats-.006,.84,.022),.005),red if i%2==0 else cream,Vector3((i-(slats-1)*.5)*wide/slats,.47,.531))
	Forms.put(self,Forms.block(Vector3(wide+.06,.045,.60),.014),wood,Vector3(0,.925,.28))
	for q in [[.555,.085],[.43,.05]]:Forms.put(self,Forms.block(Vector3(wide-.04,q[1],.020),.006),wood,Vector3(0,.948+q[1]*.5,q[0]))
	for s in [-1,1]:
		Forms.put(self,Forms.block(Vector3(.07,2.12,.52),.012),red,Vector3(s*(wide*.5+.005),1.06,.27))
		Forms.put(self,Forms.block(Vector3(.012,.60,.36),.004),cream,Vector3(s*(wide*.5+.043),1.45,.27))
	Forms.put(self,Forms.block(Vector3(wide,1.24,.030),.006),Forms.stuff("2c3d42",.75,0.,"painted",1.,.5),Vector3(0,1.56,.030))
	# the roof board with the lamps, and what it says
	Forms.put(self,Forms.block(Vector3(wide+.14,.34,.05),.014),red,Vector3(0,2.20,.545))
	Forms.put(self,Forms.block(Vector3(wide+.08,.030,.56),.008),dark,Vector3(0,2.045,.27))
	lamp.light_color=Color("ffc27a")
	lamp.position=Vector3(0,1.96,.62)
	lamp.omni_range=1.9
	lamp.omni_attenuation=1.1
	lamp.light_energy=.34
	add_child(lamp)
	bulb=Forms.stuff("e2cfa0",.3)
	bulb.emission_enabled=true
	bulb.emission=Color("ffb45a")
	bulb.emission_energy_multiplier=0.
	var ball:=SphereMesh.new()
	ball.radius=.5
	ball.height=1.
	ball.radial_segments=16
	ball.rings=9
	var nb:=15
	for i in nb:
		for y in [2.06,2.345]:
			if (i*7+int(y))%9==0:continue                       # some are missing
			Forms.put(self,ball,bulb,Vector3((i-(nb-1)*.5)*wide/nb,y,.575)).scale=Vector3.ONE*.026
	var says:=Label3D.new()
	says.text="MAKE THEM LAUGH"
	says.font=load("res://fonts/PixelifySans.ttf") if ResourceLoader.exists("res://fonts/PixelifySans.ttf") else null
	says.font_size=96
	says.pixel_size=.00175
	says.modulate=Color("cdb98c")
	says.outline_size=0
	says.shaded=true
	says.position=Vector3(0,2.205,.572)
	add_child(says)
	# five of them
	var paint:=ShaderMaterial.new()
	paint.shader=PAINT
	paint.set_shader_parameter("hair",PackedColorArray(HAIR.map(func(q):return Color(q).darkened(.35))))
	var skull:=_head()
	var nose:=Forms.stuff("7c1512",.18)
	var curl:=TorusMesh.new()
	curl.inner_radius=.0065
	curl.outer_radius=.0125
	curl.rings=8
	curl.ring_segments=4
	for i in N:
		var post:=Node3D.new()
		add_child(post)
		post.position=Vector3((i-(N-1)*.5)*APART,UP,.27)
		posts.append(post)
		yaw_.append([.42,-.30,.12,-.62,.25][i])
		var own_:=paint.duplicate()                                  # so that the paint knows which head this is
		own_.set_shader_parameter("who",float(i))
		Forms.put(post,skull,own_)
		Forms.put(post,ball,nose,Vector3(0,.002,.139)).scale=Vector3(.050,.048,.046)
		Forms.put(post,_turned([Vector2(.050,-.40),Vector2(.050,-.17),Vector2(.066,-.12)]),cream)
		Forms.put(post,_turned([Vector2(.10,-.425),Vector2(.105,-.41),Vector2(.105,-.395),Vector2(.05,-.385)]),iron)
		var cloth:=Forms.stuff(["8b7f63","6f2a2c","7a7460","2f4c55","857a5e"][i],.95)
		cloth.cull_mode=BaseMaterial3D.CULL_DISABLED
		var ruff:=_ruff(cloth)
		ruff.reparent(post,false)
		ruff.position=Vector3(0,-.150,0)
		# a cone of tin on the head, dented, with a ball of wool on it
		var hat:=Node3D.new()
		post.add_child(hat)
		hat.position=Vector3(.012*sin(i*4.),.112,-.012)
		hat.rotation=Vector3(-.10,0,[.10,-.16,.05,.20,-.08][i])
		var tone:String=["2f4c55","8a6a1c","6b1e20","2f5a2c","5a2444"][i]
		Forms.put(hat,_turned([Vector2(.094,0),Vector2(.088,.012),Vector2(.050,.105),Vector2(.006,.205)]),Forms.stuff(tone,.35,.2,"painted",3.,.5))
		var wool:=Forms.stuff(HAIR[i],1.)
		Forms.put(hat,ball,wool,Vector3(0,.212,0)).scale=Vector3.ONE*.036
		Forms.put(hat,ball,wool,Vector3(0,.075,.074)).scale=Vector3.ONE*.030
		# hair at the sides: rings of it
		var many:=MultiMesh.new()
		many.transform_format=MultiMesh.TRANSFORM_3D
		many.mesh=curl
		many.instance_count=2*210
		for k in 2*210:
			var s:=-1. if k<210 else 1.
			var d:=Vector3(rng.randfn(),rng.randfn(),rng.randfn()).normalized()
			var bald:=1. if rng.randf()>.10+.10*i*float(s>0.) else 0.
			many.set_instance_transform(k,Transform3D(Basis.from_euler(Vector3(rng.randf(),rng.randf(),rng.randf())*TAU).scaled(Vector3.ONE*maxf(bald,.001)*rng.randf_range(.8,1.5)),
				Vector3(s*.122,.035,-.020)+d*Vector3(.036,.062,.050)*rng.randf_range(.75,1.1)))
		var tuft:=MultiMeshInstance3D.new()
		tuft.multimesh=many
		tuft.material_override=wool
		post.add_child(tuft)
	# wooden balls in the trough, one on the floor, and one that never came out again
	var worn:=Forms.stuff("a58c62",.5,0.,"planks",4.,.3)
	for q in [Vector3(-.71,.970,.49),Vector3(-.655,.970,.50),Vector3(-.12,.970,.485),Vector3(.33,.970,.495),Vector3(.86,.970,.49),Vector3(.44,.023,.74)]:Forms.put(self,ball,worn,q).scale=Vector3.ONE*.044
	Forms.put(posts[3],ball,worn,Vector3(.012,-.088,.066)).scale=Vector3.ONE*.044
	# numbers under them, for whoever is asked to choose one
	for i in N:
		var n:=Label3D.new()
		n.text=str(i+1)
		n.font=says.font
		n.font_size=64
		n.pixel_size=.0014
		n.modulate=Color("2a1b16")
		n.outline_size=0
		n.shaded=true
		n.position=Vector3((i-(N-1)*.5)*APART,.79,.5435)
		add_child(n)
