extends SceneTree
## How he looks round and gets along (rooms/tempo.gd, core/look.gd, rooms/gait.gd), as in every other game seen through somebody's eyes:
## the picture goes exactly where the mouse goes in the same frame, Shift runs until his breath is gone, Ctrl crouches, he starts and stops
## quickly, and along a wall he slides instead of sticking.
##   -s tests/move_test.gd -- F002|F095|F001...     (any 3D room that lets him walk at once)
const Look:=preload("res://scripts/core/look.gd")
const Tempo:=preload("res://scripts/rooms/tempo.gd")
var m
var r
var bad:=0
func _init():_run.call_deferred()
func check(ok:bool,what:String):
	print("ok   " if ok else "FAIL ",what)
	if not ok:bad+=1
func hold(code:Key,down:bool):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=down
	Input.parse_input_event(k)
	Input.flush_buffered_events()
func wait(s:float):
	var to:float=r.t+s
	while is_instance_valid(r) and r.t<to:await process_frame
func flick(by:Vector2):
	var e:=InputEventMouseMotion.new()
	e.screen_relative=by
	e.relative=by
	r._input(e)
func seen()->Vector2:
	var f:Vector3=-r.cam.global_basis.z
	return Vector2(asin(clampf(f.y,-1.,1.)),atan2(-f.x,-f.z))
func at()->Vector2:return Vector2(r.cam.position.x,r.cam.position.z)

