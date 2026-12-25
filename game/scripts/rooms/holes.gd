extends RefCounted
## Small holes, close together: where they are, and what lives in them. The same crooked honeycomb as holes.gdshaderinc, counted out here for
## whatever has to sit in a hole or come out of one.
const WALL:=preload("res://scripts/rooms/holes_wall.gdshader")
const PAPER:=preload("res://scripts/rooms/holes_paper.gdshader")
const SKIN:=preload("res://scripts/rooms/holes_skin.gdshader")
const WORM:=preload("res://scripts/rooms/holes_worm.gdshader")
const LENS:=preload("res://scripts/rooms/holes_lens.gdshader")
const N:=64
var guess:PackedByteArray
var cells:ImageTexture
var all:=[]                                    # every material with holes in it

func _init(seed_:=41):
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_
	guess.resize(N*N*4)
	for i in guess.size():guess[i]=rng.randi()%256
	cells=ImageTexture.create_from_image(Image.create_from_data(N,N,false,Image.FORMAT_RGBA8,guess))

func stuff(shader:Shader,how:={})->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=shader
	m.set_shader_parameter("cells",cells)
	for k in how:m.set_shader_parameter(k,how[k])
	all.append(m)
	return m

func each(what:String,v):for m in all:m.set_shader_parameter(what,v)

## The middle of every hole between a and b: [x, y, how wide, whose turn it is]
func middles(a:Vector2,b:Vector2,cell:=.024,wide:=.0072)->Array:
	var out:=[]
	for y in range(floori(a.y/(cell*.866)),ceili(b.y/(cell*.866))+1):
		var odd:=.5*posmod(y,2)
		for x in range(floori(a.x/cell),ceili(b.x/cell)+1):
			var i:=(posmod(y,N)*N+posmod(x,N))*4
			var c:=Vector2((x+odd+.5+(guess[i]/255.-.5)*.44)*cell,(y+.5+(guess[i+1]/255.-.5)*.44)*cell*.866)
			if c.x>a.x and c.x<b.x and c.y>a.y and c.y<b.y:out.append([c.x,c.y,wide*(.62+.62*guess[i+2]/255.),guess[i+3]/255.])
	return out

## A soft thing with a round end. One long, one thick, along z.
static func grub()->ArrayMesh:
	var line:=[]
	for i in 15:line.append(Vector2(1.-.12*i/14.,.90*i/14.))
	for i in 6:line.append(Vector2(.88*cos(PI*.5*(i+1)/6.),.90+.10*sin(PI*.5*(i+1)/6.)))
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in line.size():
		for k in 11:
			var a:=TAU*k/10.
			st.set_smooth_group(0)
			st.set_uv(Vector2(k/10.,line[i].y))
			st.set_normal(Vector3(cos(a),sin(a),.0 if i<15 else (i-14)*.5).normalized())
			st.add_vertex(Vector3(cos(a)*line[i].x,sin(a)*line[i].x,line[i].y))
	for i in line.size()-1:
		for k in 10:
			var q:=i*11+k
			for v in [q,q+11,q+1,q+1,q+11,q+12]:st.add_index(v)
	return st.commit()

## places: [Transform3D (z out of the hole, already as long and as thick as it should be), when 0..1]
func grubs(parent:Node,places:Array)->MultiMeshInstance3D:
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=grub()
	mm.instance_count=places.size()
	for i in places.size():
		mm.set_instance_transform(i,places[i][0])
		mm.set_instance_custom_data(i,Color(places[i][1],fmod(i*.618,1.),fmod(i*.377,1.),fmod(i*.271,1.)))
	var n:=MultiMeshInstance3D.new()
	n.multimesh=mm
	n.material_override=stuff(WORM)
	n.extra_cull_margin=1.
	n.set_meta("no_touch",true)
	parent.add_child(n)
	return n
