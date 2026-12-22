extends SceneTree
# Trailer unit. No live profile, hardware inputs or real desktop.
var m
var base:=OS.get_environment("SHOTS").replace("\\","/")
var job:=OS.get_cmdline_user_args()[0]
var r
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/trailer/") or not base.ends_with("/.wipe-check/core/trailer"):
		quit(2)
		return
	call_deferred("go")

func shot(tag:String,i:int):
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	assert(im.get_size()==Vector2i(1920,1080))
	assert(im.save_jpg(base+"/%s%04d.jpg"%[tag,i],.97)==OK)
	if i%120==0:print(tag," ",i)
func go():
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	root.size=Vector2i(1920,1080)
	preload("res://scripts/core/graphics.gd").choose(2,0)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	seed(235)
	for i in 16:await process_frame
	if job=="paper":
		for cue in ["paper_tick","paper_peel","paper_snap"]:
			assert(m.sfx.streams[cue].save_to_wav(base+"/"+cue+".wav")==OK)
	elif job=="pull":
		# Same staged trigger as the in-game preview. Only capture Pip's corner.
		m.morph.any_stage=true
		m.morph.tear_next()
		m.morph.any_stage=false
		for i in 690:
			await RenderingServer.frame_post_draw
			if i<180:continue
			var im:=root.get_texture().get_image().get_region(Rect2i(0,0,384,324))
			assert(im.save_png(base+"/pull%04d.png"%i)==OK)
			if i%60==0:print(i," ",m.morph.wounds())
	elif job=="finish":
		m.round_n=8
		m.charms=["sixes"]
		m.start_round()
		for attempt in 50:
			m.new_hand()
			m.cur=[5,5,5,5,0]
			m.held=[true,true,true,true,false]
			m.rolls=2
			m.refresh()
			seed(880+attempt)
			m.do_roll()
			if m.cur.back()==5 and m.busy:
				print("Rerolled ",m.cur," take ",attempt)
				for i in 148:
					if i==74:m.do_score()
					await shot("finish",i)
				break
			m.cancel_die_motion()
	elif job=="take2":
		await pickup()
	elif job=="sea" or job=="wreck":
		m.menus.camera_filter=2
		m.open_dive("Dive")
		r=m.dive_room
		while not r.visible:await process_frame
		r.guide=false
		r.reached=1e4
		r.flares_left=12
		r.light_flare()
		for i in 220:
			if r.unfocused:r._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
			r.resting=false
			r.fear_card.hide()
			r.flare.burn=12.
			var u:=i/220.
			var at:=Vector3(18,-58+2*u,-36-5*u)
			var d:=(Vector3(24,-63+15*u,-50)-at).normalized()
			r.cam.position=at
			r.pitch=asin(d.y)
			r.yaw=atan2(-d.x,-d.z)
			r.velocity=Vector3.ZERO
			if i<4:r.cam_kit.started=false
			r.last_tick=Time.get_ticks_msec()
			await shot(job,i)
	elif job=="night":
		m.meta._start_hall(true,true)
		r=m.meta.hall
		while not r.visible:await process_frame
		while r.t<11.:await process_frame
		for i in 280:
			r.line_until=0.
			r.cam.position=Vector3(.1,1.48,-2.5-i*.017)
			r.yaw=.23-i*.0015
			r.pitch=-.07
			r.torch.show()
			await shot("night",i)
	else:
		await table()
	if is_instance_valid(r):
		r.leave(false)
		for i in 240:
			if not is_instance_valid(r):break
			await process_frame
	await preload("res://tests/finish_audio.gd").drain(m)
	print("DONE ",job)
	quit()
