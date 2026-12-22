extends Control
## Where to go, without a map. A room answers goal(): {"at": Vector3, "say": "The lamp. By the bed."} or {}.
## If the player isn't getting there, in this order: the place itself takes a little light, then a small mark at the edge
## of the picture (or over the place) shows the side, then he says it. H asks for all of it at once.
## Nothing here appears while the room is hushed, in a scare, or while E already does something.
var room
var glow:=OmniLight3D.new()
var asked:=-9.
var lost:=0.                        # seconds without getting nearer
var best:=99.
var place:=Vector3.INF
var mark:=0.
var told:=0.
var shown:=0                        # tests: how often a mark came up

func build(r):
	room=r
	size=Vector2(640,360)
	mouse_filter=MOUSE_FILTER_IGNORE
	glow.light_color=Color("ffb56b")
	glow.light_energy=0.
	glow.omni_range=1.7
	glow.omni_attenuation=1.3
	glow.light_specular=.15
	r.view.add_child(glow)
	r.add_child(self)
	return self

func ask():
	asked=room.t
	told=0.
	lost=maxf(lost,30.)

func frame(dt:float):
	var g:Dictionary=room.goal() if room.t>=room.controls_at and room.scare<0. and room.exiting<0. else {}
	var calm:bool=not room.hushed()
	if g.is_empty():
		glow.light_energy=move_toward(glow.light_energy,0.,dt)
		mark=move_toward(mark,0.,dt*3.)
		lost=0.
		place=Vector3.INF
		queue_redraw()
		return
	var at:Vector3=g.at
	var far:=Vector2(at.x-room.cam.position.x,at.z-room.cam.position.z).length()
	if place==Vector3.INF or place.distance_to(at)>1.2:
		best=far
		lost=0.
		told=0.
	place=at
	if far<best-.5:
		best=far
		lost=maxf(0.,lost-4.)
	var here:bool=room.offered!="" and (room.loose==null or room.loose.offering=="")
	if here:lost=0.
	elif calm:lost+=dt
	var slow:float=g.get("wait",1.)
	var on:float=smoothstep(3.*slow,7.*slow,lost) if not here else 0.
	glow.global_position=at+Vector3(g.get("off",Vector3(0,.25,0)))
	glow.light_energy=lerpf(glow.light_energy,on*float(g.get("light",.42))*(.82+.18*sin(room.t*1.7)),1.-exp(-dt*2.))
	var want:bool=calm and not here and (lost>9.*slow or room.t-asked<6.)
	if want and mark<=0.:shown+=1
	mark=move_toward(mark,1. if want else 0.,dt*(1.6 if want else 3.))
	if calm and g.has("say") and not here and room.said()=="" and room.caption.text=="" and (lost>15.*slow or room.t-asked<1.) and told<=0.:
		told=14.
		room.say(g.say,3.4)
	told=maxf(0.,told-dt)
	queue_redraw()

func _draw():
	if mark<=.01 or place==Vector3.INF:return
	var local:Vector3=room.cam.global_transform.affine_inverse()*(place+Vector3(0,.12,0))
	var tone:=Color(1.,.86,.62,.88*mark)
	var dark:=Color(0,0,0,.6*mark)
	var up:=2.*sin(room.t*2.6)
	var inside:=false
	if local.z<-.2:
		var p:Vector2=room.cam.unproject_position(place+Vector3(0,.12,0))*640./float(room.view.size.x)
		if Rect2(46,40,548,250).has_point(p):
			inside=true
			# Four small corners round the place, like a camera finding focus.
			var r:=clampf(46./maxf(.6,-local.z),11.,34.)+up*.6
			for s in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
				var c:Vector2=p+s*r
				for q in [[dark,3.2],[tone,1.5]]:
					draw_line(c,c-Vector2(s.x*5.,0),q[0],q[1],true)
					draw_line(c,c-Vector2(0,s.y*5.),q[0],q[1],true)
	if not inside:
		var side:=1. if local.x>=0. else -1.
		var y:=clampf(180.-local.y/maxf(.7,Vector2(local.x,local.z).length())*160.,90.,240.)
		var tip:=Vector2(320.+side*(292.+up),y)
		for q in [[dark,4.],[tone,1.8]]:
			draw_polyline(PackedVector2Array([tip-Vector2(side*9.,11.),tip,tip-Vector2(side*9.,-11.)]),q[0],q[1],true)
