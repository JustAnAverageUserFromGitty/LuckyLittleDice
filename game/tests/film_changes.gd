extends SceneTree
## Films of the newest changes, for the user. Only for --write-movie: -s tests/film_changes.gd -- hands|wipe|insides|walk ROOM
var m
var r
var a:=OS.get_cmdline_user_args()
func secs(s:float):
	var to:float=m.t_time+s
	while m.t_time<to:
		m.glow=maxf(m.glow,60.)
		await process_frame
func point(at:Vector2):
	var e:=InputEventMouseMotion.new()
	e.position=at
	root.push_input(e,true)
	m.touch.mouse=at
	arrow.position=at-Vector2.ONE
var arrow:=TextureRect.new()                   # the system's own cursor isn't in a recording
func glide(to:Vector2,s:float):
	var from:Vector2=m.touch.mouse
	var t0:float=m.t_time
	while m.t_time<t0+s:
		point(from.lerp(to,m.touch.ease_((m.t_time-t0)/s)))
		await process_frame
func show_arrow():
	arrow.visible=not m.cursor_grab.on
	arrow.texture=ImageTexture.create_from_image(m.cursor_image())
	arrow.size=arrow.texture.get_size()
func gesture(g:String,faces:Array,words:=[],plan:=""):
	m.cursor_grab.last_at=-9999.
	m.touch.start(["x_"+g,"A","any",faces,g,words],false)
	if plan!="":m.touch.plan=plan
	while not m.touch.now.is_empty() or m.cursor_grab.on:
		show_arrow()
		await process_frame
	if plan in ["throw","eat"]:point(m.cursor_grab.at)
	show_arrow()
	await secs(.5)
func hold(code:Key,down:bool):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)
func press(code:Key):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	r._input(e)
func look(yaw:float,pitch:float,s:float):
	var y0:float=r.yaw
	var p0:float=r.pitch
	var t0:float=r.t
	while r.t<t0+s:
		var k:float=m.touch.ease_((r.t-t0)/s)
		r.yaw=lerp_angle(y0,yaw,k)
		r.pitch=lerpf(p0,pitch,k)
		await process_frame
func to_thing(b,s:float):
	var d:Vector3=b.position-r.cam.position
	await look(atan2(-d.x,-d.z),atan2(d.y,Vector2(d.x,d.z).length()),s)
