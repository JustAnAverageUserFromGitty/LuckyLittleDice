extends RefCounted
## Whoever this house belongs to (F032). An eye at the round window, and one hand that puts things back where they go.
## Never more than that is seen. It isn't angry. It is tidying.
const LongHand:=preload("res://scripts/rooms/long_hand.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const S:=6.4                                    # how much bigger the hand is than one that would fit him
const EYE_R:=.50
var room
var place
var view:Node
var eye:Node3D
var eye_m:ShaderMaterial
var lid_k:=1.                                   # 1 shut
var lid_to:=1.
var lid_v:=0.
var glance:=Vector2.ZERO
var home:Node3D                                 # a space S times too big, for the hand
var paw
var keys:=[]                                    # [t, where the palm is, where the fingers point, the back of it, {finger: point}, open]
var from:=0.
var here:=Transform3D()
var hits:={}
var landed:=Callable()                          # (finger, point)

func _init(r):
	room=r
	place=r.place
	view=r.view
	_eye()
	_paw()

# ---------------------------------------------------------------- the eye

func _eye():
	eye=place.kit.node(view,place.ROUND+Vector3(0,-.02,-EYE_R-.045))
	eye_m=place._skin(4,9.,.16)
	var ball:=SphereMesh.new()
	ball.radius=EYE_R
	ball.height=EYE_R*2.
	ball.radial_segments=72
	ball.rings=44
	Forms.put(eye,ball,eye_m)
	# painted hair would do for a doll of this size. These are bristles.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r:=RandomNumberGenerator.new()
	r.seed=6
	for i in 74:
		var w:=lerpf(-1.15,1.15,(i+r.randf_range(-.3,.3))/73.)
		var up:=.695
		var root:=Vector3(sin(w)*cos(up),sin(up),cos(w)*cos(up))
		var out:=(root+Vector3(sin(w)*.25+r.randf_range(-.08,.08),-.75,.0)).normalized()
		var side:=out.cross(root).normalized()
		var long_:=r.randf_range(.085,.125)
		var pts:=[]
		for k in 5:
			var u:=k/4.
			pts.append(root*EYE_R*.995+out*long_*u+root*.045*u*u)
		for k in 4:
			var a:=.0042*(1.-k/4.2)
			var b:=.0042*(1.-(k+1)/4.2)
			for v in [pts[k]-side*a,pts[k]+side*a,pts[k+1]+side*b,pts[k]-side*a,pts[k+1]+side*b,pts[k+1]-side*b]:
				st.set_normal(root)
				st.add_vertex(v)
	var hair:StandardMaterial3D=place.kit.plain("0b0706",.4).duplicate()
	hair.cull_mode=BaseMaterial3D.CULL_DISABLED
	Forms.put(eye,st.commit(),hair)
	for m in eye.get_children():m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eye.visible=false

func _look(dt:float):
	if not eye.visible:return
	# lead turns it, not muscle: it falls open, goes past, and rocks
	lid_v+=((lid_to-lid_k)*620.-lid_v*15.)*dt
	lid_k+=lid_v*dt
	if lid_k>1.:
		lid_k=1.
		lid_v=0.
	eye.basis=Basis(Vector3.UP,glance.x)*Basis(Vector3.RIGHT,1.22*lid_k-glance.y*(1.-lid_k))

# ---------------------------------------------------------------- the hand

func _paw():
	home=place.kit.node(view,Vector3.ZERO)
	home.scale=Vector3.ONE*S
	paw=LongHand.new()
	home.add_child(paw)
	paw.make(-1)
	paw.stiff=.62
	for m in paw.model.find_children("*","MeshInstance3D",true,false):m.material_override=place._skin(5,S)
	# a ball in every joint, and the dark where it sits
	var dark:StandardMaterial3D=place.kit.plain("120d0b",.9)
	var china:ShaderMaterial=place._skin(5,S)
	for f in 5:
		for k in 3:
			var b:=BoneAttachment3D.new()
			paw.bones.add_child(b)
			b.bone_name=LongHand.NAMES[f]+str(k)
			var ball:=SphereMesh.new()
			ball.radius=LongHand.PAD[k]*(1.42 if k==0 else 1.30)
			ball.height=ball.radius*2.
			ball.radial_segments=24
			ball.rings=14
			Forms.put(b,ball,china)
			var ring:=TorusMesh.new()
			ring.inner_radius=LongHand.PAD[k]*.96
			ring.outer_radius=LongHand.PAD[k]*1.16
			ring.rings=24
			ring.ring_segments=8
			for y in [-.0062,.0062]:Forms.put(b,ring,dark,Vector3(0,y*(1.-.15*k),0))
	# where the arm goes into a sleeve: June's doll has the same dress
	var arm_:=BoneAttachment3D.new()
	paw.bones.add_child(arm_)
	arm_.bone_name="forearm"
	var prof:=[]
	for i in 15:
		var u:=i/14.
		prof.append(Vector2(lerpf(.0235,.060,smoothstep(0.,.16,u))-.012*smoothstep(.2,.6,u)+.03*smoothstep(.6,1.,u),.022+.62*u))
	var blue:StandardMaterial3D=place.tex("rough_linen","3c4a63",9.,1.,false)
	blue.cull_mode=BaseMaterial3D.CULL_DISABLED
	place.kit.turned(arm_,prof,blue,Vector3.ZERO,Vector3.ZERO,36)
	var white:StandardMaterial3D=place.tex("rough_linen","cfc7b4",14.,1.,false)
	white.cull_mode=BaseMaterial3D.CULL_DISABLED
	Forms.put(arm_,_ruffle(),white)
	place.kit.turned(arm_,[Vector2(.0225,.034),Vector2(.0262,.030),Vector2(.0262,.022),Vector2(.0225,.018)],blue,Vector3.ZERO,Vector3.ZERO,36)
	home.visible=false

## Gathered at the wrist, and in folds from there on.
func _ruffle()->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n:=192
	var rows:=9
	var at:=func(i:int,j:int)->Vector3:
		var a:=TAU*i/n
		var v:=float(j)/rows
		var fold_:=sin(a*13.+.6*sin(a*3.))
		var r:=lerpf(.0232,.0475,pow(v,.75))+.0062*v*fold_
		return Vector3(cos(a)*r,.024-.036*v+.0035*v*fold_-.0022*absf(sin(a*39.))*smoothstep(.75,1.,v),sin(a)*r)
	for j in rows:
		for i in n:
			for q in [[0,0],[1,1],[0,1],[0,0],[1,0],[1,1]]:
				st.set_uv(Vector2(float(i+q[0])/n*3.,(j+q[1])/float(rows)*.3))
				st.add_vertex(at.call(i+q[0],j+q[1]))
	st.index()
	st.generate_normals()
	return st.commit()

static func way(tips:Vector3,top:Vector3)->Basis:
	tips=tips.normalized()
	top=top.slide(tips).normalized()
	return Basis(top.cross(-tips),top,-tips)

## Follows `keys` from the moment play() was called. Between two of them it moves as a hand does, slow at both ends.
func play(all:Array,t:float):
	keys=all
	from=t
	hits.clear()
	home.visible=true

func over(t:float)->bool:return keys.is_empty() or t-from>keys[-1][0]

func _hand(dt:float,t:float):
	if not home.visible or keys.is_empty():return
	var u:=t-from
	var i:=0
	while i<keys.size()-2 and u>keys[i+1][0]:i+=1
	var a:Array=keys[i]
	var b:Array=keys[mini(i+1,keys.size()-1)]
	var k:=smoothstep(0.,1.,clampf((u-a[0])/maxf(.01,b[0]-a[0]),0.,1.))
	var how:=way(a[2],a[3]).slerp(way(b[2],b[3]),k)
	var at:Vector3=(a[1] as Vector3).lerp(b[1],k)+Vector3(0,.012*sin(t*1.3),.012*sin(t*.9+1.))
	here=Transform3D(how,at)
	var tips:={}
	for f in 5:
		var pa=a[4].get(f)
		var pb=b[4].get(f)
		if pa==null and pb==null:continue
		# each finger a little after the one before it
		var late:=clampf((u-a[0])/maxf(.01,b[0]-a[0])*1.35-.35*[.0,.33,.66,1.,.2][f],0.,1.)
		var w:=smoothstep(0.,1.,late)
		if pa==null:
			if w<.25:continue
			pa=pb+Vector3(0,.35,0)
		if pb==null:
			if w>.75:continue
			pb=pa+Vector3(0,.35,0)
		var p:Vector3=(pa as Vector3).lerp(pb,w)
		if not (pa as Vector3).is_equal_approx(pb):p.y+=.16*sin(PI*w)
		if b[4].get(f)!=null and w>.985 and not hits.has([i,f]):
			hits[[i,f]]=true
			if landed.is_valid() and not (a[4].get(f)!=null and (a[4][f] as Vector3).distance_to(b[4][f])<.05):landed.call(f,b[4][f])
		tips[f]=paw.tip(Transform3D(how,at/S),f,p/S)
	paw.step(dt,lerpf(a[5],b[5],k),tips)
	var shoulder:=at+Vector3(-.62,.78,.06).normalized()*4.35
	paw.reach(Transform3D(how,at/S),shoulder/S,Vector3(-.3,.2,1.))

func frame(dt:float,t:float):
	_look(minf(dt,.034))
	_hand(dt,t)
