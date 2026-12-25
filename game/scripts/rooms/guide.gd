extends Control
## Where to go, without a map. A room answers goal(): {"at": Vector3, "say": "The lamp. By the bed."} or {}.
## If the player isn't getting there, in this order: the place itself takes a little light, then a small mark at the edge
## of the picture (or over the place) shows the side, then he says it. H asks for all of it at once.
## A goal with "now" is urgent: its mark is up at once and stays, with "name" and the metres under it. "via" is the next corner
## on the way there, and the mark waits at that corner until the place itself can be seen.
## task(): {"words", "key"?, "bar"?, "hot"?, "always"?} is what to do this very moment, at the top of the picture.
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

func _notification(what:int):
	if what==NOTIFICATION_PREDELETE:preload("res://scripts/core/tidy.gd").pieces(self)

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

var urgent:=false
var named:=""
var metres:=0.
var corner:=false
var aim_at:=Vector3.INF
var job:={}                         # what task() said last
var job_a:=0.
var font:Font
var top:=0.

func frame(dt:float):
	var now_:Dictionary=room.task() if room.scare<0. and room.exiting<0. else {}
	if room.hushed() and not now_.get("always",false):now_={}      # "always": also where everything holds its breath
	if not now_.is_empty():
		if job.get("words","")!=now_.words:top=room.t
		job=now_
	job_a=move_toward(job_a,0. if now_.is_empty() else 1.,dt*4.)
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
	urgent=g.get("now",false)
	named=g.get("name","")
	metres=far
	if urgent:
		var next:Vector3=g.get("via",at)
		corner=next.distance_to(at)>1.
		# It glides from corner to corner instead of jumping.
		aim_at=next if mark<=.02 or aim_at==Vector3.INF else aim_at.lerp(next,1.-exp(-dt*7.))
	else:aim_at=at
	if far<best-.5:
		best=far
		lost=maxf(0.,lost-4.)
	var here:bool=room.offered!="" and (room.loose==null or room.loose.offering=="")
	if here:lost=0.
	elif calm:lost+=dt
	var slow:float=g.get("wait",1.)
	var on:float=smoothstep(3.*slow,7.*slow,lost) if not here else 0.
	glow.global_position=at+Vector3(g.get("off",Vector3(0,.25,0)))
	if urgent and calm:on=1.
	glow.light_energy=lerpf(glow.light_energy,on*float(g.get("light",.42))*(.82+.18*sin(room.t*1.7)),1.-exp(-dt*2.))
	var want:bool=calm and not here and (urgent or lost>9.*slow or room.t-asked<6.)
	if want and mark<=0.:shown+=1
	mark=move_toward(mark,1. if want else 0.,dt*(1.6 if want else 3.))
	if calm and g.has("say") and not here and room.said()=="" and room.caption.text=="" and (lost>15.*slow or room.t-asked<1.) and told<=0. and not urgent:
		told=14.
		room.say(g.say,3.4)
	told=maxf(0.,told-dt)
	queue_redraw()

func _write(words:String,at:Vector2,size_:int,tone:Color):
	if font==null:font=room.prompt_text.get_theme_font("font")
	var w:=font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x
	at.x=clampf(at.x,w*.5+12.,628.-w*.5)         # all of it stays on the screen
	draw_string_outline(font,at-Vector2(w*.5,0),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,4,Color(0,0,0,.72*tone.a))
	draw_string(font,at-Vector2(w*.5,0),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,tone)

## What to do now: one line, a key to hold if there is one, and how much of it is left.
func _task():
	if job_a<=.01 or job.is_empty():return
	if font==null:font=room.prompt_text.get_theme_font("font")
	var hot:float=job.get("hot",0.)
	var tone:=Color("f1ede0").lerp(Color("ff8d74"),hot)
	tone.a=job_a
	var fresh:=exp(-(room.t-top)*3.)
	var size_:=17
	var key:String=job.get("key","")
	var w:=font.get_string_size(job.words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_).x
	var kw:=font.get_string_size(key,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+18. if key!="" else 0.
	var gap:=10. if key!="" else 0.
	var x:=320.-(w+kw+gap)*.5
	draw_rect(Rect2(x-14,24-fresh*2.,w+kw+gap+28,28+fresh*4.),Color(.025,.027,.035,.66*job_a))
	if key!="":
		var r:=Rect2(x,28,kw,20)
		var down:bool=job.get("down",false)
		draw_rect(r,Color(tone,(.92 if down else .10+.10*sin(room.t*7.))*job_a))
		draw_rect(r,tone,false,1.4)
		draw_string(font,Vector2(x+9,43),key,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color(.05,.05,.06,job_a) if down else tone)
	draw_string(font,Vector2(x+kw+gap,44),job.words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,tone)
	if job.has("bar"):
		draw_rect(Rect2(230,56,180,4),Color(0,0,0,.6*job_a))
		draw_rect(Rect2(230,56,180.*clampf(job.bar,0.,1.),4),tone)

func _draw():
	_task()
	if urgent and aim_at!=Vector3.INF and mark>.01:
		_urgent()
		return
	if mark<=.01 or place==Vector3.INF:return
	var local:Vector3=room.cam.global_transform.affine_inverse()*(place+Vector3(0,.12,0))
	var tone:=Color(1.,.86,.62,.88*mark)
	var dark:=Color(0,0,0,.6*mark)
	var up:=2.*sin(room.t*2.6)
	var inside:=false
	if local.z<-.2:
		var p:Vector2=seen_at(place+Vector3(0,.12,0))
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

## The way to somewhere he has to be right now.
func _urgent():
	var local:Vector3=room.cam.global_transform.affine_inverse()*aim_at
	var tone:=Color(1.,.80,.42,.95*mark)
	var dark:=Color(0,0,0,.65*mark)
	var beat:=2.2*sin(room.t*5.)
	var words:="%s  %d m"%[named,roundi(metres)]
	if local.z<-.2:
		var p:Vector2=seen_at(aim_at)
		if Rect2(40,72,560,200).has_point(p):
			if corner:
				# round this corner: an arrow that points down at it
				for q in [[dark,6.],[tone,3.]]:draw_polyline(PackedVector2Array([p+Vector2(-11,-15+beat),p+Vector2(0,-4+beat),p+Vector2(11,-15+beat)]),q[0],q[1],true)
			else:
				var r:=clampf(75./maxf(.6,-local.z),13.,46.)+beat*.5
				for s in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
					var c:Vector2=p+s*r
					for q in [[dark,5.],[tone,2.6]]:
						draw_line(c,c-Vector2(s.x*8.,0),q[0],q[1],true)
						draw_line(c,c-Vector2(0,s.y*8.),q[0],q[1],true)
				p.y-=r-12.
			_write(words,Vector2(clampf(p.x,70.,570.),p.y-24.+beat*.4),13,tone)
			return
	var side:=1. if local.x>=0. else -1.
	var tip:=Vector2(320.+side*(286.+beat),170.)
	for q in [[dark,7.],[tone,3.6]]:draw_polyline(PackedVector2Array([tip-Vector2(side*13.,17.),tip,tip-Vector2(side*13.,-17.)]),q[0],q[1],true)
	_write(words,Vector2(320.+side*250.,206.),13,tone)

## Where a point is in the picture. In F095 the picture can be the wrong way round.
func seen_at(p:Vector3)->Vector2:
	var q:Vector2=room.cam.unproject_position(p)*640./float(room.view.size.x)
	return Vector2(640.-q.x,q.y) if room.picture_!=null and room.picture_.flip_h else q
