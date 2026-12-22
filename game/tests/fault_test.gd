extends SceneTree
## The LAST tear, whole, in the real table: muffled scream, hard cut, blood, four words, and back.
##   --fixed-fps 30 -s tests/fault_test.gd -- [calm]     (needs a window; saves pictures of the scene)
var m

func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)

func w(s:float):
	await create_timer(s).timeout

func snap(id:String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://look_%s.jpg"%id)

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var calm:=OS.get_cmdline_user_args().has("calm")
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await w(.6)
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.menus.flashes_ok=not calm
	m.hz=m.Horror.new()
	for e in m.meta.EVENTS:m.hz.meta.append(e["id"])
	m.runs=9
	m.new_run()
	await w(.5)
	m.friends.queue.clear()
	var mo=m.morph
	mo.force=true
	mo.any_stage=true
	mo.next_at=9999.
	mo.test_hold=1
	var seen:=0
	for i in 6:
		if i<5:
			# The first five are only marked as done and mended.
			m.hz.answers["wounds"]=i+1
			m.hz.answers["sewn"]=i+1
			m._rebuild_faces()
			await w(.1)
	var music:=AudioServer.get_bus_index("Music")
	var was_mute:=AudioServer.is_bus_mute(music)
	var home:StringName=mo.voice.bus
	mo.tear_next()
	var limit:float=mo.game_t+60.
	var fr:=0
	while mo.busy and mo.game_t<limit and seen==0:
		await process_frame
		fr+=1
		if fr%35==0:await snap("tear%03d"%(fr/35))
		for c in mo.get_children():
			if c.get_script()==mo.AllYourFault and c.u>=0.:
				seen=1
				check(mo.wounds()==6,"it comes with the last piece: %d"%mo.wounds())
				check(not mo.voice.playing,"the scream is cut off")
				check(mo.voice.bus==home,"and the voice is let out of the wall")
				check(AudioServer.is_bus_mute(music),"no music")
				var n:=0
				var paused:=false
				while is_instance_valid(c) and c.is_processing():
					if n%12==0:await snap(("calm" if calm else "full")+"%03d"%n)
					if not is_instance_valid(c):break
					if c.said==2 and not paused:
						paused=true
						var at:float=c.u
						m.menus.pause_panel.visible=true
						for k in 20:await process_frame
						check(absf(c.u-at)<.07 and not c.visible,"the pause menu holds it: %.2f %.2f"%[at,c.u])
						m.menus.pause_panel.visible=false
					n+=1
					await process_frame
				check(paused,"four words, one by one")
				check(not is_instance_valid(c) or c.said==4,"all four words")
	check(seen==1,"the scene came")
	await w(.3)
	check(AudioServer.is_bus_mute(music)==was_mute,"the music has its bus back")
	fr=0
	while mo.busy and mo.game_t<limit+90.:
		await process_frame
		fr+=1
		if fr%90==0:await snap("zafter%03d"%(fr/90))
	check(not mo.busy,"the tear goes on to its end")
	for c in mo.get_children():check(c.get_script()!=mo.AllYourFault,"nothing is left of it")
	print("PASS fault","_calm" if calm else "")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
