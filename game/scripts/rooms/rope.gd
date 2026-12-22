extends MeshInstance3D
## A rope you can see, touch and lose. 34 points, held together by their spacing and pulled down by their weight.
##   step(dt, top, tail, hold, pins)   top: where it hangs from, or null once nothing holds it. tail: where the rest of it,
##   hanging below, pulls the last point; hold 0..1 how hard. pins: places the rope has to pass through, one for each hand. It runs through them; it isn't nailed to them.
##   lay(points)  put it along a fixed path instead.     point_at(y)  where the rope is at that height.
const N:=34
const GAP:=.14
var at:=PackedVector3Array()
var was:=PackedVector3Array()
var stuff:=ShaderMaterial.new()
var left:=0.
var run:=0.
var gap:=GAP
var fast:=0.          # 0..1, running too quickly to see the strands
var ringing:=0.       # metres it shivers when it is pulled tight
var clock:=0.

func _init():
	at.resize(N)
	was.resize(N)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings:=(N-1)*5
	var sides:=15
	for i in rings+1:
		for k in sides+1:
			st.set_uv(Vector2(k/float(sides),i/float(rings)))
			st.add_vertex(Vector3.ZERO)
	for i in rings:
		for k in sides:
			var a:=i*(sides+1)+k
			for j in [a,a+1,a+sides+1,a+1,a+sides+2,a+sides+1]:st.add_index(j)
	mesh=st.commit()
	stuff.shader=preload("res://scripts/rooms/rope.gdshader")
	material_override=stuff
	custom_aabb=AABB(Vector3(-60,-900,-60),Vector3(120,920,120))

func hang(top:Vector3):
	for i in N:
		at[i]=top+Vector3(0,-GAP*i,0)
		was[i]=at[i]
	_draw_it()

func lay(points:Array):
	for i in N:
		var f:=i*(points.size()-1.)/(N-1.)
		var k:=mini(int(f),points.size()-2)
		at[i]=(points[k] as Vector3).lerp(points[k+1],f-k)
	gap=points[0].distance_to(points[-1])/(N-1.)
	_draw_it()

func step(dt:float,top,tail:Vector3,hold:float,pins:=[]):
	left=minf(left+dt,.05)
	while left>=1./120.:
		left-=1./120.
		var h:=1./120.
		for i in N:
			var v:=(at[i]-was[i])*.992
			was[i]=at[i]
			at[i]+=v+Vector3(0,-9.81*h*h,0)
		at[N-1]=at[N-1].lerp(tail,hold*.35)
		for k in 14:
			if top!=null:at[0]=top
			for p in pins:_through(p)
			for i in N-1:
				var d:=at[i+1]-at[i]
				var far:=d.length()
				# A rope only resists being longer. Pushed together, it just folds.
				if far<=gap:continue
				var push:=d*((far-gap)/maxf(far,.0001)*.5)
				at[i]+=push
				at[i+1]-=push
			# Thick rope won't fold double: it bows.
			for i in N-2:
				var d:=at[i+2]-at[i]
				var far:=d.length()
				if far<gap*1.86:
					var push:=d*((far-gap*1.86)/maxf(far,.0001)*.22)
					at[i]+=push
					at[i+2]-=push
	if top!=null:at[0]=top
	_draw_it()

## Between two points of the rope, sideways only, shared by how near each is. So a hand moving along it never makes it jump.
func _through(p:Vector3):
	for i in N-1:
		if at[i].y<p.y or at[i+1].y>=p.y:continue
		var f:=(at[i].y-p.y)/maxf(.0001,at[i].y-at[i+1].y)
		var off:=p-at[i].lerp(at[i+1],f)
		off.y=0.
		var w:=(1.-f)*(1.-f)+f*f
		if i>0:at[i]+=off*(1.-f)/w
		at[i+1]+=off*f/w
		return

func _draw_it():
	stuff.set_shader_parameter("pts",at)
	stuff.set_shader_parameter("run",run)
	stuff.set_shader_parameter("gap",gap)
	stuff.set_shader_parameter("fast",fast)
	stuff.set_shader_parameter("ring",ringing)
	stuff.set_shader_parameter("clock",clock)

func nearest(y:float)->int:
	var best:=0
	for i in N:
		if absf(at[i].y-y)<absf(at[best].y-y):best=i
	return best

func point_at(y:float)->Vector3:
	for i in N-1:
		if at[i].y>=y and at[i+1].y<y:return at[i].lerp(at[i+1],(at[i].y-y)/maxf(.0001,at[i].y-at[i+1].y))
	return Vector3(at[0].x,y,at[0].z)
