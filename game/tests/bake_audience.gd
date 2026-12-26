extends SceneTree
## Makes the people in the theatre (rooms/f094_house.gd): the same people as everywhere, sitting, standing and bending over, without bones.
##   -s tests/bake_audience.gd -- [only these poses]      writes res://assets/people/house/<who>_<pose>_<near|far>.res
## COLOR: r = what it is (0 top, .25 coat, .5 trousers, .75 shoes, 1 skin), a = how much it goes with the head. Meta "neck": where the head turns.
const WHO:=["man_shirt","man_coat","woman_blouse","woman_old","woman_dress"]
const POSES:=["sits","stands","over","brace"]     # brace: in an aeroplane, F083
const MOST:={"near":[15000,9000],"far":[5200,3200]}

func _init():run()

func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/people/house"))
	await process_frame
	for who in WHO:
		for how in POSES:
			if not OS.get_cmdline_user_args().is_empty() and not how in OS.get_cmdline_user_args():continue
			var p=load("res://scripts/rooms/people.gd").new()
			root.add_child(p)
			p.make(who,{"seed":hash(who)%50})
			p.calm=0.
			p.turning=false
			if how in ["sits","brace"]:p.sit("chair",Vector3(0,.50,0),0.,0.)
			for i in 90:
				if how=="over":
					p.bow=.62
					p.nod=Vector3(-.30,0,0)
				if how=="brace":
					# Bent over his knees, his head down, and both hands on the back of it.
					p.lean=Vector3(1.05,0,0)
					p.nod=Vector3(.55,0,0)
					if i>8:
						for s in [-1,1]:
							var skull:Vector3=(p.bones.global_transform*p.bones.get_bone_global_pose(p.bones.find_bone("Head"))).origin
							var top:Transform3D=p.bones.global_transform*p.bones.get_bone_global_pose(p.bones.find_bone("Head"))
							var back:Vector3=skull+Vector3(0,.115,.045)
							var f:=Vector3(-s*.86,.10,.12).normalized()
							var b:=(Vector3.UP-f*f.dot(Vector3.UP)).normalized()
							p.hands[s]={"at":Transform3D(Basis(b.cross(-f),b,-f),back+Vector3(s*.075,.012*(1+s),-.01*s)),"w":1.,"grip":.32,"pole":Vector3(1.2*s,-.35,.2)}
				p.step(1./30.)
				if i%30==0:await process_frame
			var made:=_bake(p)
			for size in MOST:
				var mesh:=ArrayMesh.new()
				for k in 2:
					var a:Array=made[k]
					var im:=ImporterMesh.new()
					im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a)
					im.generate_lods(60.,25.,[])
					var best:PackedInt32Array=a[Mesh.ARRAY_INDEX]
					for l in im.get_surface_lod_count(0):
						var idx:PackedInt32Array=im.get_surface_lod_indices(0,l)
						if best.size()/3>MOST[size][k]:best=idx
					mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,_only(a,best))
				mesh.set_meta("neck",made[2])
				var path:="res://assets/people/house/%s_%s_%s.res"%[who,how,size]
				ResourceSaver.save(mesh,path,ResourceSaver.FLAG_COMPRESS)
				print("MADE ",path.get_file()," ",mesh.surface_get_array_index_len(0)/3," + ",mesh.surface_get_array_index_len(1)/3," box ",mesh.get_aabb())
			p.queue_free()
	print("PASS bake_audience")
	quit()

