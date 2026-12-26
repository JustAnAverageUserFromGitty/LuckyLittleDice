extends "res://scripts/rooms/frights/own.gd"
## Fear of mirrors. All of it is in the glass or on it, and never in the room.
##   taps    knuckles on glass, from the other side, behind his back. When he looks there is only what a hand has left
##   back    he looks at himself, and the one in the glass turns round. He sees the back of his own head, which nobody ever does (Magritte painted that)
##   behind  he looks at himself, and there is somebody at his shoulder. Only in there
##   cracks  one of the pictures on the wall bursts, with him in it
var glass:=""
var pose:={}
var until:=0.
var n:=0
var burst:={}
var man_ready:=""

func names()->Array:return ["taps","back","behind","cracks"]
func loud()->Array:return ["behind","cracks"]
func shown()->Array:return ["behind"]
func _init(room):
	super(room)
	read(["web/glass0","web/glass1","web/glass2","web/glass3","web/crack","shock/glass"])

func _there()->Array:return ["bath","crack","window","tv","cheval"].filter(func(q):return not r.glasses[q].get("away",false))

func may(kind:String)->bool:
	glass=""
	match kind:
		"taps":
			var near:=6.5
			for q in _there():
				var d:Dictionary=r.glasses[q]
				var far:float=d.glass.global_position.distance_to(r.cam.position)
				if far<1.3 or far>=near or d.glass.in_view() or off(d.glass.global_position)<70. or d.has("pressed"):continue
				near=far
				glass=q
		"back","behind":
			if r.going>.45:return false
			for q in _there():
				if r.glasses[q].show=="him" and r.looking_into(q,2.1 if kind=="back" else 1.9,.74) and r.glasses[q].glass.visible_at(r.cam.position-Vector3(0,.2,0),-.04):glass=q
		"cracks":
			var g=r.glasses.photos.glass
			if burst.is_empty() and g.global_position.distance_to(r.cam.position)<4.5 and not g.in_view():glass="photos"
	return glass!=""

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

func _taps(u:float,_dt:float,first:bool):
	var d:Dictionary=r.glasses[glass]
	var p:Vector3=d.glass.global_position
	var m:ShaderMaterial=d.faces[0]
	if first:
		n=0
		until=0.
		for i in 9:
			at([.0,.30,.60,2.2,2.46,2.72,4.1,4.28,4.46][i],func():
				if until==0.:sound("web/glass%d"%(randi()%4),p,[-13.,-9.,-5.][i/3],.62))
		var s:Vector2=m.get_shader_parameter("size")
		m.set_shader_parameter("print_at",Vector2(s.x*.10,s.y*.02))
	if until==0. and (off(p)<40. and d.glass.on or u>7.):
		until=u
		queue.clear()
		f.log_[-1].append("looked" if u<=7. else "missed")
	# What it left goes, as breath does.
	if not d.has("pressed"):m.set_shader_parameter("print",(.85 if until==0. else .85*(1.-smoothstep(1.5,5.5,u-until))) if u>.6 else 0.)
	if until>0. and u>until+5.6:f._over(0.)

const ROUND:=[.15,1.35,3.1]                      # it begins to turn, it has turned, it is over
func _back(u:float,_dt:float,first:bool):
	if first:
		until=0.
		pose={"of":glass,"since":r.t,"way":[-1.,1.].pick_random()}
		at(ROUND[0],func():sound("foley/cloth4",r.glasses[glass].glass.global_position-r.glasses[glass].glass.global_basis.z*.5,-17.,.86))
	# Until a blink, or until he has looked away.
	if not pose.is_empty() and (u>ROUND[2] or u>ROUND[1] and not r.looking_into(glass,2.6,.60)):
		if u>ROUND[2] and not calm():r.lens.material.set_shader_parameter("fault",.5)
		pose={}
		until=u
	elif pose.is_empty() and u>until+.09:
		r.lens.material.set_shader_parameter("fault",0.)
		f._over(0.)

## f095.gd asks before every reflection: what does the one in this glass do now?
func odd(which:String,now_:Dictionary)->Dictionary:
	if pose.is_empty() or pose.of!=which:return now_
	var k:=smoothstep(ROUND[0],ROUND[1],r.t-pose.since)
	return {"eye":now_.eye,"yaw":now_.yaw+PI*k*pose.way,"pitch":lerpf(now_.pitch,-.06,k),"hands":{} if k>.02 else now_.hands}

func _behind(u:float,dt:float,first:bool):
	var man=f.man
	var fwd:=ahead()
	if first:
		if man_ready!=glass:
			man_ready=glass
			r.glasses[glass].glass.only_there(man)
			for p in man.find_children("*","GeometryInstance3D",true,false):p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.side=[-1.,1.].pick_random()
		f._put(floor_(r.cam.position-fwd*.50+fwd.cross(Vector3.UP)*.27*f.side))
		man.rotation.y=atan2(fwd.x,fwd.z)
		man.show()
		man.play("Idle",0.)
		man.calm=0.
		man.watch=null
		man.nod=Vector3(.10,0,-.20*f.side)
		f._shock().strike("mirror",1.)
		var g_:Vector3=r.glasses[glass].glass.global_position
		var side_:float=f.side
		f._shock().look(func():return Vector3(g_.x,r.cam.global_position.y,g_.z)+r.cam.global_basis.x*.12*side_,.62)      # whoever was just turning away sees it after all
	if u<.50:
		man.lean=Vector3(.10+.16*smoothstep(0.,.3,u),0,0)
		man.step(dt,false)
	else:man.hide()
	r.lens.material.set_shader_parameter("fault",.35*(1.-u/.5) if u<.5 else 0.)
	f._over(1.6)

func _cracks(u:float,_dt:float,first:bool):
	if first:
		var d:Dictionary=r.glasses.photos
		var i:int=randi()%d.faces.size()
		var m:ShaderMaterial=d.faces[i]
		burst={"i":i}
		for q in ["seen_b","seen_c"]:m.set_shader_parameter(q,d.glass.picture.get_texture())
		m.set_shader_parameter("crack",1.)
		jolt(.8)
		sound("web/crack",d.glass.global_position,9.,.9)
		sound("shock/glass",d.glass.global_position,7.,1.)
	f._over(2.4)
