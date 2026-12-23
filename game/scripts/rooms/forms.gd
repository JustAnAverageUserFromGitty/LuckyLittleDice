extends RefCounted
## Shapes for rooms that are built in code: a block with worn, rounded edges, a bent pipe, plain materials. All static.

## A box whose edges are rounded by `r`. Good for cushions (r large), painted steel and timber (r small).
static func block(size: Vector3, r: float, seg := 3) -> ArrayMesh:
	var id := [size, r, seg]
	if not _blocks.has(id):
		if _blocks.size() > 600: _blocks.clear()
		_blocks[id] = _block(size, r, seg)
	var mesh := made(_blocks[id])
	# A small rounding, seen from further off, is one slanted face instead of three. .4 r is the most it can be out.
	if seg == 3 and r <= .03: mesh.set_meta("coarse", [r*.4, _coarse()])
	return mesh

static var _plain := PackedInt32Array()
static func _coarse() -> PackedInt32Array:
	if _plain.is_empty():
		var keep := [0, 3, 4, 7]
		for face in 6:
			for j in 3:
				for i in 3:
					var a: int = face*64+keep[j]*8+keep[i]
					var b: int = face*64+keep[j]*8+keep[i+1]
					var c: int = face*64+keep[j+1]*8+keep[i]
					var d: int = face*64+keep[j+1]*8+keep[i+1]
					_plain.append_array(PackedInt32Array([a, c, b, b, c, d]))
	return _plain

## The same block is asked for again and again (every window has the same four). Its numbers are kept, never the mesh itself,
## so whoever changes his mesh changes only his own.
static var _blocks := {}

## A mesh that still knows its numbers. Joining pieces (scopo_kit.bake) reads them from here. From the mesh they would have
## to come back from the graphics card, one wait for each of 5000 pieces.
static func made(arrays: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.set_meta("numbers", arrays)
	return mesh

static func _block(size: Vector3, r: float, seg: int) -> Array:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	r = minf(r, minf(size.x, minf(size.y, size.z))*.499)
	var inner := size*.5-Vector3.ONE*r
	var at := 0
	for face in 6:
		var axis := face/2
		var way := 1. if face % 2 == 0 else -1.
		var u := Vector3.ZERO
		var v := Vector3.ZERO
		u[(axis+1) % 3] = 1.
		v[(axis+2) % 3] = way
		var n := Vector3.ZERO
		n[axis] = way
		var m := seg*2+2
		for j in m:
			for i in m:
				var a := Vector2(_place(i, seg), _place(j, seg))
				# on the cube, then pushed onto the rounded shape
				var side := Vector2(signf(a.x), signf(a.y))
				var bend := Vector2(absf(a.x), absf(a.y))
				var d := (n+u*side.x*tan(bend.x*PI*.25)+v*side.y*tan(bend.y*PI*.25)).normalized()
				var corner := n*inner[axis]+u*side.x*inner[(axis+1) % 3]+v*side.y*inner[(axis+2) % 3]
				st.set_normal(d)
				st.set_uv(Vector2(.5+a.x*.5, .5-a.y*.5))
				st.add_vertex(corner+d*r)
		for j in m-1:
			for i in m-1:
				var q := at+j*m+i
				for e in [q, q+m, q+1, q+1, q+m, q+m+1]: st.add_index(e)
		at += m*m
	st.generate_tangents()
	return st.commit_to_arrays()

static func _place(i: int, seg: int) -> float:
	# -1 .. -0 (left corner's arc), then +0 .. 1. A tiny value keeps the side it belongs to.
	return (float(i)/seg-1.-.0001) if i <= seg else (float(i-seg-1)/seg+.0001)

static func put(parent: Node, mesh: Mesh, mat: Material, at := Vector3.ZERO, turn := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	parent.add_child(n)
	n.position = at
	n.rotation = turn
	return n

## A round bar through these points, with n sides.
static func pipe(points: Array, r: float, n := 10) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := Vector3.ZERO
	for i in points.size():
		var way: Vector3 = (points[mini(i+1, points.size()-1)]-points[maxi(i-1, 0)]).normalized()
		if side == Vector3.ZERO: side = way.cross(Vector3.UP if absf(way.y) < .9 else Vector3.RIGHT).normalized()
		side = side.slide(way).normalized()
		var up := way.cross(side)
		for k in n+1:
			var a := TAU*k/n
			var d := side*cos(a)+up*sin(a)
			st.set_normal(d)
			st.set_uv(Vector2(float(k)/n, float(i)))
			st.add_vertex(points[i]+d*r)
	for i in points.size()-1:
		for k in n:
			var q := i*(n+1)+k
			for e in [q, q+1, q+n+1, q+1, q+n+2, q+n+1]: st.add_index(e)
	return made(st.commit_to_arrays())

static func stuff(tone: String, rough := .8, metal := 0., picture := "", size := 1., normal := 1.) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tone)
	m.roughness = rough
	m.metallic = metal
	if picture != "":
		var file := {"brick": ["worn_brick_wall_Diffuse.jpg", "worn_brick_wall_nor_gl.jpg"], "planks": ["wooden_planks_Diffuse.jpg", "wooden_planks_nor_gl.jpg"], "concrete": ["hall_diff.jpg", "hall_nor_gl.jpg"],
			"painted": ["ph/rusty_painted_metal/rusty_painted_metal_diff_2k.jpg", "ph/rusty_painted_metal/rusty_painted_metal_nor_gl_2k.jpg"]}
		m.albedo_texture = load("res://assets/"+file[picture][0])
		m.normal_enabled = true
		m.normal_texture = load("res://assets/"+file[picture][1])
		m.normal_scale = normal
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE*size
	return m
