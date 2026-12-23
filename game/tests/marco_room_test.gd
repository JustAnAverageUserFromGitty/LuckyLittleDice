extends SceneTree
## Plays the Marco Polo room with a renderer, without a microphone. Takes pictures if SHOTS is set.
var m
var r
const SAVE := "user://test_save.json"

func shot(name: String) -> void:
	var folder := OS.get_environment("SHOTS")
	if folder != "":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder+"/marco_"+name+".png")

func frames(n: int) -> void:
	for i in n:
		await process_frame

func open() -> void:
	m.offer.on=true
	assert(m.fears.open_room("MARCO"))
	r = m.meta.hall
	while not r.visible:
		await process_frame

func key(code: int) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	r._input(e)

func stand(at: Vector3, yaw: float) -> void:
	r.cam.position = at
	r.yaw = yaw

func put(at: Vector2, facing: Vector2) -> void:
	var s = r.seeker
	s.at = at; s.from = at; s.to = at; s.lurch = 1; s.route = []; s.facing = facing; s.gap = 99

func _init() -> void:
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/"):
		quit(2)
		return
	m = load("res://main.tscn").instantiate()
	m.save_path = SAVE
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.tut = -1
	var score: int = m.score
	var hands: int = m.hands
	# Finish it.
	await open()
	assert(not m.mic.live)
	assert(not r.way_over.visible)
	var END: float = r.controls_at
	for stop in [["i0",.06],["i1",.6],["i2",1.9],["i3",3.6],["i4",4.2],["i5",5.5],["i5b",5.84],["i6",5.95],["i7",6.6],["i8",7.45],["i9",7.72],["i10",7.86],["i11",8.14],["i12",8.5],["i13",9.45],["i14",11.1],["title",END+2.4]]:
		while r.t<stop[1]:
			await process_frame
		await shot(stop[0])
		if stop[0]=="i1":
			assert(not r.clown.visible)
			key(KEY_M)
			key(KEY_E)  # too early to skip by accident
			assert(r.called==0 and not r.intro.fired.has("smash"))
		if stop[0]=="i3":
			assert(m.sfx.duck>0)   # still playing, on the laptop
		if stop[0]=="i7":
			assert(m.sfx.duck==0)  # shut
		if stop[0]=="i14":
			assert(r.line=="Where am I?" and r.intro.smoke.emitting and not r.intro.ended)
	assert(r.intro.ended and r.cam.position.y>1.3)
	while r.t<END+5.2:
		await process_frame
	r.seeker.config.sight = 0.0
	# The spawn is behind real cabinets. A centered but obscured target must move.
	put(Vector2(-2,-17.4),Vector2(0,1))
	assert(not r._in_view())
	r.seeker.go(Vector2(-4,-17))
	r.seeker.gap=0
	await frames(18)
	assert(not r.observed and r.seeker.at.distance_to(Vector2(-2,-17.4))>.1)
	# In the open, gaze freezes even a step that was already in motion.
	put(Vector2(0,-5),Vector2(0,1))
	r.seeker.from=Vector2(0,-5.25)
	r.seeker.to=Vector2(0,-4.75)
	r.seeker.lurch=.5
	r.seeker.gap=2 # measure the interrupted stride before another can begin
	await frames(4)
	var still:Transform3D=r.clown.transform
	var body:Transform3D=r.clown.body.transform
	await frames(60)
	assert(r.observed and r.clown.transform==still and r.clown.body.transform==body and r.seeker.lurch==.5)
	await shot("observed")
	r.yaw=PI
	await frames(12)
	assert(not r.observed and r.seeker.lurch>.5)
	r.yaw=0
	await frames(3)
	put(Vector2(-7,-17.5),Vector2(0,1))
	key(KEY_M)
	assert(r.called==1 and r.line=="Marco?")
	await create_timer(r.seeker.config.pause+.16).timeout
	assert(r.heard==["polo"] and r.line=="Polo!")
	var found:=false
	for player in r.view.find_children("*","AudioStreamPlayer3D",true,false):
		if player.stream==r.polo and player.bus==r.sound_bus and player.position.x<0:found=true
	assert(found)
	await shot("polo")
	await create_timer(r.seeker.config.again).timeout
	put(Vector2(0,-4.4),Vector2(0,1))
	key(KEY_M)
	await create_timer(1.8).timeout
	assert(r.heard==["polo","polo"] and r.seeker.clues==0)
	key(KEY_N)
	assert(r.seeker.clues==1 and r.seeker.last_seen.distance_to(r._me())>.5)
	assert(r.seeker.state=="investigate")
	print("PASS hidden spawn, obstruction, mid-step freeze, release, close and far calls, approximate clue")
	put(Vector2(0,-10.4),Vector2(0,1))
	stand(Vector3(.1,1.38,-5.2),0)
	r.seeker.gap = 99
	await frames(20)
	await shot("far")
	put(Vector2(0,-6.9),Vector2(0,1))
	await frames(20)
	await shot("near")
	put(Vector2(7.5,-17.5),Vector2(0,1))
	for item in r.tasks.list:
		stand(Vector3(item.at.x-signf(item.at.x)*.9,1.38,item.at.z),PI/2 if item.at.x<0 else -PI/2)
		await frames(3)
		assert(r.offered==item.label)
		if item.id=="band":
			await shot("task")
		key(KEY_E)
		assert(item.done)
	await frames(3)
	assert(r.in_a_row and not r.answered_)
	stand(Vector3(0,1.38,-4.6),PI)
	r.pitch=-.35
	await frames(40)
	await shot("row")
	assert(r.loose.things.filter(func(b):return b.get_meta("kind","")=="ball" and absf(b.global_position.z+2.35)<.12).size()==3)
	stand(Vector3(0,1.38,-1),PI)
	await frames(3)
	assert(r.answered_)                                         # nobody called
	assert(r.offered=="Leave")
	key(KEY_E)
	while is_instance_valid(m.meta.hall):
		await process_frame
	assert(m.hz.answers.marco=="completed" and m.score==score and m.hands==hands and m.phase=="play")
	var saved=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	assert(saved.horror.answers.marco=="completed")
	# Get caught: straight to black, then the same dice table, with nothing said about it.
	m.hz.answers.erase("marco")
	var words: String = m.bubble_lbl.text
	m.menus.flashes_ok = false   # the calm version, and the skip
	await open()
	while r.t<1.1:
		await process_frame
	key(KEY_E)
	assert(r.t>9)  # skipped
	while r.t<r.controls_at+.3:
		await process_frame
	assert(r.intro.ended and r.intro.smoke.emitting)
	assert(r.intro.arc_light.light_energy<1.2)
	m.menus.flashes_ok = true
	r.seeker.age = 99
	stand(Vector3(0,1.38,-3),0)
	await shot("wreck")
	put(Vector2(0,-6),Vector2(0,1))
	r.yaw=PI
	r.seeker.sure=1.
	r.seeker.gap = 0
	while r.taken<0:
		await process_frame
	# Its hands and its face, for as long as a face takes. Then black.
	assert(r.seized>=0. and r.scare>=0)
	var since_:int=0
	while r.veil.modulate.a<1.:
		if since_%2==0:await shot("seized%02d"%since_)
		since_+=1
		await process_frame
	assert(r.seized<0. and r.grip.struck==1 and since_>3)
	var buses := AudioServer.bus_count
	while is_instance_valid(m.meta.hall):
		await process_frame
	await frames(3)
	assert(m.hz.answers.marco=="caught" and m.score==score and m.hands==hands and m.phase=="play")
	# the room and his footsteps each have a bus of their own, and take it along
	assert(m.bubble_lbl.text==words and AudioServer.bus_count==buses-2 and m.process_mode!=Node.PROCESS_MODE_DISABLED)
	assert(m.mic.word.get_connections().size()==1)  # only the settings page is still listening
	# Leaving always works.
	m.hz.answers.erase("marco")
	await open()
	while r.t<1.2:
		await process_frame
	key(KEY_ESCAPE)
	var paused_at:float=r.t
	key(KEY_ENTER)
	key(KEY_M)
	await frames(8)
	assert(r.room_paused and r.t==paused_at and r.exiting<0 and r.called==0)
	key(KEY_ESCAPE)
	assert(not r.room_paused)
	key(KEY_ESCAPE)
	key(KEY_L)
	while is_instance_valid(m.meta.hall):
		await process_frame
	assert(not m.hz.answers.has("marco"))
	# The screens around it.
	m.menus.open_settings()
	await frames(5)
	await shot("settings")
	m.menus.open_mic()
	m.mic.allowed = true
	m.menus._fill_mic()
	await frames(5)
	await shot("mic")
	m.mic.allowed = false
	m.menus.close_mic()
	m.menus.close_settings()
	m.menus.pause_panel.hide()
	m.mic.asked = false
	m.menus.ask_mic(func(): pass)
	await frames(5)
	await shot("consent")
	m.menus.mic_then = Callable()
	m.menus.close_mic()
	m.offer.begin()
	while m.offer.row.get_child_count()<2:
		await process_frame
	await frames(60)
	m.offer.choose("NO")
	await frames(30)
	await shot("offer")
	m.offer.stop()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS Marco Polo room")
	quit()
