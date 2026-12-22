extends SceneTree
## Microphone, words, the seeker and Pip's offer. Headless. Never opens a real microphone:
## sound is made up here or spoken by the computer's own voices.
var m
const Ear=preload("res://scripts/rooms/alpha_listening.gd")
const SAVE := "user://test_save.json"
const Seeker := preload("res://scripts/rooms/seeker.gd")

func tone(seconds: float, loud: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in int(seconds*48000):
		var x := sin(i*.06)*loud
		out.append(Vector2(x,x))
	return out

func hear(seconds: float, loud: float) -> void:
	for n in int(seconds*50):
		m.mic.feed(tone(.02,loud),48000)

func _init() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/"):
		quit(2)
		return
	m = load("res://main.tscn").instantiate()
	m.save_path = SAVE
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	microphone()
	test_levels()
	await words()
	seeker()
	await offer()
	settings()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS microphone, words, seeker and offer")
	quit()

func microphone() -> void:
	var mic = m.mic
	assert(not mic.allowed and not mic.open(["marco"]) and not mic.live and not mic.sign_layer.visible)
	var log := []
	mic.sound_started.connect(func(): log.append("start"))
	mic.sound_ended.connect(func(_s): log.append("end"))
	mic.rhythm.connect(func(g): log.append(snappedf(g,.1)))
	mic.calibrate()
	hear(1.6,.01)
	assert(mic.calibrating<0 and mic.floor_level>.005 and mic.floor_level<.01)
	hear(.5,.01)
	assert(log.is_empty())            # the room's own noise isn't a sound
	for n in 4:
		hear(.1,.3)
		hear(.4,.0)
	assert(log.count("start")==4 and log.count("end")==4 and log.has(.5))
	log.clear()
	mic.cover(1.0)                     # the game is being loud
	hear(.5,.4)
	assert(log.is_empty())
	hear(1.0,0)
	log.clear()
	var said := []
	mic.word.connect(func(w,_s,source): said.append([w,source]))
	mic.press("marco")
	assert(said == [["marco","key"]])

func test_levels():
	var mic=m.mic
	mic.mode="auto"
	mic.measured={"start":.005,"speak":.019,"loud":.14}
	var obs:=Ear.new()
	var got:=[]
	var report:=func(p):got.append(p)
	var where:=Vector2(2,-3)
	for pair in [[.002,"background"],[.012,"whisper"],[.11,"audible"]]:
		for i in 13:
			mic.feed(tone(.02,pair[0]),48000)
			obs.step(mic,where,report)
		assert(obs.category==pair[1])
		for i in 66:
			mic.feed(tone(.02,0.),48000)
			obs.step(mic,Vector2.ZERO,report)
	assert(got==[where])
	mic.cover(1.)
	for i in 130:
		mic.feed(tone(.02,.7 if i<42 else 0.),48000)
		obs.step(mic,where,report)
	assert(got==[where])
	print("PASS noise, whisper, delayed speech position and covered feedback")

func words() -> void:
	var mic = m.mic
	if mic.words.program() == "" or OS.get_name() != "Windows":
		print("SKIPPED words: no recogniser on this system")
		return
	var folder := ProjectSettings.globalize_path("user://spoken").replace("/","\\")
	DirAccess.make_dir_recursive_absolute(folder)
	var say := FileAccess.open("user://spoken/say.ps1",FileAccess.WRITE)
	say.store_string("""param($dir)
Add-Type -AssemblyName System.Speech
$f = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(16000,[System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen,[System.Speech.AudioFormat.AudioChannel]::Mono)
foreach ($v in 'David','Zira') { foreach ($w in 'Marco','Market','Hello there','Taco','Polo') {
 $s = New-Object System.Speech.Synthesis.SpeechSynthesizer; $s.SelectVoice("Microsoft $v Desktop")
 $s.SetOutputToWaveFile("$dir\\$w-$v.wav",$f); $s.Speak($w); $s.Dispose() } }
""")
	say.close()
	if not "fixtures" in OS.get_cmdline_user_args():
		assert(OS.execute("powershell",["-NoProfile","-ExecutionPolicy","Bypass","-File",folder+"\\say.ps1",folder]) == 0)
	seed(847)
	var said := []
	var obs:=Ear.new()
	var hints:=[]
	var report:=func(p):hints.append(p)
	var took := func(w,_s,source):
		if source=="voice":
			said.append(w)
			obs.command(mic.clock)
	mic.word.connect(took)
	assert(mic.words.start(["marco"]))
	var until := Time.get_ticks_msec()+15000
	while mic.words.state=="starting" and Time.get_ticks_msec()<until:
		mic.words.poll()
		OS.delay_msec(20)
	assert(mic.words.state=="ready")
	for voice in ["David","Zira"]:
		for w in ["Marco","Market","Hello there","Taco","Polo"]:
			said.clear()
			hints.clear()
			obs.reset()
			var path:="user://spoken/%s-%s.wav" % [w,voice]
			assert(FileAccess.file_exists(path),"Missing synthetic voice fixture "+path)
			var pcm := FileAccess.get_file_as_bytes(path).slice(46)
			assert(pcm.size()>8000,"Empty synthetic voice fixture "+path)
			var begin := Time.get_ticks_msec()
			mic.feed(tone(.4,0),48000)
			var frames := PackedVector2Array()
			for i in pcm.size()/2:
				var x: float = pcm.decode_s16(i*2)/32768.0*.5+randf_range(-.002,.002)
				for k in 3:
					frames.append(Vector2(x,x))
			frames.append_array(tone(1.5,0))
			for n in frames.size()/960:   # in small pieces, as a microphone would
				mic.feed(frames.slice(n*960,n*960+960),48000)
				mic.hear_words()
				obs.step(mic,Vector2.ONE,report)
				OS.delay_msec(18)
			while Time.get_ticks_msec()-begin<1500:
				mic.hear_words()
				OS.delay_msec(10)
			print("  ",voice," said ",w,": ",said," clues ",hints.size())
			assert(hints.is_empty() if w=="Marco" else not hints.is_empty())
			assert(said == (["marco"] if w=="Marco" else []))
	var pid: int = mic.words.pipe.pid
	mic.close()
	OS.delay_msec(2500)
	assert(not OS.is_process_running(pid))   # the helper never outlives the microphone
	mic.word.disconnect(took)
	for file in DirAccess.get_files_at("user://spoken"):
		DirAccess.remove_absolute(folder+"\\"+file)
	DirAccess.remove_absolute(folder)

func new_seeker(at := Vector2(0,-17)):
	var s = Seeker.new()
	s.place(at,Rect2(-8,-18,16,17),[Rect2(-3,-9,6,2)])
	return s

func run(s, seconds: float, player: Vector2, moving: float) -> void:
	for n in int(seconds*30):
		s.update(1/30.0,player,moving)

func seeker() -> void:
	# The same seed yields the same patrol regardless of the player's position,
	# motion or number of requests. No sight or sound information in this trial.
	var a=new_seeker()
	var b=new_seeker()
	var steps:=[0]
	var replies:=[]
	for unit in [a,b]:
		unit.ear.seed=71
		unit.config.sight=0.
	a.stepped.connect(func(_p,_w):steps[0]+=1)
	b.answered.connect(func(at):replies.append(at))
	for i in 1800:
		if i%9==0:b.call_out(Vector2(7,-2))
		a.update(1./30.,Vector2(-7,-16),0.)
		b.update(1./30.,Vector2(7,-2),1.)
		assert(a.at==b.at and a.state==b.state)
	assert(steps[0] in range(4,13) and replies.size()>10)
	var here:Vector2=b.at
	run(a,4.,Vector2.ZERO,0.)
	for i in 240:b.update(.1,Vector2.ZERO,1.,true)
	assert(b.at==here)
	run(b,5.,Vector2.ZERO,0.)
	assert(b.at!=here)
	print("PASS independent patrol, sparse steps, repeated replies, held gaze and release")
	# Walls hide the player. In the open it sees, chases and catches.
	var s
	for tries in 40:
		s = new_seeker(Vector2(0,-12))
		s.age = 99
		s.facing = Vector2(0,1)
		assert(not s.sees(Vector2(0,-6)) and s.sees(Vector2(0,-10)))
		s.sure = 1.0
		s._become("chase")
		run(s,6,Vector2(1,-10),0)
		assert(s.state=="done")
	# It never walks through a wall, and it always ends up somewhere.
	s = new_seeker()
	s.config.sight = 0.0
	var seen := {}
	for n in 9000:
		s.update(1/30.0,Vector2(7,-2),.5)
		assert(not s.walls[0].has_point(s.at) and s.area.grow(.6).has_point(s.at))
		seen[Vector2i(s.at/4)] = true
		if n%900==0:
			s.hear(Vector2(-6+n/900.0,-3),50)
	assert(seen.size()>5)
	# A player who runs can always get away from a chase in the open.
	assert(s.config.stride/s.config.chase < 3.35)

func wait_for(test: Callable, seconds := 30.0) -> void:
	for n in int(seconds*30):
		if test.call():
			return
		await process_frame
	assert(false,"timed out")

func offer() -> void:
	var o = m.offer
	m.meta.reset_ui()
	m.tut = -1
	m.hz.answers["played"] = 2
	m.round_n = 3
	m.start_round()
	for n in 8:
		o.new_hand()
		o.scored("high",2)
	assert(o.bored() and not o.due())    # off until the user approves it
	o.on = true
	assert(o.due())
	o.hands = [false,false,false,false,false,false]
	assert(not o.due())
	m.hz.answers["played"] = 4
	m.round_n = 7
	assert(o.due())                       # the ordinary way in
	m.fears.taste().set_limit("pursuit","avoid")
	assert(not o.due())
	m.fears.prefs().limits.clear()
	m.hz.answers["marco"] = "caught"
	assert(not o.due())
	m.hz.answers.erase("marco")
	# NO: the drawn hand goes to YES. The real mouse is never moved.
	var mouse := Input.mouse_mode
	o.begin()
	assert(m.scene())
	var before: int = m.rolls
	m.do_roll()
	assert(m.rolls==before)
	await wait_for(func(): return o.row.get_child_count()==2)
	m.menus.toggle_pause()
	assert(m.menus.pause_panel.visible)
	o.choose("NO")
	var held: float = o.pushing
	for n in 20: await process_frame
	assert(o.pushing==held)               # pausing works, and holds the trick
	m.menus.toggle_pause()
	await wait_for(func(): return m.bubble_lbl.text.contains("Wonderful"))
	assert(Input.mouse_mode==mouse and not m.hz.answers.has("marco"))
	# The microphone question is real: no means no, and it is asked once.
	await wait_for(func(): return m.menus.mic_panel.visible)
	assert(not o.active and not m.mic.asked)
	m.menus.toggle_pause()
	assert(m.menus.mic_panel.visible)
	m.menus.mic_rows.get_child(2).pressed.emit()
	assert(m.mic.asked and not m.mic.allowed and not m.menus.mic_panel.visible)
	var then := [0]
	m.menus.ask_mic(func(): then[0] += 1)
	assert(then[0]==1 and not m.menus.mic_panel.visible)
	# Quitting in the middle leaves nothing behind.
	o.begin()
	m.quit_to_menu()
	assert(not o.active and not m.mic.live)
	m.menus.title.hide()
	o.on = false
	# Results: caught counts as having happened, but isn't one of the 100.
	var found: int = m.fears.discovered().size()
	m.fears.opened("MARCO")
	assert(m.fears.room_result("MARCO","caught")=="caught" and m.hz.answers.marco=="caught")
	assert(m.fears.discovered().size()==found and m.fears.active==null)
	m.hz.answers.erase("marco")
	m.fears.opened("MARCO")
	m.fears.room_result("MARCO",false)
	assert(not m.hz.answers.has("marco"))  # leaving with Esc: it can come back

func settings() -> void:
	m.menus.open_mic()
	assert(m.menus.mic_panel.visible)
	m.mic.allowed = true
	m.mic.sensitivity = .75
	m.menus.close_mic()
	m.mic.allowed = false
	m.mic.sensitivity = 0
	m.menus.load_settings(false)
	m.mic.allowed = m.menus.mic_book.allowed
	assert(m.mic.allowed and m.menus.mic_book.sensitivity==.75)
	m.mic.allowed = false
	m.menus._save_mic()
