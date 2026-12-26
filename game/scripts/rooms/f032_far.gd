extends RefCounted
## The other half of the loft (F032), behind the shelf with the dolls. June's little house hasn't got it: hers ends at that wall.
## One sees into it over the shelf from the first minute. The way in is low, and June's three boxes stand in front of it.
## Sixty more of them sit in there along both sides. When he looks away and back again, they are all looking at him.
const LONG:=7.2
const WAY:=Vector2(.04,1.20)                    # the opening under the shelf, from x to x
const LOW:=.98                                  # and how high it is
const EYE:=.76                                  # his eyes, on hands and knees
var r
var place
var who:=[]
var mm:={}
var next:=0
var was_in:=false
var said:=false
var turned:=0                                   # tests: how many heads have turned, all of them unseen

func _init(room):
	r=room
	place=r.place

func inside()->bool:return r.cam.position.z>.35

## May he go in? Not before the boxes are gone, and not when they are after him.
func open_()->bool:return inside() or r.put_n>=3 and r.phase in ["chore","carry","puzzle","window"]

func build():
	var kit=place.kit
	var n:Node3D=kit.node(r.view,Vector3.ZERO)
	var wide:float=place.WIDE
	var knee:float=place.KNEE
	var top:float=place.TOP_
	var floor_:ShaderMaterial=place.wood("old_wood_floor","a08e78",Vector3(0,0,1),.46,false,.8)
	var under:ShaderMaterial=place.wood("rough_wood","8a7864",Vector3(0,0,1),.7,true)
	var post_:ShaderMaterial=place.wood("rough_wood","9a8469",Vector3(0,1,0),.8,true)
	var deal:ShaderMaterial=place.wood("old_planks_02","a8937a",Vector3(0,0,1),.42,true)
	var stand:ShaderMaterial=place.wood("old_planks_02","9c8870",Vector3(0,1,0),.42,true)
	kit.box(n,Vector3(0,-.014,LONG*.5),Vector3(wide*2.,.028,LONG),floor_)
	# what is left of the wall between the two halves: boards up to the shelf, and a gap in them
	for q in [[-wide,WAY.x,0.,1.04],[WAY.y,wide,0.,1.04],[WAY.x,WAY.y,LOW,1.04]]:kit.box(n,Vector3((q[0]+q[1])*.5,(q[2]+q[3])*.5,.012),Vector3(q[1]-q[0],q[3]-q[2],.024),stand)
	for x in WAY:kit.box(n,Vector3(x,LOW*.5,.0),Vector3(.05,LOW,.07),post_,.003)
	var a:=atan2(top-knee,wide)
	var long_:=Vector2(wide,top-knee).length()
	for s in [-1.,1.]:
		kit.box(n,Vector3(s*(wide+.012),knee*.5,LONG*.5),Vector3(.024,knee+.1,LONG),deal)
		kit.box(n,Vector3(s*(wide-.05),knee-.03,LONG*.5),Vector3(.10,.08,LONG),under)
		var way:=Vector3(s*cos(a),-sin(a),0)
		var out:=Vector3(s*sin(a),cos(a),0)
		var ridge:=Vector3(0,top,0)
		kit.box(n,ridge+way*long_*.5+out*.075+Vector3(0,0,LONG*.5),Vector3(long_+.05,.022,LONG+.04),place._slant(s,"old_planks_02","9a866d",.42,true),0.,Vector3(0,0,-s*a))
		for i in 12:
			kit.box(n,Vector3(s*(wide-.045),knee*.5,.30+.616*i),Vector3(.07,knee,.055),post_)
			kit.box(n,ridge+way*(long_*.5+.02)+out*.005+Vector3(0,0,.30+.616*i),Vector3(long_,.115,.052),place._slant(s,"rough_wood","98826a",.8,false),.003,Vector3(0,0,-s*a))
		# a plank on blocks, for those who have no room on the floor
		kit.box(n,Vector3(s*1.42,.330,3.85),Vector3(.30,.024,5.3),deal,.003)
		for z in [1.4,3.0,4.7,6.3]:kit.box(n,Vector3(s*1.42,.16,z),Vector3(.24,.32,.12),post_,.004)
	kit.box(n,Vector3(.03,top-.05,LONG*.5),Vector3(.05,.20,LONG),under)
	await r.breathe()
	# the far wall, and a window nobody has washed
	for q in [[-wide,-.30,0.,top],[.30,wide,0.,top],[-.30,.30,0.,1.25],[-.30,.30,1.85,top]]:_boards(n,q,stand)
	for x in [-1.25,-.62,.62,1.25]:kit.box(n,Vector3(x,place.slope(x)*.5,LONG-.045),Vector3(.055,place.slope(x)-.04,.07),post_)
	for y in [1.23,1.87]:kit.box(n,Vector3(0,y,LONG-.03),Vector3(.70,.05,.07),post_,.004)
	for x in [-.32,0.,.32]:kit.box(n,Vector3(x,1.55,LONG-.03),Vector3(.045 if x!=0. else .022,.64,.06),post_,.004)
	await kit.bake_all([n],r.breathe)
	var pane:MeshInstance3D=kit.box(r.view,Vector3(0,1.55,LONG+.02),Vector3(.62,.60,.004),place.pane_m)
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# what one puts in a loft, at the end where it is out of the way
	for q in [["old_bed_frame",Vector3(-1.30,0,6.55),PI*.5,.72],["wicker_basket_01",Vector3(1.05,0,6.60),.4,1.],["wooden_stool_01",Vector3(.62,0,6.78),.2,.9]]:
		if q[0]!="old_bed_frame":place.piece(q[0],"",q[1],q[2],q[3],r.view)
		await r.breathe()
	for q in [[Vector3(-1.05,.007,6.72),.2],[Vector3(-1.02,.332,6.70),-.15],[Vector3(-.62,.007,6.82),1.4],[Vector3(1.62,.007,.55),.1],[Vector3(-1.60,.007,.60),1.5]]:place.piece("cardboard_box_01","",q[0],q[1],1.,r.view)
	await r.breathe()
	# the moon on this side comes in through the dirt, and there is a little of it everywhere
	var moon:=SpotLight3D.new()
	r.view.add_child(moon)
	moon.look_at_from_position(Vector3(.9,4.3,12.6),Vector3(-.12,.05,3.6))
	moon.light_color=Color("8fb0dc")
	moon.spot_range=16.
	moon.spot_angle=7.
	moon.light_energy=7.
	moon.shadow_enabled=true
	var dim:=OmniLight3D.new()
	r.view.add_child(dim)
	dim.position=Vector3(0,1.9,5.4)
	dim.light_color=Color("7f95b4")
	dim.omni_range=5.5
	dim.light_energy=.30
	for q in [Rect2(-1.6,-.65,1.6+WAY.x,.77),Rect2(WAY.y,-.65,.5,.77),Rect2(-1.6,1.1,1.10,5.5),Rect2(.50,1.1,1.10,5.5),Rect2(-1.6,6.35,3.2,.8)]:r.solid.append(q)
	if not r.mild:await _dolls()