func _run():
	var id:String=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room(id,true),"opens")
	r=m.meta.hall
	if r==null:
		quit(2)
		return
	while not r.visible:await process_frame
	while r.t<maxf(r.controls_at,0.)+.3:await process_frame
	if id=="F001":
		while r.t<r.INTRO_END+.5:await process_frame
	if id=="F013":                               # up on the gantry, where he walks
		r.height=1.30
		while r.phase!="deck":await process_frame
		r.on=0
		await wait(1.)
	preload("res://scripts/rooms/fright.gd").off=true
	await wait(.5)

	# ---- looking
	Look.speed=1.
	Look.flipped=false
	r.pitch=0.
	await wait(.6)
	var rest:=seen()-Vector2(r.pitch,r.yaw)
	var far:=0.
	for i in 24:
		flick(Vector2(38.*sin(i*.9),9.*cos(i*.7)))
		var want:=Vector2(r.pitch,r.yaw)
		await process_frame
		# frame() of this very picture has run now
		var d:=seen()-want-rest
		far=maxf(far,Vector2(d.x,wrapf(d.y,-PI,PI)).length())
	check(far<.030,"the picture is where the mouse is, in the same frame: %.3f rad off at most"%far)
	var y0:float=r.yaw
	flick(Vector2(100,0))
	var one:float=y0-r.yaw
	Look.speed=2.1
	y0=r.yaw
	flick(Vector2(100,0))
	check(absf((y0-r.yaw)/one-2.1)<.01,"mouse speed 210 %%: %.2f times as far"%((y0-r.yaw)/one))
	Look.speed=1.
	r.pitch=0.
	flick(Vector2(0,40))
	var down:float=r.pitch
	r.pitch=0.
	Look.flipped=true
	flick(Vector2(0,40))
	check(down<-.05 and is_equal_approx(r.pitch,-down),"up and down can be swapped")
	Look.flipped=false
	r.pitch=0.

	# ---- walls
	var stuck:=0
	var tried:=0
	var b:Rect2=r.bounds
	var stand:Vector3=r.cam.position
	for ix in 26:
		for iz in 40:
			var p:=b.position+b.size*Vector2((ix+.5)/26.,(iz+.5)/40.)
			var from:=Vector3(p.x,stand.y,p.y)
			if r._collide(from,p).distance_to(p)>.0001:continue          # not a place to stand
			for a in 8:
				var d:=Vector2.from_angle(PI*.25*a+.39)*.05
				var to:Vector2=(p+d).clamp(b.position,b.end)
				var got:Vector2=r._collide(from,to)
				if got.distance_to(p)>.012:continue
				var free:=0.
				for q in [Vector2(d.x,0),Vector2(0,d.y)]:
					var alone:Vector2=(p+q).clamp(b.position,b.end)
					if alone.distance_to(p)>.012 and r._collide(from,alone).distance_to(alone)<.0001:free=maxf(free,absf(q.x+q.y))
				if free>.012:
					stuck+=1
					if stuck<4:print("     stuck at ",p," going ",d)
			tried+=1
	check(stuck==0,"he slides along everything: %d stuck of %d places"%[stuck,tried])

	# ---- walking, running, crouching. Where there is room for it: the longest free way from here
	var best:=0.
	var way:=0.
	var here:=at()
	for a in 32:
		var ang:=TAU*a/32.
		var dir:=Vector2(-sin(ang),-cos(ang))
		var p:=here
		for i in 160:
			var n:Vector2=r._collide(Vector3(p.x,stand.y,p.y),(p+dir*.08).clamp(b.position,b.end))
			if n.distance_to(p+dir*.08)>.01:break
			p=n
		if p.distance_to(here)>best:
			best=p.distance_to(here)
			way=ang
	print("     free way ",snappedf(best,.1)," m, walk ",r.speed)
	r.yaw=way
	r.trunk=way
	r.pitch=0.
	await wait(.2)
	if id=="MARCO":r.seeker.state="done"          # not now
	if best>1.6 and not r.speed<.1:
		var from_t:float=r.t
		hold(KEY_W,true)
		while r.t<from_t+.30:await process_frame
		var early:float=r.bearing.vel.length()
		check(early>r.speed*.80,"after three tenths he walks: %.2f of %.2f"%[early,r.speed])
		await wait(.25)
		hold(KEY_W,false)
		var p1:=at()
		await wait(.30)
		var p2:=at()
		await wait(.4)
		check(at().distance_to(p2)<.05 and p1.distance_to(at())<.30,"and stands still again: %.2f m further"%p1.distance_to(at()))
		# down
		var y:float=r.cam.position.y
		hold(KEY_CTRL,true)
		await wait(.9)
		check(y-r.cam.position.y>r.eye*.30,"crouches: %.2f lower"%(y-r.cam.position.y))
		hold(KEY_CTRL,false)
		await wait(1.)
		check(absf(y-r.cam.position.y)<.05,"and up again: %.3f"%(y-r.cam.position.y))
		# run, to and fro
		var base:float=r.speed
		var fast:=0.
		var shots:=0
		hold(KEY_SHIFT,true)
		hold(KEY_W,true)
		var ran:=0.
		var there:=at()
		var next:=clampf(best*.75,1.2,20.)
		var until:float=r.t+20.
		while r.t<until and not r.tempo.winded:
			if at().distance_to(there)>next:
				there=at()
				r.yaw+=PI
				r.trunk=r.yaw
				next=clampf(best*.75,1.2,20.)
			fast=maxf(fast,r.going)
			ran+=r.get_process_delta_time()
			if closed_(): break
			if OS.get_cmdline_user_args().has("shots") and ran>1.2 and shots<9 and int(ran*30)%4==0:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("user://scopo_%02d_run_%s.jpg"%[shots,id],.92)
				shots+=1
			await process_frame
		var want:float=maxf(base,minf(base*lerpf(1.,r.tempo.rush,smoothstep(.95,1.25,base)),Tempo.RUN_MOST))
		print("     ran ",snappedf(fast,.01)," of ",snappedf(want,.01),", breath gone after ",snappedf(ran,.1)," s, wind ",snappedf(r.tempo.wind,.01))
		if want>base*1.12:
			check(fast>base*1.15,"Shift runs: %.2f against %.2f"%[fast,base])
			if best>4.:check(r.tempo.winded and ran>7. and ran<16.,"and his breath gives out: %.1f s"%ran)
		hold(KEY_SHIFT,false)
		hold(KEY_W,false)
		await wait(1.5)
		check(r.cam.fov<=r.tempo.own_fov+.05,"the picture is as wide as before: %.2f"%r.cam.fov)
	else:print("     no way to walk here")
	print("PASS move " if bad==0 else "FAIL move ",id)
	quit(bad)

func closed_()->bool:return not is_instance_valid(r) or r.closed
