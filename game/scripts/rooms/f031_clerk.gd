extends RefCounted
## The clerk of the shop (F031), and everybody else in there who is made of plastic. They are the same people as in the other rooms
## (people.gd, one rig), in a shell, and without what makes a person: no breath, no weight going from foot to foot, no glance.
## A person moves in curves, starting and stopping softly. This one has motors: it goes at one speed, stops at once, and trembles for a moment.
const People:=preload("res://scripts/rooms/people.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const SHELL:=preload("res://scripts/rooms/f031_plastic.gdshader")
var view:Node
var who
var heard:=Callable()                         # heard(kind, where): a motor starts, a joint, a foot
var head_to:=Vector3.ZERO                     # x forward and down, y to its left, z tilt; radians
var head:=Vector3.ZERO
var head_speed:=2.6
var arms:={}                                  # side -> {from, to, at, secs, grip, now}      side 1 its left hand, -1 its right one
var key_:Node3D
const KEY_RESTS:=.53
var slack:=0.                                 # 1: run down
var lean_to:=0.
var height:=0.
var _stopped:=-9.
var _moving:=false
var t:=0.

func _init(v:Node):view=v

## A shell over somebody: skin, no hair, seams at the neck and the wrists.
static func shell(p,tone:String,worn:=.5):
	for m in p.find_children("*","MeshInstance3D",true,false):
		var kind:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else str(m.name)
		if kind in ["skin","skin_l"]:
			var s:=ShaderMaterial.new()
			s.shader=SHELL
			s.set_shader_parameter("tone",Color(tone))
			s.set_shader_parameter("worn",worn)
			m.material_override=s
		elif kind=="hair":m.hide()
	for q in [["neck_01","Head",.45,.0595],["hand_l","middle_01_l",.02,.0285],["hand_r","middle_01_r",.02,.0285]]:
		var a:Vector3=p.bones.get_bone_global_rest(p._id[q[0]]).origin
		var b:Vector3=p.bones.get_bone_global_rest(p._id[q[1]]).origin
		var up:=(b-a).normalized()
		var x:=up.cross(Vector3.BACK).normalized() if absf(up.z)<.9 else up.cross(Vector3.RIGHT).normalized()
		var r:float=q[3]
		var on:=Transform3D(Basis(x,up,x.cross(up)),a.lerp(b,q[2]))
		pin(p,q[0],on,Forms.pipe(_around(p,on,r),.0022,5),Forms.stuff("1c1814",.9))

## Round this neck, or this wrist: where the skin of just this one is. Nobody has the same, and a ring that is too wide floats beside it.
static func _around(p,on:Transform3D,r:float)->Array:
	var far:=[]
	far.resize(18)
	far.fill(0.)
	var into:=on.affine_inverse()
	var from:=on.origin
	for m in p.find_children("*","MeshInstance3D",true,false):
		var kind:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else str(m.name)
		if not kind in ["skin","skin_l"]:continue
		for v:Vector3 in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			if absf(v.y-from.y)>.05 or absf(v.x-from.x)>.09:continue
			var q:=into*v
			if absf(q.y)>.009:continue
			var w:=Vector2(q.x,q.z).length()
			if w<r*1.35:
				var i:=int(fposmod(atan2(q.z,q.x)/TAU+.5/18.,1.)*18.)%18
				far[i]=maxf(far[i],w)
	var out:=[]
	for i in 19:
		var k:=i%18
		var w:float=far[k]
		if w==0.:w=maxf(far[(k+1)%18],far[(k+17)%18])
		if w==0.:w=r*.93
		out.append(Vector3(cos(k*TAU/18.),0,sin(k*TAU/18.))*w)
	return out

## Something fixed to a bone, given where it is on the resting body.
static func pin(p,bone:String,at:Transform3D,mesh:Mesh,mat:Material)->Node3D:
	var b:=BoneAttachment3D.new()
	p.bones.add_child(b)
	b.bone_name=bone
	var m:=MeshInstance3D.new()
	m.mesh=mesh
	m.material_override=mat
	b.add_child(m)
	m.transform=p.bones.get_bone_global_rest(p._id[bone]).affine_inverse()*at
	return m

func make():
	who=People.new()
	view.add_child(who)
	who.make("man_shirt",{"seed":3,"top":"#59645a","bottom":"#1f2328","shoes":"#14110e","restless":0.})
	shell(who,"cdb196",.75)
	_still(who)
	# a name tag, and the key that winds it
	pin(who,"spine_03",Transform3D(Basis(Vector3.RIGHT,-.12),Vector3(-.085,1.335,.128)),Forms.block(Vector3(.062,.020,.004),.002),Forms.stuff("b89b52",.3,.8))
	var back:Vector3=Vector3(0,1.22,-.128)
	pin(who,"spine_02",Transform3D(Basis(Vector3.RIGHT,PI*.5),back),Forms.pipe([Vector3(0,-.02,0),Vector3(0,.006,0)],.016,12),Forms.stuff("8a7440",.35,.85))
	var b:=BoneAttachment3D.new()
	who.bones.add_child(b)
	b.bone_name="spine_02"
	key_=Node3D.new()                          # it stands a little askew, as a right hand left it
	b.add_child(key_)
	key_.transform=who.bones.get_bone_global_rest(who._id.spine_02).affine_inverse()*Transform3D(Basis(Vector3.BACK,KEY_RESTS),back)
	var brass:=Forms.stuff("a88b45",.3,.85)
	Forms.put(key_,Forms.pipe([Vector3(0,0,.01),Vector3(0,0,-.040)],.006,8),brass)
	Forms.put(key_,Forms.block(Vector3(.004,.050,.026),.001),brass).position=Vector3(0,0,-.054)
	for s in [-1,1]:Forms.put(key_,Forms.pipe([Vector3(0,0,-.038),Vector3(0,s*.012,-.040),Vector3(0,s*.027,-.045),Vector3(0,s*.032,-.056),Vector3(0,s*.025,-.068),Vector3(0,s*.011,-.069),Vector3(0,0,-.060),Vector3(0,0,-.038)],.0045,8),brass)        # flat, on edge: it is held between thumb and fingers

static func _still(p):
	p.calm=0.
	p.rate=1.
	p.turning=false
	p.heed=1.
	p.player.speed_scale=0.

func stand(at:Vector3,yaw:float):
	who.position=at
	height=at.y
	who.rotation.y=yaw
	who.there=true
	who.velocity=0.
	who.planted.clear()
	who.steps_.clear()

## On the spot, at one speed, like something on a turntable.
var turn_to:=INF
var turn_speed:=2.3
func turn(yaw:float,fast:=2.3):
	turn_to=yaw
	turn_speed=fast
	if heard.is_valid():heard.call("servo_long",who.global_position+Vector3(0,1.,0))

func eyes()->Vector3:return who.head()

## Turn the head to a place: how far that is, seen from its own chest. It has no neck that would stop it.
func toward(p:Vector3)->Vector3:
	var d:Vector3=who.global_basis.orthonormalized().inverse()*(p-(who.global_position+Vector3(0,1.58,0)))
	return Vector3(-atan2(d.y,Vector2(d.x,d.z).length()),atan2(d.x,d.z),0)

## It goes over like a board, stiff, about the tips of its shoes. k: 0 standing, 1 flat on its face.
## Nothing of it bends while it falls. Afterwards only what is asked for: the head comes up (up), and one arm goes out (out: world, or null).
var _board:=[]
func falls(toe:Vector3,yaw:float,k:float,up:=0.,round_:=0.,out=null,grip:=.2):
	var b=who.bones
	if _board.is_empty():
		for i in b.get_bone_count():_board.append(b.get_bone_pose_rotation(i))
	else:
		for i in _board.size():b.set_bone_pose_rotation(i,_board[i])
	var a:=(PI*.5+.035)*k
	var f:=Basis(Vector3.UP,yaw)
	who.global_transform=Transform3D(f*Basis(Vector3.RIGHT,a),toe+Vector3(0,.175*sin(a),0)-f.z*.175*cos(a))
	if up!=0. or round_!=0.:
		who._turn("neck_01",Vector3(-.5*up,round_*.4,0))
		who._turn("Head",Vector3(-.62*up,round_*.6,.12*up))
	if out!=null:who._limb(["upperarm_","lowerarm_","hand_"],-1,{"at":out,"w":1.,"grip":grip},Vector3(-1.,.3,.2))

## A hand goes somewhere in a straight line and at one speed. at: world, or local to it with `own`.
func arm(side:int,at:Transform3D,secs:=.7,grip:=.3,own:=false):
	var now:Dictionary=arms.get(side,{})
	arms[side]={"from":now.get("now",_side_of(side)),"to":(at if own else who.global_transform.affine_inverse()*at),"at":t,"secs":maxf(secs,.001),"grip":grip,"was":now.get("g",.3)}
	if secs>.1 and heard.is_valid():heard.call("servo",who.global_position+Vector3(0,1.2,0))

## Hanging down beside it.
static func _side_of(side:int)->Transform3D:return palm(Vector3(side*.235,.80,.03),Vector3(0,-1,.08),Vector3(side,0,0))

## Held exactly there, this picture (the parcel leads its hands).
func hold(side:int,at:Transform3D,grip:float):
	arms[side]={"now":who.global_transform.affine_inverse()*at,"g":grip,"fixed":true}

func drop(side:int,secs:=.8):arm(side,_side_of(side),secs,.28,true)

func step(dt:float,moving:=true):
	t+=dt
	if not who.there:turn_to=INF
	if turn_to<INF:
		var off:=angle_difference(who.rotation.y,turn_to)
		who.rotation.y+=clampf(off,-dt*turn_speed,dt*turn_speed)
		# Its feet go round with it: nobody ever taught it to step.
		who.steps_.clear()
		for s in [1,-1]:
			var h:Transform3D=who._home(s,who.rotation.y)
			who.planted[s]={"at":h,"from":h,"yaw":who.rotation.y,"was":who.rotation.y,"to":who.rotation.y,"u":1.}
		if absf(off)<.004:
			turn_to=INF
			if heard.is_valid():heard.call("settle",who.global_position+Vector3(0,.3,0))
	var d:=head_to-head
	var far:=d.length()
	if far>.004:
		if not _moving and far>.05 and heard.is_valid():heard.call("servo" if far<1.2 else "servo_long",eyes())
		_moving=true
		head+=d*minf(1.,head_speed*dt/far)
		if (head_to-head).length()<=.004:
			_stopped=t
			_moving=false
			if heard.is_valid() and far>.0:heard.call("settle",eyes())
	var after:=t-_stopped
	var shiver:=.030*exp(-after*11.)*sin(after*64.) if after<.6 else 0.
	who.watch=who.global_position+who.global_basis.z*6.+Vector3(0,1.58,0)
	who._seen=who.watch
	who.nod=head+Vector3(shiver+.34*slack,shiver*.6,.10*slack)
	who.lean=Vector3(lean_to+.10*slack,0,who.lean.z if who.velocity>.2 else 0.)
	for side in arms:
		var a:Dictionary=arms[side]
		if not a.has("fixed"):
			var k:=clampf((t-a.at)/a.secs,0.,1.)
			a.now=a.from.interpolate_with(a.to,k)
			a.g=lerpf(a.was,a.grip,smoothstep(.75,1.,k))
			if k<1.:a.now.origin+=Vector3(0,.05*sin(PI*k),0)
			else:
				var w:float=t-a.at-a.secs
				if w<.5:a.now.origin+=Vector3(0,.0035,.002)*exp(-w*12.)*sin(w*70.)
		var g:Transform3D=a.now
		if slack>0.:g.origin+=Vector3(0,-.05*slack,0)
		who.hands[side]={"local":g,"grip":a.g,"w":1.,"pole":Vector3(.75*side,-.8,-.4)}
	if who.clip=="Idle":who.player.speed_scale=0.
	who.global_position.y=height
	who.step(dt,moving)
	if who.stepped and heard.is_valid():heard.call("step",who.global_position)

## From the contact point of the palm: f along the fingers, b out of the back of the hand.
static func palm(at:Vector3,f:Vector3,b:Vector3)->Transform3D:
	f=f.normalized()
	b=b.slide(f).normalized()
	return Transform3D(Basis(b.cross(-f),b,-f),at-f*.085+b*.028)

# ---------------------------------------------------------------- the others

## One who only stands there. pose: {side: [place, along the fingers, back of the hand, grip]}, in its own space.
static func dummy(v:Node,kind:String,how:Dictionary,at:Vector3,yaw:float,pose:Dictionary,turn:=Vector3.ZERO,tone:="cdb196"):
	var p=People.new()
	v.add_child(p)
	how.restless=0.
	p.make(kind,how)
	shell(p,tone,how.get("worn",.45))
	_still(p)
	p.position=at
	p.rotation.y=yaw
	set_pose(p,pose)
	p.nod=turn
	settle(p)
	return p

static func set_pose(p,pose:Dictionary):
	p.hands.clear()
	for side in [-1,1]:
		var q:Array=pose.get(side,[Vector3(side*.215,.84,.02),Vector3(0,-1,.12),Vector3(side,0,0),.24])
		p.hands[side]={"local":palm(q[0],q[1],q[2]),"grip":q[3],"w":1.,"pole":Vector3(.75*side,-.8,-.4)}

## Stand still for good. One picture's work now, and none afterwards.
static func settle(p,n:=7):
	p.watch=p.global_position+p.global_basis.z*6.+Vector3(0,1.58*p.look.get("size",1.),0)
	p._seen=p.watch
	for i in n:p.step(.12,false)

## A coat with nobody in it, on its hanger. at: where the hanger hangs on the rail.
static func coat(v:Node,at:Vector3,yaw:float,tone:String,kind:="man_coat"):
	var p=People.new()
	v.add_child(p)
	p.make(kind,{"coat":tone,"top":tone,"restless":0.,"seed":hash(tone)})
	for m in p.find_children("*","MeshInstance3D",true,false):
		var part:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else str(m.name)
		if not part in (["coat","coat_tail"] if kind=="man_coat" else ["top","skirt"]):m.hide()
	_still(p)
	p.position=at-Vector3(0,1.53,0)
	p.rotation.y=yaw
	p.hands.clear()
	for side in [-1,1]:p.hands[side]={"local":palm(Vector3(side*.17,.80,.02),Vector3(0,-1,.02),Vector3(side,0,0)),"grip":.3,"w":1.}
	settle(p,3)
	var wire:=Forms.stuff("9a9a98",.35,.8)
	Forms.put(p,Forms.pipe([Vector3(0,1.42,0),Vector3(0,1.50,0),Vector3(.0,1.525,.018),Vector3(0,1.545,.0),Vector3(0,1.53,-.018)],.0022,5),wire)
	Forms.put(p,Forms.pipe([Vector3(-.17,1.385,0),Vector3(0,1.425,0),Vector3(.17,1.385,0)],.008,6),Forms.stuff("6b5236",.7))
	return p
