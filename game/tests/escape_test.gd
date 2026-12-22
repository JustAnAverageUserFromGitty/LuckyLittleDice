extends SceneTree
## Can he get out of the map, or through something? Walks (with the room's own _collide) into every place that can be reached from the
## start, doors open, and asks the geometry itself: is there a floor, is his head in a wall, did a step go through a surface?
##   escape_test -- ID shots x [list]
var STEP:=.34
const LOOSE:=["curtain","needle"]
var m
var r
var parts:=[]                                 # {mesh: TriangleMesh, box: AABB, inv: Transform3D, name}
var cells:={}                                 # which of them reach into which three metres
func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func ray(a:Vector3,b:Vector3):
	var box:=AABB(a,Vector3.ZERO).expand(b).grow(.001)
	var best=null
	# Only what stands in the same three metres: a street has thousands of things in it.
	var near:={}
	for x in range(floori(box.position.x/3.),floori(box.end.x/3.)+1):
		for z in range(floori(box.position.z/3.),floori(box.end.z/3.)+1):
			for i in cells.get(Vector2i(x,z),[]):near[i]=true
	for i_ in near:
		var q:Dictionary=parts[i_]
		if not q.box.intersects(box):continue
		var h:Dictionary=q.mesh.intersect_segment(q.inv*a,q.inv*b)
		if not h.is_empty():
			var p:Vector3=q.inv.affine_inverse()*(h.position as Vector3)
			if best==null or a.distance_to(p)<a.distance_to(best[0]):best=[p,q.name]
	return best

