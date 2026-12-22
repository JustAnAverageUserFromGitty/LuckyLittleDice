extends SceneTree
## Two surfaces in exactly the same place flicker against each other. Finds every such pair in a room.
##   layers_test -- ID shots x        (rooms only open with a renderer)
const NEAR:=.00012                               # closer together than this and they fight
const BIG:=.012                                  # square metres of overlap that can be seen
func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func run():
	var id:=OS.get_cmdline_user_args()[0]
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.cur=[3,2,1,4,0]
	m.refresh()
	for i in 30:await process_frame
	m.held=[false,true,false,false,true]
	m.fears.taste().set_limit("motion","standard")
	var ok:bool=m.fears.open_room(id,true)
	if not ok:
		print("FAIL did not open ",id)
		quit(1)
		return
	var r=m.meta.hall
	while not r.visible:await process_frame
	for i in 20:await process_frame
	var planes:={}
	var n:=0
	for q in r.view.find_children("*","MeshInstance3D",true,false):
		if q.mesh==null or q.skin!=null or not q.is_visible_in_tree():continue
		var g:Transform3D=q.global_transform
		for s in q.mesh.get_surface_count():
			if q.mesh is ArrayMesh and q.mesh.surface_get_primitive_type(s)!=Mesh.PRIMITIVE_TRIANGLES or q.mesh is ImmediateMesh:continue
			var mt:Material=q.get_active_material(s)
			var a:Array=q.mesh.surface_get_arrays(s)
			var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var ix=a[Mesh.ARRAY_INDEX]
			var count:int=ix.size() if ix!=null and ix.size()>0 else v.size()
			for k in range(0,count-2,3):
				var p:=[]
				for e in 3:p.append(g*(v[ix[k+e]] if ix!=null and ix.size()>0 else v[k+e]))
				var c:Vector3=(p[1]-p[0]).cross(p[2]-p[0])
				if c.length()<.03:continue
				var nn:=-c.normalized()                       # Godot winds clockwise
				var key:=Vector3i((nn*200.).round())
				if not planes.has(key):planes[key]=[]
				planes[key].append([nn.dot(p[0]),p,mt,q])
				n+=1
	var seen:={}
	for key in planes:
		var all:Array=planes[key]
		all.sort_custom(func(a,b):return a[0]<b[0])
		var nn:=(Vector3(key)/200.).normalized()
		var ax:=nn.cross(Vector3.UP if absf(nn.y)<.9 else Vector3.RIGHT).normalized()
		var ay:=nn.cross(ax)
		for q in all:
			var f:PackedVector2Array=[]
			for p in q[1]:f.append(Vector2(ax.dot(p),ay.dot(p)))
			q.append(f)
			q.append(Rect2(f[0],Vector2.ZERO).expand(f[1]).expand(f[2]))
		for i in all.size():
			for j in range(i+1,all.size()):
				if all[j][0]-all[i][0]>NEAR:break
				if all[i][2]==all[j][2] or not all[i][5].intersects(all[j][5]):continue
				var area:=0.
				var at:=Vector2.ZERO
				for poly in Geometry2D.intersect_polygons(all[i][4],all[j][4]):
					for e in poly.size():
						area+=(poly[e] as Vector2).cross(poly[(e+1)%poly.size()])*.5
						at=poly[0]
				if absf(area)<BIG:continue
				# What nobody can ever see: the underside of what lies on the floor, a face with something lying on it, and the
				# outer corners of a house he never leaves.
				var where:Vector3=ax*at.x+ay*at.y+nn*all[i][0]
				if nn.y<-.9 and where.y<.06:continue
				if nn.y>.9 and planes.has(-key) and planes[-key].any(func(q):return absf(-q[0]-all[i][0])<.012 and q.size()>5 and Rect2(q[5]).size.length()>.1 and (q[1][0] as Vector3).distance_to(where)<.6):continue
				if id in ["F065","F095"] and not r.bounds.grow(.2).has_point(Vector2(where.x,where.z)):continue
				var id_:="%s | %s | n %s"%[_name(all[i]),_name(all[j]),nn.snapped(Vector3.ONE*.01)]
				if not seen.has(id_):seen[id_]=[0.,(ax*at.x+ay*at.y+nn*all[i][0]).snapped(Vector3.ONE*.01),0]
				seen[id_][0]+=absf(area)
				seen[id_][2]+=1
	var ids:=seen.keys()
	ids.sort_custom(func(a,b):return seen[a][0]>seen[b][0])
	for k in ids.slice(0,14):print("FIGHT %.2f m2 x%d at %s  %s"%[seen[k][0],seen[k][2],seen[k][1],k])
	print("LAYERS ",id," triangles ",n," fights ",ids.size())
	if ids.size()>0:print("FAIL surfaces in the same place")
	else:print("PASS")
	quit(1 if ids.size()>0 else 0)

func _name(q:Array)->String:
	var mt=q[2]
	var c:=""
	if mt is ShaderMaterial:
		c=str(mt.resource_name)
		for k in ["base","tone","first","colour","color"]:
			var x=mt.get_shader_parameter(k)
			if x!=null:c+=" "+(x.to_html(false) if x is Color else str(x))
	elif mt is StandardMaterial3D:c=mt.albedo_color.to_html(false)
	return "%s/%s[%s]"%[q[3].get_parent().name,q[3].name,c]