func wait_room(s:float):
	var t0:float=r.t
	while r.t<t0+s:await process_frame
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var room=load("res://scripts/rooms/room.gd")
	room.leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.cursor_grab.leave_mouse=true
	m.morph.next_at=9999.
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock]:
		if n is Node:n.set_process(false)
	arrow.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	arrow.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var over:=CanvasLayer.new()
	over.layer=60
	root.add_child(over)
	over.add_child(arrow)
	arrow.hide()
	await secs(1.)
	match a[0]:
		"hands":
			m.do_roll()
			while m.busy:await process_frame
			point(Vector2(330,230))
			await secs(1.4)
			await gesture("wave",[["happy",2.2]],["Hi!",.35," Hi hi hi."])
			await gesture("peek",[["giggle",3.2]],["You can't see me.",.8," ...You can see me."])
			await glide(m.pip_rect.global_position+Vector2(58,24),.8)
			await gesture("grab",[["surprised",.5],["held",1.2],["giggle",1.6]],["Ooh. Mine!"],"throw")
			await glide(m.pip_rect.global_position+Vector2(58,30),1.)
			await gesture("grab",[["pout",.7],["smirk",1.],["giggle",1.5]],["Okay. That's it."],"eat")
			await glide(Vector2(200,150),.8)
			await secs(.6)
			m.hz.answers.merge({"group_photo":true,"fake_end":true,"story":0.},true)
			for k in ["admitted","devlog","fakeend"]:m.hz.meta.append(k)
			m.morph.set_process(false)
			m.runs=14
			m.alive.preview={"wounds":2,"sewn":2}
			m._rebuild_faces()
			await secs(.6)
			await gesture("hush",[["watch",2.4]])
			await glide(m.pip_rect.global_position+Vector2(58,30),.8)
			await gesture("grab",[["watch",3.2]],[],"stain")
			await glide(Vector2(300,200),1.)
			await secs(1.)
		"wipe":
			for way in ["palm","other","fog","smash"]:
				m.hz.answers.merge({"blood":.5,"flood":.3,"wounds":1,"sewn":1},true)
				m.morph.begin_wipe()
				var w=m.morph.wipe
				w.route=way
				if way=="other":w.lines=["Many hands, light work.","Someone taught me that.","...","Both of mine are over here."]
				if way=="palm":w.lines[2]="The tissue's gone all soft."
				w.elapsed={"palm":6.2,"other":3.6,"fog":10.6,"smash":14.6}[way]
				while is_instance_valid(w) and w.active:await process_frame
				await secs(.4)
		"insides":
			m.hz.answers.merge({"group_photo":true,"fake_end":true,"story":0.},true)
			for k in ["admitted","devlog","fakeend"]:m.hz.meta.append(k)
			for e in m.meta.EVENTS:m.hz.meta.append(e["id"])
			m.runs=14
			m.menus.flashes_ok=true
			var s:=3.4
			m.stage.pivot_offset=Vector2.ZERO
			m.stage.scale=Vector2.ONE*s
			for n in 5:
				m.alive.preview={"wounds":n+1,"sewn":n}
				m._rebuild_faces()
				m.stage.position=Vector2(320,180)-(m.pip_rect.position+Vector2(34,34))*s
				await secs(2.2)
			m.stage.scale=Vector2.ONE
			m.stage.position=Vector2.ZERO
			m.alive.preview={}
			m.hz.answers["wounds"]=5
			m.hz.answers["sewn"]=5
			m._rebuild_faces()
			var mo=m.morph
			mo.force=true
			mo.any_stage=true
			mo.test_hold=1
			await secs(1.)
			mo.tear_next()
			var seen:=false
			while mo.busy:
				await process_frame
				var there:=false
				for c in mo.get_children():
					if c.get_script()==mo.AllYourFault:there=true
				if there:seen=true
				elif seen:break
			await secs(2.)
		"walk":
			m.fears.open_room(a[1],true)
			r=m.meta.hall
			while not r.visible or r.t<r.controls_at+.2:await process_frame
			var things:Array=r.loose.things.filter(func(b):return b.get_meta("kind") in ["ball","bucket","can"])
			var b=things[0]
			await look(r.yaw,-.75,.9)
			hold(KEY_W,true)
			await wait_room(1.3)
			hold(KEY_W,false)
			await wait_room(.5)
			for k in mini(2,things.size()):
				b=things[k]
				await to_thing(b,.8)
				var t0:float=r.t
				hold(KEY_W,true)
				var moved:=false
				while r.t<t0+4. and not moved:
					var d:Vector3=b.position-r.cam.position
					r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.12)
					r.pitch=lerpf(r.pitch,atan2(d.y,Vector2(d.x,d.z).length()),.10)
					moved=b.linear_velocity.length()>.5
					await process_frame
				hold(KEY_W,false)
				await wait_room(1.1)
			await to_thing(b,.5)
			var t1:float=r.t
			hold(KEY_W,true)
			while r.t<t1+3.:
				var d:Vector3=b.position-r.cam.position
				r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.15)
				r.pitch=lerpf(r.pitch,atan2(d.y,Vector2(d.x,d.z).length()),.15)
				if Vector2(d.x,d.z).length()<.95:break
				await process_frame
			hold(KEY_W,false)
			await wait_room(.4)
			await to_thing(b,.3)
			press(KEY_E)
			await wait_room(1.)
			await look(r.yaw+1.9,-.15,1.4)
			# Thrown with the turn of his body.
			look(r.yaw-1.1,.05,.35)
			await wait_room(.22)
			press(KEY_E)
			await wait_room(1.8)
			press(KEY_H)
			await wait_room(1.2)
			var g:Dictionary=r.goal()
			if not g.is_empty():
				var d:Vector3=g.at-r.cam.position
				await look(atan2(-d.x,-d.z),atan2(d.y,Vector2(d.x,d.z).length()),1.2)
			await wait_room(1.6)
	print("PASS film")
	quit()