func table():
	var laugh=preload("res://scripts/scream.gd").laugh(1034,2./9.)[0]
	laugh.save_to_wav(base+"/laugh.wav")
	m.friendship.configure(m,true)
	var wave:=TextureRect.new()
	m.morph._fit_paw(wave,1.,false,0)
	m.pip_rect.add_child(wave)
	m.say("HEWWO! :3","happy")
	for i in 5:
		m.friend_icons[i].texture.get_image().save_png(base+"/friend%d.png"%i)
	for i in 540:
		var u:=i/60.
		wave.visible=u>2.8 and u<6.6
		wave.position=Vector2(m.pip_rect.size.x-13,32+20*(1.-smoothstep(2.8,3.3,u))+18*smoothstep(6.,6.6,u))
		wave.rotation=.3+.48*sin(u*8.)
		wave.modulate.a=smoothstep(2.8,3.3,u)*(1.-smoothstep(6.,6.6,u))
		if i==400:m.say("And these are my friends!","happy")
		await shot("hi",i)
	wave.queue_free()
	m.cur=[0,1,2,3,4]
	m.refresh()
	for i in 660:
		if i%120==0 and i<600:
			var j:=floori(i/120.)
			m.say(["Slow and steady, everyone.","Let's beat our high score!","Everything in its right place!","Woof! Woof!","I'll try my best!"][j],"happy",m.FRIENDS[j].n)
			m.friendship.frame=0.
			m.friendship.reactions=["kept","kept","kept","kept","kept"]
			m.friendship.reactions[j]="celebrate"
			m._hop(j)
		await shot("pals",i)
	m.new_hand()
	m.say("Ready?","happy")
	m.do_roll()
	for i in 160:
		if i==63:
			m.cur=[0,1,2,3,4]
			m.refresh()
			m.powers.charge[2]=m.powers.need(2)
			m.powers.use(2)
		if i==123:m.do_score()
		await shot("roll",i)
	for i in 100:await process_frame
	m.phase="shop"
	m.coins=16
	m.anim_lock=false
	m.shop=[{"k":"c","id":"sixes"},{"k":"c","id":"pairs"},{"k":"f","id":"gold"},{"k":"i","id":m.R.ITEMS.keys()[0]}]
	m._build_shop()
	m.refresh()
	for i in 300:
		if i==75:m.buy(0)
		if i==164:m.buy(1)
		if i==227:m.apply_sticker(0,5)
		await shot("shop",i)
	m.round_n=8
	m.start_round()
	m.new_hand()
	m.cur=[5,5,5,5,0]
	m.rolls=2
	m.refresh()
	for i in 295:
		if i in [14,28,42,56]:m.hold(floori(i/14.)-1)
		if i==120:
			seed(27)
			m.do_roll()
			print("ROLL ",m.cur)
		if i==186 and not m.busy:m.do_score()
		await shot("six",i)
	m.round_n=2
	m.start_round()
	m.new_hand()
	m.say("Your turn!","happy")
	for i in 420:
		if i in [25,114,192]:
			var e:=InputEventMouseButton.new()
			e.button_index=MOUSE_BUTTON_LEFT
			e.pressed=true
			m._poke_pip(e)
		if i==244:m.morph.itch_progress=3.
		await shot("poke",i)

func pickup():
	m.say("HEWWO! :3","happy")
	for i in 225:
		if i in [8,115]:m.touch.start(m.touch.LIST[5],true)
		await shot("wave",i)
	m.round_n=8
	m.charms=["sixes"]
	m.start_round()
	m.new_hand()
	m.cur=[5,5,5,5,0]
	m.rolls=2
	m.say("One more?","happy")
	m.refresh()
	for i in 285:
		if i in [14,28,42,56]:m.hold(floori(i/14.)-1)
		if i==120:
			for s in 300:
				seed(s)
				if m.weighted_face(m.dice[4])==5:
					seed(s)
					break
			m.do_roll()
			print("ACTUAL ",m.cur)
		if i==201:m.do_score()
		await shot("risk",i)
	m.touch.stop()
	m.phase="play"
	m.anim_lock=false
	m.start_round()
	m.new_hand()
	m.say("Your turn!","happy")
	for i in 520:
		if i in [12,132,260]:
			m.touch.stop()
			var pick:String={12:"a_boop",132:"a_nose",260:"b_again2"}[i]
			for entry in m.touch.LIST:
				if entry[0]==pick:m.touch.start(entry)
		if i==390:
			m.touch.stop()
			m.morph.itch_progress=3.
			m.morph.itch_rest=0.
		await shot("odd",i)
