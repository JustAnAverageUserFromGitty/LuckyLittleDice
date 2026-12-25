extends MeshInstance3D
## Pencil on paper, written stroke by stroke. Space: x right, y up the page, in metres.
##   add("61 m",Vector2(x,y),height)   write(k) shows the first k metres of line; `tip` is where the pencil is.
const G:={"0":["6,0 2,1 0,4 1,8 4,9 7,7 7,3 5,0"],"1":["1,7 4,9 4,0"],"2":["0,7 2,9 5,9 6,7 5,5 0,0 6,0"],"3":["0,8 3,9 6,8 5,5 2,5 5,5 7,3 5,0 1,0"],
	"4":["5,0 5,9 0,3 7,3"],"5":["6,9 1,9 1,5 4,6 7,4 6,1 3,0 0,1"],"6":["5,9 1,5 0,2 3,0 6,1 6,4 3,5 1,4"],"7":["0,9 6,9 2,0"],"8":["4,5 1,7 3,9 6,7 2,4 1,1 4,0 6,2 4,5"],"9":["6,7 3,9 1,7 2,5 5,5 6,7 5,0"],
	"m":["0,0 0,5 2,5 3,0 3,4 5,5 6,0"],"s":["6,4 3,5 1,4 5,2 4,0 0,1"],"a":["6,4 3,5 0,2 2,0 5,2 6,5 6,0"],"f":["1,-3 3,5 5,9 7,8","0,4 6,5"],"e":["1,2 6,3 5,5 2,4 1,1 3,0 6,1"],"~":["0,0 3,9 5,1 8,8 10,0 13,4 16,2 19,5 24,3 32,5","3,-2 14,-1 30,0"],"-":["0,4 5,4"],".":["1,0 2,0"]}
var strokes:=[]          # each: Array of Vector2, resampled
var length:=0.
var shown:=0.
var tip:=Vector2.ZERO
var rng:=RandomNumberGenerator.new()

func _init():
	rng.seed=61
	mesh=ImmediateMesh.new()
	var m:=StandardMaterial3D.new()
	m.albedo_color=Color(.030,.028,.034,.94)
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness=.45
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	material_override=m

func add(words:String,at:Vector2,high:float):
	var x:=at.x
	for c in words:
		for s in G.get(c,[]):
			var raw:=[]
			for p in s.split(" "):
				var v:PackedStringArray=p.split(",")
				raw.append(Vector2(x,at.y)+(Vector2(float(v[0])+float(v[1])*.13,float(v[1]))+Vector2(rng.randf_range(-.35,.35),rng.randf_range(-.35,.35)))*high/9.)
			var path:=[]
			for i in raw.size()-1:
				for k in 6:path.append(raw[i].cubic_interpolate(raw[i+1],raw[maxi(i-1,0)],raw[mini(i+2,raw.size()-1)],k/6.))
			path.append(raw[-1])
			for i in path.size()-1:length+=path[i].distance_to(path[i+1])
			strokes.append(path)
		x+=high*(.42 if c==" " else .92)

func write(to:float):
	shown=to
	var im:ImmediateMesh=mesh
	im.clear_surfaces()
	var left:=to
	var open:=false
	for path in strokes:
		for i in path.size()-1:
			if left<=0.:break
			var a:Vector2=path[i]
			var b:Vector2=path[i+1]
			var d:=a.distance_to(b)
			if d<1e-7:continue
			if left<d:b=a.lerp(b,left/d)
			left-=d
			tip=b
			var n:=(b-a).normalized().orthogonal()*(.00072+.00024*sin(i*1.7+a.x*900.))
			if not open:
				im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
				open=true
			for v in [a-n,a+n,b+n,a-n,b+n,b-n]:
				im.surface_set_normal(Vector3.BACK)
				im.surface_add_vertex(Vector3(v.x,v.y,0))
		if left<=0.:break
	if open:im.surface_end()
