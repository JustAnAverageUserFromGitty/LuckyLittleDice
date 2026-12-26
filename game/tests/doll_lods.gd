extends SceneTree
## Makes assets/attic/doll_small.res, the doll for a crowd: the same shapes with fewer corners, taken from the steps Godot made on import.
##   -s tests/doll_lods.gd            only says what there is
##   -s tests/doll_lods.gd -- write   writes it
## for the few that are near him, and for all the others
const MOST:=[{"Head":8300,"Hair":40000,"Dress":4000,"Arms":1000,"Legs":700,"Sits":700,"Bow":200},{"Head":2100,"Hair":3600,"Dress":4000,"Arms":480,"Legs":340,"Sits":340,"Bow":200}]
func _init():
	var s:Node=load("res://assets/attic/doll.glb").instantiate()
	var all:={}
	for m in s.find_children("*","MeshInstance3D",true,false):
		var a:Array=m.mesh.surface_get_arrays(0)
		var q:=RenderingServer.mesh_get_surface(m.mesh.get_rid(),0)
		var n:int=a[Mesh.ARRAY_VERTEX].size()
		var steps:=[]
		for l in q.get("lods",[]):
			var b:PackedByteArray=l.index_data
			var ix:=PackedInt32Array()
			var wide:=2 if n<=65536 else 4
			ix.resize(b.size()/wide)
			for i in ix.size():ix[i]=b.decode_u16(i*2) if wide==2 else b.decode_u32(i*4)
			steps.append([ix.size()/3,l.edge_length,ix])
		print(m.name," full ",a[Mesh.ARRAY_INDEX].size()/3," corners ",n," steps ",steps.map(func(x):return [x[0],snappedf(x[1],.0001)]))
		all[str(m.name)]=[a,steps]
	if OS.get_cmdline_user_args().has("write"):
		var box:=Resource.new()                    # every part on its own: a crowd draws all heads at once, then all hair
		for level in 2:
			for part in all:
				var a:Array=all[part][0]
				var rest:={}
				var ix:PackedInt32Array=a[Mesh.ARRAY_INDEX]
				for l in all[part][1]:
					if ix.size()/3>MOST[level][part]:ix=l[2]
					else:rest[l[1]]=l[2]
				# only the corners that are still used
				var to:={}
				for i in ix:if not to.has(i):to[i]=to.size()
				var b:=[]
				b.resize(Mesh.ARRAY_MAX)
				for w in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_COLOR]:
					if a[w]==null:continue
					var old=a[w]
					var new_=old.duplicate()
					new_.resize(to.size())
					for i in to:new_[to[i]]=old[i]
					b[w]=new_
				b[Mesh.ARRAY_INDEX]=PackedInt32Array(Array(ix).map(func(i):return to[i]))
				var lods:={}
				for e in rest:
					if Array(rest[e]).all(func(i):return to.has(i)):lods[e]=PackedInt32Array(Array(rest[e]).map(func(i):return to[i]))
				var out:=ArrayMesh.new()
				out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,b,[],lods)
				box.set_meta(part+str(level),out)
				print(part," -> ",ix.size()/3," corners ",to.size()," further steps ",lods.size())
		print("SAVED ",error_string(ResourceSaver.save(box,"res://assets/attic/doll_small.res",ResourceSaver.FLAG_COMPRESS)))
	quit(0)