func run():
	var id:=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.open_room(id,true)
	r=m.meta.hall
	while not r.visible:await process_frame
	for i in 20:await process_frame
	if id=="SCOPO":STEP=.5
	var args:=OS.get_cmdline_user_args()
	var band:=Vector2(-INF,INF)                  # z0=.. z1=..: only this part of a big map
	for a in args:
		if a.begins_with("z0="):band.x=float(a.substr(3))
		if a.begins_with("z1="):band.y=float(a.substr(3))
	var leaves:=[]
	if "doors" in r:
		for d in r.doors:
			if d is Dictionary and d.get("leaf") is Node:leaves.append(d.leaf)
	var people:=[]
	for q in r.view.find_children("*","Skeleton3D",true,false):people.append(q)
	for q in r.view.find_children("*","MeshInstance3D",true,false):
		if q.mesh==null or q.skin!=null or not q.is_visible_in_tree() or r.cam.is_ancestor_of(q):continue
		if people.any(func(s):return s.is_ancestor_of(q)):continue
		if leaves.any(func(s):return s==q or s.is_ancestor_of(q)):continue
		if q.has_meta("moves") or q.get_parent().has_meta("moves"):continue
		if q.has_meta("loose") or q.get_parent().has_meta("loose"):continue
		var part_of:Node=q.get_parent()
		while part_of!=r.view and not part_of.has_meta("moves"):part_of=part_of.get_parent()
		if part_of.has_meta("moves"):continue
		var a:Material=q.get_active_material(0) if q.mesh.get_surface_count()>0 else null
		if a is BaseMaterial3D and a.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA and a.albedo_color.a<.25:continue
		var t:TriangleMesh=q.mesh.generate_triangle_mesh()
		if t==null:continue
		var n:Node=q
		var name_:String=str(q.name)
		while n.get_parent()!=null and n.get_parent()!=r.view:n=n.get_parent()
		parts.append({"mesh":t,"box":q.global_transform*q.mesh.get_aabb(),"inv":q.global_transform.affine_inverse(),"name":("%s %s"%[q.global_transform.origin.snappedf(.1),(q.global_transform*q.mesh.get_aabb()).size.snappedf(.01)])+(" "+a.albedo_color.to_html(false) if a is BaseMaterial3D else "")})
	for i in parts.size():
		var b:AABB=parts[i].box
		for x in range(maxi(floori(b.position.x/3.),-80),mini(floori(b.end.x/3.),80)+1):
			for z in range(maxi(floori(b.position.z/3.),-80),mini(floori(b.end.z/3.),80)+1):
				if not cells.has(Vector2i(x,z)):cells[Vector2i(x,z)]=[]
				cells[Vector2i(x,z)].append(i)
	r.set_process(false)
	if "doors" in r:
		for d in r.doors:
			if d is Dictionary and d.has("open") and not str(d.get("name","")).ends_with("back") and str(d.get("name","")) not in ["left front","right front",""]:
				d.open=1.
				d.to=1.
	for s in ["stage"]:
		if s in r and id=="TRYPANO":r.stage="deep"
	# His way in. Where he wakes is not always where he stands, so start from the spot he is first let go at.
	var starts:=[r.cam.position]
	var more:={"TRYPANO":[Vector3(-3.4,0,-5.),Vector3(22.6,0,-34.5),Vector3(33.2,0,-38.9),Vector3(24,0,-46.7)],"SCOPO":[Vector3(-14.75,0,6.05),Vector3(-9.,0,6.)]}
	starts+=more.get(id,[])
	if id=="SCOPO":
		for z in range(-108,18,6):starts.append(Vector3(0,0,z))
	starts=starts.filter(func(s):return s.z>=band.x and s.z<=band.y)
	var eye:float=r.eye
	var seen:={}
	var todo:=[]
	for s in starts:
		var c:=Vector2i(roundi(s.x/STEP),roundi(s.z/STEP))
		if not seen.has(c):
			seen[c]=Vector2(s.x,s.z)
			todo.append(c)
	var close:=[]
	if id=="SCOPO":
		close=r.town.kit.solids.duplicate()
		for d in r.doors:close.append(d.rect.grow(1.2))
	var bad:={}
	var began:=Time.get_ticks_msec()
	while not todo.is_empty() and Time.get_ticks_msec()-began<70000:
		var c:Vector2i=todo.pop_back()
		var at:Vector2=seen[c]
		var y:float=eye+(r.floor_at(at.y) if r.has_method("floor_at") else 0.)
		var p:=Vector3(at.x,y,at.y)
		var f=ray(p-Vector3(0,.25,0),p-Vector3(0,3.2,0))
		if f==null:f=ray(p+Vector3(.03,-.25,.02),p+Vector3(.03,-3.2,.02))          # exactly on the seam of two floors
		# Indoors something has to be over his head too.
		if id not in ["SCOPO","M008","F014"] and ray(p+Vector3(.013,.1,.017),p+Vector3(.013,9.,.017))==null:bad[["no ceiling",Vector2i(at.round())]]=at
		if f==null:bad[["no floor",Vector2i(at.round())]]=at
		for k in 8:
			var a:=TAU*k/8.
			var h=ray(p,p+Vector3(cos(a),0,sin(a))*.085)
			if h!=null and args.has("list"):print("HEAD ",h[1]," at ",at.snappedf(.01)," hit ",h[0].snappedf(.01))
			if h!=null:bad[["head in "+h[1],Vector2i(at.round())]]=at
		for k in 8:
			var a:=TAU*k/8.
			var want:=at+Vector2(cos(a),sin(a))*STEP
			var now:=at
			var trail:=[at]
			if not close.is_empty() and not close.any(func(q):return q.intersects(Rect2(at,Vector2.ZERO).expand(want).grow(.6))):
				# Nothing solid anywhere near: only the edge of the map can stop him.
				now=want.clamp(r.bounds.position,r.bounds.end)
				trail.append(now)
			# in the small steps he really takes
			for i in (ceili(STEP/.055)+1 if trail.size()==1 else 0):
				r.cam.position=Vector3(now.x,y,now.y)
				var goal:Vector2=(now+(want-now).limit_length(.055)).clamp(r.bounds.position,r.bounds.end)
				var got:Vector2=r._collide(Vector3(now.x,y,now.y),goal)
				now=got
				trail.append(now)
			if now.distance_to(at)<.16:continue
			var y2:float=eye+(r.floor_at(now.y) if r.has_method("floor_at") else 0.)
			for up in [-.05,-.75]:
				var h=ray(Vector3(at.x,y+up,at.y),Vector3(now.x,y2+up,now.y))
				if h!=null and y2==y:
					# The straight line may cut a corner he went round. What counts is the way he really took.
					h=null
					for i in trail.size()-1:
						if trail[i].distance_to(trail[i+1])>.001 and h==null:h=ray(Vector3(trail[i].x,y+up,trail[i].y),Vector3(trail[i+1].x,y+up,trail[i+1].y))
				if h!=null and args.has("list"):
					var solids:Array=r.kit.solids if "kit" in r and "solids" in r.kit else (r.town.kit.solids if "town" in r else [])
					print("WHERE ",h[0].snappedf(.01)," ",h[1]," from ",at.snappedf(.01)," to ",now.snappedf(.01)," solids ",solids.filter(func(q):return q.grow(.45).has_point(at)).map(func(q):return [q.position.snappedf(.01),q.end.snappedf(.01)]))
				if h!=null:bad[["through "+h[1]+(" (low)" if up<-.5 else ""),Vector2i((h[0].x as float),(h[0].z as float))]]=Vector2(h[0].x,h[0].z)
			if now.y<band.x or now.y>band.y:continue
			var q:=Vector2i(roundi(now.x/STEP),roundi(now.y/STEP))
			if not seen.has(q):
				seen[q]=now
				todo.append(q)
	print("REACHED ",seen.size()," places, left ",todo.size()," in ",(Time.get_ticks_msec()-began)/1000.," s")
	var by:={}
	for k in bad:
		if not by.has(k[0]):by[k[0]]=[]
		by[k[0]].append(bad[k].snappedf(.1))
	var some:=0
	for k in by:
		some+=1
		print("BAD ",k,"  x",by[k].size(),"  ",by[k].slice(0,5))
	if by.is_empty():print("PASS escape ",id)
	quit(0 if by.is_empty() else 1)
