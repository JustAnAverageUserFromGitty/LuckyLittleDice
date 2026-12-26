extends RefCounted
## The small screens in the backs of the seats, for F083. All of them show the same: where they are, and how high. Nobody in the room ever says a word about it.
## One picture for all (a SubViewport, drawn anew twice a second), and one MultiMesh. set_to(height, seconds) lets the number run there.
const SIZE:=Vector2(.206,.124)
const TILT:=.155                               # the backs lean
var cabin
var high:=11278.
var aim:=11278.
var rate:=0.
var view:SubViewport
var number:Label
var small:Label
var plane:Polygon2D
var screen:StandardMaterial3D
var many:MultiMeshInstance3D
var drawn:=-9.
var way:=.0                                    # how far along the line, 0 to 1

func _init(of,to:Node3D):
	cabin=of
	view=SubViewport.new()
	view.size=Vector2i(384,232)
	view.disable_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	to.add_child(view)
	var sea:=ColorRect.new()
	sea.color=Color("0b2036")
	sea.size=view.size
	view.add_child(sea)
	# a coast, a little land, and the line between the two towns
	var rng:=RandomNumberGenerator.new()
	rng.seed=11
	for q in [[Vector2(70,70),92.],[Vector2(330,140),84.]]:
		var land:=Polygon2D.new()
		var p:=PackedVector2Array()
		for i in 26:p.append(q[0]+Vector2.from_angle(i*TAU/26.)*q[1]*rng.randf_range(.62,1.05)*Vector2(1.,.62))
		land.polygon=p
		land.color=Color("23423a")
		sea.add_child(land)
	var line:=Line2D.new()
	for i in 21:line.add_point(_on(i/20.))
	line.width=3.
	line.default_color=Color("d9dfe6")
	sea.add_child(line)
	plane=Polygon2D.new()
	plane.polygon=PackedVector2Array([Vector2(15,0),Vector2(2,-3),Vector2(-3,-14),Vector2(-7,-14),Vector2(-4,-3),Vector2(-11,-3),Vector2(-14,-7),Vector2(-16,-7),Vector2(-14,0),Vector2(-16,7),Vector2(-14,7),Vector2(-11,3),Vector2(-4,3),Vector2(-7,14),Vector2(-3,14),Vector2(2,3)])
	plane.color=Color("ffd35a")
	sea.add_child(plane)
	var bar:=ColorRect.new()
	bar.color=Color("06101c")
	bar.position=Vector2(0,158)
	bar.size=Vector2(384,74)
	sea.add_child(bar)
	small=_words(bar,"Altitude",Vector2(16,4),17,Color("8fa6bd"))
	number=_words(bar,"",Vector2(14,20),42,Color("f2f5f8"))
	screen=StandardMaterial3D.new()
	screen.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	screen.albedo_texture=view.get_texture()
	screen.albedo_color=Color(.62,.66,.72)
	var glass:=QuadMesh.new()
	glass.size=SIZE
	var rim:=BoxMesh.new()
	rim.size=Vector3(SIZE.x+.022,SIZE.y+.022,.010)
	var at:=[]
	var lean:=Basis(Vector3.RIGHT,TILT)
	for k in cabin.ROWS:for s in [-1,1]:for i in 3:at.append(Vector3(s*(cabin.BLOCK+(i-1)*cabin.SEAT),1.074,cabin.row_z(k)+.02+.5145))
	for q in [[rim,cabin.mats.dark,.002],[glass,screen,.0085]]:
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=q[0]
		mm.instance_count=at.size()
		for i in at.size():mm.set_instance_transform(i,Transform3D(lean,at[i]+lean.z*float(q[2])))
		var mi:=MultiMeshInstance3D.new()
		mi.multimesh=mm
		mi.material_override=q[1]
		mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		to.add_child(mi)
		if q[0]==rim:rims=mi
		else:many=mi
var rims:MultiMeshInstance3D

func _words(to:Control,what:String,at:Vector2,size:int,tone:Color)->Label:
	var l:=Label.new()
	l.text=what
	l.position=at
	l.add_theme_font_override("font",load("res://assets/fonts/DroidSerif-Regular.ttf"))
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",tone)
	to.add_child(l)
	return l

func _on(k:float)->Vector2:return Vector2(62,96).lerp(Vector2(330,112),k)-Vector2(0,52.*sin(PI*k))

func set_to(h:float,seconds:float):
	aim=h
	rate=absf(high-h)/maxf(.1,seconds)

func step(t:float,dt:float):
	high=move_toward(high,aim,rate*dt)
	many.visible=cabin.crumple<0.
	rims.visible=many.visible
	if t-drawn<.45 and t>=drawn:return
	drawn=t
	way=minf(.985,.90+t*.0006)
	plane.position=_on(way)
	plane.rotation=(_on(way+.01)-_on(way-.01)).angle()
	var n:=int(high+randf_range(-3.,3.))
	number.text=("%d %03d m"%[n/1000,n%1000]) if n>=1000 else "%d m"%n
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
