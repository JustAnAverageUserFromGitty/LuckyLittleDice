extends SceneTree
## Makes res://assets/gorge/gorge.scn from the raw numbers of tools/build_gorge.py and tools/build_forest.py.
##   -s tests/bake_gorge.gd -- <folder with raw/ and trees/>
const NEAR:=46.                                 # up to here a tree is made of fourteen slices, further off of five
var from:=""
func _init():
	from=OS.get_cmdline_user_args()[0]
	run()

func floats(f:String)->PackedFloat32Array:return FileAccess.get_file_as_bytes(from+"/raw/"+f).to_float32_array()

func run():
	var top:=Node3D.new()
	top.name="Gorge"
	var meta:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(from+"/raw/meta.json"))
	for n in meta:
		var a:=[]
		a.resize(Mesh.ARRAY_MAX)
		var v:=PackedVector3Array()
		var no:=PackedVector3Array()
		var c:=PackedColorArray()
		var fv:=floats(n+".v")
		var fn:=floats(n+".n")
		var fc:=floats(n+".c")
		for i in range(0,fv.size(),3):
			v.append(Vector3(fv[i],fv[i+1],fv[i+2]))
			no.append(Vector3(fn[i],fn[i+1],fn[i+2]))
		for i in range(0,fc.size(),4):c.append(Color(fc[i],fc[i+1],fc[i+2],1.))
		var ix:=FileAccess.get_file_as_bytes(from+"/raw/"+n+".i").to_int32_array()
		for i in range(0,ix.size(),3):              # Godot winds the other way
			var k:=ix[i+1]
			ix[i+1]=ix[i+2]
			ix[i+2]=k
		a[Mesh.ARRAY_VERTEX]=v
		a[Mesh.ARRAY_NORMAL]=no
		a[Mesh.ARRAY_COLOR]=c
		a[Mesh.ARRAY_INDEX]=ix
		var im:=ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a)
		im.generate_lods(30.,20.,[])
		var m:=MeshInstance3D.new()
		m.name=n
		m.mesh=im.get_mesh()
		m.mesh.custom_aabb=m.mesh.get_aabb().merge(AABB(m.mesh.get_aabb().position-Vector3(0,900,0),Vector3.ONE))
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if n in ["here","there"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		top.add_child(m)
		m.owner=top
	print("stone")
	var all:={}                                    # kind -> [[pos, size, turn, sun, shade, deep]]
	for k in ["fir_a","fir_b","pine_a","pine_c","leaf","bush"]:
		var f:=floats(k+".t")
		for i in range(0,f.size(),8):
			var p:=Vector3(f[i],f[i+1],f[i+2])
			var kind:String=k
			var size:=f[i+3]
			# Right beside him only the two that were taken in twice the size.
			if absf(p.x)<30. and p.y>-14. and minf(absf(p.z-6.),absf(p.z+186.))<34.:
				if k in ["fir_b","leaf"]:kind="fir_a";size*=.9 if k=="fir_b" else .5
				if k=="pine_c":kind="pine_a";size*=.65
			if not FileAccess.file_exists(from+"/trees/"+kind+".json"):print("no ",kind," yet") if i==0 else null;kind="fir_b"
			if not all.has(kind):all[kind]=[]
			all[kind].append([p,size,f[i+4],f[i+5],f[i+6],f[i+7]])
	var count:=0
	for k in all:
		var q:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(from+"/trees/"+k+".json"))
		var fine:=_tree(q.half,q.high,true)
		var plain:=_tree(q.half,q.high,false)
		var heaps:={}
		for e in all[k]:
			var id:=Vector3i(floori(e[0].x/90.),floori(e[0].y/110.),floori(e[0].z/90.)) if absf(e[0].x)<300. else Vector3i(floori(e[0].x/300.)+50,0,0)
			if not heaps.has(id):heaps[id]=[]
			heaps[id].append(e)
		for id in heaps:
			var near:=[]
			for e in heaps[id]:if _way(e[0])<NEAR+30.:near.append(e)
			_put(top,k,plain,heaps[id],"far")
			if not near.is_empty():_put(top,k,fine,near,"near")
			count+=1
	var s:=PackedScene.new()
	s.pack(top)
	print("MADE gorge.scn ",ResourceSaver.save(s,"res://assets/gorge/gorge.scn",ResourceSaver.FLAG_COMPRESS)," heaps ",count)
	quit()

func _way(p:Vector3)->float:return Vector3(p.x,p.y,p.z-clampf(p.z,-190.,20.)).length()

func _put(top:Node,k:String,mesh:Mesh,l:Array,how:String):
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=mesh
	mm.instance_count=l.size()
	var box:=AABB(l[0][0],Vector3.ZERO)
	for i in l.size():
		var e:Array=l[i]
		mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,e[2]).scaled(Vector3.ONE*e[1]),e[0]-Vector3(0,.15,0)))
		mm.set_instance_custom_data(i,Color(e[3],e[4],fposmod(e[2]*7.13,1.),e[5]))
		box=box.expand(e[0]+Vector3(0,20,0)).expand(e[0])
	mm.custom_aabb=box.grow(9.).merge(AABB(box.position-Vector3(0,900. if box.position.y<-20. else 0.,0),Vector3.ONE))
	var n:=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.name="%s_%s_%d"%[k,how,top.get_child_count()]
	n.set_meta("kind",k)
	n.set_meta("how",how)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if how=="near" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top.add_child(n)
	n.owner=top

## Slices: tools/build_forest.py says which tile holds which.
func _tree(half:float,high:float,fine:bool)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var s:=2.*half/5.
	if fine:
		for i in 5:
			_card(st,Vector3(0,high*.5,half-(i+.5)*s),Vector3(half,0,0),Vector3(0,high*.5,0),Rect2(i/8.,0,.125,.5))
			_card(st,Vector3(half-(i+.5)*s,high*.5,0),Vector3(0,0,-half),Vector3(0,high*.5,0),Rect2(((5+i)%8)/8.,.5*((5+i)/8),.125,.5))
	else:
		_card(st,Vector3(0,high*.5,0),Vector3(half,0,0),Vector3(0,high*.5,0),Rect2(2./8.,.5,.125,.5))
		_card(st,Vector3(0,high*.5,0),Vector3(0,0,-half),Vector3(0,high*.5,0),Rect2(3./8.,.5,.125,.5))
	for i in ([0,1,2,3] if fine else [0,1,2]):
		_card(st,Vector3(0,high*(i+.55)/4.,0),Vector3(half,0,0),Vector3(0,0,-half),Rect2((4+i/2)/8.,.5+.25*(i%2),.125,.25))
	return st.commit()

func _card(st:SurfaceTool,c:Vector3,x:Vector3,y:Vector3,r:Rect2):
	var n:=x.cross(y).normalized()
	for q in [[-1,-1],[1,1],[1,-1],[-1,-1],[-1,1],[1,1]]:
		st.set_normal(n)
		st.set_uv(Vector2(r.position.x+r.size.x*(.5+.5*q[0]*.995),r.position.y+r.size.y*(.5-.5*q[1]*.995)))
		st.add_vertex(c+x*q[0]+y*q[1])