func _boards(n:Node3D,q:Array,m:Material):
	# upright boards, each as high as the roof lets it be
	var x:float=q[0]
	while x<q[1]-.002:
		var w:=minf(.20,q[1]-x)
		var high:=minf(q[3],place.slope(x+w*.5)+.03)
		if high>q[2]:place.kit.box(n,Vector3(x+w*.5,(q[2]+high)*.5,LONG+.012),Vector3(w,high-q[2],.024),m)
		x+=w

# ---------------------------------------------------------------- the ones who sit here

func _dolls():
	var box:Resource=load("res://assets/attic/doll_small.res")
	var ball:=SphereMesh.new()
	ball.radius=.0372*.4
	ball.height=.0744*.4
	ball.radial_segments=16
	ball.rings=10
	var dice:=RandomNumberGenerator.new()
	dice.seed=3207
	for s in [-1.,1.]:
		for i in 14:who.append({"p":Vector3(s*(1.31+dice.randf_range(-.02,.02)),.342,1.42+.37*i),"yaw":-s*PI*.5+dice.randf_range(-.15,.15),"how":1})
		for i in 13:who.append({"p":Vector3(s*(.86+dice.randf_range(-.05,.05)),0.,1.62+.385*i),"yaw":-s*PI*.5+dice.randf_range(-.25,.25),"how":2 if dice.randf()<.7 else 0})
	for i in 7:who.append({"p":Vector3(-.42+.14*i,0.,6.44+.10*(i%2)),"yaw":PI+dice.randf_range(-.1,.1),"how":0})
	for d in who:
		d.size=dice.randf_range(.54,.84)
		d.head=Vector2(dice.randf_range(-.25,.25),dice.randf_range(.10,.42))       # at first they look down, as things do that nobody plays with
		d.tilt=dice.randf_range(-.22,.22)
		d.bald=dice.randf()<.12
	for q in r.crowd.PARTS:
		var m:=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.use_custom_data=true
		m.mesh=ball if q[0].begins_with("Eye") else box.get_meta(q[0]+"1")
		m.instance_count=who.size()
		m.custom_aabb=AABB(Vector3(-2.3,-.2,0),Vector3(4.6,3.,LONG))
		var skin:ShaderMaterial=place._skin(q[1])
		skin.set_shader_parameter("many",true)
		var mi:=MultiMeshInstance3D.new()
		mi.multimesh=m
		mi.material_override=skin
		r.view.add_child(mi)
		mm[q[0]]=m
	for i in who.size():
		var c:=Color(dice.randf_range(.03,1.),dice.randf_range(.03,1.),dice.randf_range(.03,1.),dice.randf_range(.02,1.))
		for part in mm:mm[part].set_instance_custom_data(i,c)
		_lay(i)
	await r.breathe()

