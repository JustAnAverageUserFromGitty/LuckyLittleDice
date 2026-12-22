extends RefCounted
## Rope burn on the father's palms. lay_on(arm) adds it over a hand made by hands.gd, without touching the shared rig or skin:
## the hand's mesh is copied once with each point's place on the open hand written into it, so the marks move with the skin.
static var marked:ArrayMesh

static func lay_on(arm:Node3D,seed:=0.)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/burn.gdshader")
	m.set_shader_parameter("seed",seed)
	for part in arm.model.find_children("Hand*","MeshInstance3D",true,false):
		if marked==null:marked=_mark(part.mesh)
		part.mesh=marked
		part.material_overlay=m
	return m

static func _mark(from:Mesh)->ArrayMesh:
	var a:=from.surface_get_arrays(0)
	var at:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
	var c:PackedColorArray=a[Mesh.ARRAY_COLOR]
	var flat:=PackedVector2Array()
	flat.resize(at.size())
	for i in at.size():
		flat[i]=Vector2(at[i].x,at[i].z)
		c[i].a=clampf(-n[i].y*.5+.5,0.,1.)
	a[Mesh.ARRAY_TEX_UV2]=flat
	a[Mesh.ARRAY_COLOR]=c
	var out:=ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},from.surface_get_format(0)&Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	return out
