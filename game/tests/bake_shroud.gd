extends SceneTree
## Makes res://assets/people/shroud/shroud.res from the raw numbers of tools/build_shroud.py: somebody under a bed cover, simulated.
##   -s tests/bake_shroud.gd -- <folder with cover.v and so on>
## Every frame of every point lies in a picture, 4096 wide (rooms/bedcover.gdshader reads it): point p of frame f is texel f*points+p.
const WIDE:=4096
var from:=""

func _init():
	from=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/people/shroud"))
	var info:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(from+"/clips.json"))
	var out:=Resource.new()
	out.set_meta("clips",info.clips)
	for k in ["face","mouth","ahead"]:
		var l:=PackedVector3Array()
		for p in info[k]:l.append(Vector3(p[0],p[1],p[2]))
		out.set_meta(k,l)
	for part in ["cover","legs"]:out.set_meta(part,_part(part,int(info[part]),int(info.frames)))
	var e:=ResourceSaver.save(out,"res://assets/people/shroud/shroud.res",ResourceSaver.FLAG_COMPRESS)
	print("PASS shroud" if e==OK else "FAIL %d"%e," ",FileAccess.get_file_as_bytes("res://assets/people/shroud/shroud.res").size()/1048576.," MB")
	quit(0 if e==OK else 1)

func _floats(f:String)->PackedFloat32Array:return FileAccess.get_file_as_bytes(from+"/"+f).to_float32_array()

func _part(n:String,points:int,frames:int)->Dictionary:
	var v:=_floats(n+".v")
	var no:=_floats(n+".n")
	var ao:=_floats(n+".a") if n=="cover" else PackedFloat32Array()
	var uv:=_floats(n+".u") if n=="cover" else PackedFloat32Array()
	var high:=ceili(points*frames/float(WIDE))
	var where:=PackedFloat32Array()
	where.resize(WIDE*high*4)
	var side:=PackedByteArray()
	side.resize(WIDE*high*4)
	for i in points*frames:
		for k in 3:
			where[i*4+k]=v[i*3+k]
			side[i*4+k]=clampi(roundi((no[i*3+k]*.5+.5)*255.),0,255)
		where[i*4+3]=1.
		side[i*4+3]=clampi(roundi((ao[i] if ao.size()>0 else 1.)*255.),0,255)
	var im:=Image.create_from_data(WIDE,high,false,Image.FORMAT_RGBAF,where.to_byte_array())
	im.convert(Image.FORMAT_RGBAH)
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	var p:=PackedVector3Array()
	var q:=PackedVector3Array()
	var t:=PackedVector2Array()
	for i in points:
		p.append(Vector3(v[i*3],v[i*3+1],v[i*3+2]))
		q.append(Vector3(no[i*3],no[i*3+1],no[i*3+2]))
		t.append(Vector2(uv[i*2],uv[i*2+1]) if uv.size()>0 else Vector2(p[-1].x,p[-1].z))
	a[Mesh.ARRAY_VERTEX]=p
	a[Mesh.ARRAY_NORMAL]=q
	a[Mesh.ARRAY_TEX_UV]=t
	var ix:=FileAccess.get_file_as_bytes(from+"/"+n+".i").to_int32_array()
	for i in range(0,ix.size(),3):                      # Godot winds the other way
		var b:=ix[i+1]
		ix[i+1]=ix[i+2]
		ix[i+2]=b
	a[Mesh.ARRAY_INDEX]=ix
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	m.custom_aabb=AABB(Vector3(-1.2,-.2,-1.2),Vector3(2.4,2.2,2.9))
	return {"mesh":m,"at":ImageTexture.create_from_image(im),"side":ImageTexture.create_from_image(Image.create_from_data(WIDE,high,false,Image.FORMAT_RGBA8,side)),"points":points}