## [body, hair, neck]
func _bake(p)->Array:
	var sk:Skeleton3D=p.bones
	var home:Transform3D=p.global_transform.affine_inverse()*sk.global_transform
	var out:=[]
	for k in 2:
		var a:=[]
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX]=PackedVector3Array()
		a[Mesh.ARRAY_NORMAL]=PackedVector3Array()
		a[Mesh.ARRAY_TEX_UV]=PackedVector2Array()
		a[Mesh.ARRAY_TEX_UV2]=PackedVector2Array()
		a[Mesh.ARRAY_COLOR]=PackedColorArray()
		a[Mesh.ARRAY_INDEX]=PackedInt32Array()
		out.append(a)
	for m in p.find_children("*","MeshInstance3D",true,false):
		if not m.visible:continue
		var skin:Skin=m.skin
		var mats:=[]
		var goes:=[]
		for i in skin.get_bind_count():
			var b:=sk.find_bone(skin.get_bind_name(i)) if skin.get_bind_name(i)!="" else skin.get_bind_bone(i)
			mats.append(home*sk.get_bone_global_pose(b)*skin.get_bind_pose(i))
			goes.append({"Head":1.,"neck_01":.45}.get(sk.get_bone_name(b),0.))
		for s in m.mesh.get_surface_count():
			var kind:=str(m.mesh.surface_get_material(0).resource_name) if m.mesh.surface_get_material(0) else str(m.name)
			var hair:=kind in ["hair","braid"]
			var what:float={"skin":1.,"skin_l":1.,"coat":.25,"coat_tail":.25,"bottom":.5,"shoes":.75}.get(kind,0.)
			var src:Array=m.mesh.surface_get_arrays(s)
			var v:PackedVector3Array=src[Mesh.ARRAY_VERTEX].duplicate()
			var n:PackedVector3Array=src[Mesh.ARRAY_NORMAL].duplicate()
			var shapes:Array=m.mesh.surface_get_blend_shape_arrays(s)
			for q in shapes.size():
				var w:float=m.get_blend_shape_value(q)
				if absf(w)<.001:continue
				var bv:PackedVector3Array=shapes[q][Mesh.ARRAY_VERTEX]
				var bn:PackedVector3Array=shapes[q][Mesh.ARRAY_NORMAL]
				var base:PackedVector3Array=src[Mesh.ARRAY_VERTEX]
				var bnorm:PackedVector3Array=src[Mesh.ARRAY_NORMAL]
				var rel:bool=m.mesh.blend_shape_mode==Mesh.BLEND_SHAPE_MODE_RELATIVE
				for i in v.size():
					v[i]+=(bv[i] if rel else bv[i]-base[i])*w
					n[i]+=(bn[i] if rel else bn[i]-bnorm[i])*w
			var bones:PackedInt32Array=src[Mesh.ARRAY_BONES]
			var ws:PackedFloat32Array=src[Mesh.ARRAY_WEIGHTS]
			var per:=bones.size()/v.size()
			var a:Array=out[1 if hair else 0]
			var first:int=a[Mesh.ARRAY_VERTEX].size()
			var uv=src[Mesh.ARRAY_TEX_UV]
			var uv2=src[Mesh.ARRAY_TEX_UV2]
			var av:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var an:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
			var au:PackedVector2Array=a[Mesh.ARRAY_TEX_UV]
			var au2:PackedVector2Array=a[Mesh.ARRAY_TEX_UV2]
			var ac:PackedColorArray=a[Mesh.ARRAY_COLOR]
			for i in v.size():
				var at:=Vector3.ZERO
				var no:=Vector3.ZERO
				var head:=0.
				for j in per:
					var w:float=ws[i*per+j]
					if w<=0.:continue
					var x:Transform3D=mats[bones[i*per+j]]
					at+=(x*v[i])*w
					no+=(x.basis*n[i])*w
					head+=w*goes[bones[i*per+j]]
				av.append(at)
				an.append(no.normalized())
				au.append(uv[i] if uv!=null else Vector2.ZERO)
				au2.append(uv2[i] if uv2!=null else Vector2.ZERO)
				ac.append(Color(what,0,0,clampf(head,0.,1.)))
			var ai:PackedInt32Array=a[Mesh.ARRAY_INDEX]
			for i in src[Mesh.ARRAY_INDEX]:ai.append(first+i)
			a[Mesh.ARRAY_VERTEX]=av
			a[Mesh.ARRAY_NORMAL]=an
			a[Mesh.ARRAY_TEX_UV]=au
			a[Mesh.ARRAY_TEX_UV2]=au2
			a[Mesh.ARRAY_COLOR]=ac
			a[Mesh.ARRAY_INDEX]=ai
	out.append((home*sk.get_bone_global_pose(sk.find_bone("neck_01"))).origin.lerp((home*sk.get_bone_global_pose(sk.find_bone("Head"))).origin,.6))
	return out

## Only the points these triangles use.
func _only(a:Array,idx:PackedInt32Array)->Array:
	var to_:={}
	var o:=[]
	o.resize(Mesh.ARRAY_MAX)
	var v:=PackedVector3Array()
	var n:=PackedVector3Array()
	var u:=PackedVector2Array()
	var u2:=PackedVector2Array()
	var c:=PackedColorArray()
	var ix:=PackedInt32Array()
	for i in idx:
		if not to_.has(i):
			to_[i]=v.size()
			v.append(a[Mesh.ARRAY_VERTEX][i])
			n.append(a[Mesh.ARRAY_NORMAL][i])
			u.append(a[Mesh.ARRAY_TEX_UV][i])
			u2.append(a[Mesh.ARRAY_TEX_UV2][i])
			c.append(a[Mesh.ARRAY_COLOR][i])
		ix.append(to_[i])
	o[Mesh.ARRAY_VERTEX]=v
	o[Mesh.ARRAY_NORMAL]=n
	o[Mesh.ARRAY_TEX_UV]=u
	o[Mesh.ARRAY_TEX_UV2]=u2
	o[Mesh.ARRAY_COLOR]=c
	o[Mesh.ARRAY_INDEX]=ix
	return o