## As f032_crowd.gd lays its own
func _lay(i:int):
	var off:Transform3D=r.crowd.OFF
	var d:Dictionary=who[i]
	var s:float=d.size
	var down:float=[0.,-.068,-.088][d.how]*s
	var b:=Transform3D(Basis(Vector3.UP,d.yaw).scaled(Vector3.ONE*s),d.p+Vector3(0,down,0))
	mm.Dress.set_instance_transform(i,b)
	mm.Arms.set_instance_transform(i,b)
	mm.Legs.set_instance_transform(i,b if d.how==0 else off if d.how==1 else b*Transform3D(Basis(Vector3.RIGHT,-PI*.5),Vector3(0,.110,.27)))
	mm.Sits.set_instance_transform(i,b*Transform3D(Basis(),Vector3(0,.11,.05)) if d.how==1 else off)
	var h:=b*Transform3D(Basis(Vector3.UP,d.head.x)*Basis(Vector3.RIGHT,d.head.y)*Basis(Vector3.BACK,d.tilt),Vector3(0,.475,0))
	mm.Head.set_instance_transform(i,h*Transform3D(Basis.from_scale(Vector3.ONE*.4),Vector3.ZERO))
	var hair:=h*Transform3D(Basis(),Vector3(0,-.475,0))
	for part in ["Hair","Bow"]:mm[part].set_instance_transform(i,off if d.bald else hair)
	for k in 2:mm["Eye%d"%k].set_instance_transform(i,h*Transform3D(Basis(),Vector3(-1. if k==0 else 1.,1.,1.)*Vector3(.0440,.1720,.0920)*.4))

func step():
	var c:Vector3=r.cam.position
	if r.phase in ["chore","carry","puzzle","window"] or r.bounds.end.y>0.:r.bounds.size.y=(6.6 if open_() else -.85)-r.bounds.position.y
	if inside() and not was_in:
		was_in=true
		r._later(1.6,func():if inside():r.say("June's house stops at that wall.",3.))
	if who.is_empty() or r.put_n<1:return
	# Four of them a picture. Whoever could be seen stays as it is.
	for k in 4:
		next=(next+1)%who.size()
		var d:Dictionary=who[next]
		var to:Vector3=c-(d.p+Vector3(0,.5*d.size,0))
		if -to.normalized().dot(-r.cam.global_basis.z)>.52 and not r.crowd.dark():continue
		var want:=angle_difference(d.yaw,atan2(to.x,to.z))
		if absf(want)>1.0:
			d.yaw+=want-signf(want)*.9
			want=signf(want)*.9
		var head:=Vector2(want,clampf(-atan2(to.y,Vector2(to.x,to.z).length()),-.52,.42))
		if head.distance_to(d.head)<.05:continue
		d.head=head
		turned+=1
		_lay(next)
	if inside() and not said and turned>50 and c.z>3.:
		said=true
		r.crowd.patter(9,.7,c+r.cam.global_basis.z*1.4,.8,-16.)
