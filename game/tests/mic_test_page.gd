extends SceneTree
## The microphone foundation. No real microphone is opened: sound is made up, or spoken by the
## computer's own voices and passed to feed(). Run without --fixed-fps. SHOTS saves a picture.
const SAVE := "user://test_mic.json"
const Mic := preload("res://scripts/voice_input/microphone.gd")
var m
var mic
var seed_at := 0.0

func noise(seconds: float, loud: float, speechlike := false) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in int(seconds*48000):
		seed_at += 1/48000.0
		# Speech is uneven: syllables about four times a second.
		var shape := (.35+.65*absf(sin(seed_at*13)))*1.6 if speechlike else 1.0
		var x := randf_range(-1,1)*loud*1.732*shape
		out.append(Vector2(x,x))
	return out

func hear(seconds: float, loud: float, speechlike := false) -> void:
	for n in int(seconds*50):
		mic.feed(noise(.02,loud,speechlike),48000)

func calibrate(room: float, whisper: float, speech: float, loud: float) -> Dictionary:
	var got := []
	var stages := []
	var take := func(r): got.append(r)
	var stage := func(s,state): stages.append(s+" "+state)
	mic.calibration_done.connect(take)
	mic.calibration_stage.connect(stage)
	mic.start_calibration()
	hear(2.1,room)
	for level in [whisper,speech,loud]:
		hear(.5,room)
		var at: int = mic.calibration.stage
		for n in 12:
			if mic.calibration.stage==at:
				hear(.4,level,true)
	mic.calibration_done.disconnect(take)
	mic.calibration_stage.disconnect(stage)
	assert(got.size()==1 and not mic.calibration.running())
	assert(stages.filter(func(s): return s.ends_with("done")) == ["silence done","whisper done","speech done","loud done"])
	return got[0]

func _init() -> void:
	m = load("res://main.tscn").instantiate()
	m.save_path = SAVE
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	mic = m.mic
	levels()
	devices()
	await page()
	await playback()
	howl()
	settings()
	await phrases("vosk")
	await phrases("windows")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS microphone foundation")
	quit()

func levels() -> void:
	# A quiet player, an ordinary one, and a loud room: each is understood on their own terms.
	for who in [["soft voice",.0008,.004,.012,.022],["ordinary",.003,.014,.06,.16],["loud room",.02,.03,.12,.25]]:
		var r := calibrate(who[1],who[2],who[3],who[4])
		print("  %s: starts at %.4f, whisper below %.4f, loud above %.4f%s" % [who[0],r.start,r.speak,r.loud," (noisy)" if r.noisy else ""])
		assert(mic.mode=="auto" and mic.threshold()>who[1] and mic.threshold()<who[3])
		assert(mic.kind_of(who[1])=="quiet" and mic.kind_of(who[3])=="speech" and mic.kind_of(who[4]*1.15)=="loud")
		if who[0] != "loud room":
			assert(mic.kind_of(who[2])=="whisper")
	# No voice at all: it waits, and can be skipped. Nobody is forced to make a sound.
	var states := []
	var log := func(s,state): states.append(s+" "+state)
	mic.calibration_stage.connect(log)
	mic.start_calibration()
	hear(12,.003)
	assert(states.has("whisper unheard") and mic.calibration.running())
	mic.calibration.again()
	assert(mic.calibration.time==0)
	for n in 3:
		mic.calibration.skip()
	mic.calibration_stage.disconnect(log)
	assert(not mic.calibration.running() and mic.threshold()>.003 and mic.threshold()<.05)
	# Detection: quiet, loud, and a fan switched on halfway.
	calibrate(.003,.014,.06,.16)
	mic._reset()
	var kinds := []
	var say := func(k): kinds.append(k)
	mic.voice_changed.connect(say)
	hear(1,.003)
	assert(kinds.is_empty())
	hear(.5,.014); hear(.5,.003)
	assert(kinds.has("whisper") and not kinds.has("loud") and kinds[-1]=="quiet")
	hear(.5,.2); hear(.5,.003)
	assert(kinds.has("loud") and kinds[-1]=="quiet")
	var before: float = mic.threshold()
	hear(8,.02)
	print("  a fan comes on: threshold %.4f to %.4f" % [before,mic.threshold()])
	assert(mic.threshold()>.02 and mic.kind_of(.02)=="quiet" and mic.kind_of(.08) != "quiet")
	mic.voice_changed.disconnect(say)
	# Modes, gain and the hand-set noise threshold.
	mic._reset()
	var by_mode := {}
	for k in ["low","normal","high"]:
		mic.mode = k
		by_mode[k] = mic.threshold()
	assert(by_mode.low>by_mode.normal and by_mode.normal>by_mode.high)
	mic.gate = .05
	assert(mic.threshold()==.05)
	mic.gate = 0
	hear(.1,.02)
	var plain: float = mic.level
	mic.gain_db = 12
	hear(.1,.02)
	assert(mic.level>plain+.2)
	mic.gain_db = 0

func devices() -> void:
	var errors := []
	var log := func(e): errors.append(e)
	mic.device_error.connect(log)
	print("  devices: %d in, %d out" % [mic.devices().size(),mic.outputs().size()])
	for name in mic.devices():
		assert(mic.use_device(name) and mic.device==name)
	for name in mic.outputs():
		assert(mic.use_output(name) and AudioServer.output_device==name)
	assert(errors.is_empty())
	assert(not mic.use_device("Unplugged thing") and mic.device=="Default" and errors.size()==1)
	assert(not mic.use_output("Unplugged thing") and mic.output=="Default" and errors.size()==2)
	mic.use_output("Default")
	mic.device_error.disconnect(log)

func page() -> void:
	assert(not mic.allowed)
	m.menus.open_mic()
	m.menus.open_mic_test()
	var p = m.menus.mic_test
	await process_frame
	# Off: the page works, and phrases can be clicked.
	assert(p.visible and not mic.live and p.heard.text.contains("off"))
	p.ticks["hello pip"].pressed.emit()
	assert(p.found.has("hello pip") and p.note.text.contains("without"))
	for n in 6:
		p._next_mode()
		p._next_effect()
		await process_frame
	mic.mode = "custom"
	p._fill()
	for n in 3: await process_frame
	assert(p.size.x<=636 and p.size.y<=356)
	var folder := OS.get_environment("SHOTS")
	if folder != "" and DisplayServer.get_name() != "headless":
		mic.voice = "speech"; p.bar.value = .6; p.mark.position.x = 110
		for n in 3: await process_frame
		root.get_texture().get_image().save_png(folder+"/mic_page.png")
	m.menus.toggle_pause()
	assert(not p.visible and m.menus.mic_panel.visible)
	m.menus.toggle_pause()
	assert(not m.menus.mic_panel.visible)
	# Every scene that listens still works from the keyboard.
	var got := []
	var take := func(w,_s,source): got.append([w,source])
	mic.word.connect(take)
	assert(not mic.open(["marco"]))
	mic.press("rainbow butterfly")
	assert(got==[["rainbow butterfly","key"]])
	mic.word.disconnect(take)

## Energy above and below 1.5 kHz, roughly, from a one-pole filter.
func split(frames: PackedVector2Array, rate: float) -> Vector2:
	var k := 1-exp(-TAU*1500/rate)
	var low := 0.0
	var e := Vector2.ZERO
	for f in frames:
		low += (f.x-low)*k
		e += Vector2(low*low,(f.x-low)*(f.x-low))
	return e/maxf(1,frames.size())

func playback() -> void:
	var fx = mic.effects
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 2
	AudioServer.add_bus_effect(fx.bus,tap)
	fx.volume = 1
	mic.set_feedback(true)
	var result := {}
	for kind in ["clean","muffled","underwater","hall"]:
		fx.use(kind)
		fx.start(AudioServer.get_mix_rate())
		assert(fx.out != null)
		await create_timer(.4).timeout
		tap.clear_buffer()
		var rate := AudioServer.get_mix_rate()
		var sent := 0.0
		var begin := Time.get_ticks_usec()
		while sent<.8:
			var now := (Time.get_ticks_usec()-begin)/1e6
			if now>sent:
				var n := noise(.01,.08)
				fx.feed(n.slice(0,int(rate*.01)),.08*(1+randf()),.01)
				sent += .01
			else:
				OS.delay_msec(1)
		var heard := tap.get_buffer(tap.get_frames_available())
		OS.delay_msec(130)
		tap.clear_buffer()
		OS.delay_msec(150)
		var tail := split(tap.get_buffer(tap.get_frames_available()),rate)
		var e := split(heard,rate)
		result[kind] = {"dull": e.x/maxf(e.y,1e-12), "tail": sqrt(tail.x+tail.y), "loud": sqrt(e.x+e.y)}
		fx.stop()
	print("  effects: ",result)
	assert(result.clean.loud>.01)
	assert(result.muffled.dull>result.clean.dull*5 and result.underwater.dull>result.clean.dull*5)
	assert(result.underwater.tail>result.clean.tail*3+1e-5 and result.hall.tail>result.clean.tail*3+1e-5)
	fx.start(48000)
	print("  delay from microphone to speaker: about %d ms, %d late frames dropped" % [fx.delay(),fx.dropped])
	assert(fx.delay()<150)
	fx.stop()
	AudioServer.remove_bus_effect(fx.bus,AudioServer.get_bus_effect_count(fx.bus)-1)

func howl() -> void:
	var fx = mic.effects
	var cut := [0]
	var log := func(): cut[0] += 1
	fx.feedback_stopped.connect(log)
	fx.use("clean")
	fx.start(48000)
	for n in 150:      # three seconds of loud talking
		fx.feed(noise(.02,.2),.2*(.3+absf(sin(n*.27))),.02)
	assert(cut[0]==0)
	for n in 80:       # a steady howl
		fx.feed(noise(.02,.3),.3,.02)
	assert(cut[0]==1 and fx.rest>0)
	fx.feedback_stopped.disconnect(log)
	# With playback on, a word that comes back through the speakers counts once.
	mic.last_word = ["marco",mic.clock]
	assert(fx.out != null)
	mic.set_feedback(false)
	assert(fx.out == null and not fx.player.playing)

func settings() -> void:
	var want := {"device": "Default", "output": "Default", "mode": "auto", "gain": 6.0, "gate": .01, "effect": "underwater", "feedback": true}
	mic.allowed = true; mic.mode = "auto"; mic.gain_db = 6; mic.gate = .01
	mic.effects.use("underwater"); mic.effects.on = true; mic.effects.volume = .35
	var start: float = mic.measured.start
	m.menus._save_mic()
	var fresh = Mic.new()
	m.menus.mic_book = {}
	m.menus.load_settings(false)
	root.add_child(fresh)
	fresh.from_book(m.menus.mic_book)
	var back: Dictionary = fresh.to_book()
	for k in want:
		assert(back[k]==want[k],k)
	assert(is_equal_approx(fresh.measured.start,start) and is_equal_approx(fresh.effects.volume,.35) and fresh.allowed)
	# Only numbers and choices are stored: no sound, and nothing that was said.
	assert(back.keys()==["allowed","asked","device","output","mode","sensitivity","floor","gain","gate","measured","feedback","feedback_volume","effect"])
	fresh.from_book({"mode": "nonsense", "measured": {"start": "x"}, "gain": 900})
	assert(fresh.mode=="normal" and fresh.measured.is_empty() and fresh.gain_db==24 and not fresh.allowed)
	fresh.queue_free()
	mic.from_book({})
	m.menus._save_mic()

func phrases(engine: String) -> void:
	if mic.words.program(engine)=="":
		print("SKIPPED ",engine,": not on this computer")
		return
	var folder := ProjectSettings.globalize_path("user://spoken2").replace("/","\\")
	DirAccess.make_dir_recursive_absolute(folder)
	var file := FileAccess.open("user://spoken2/say.ps1",FileAccess.WRITE)
	file.store_string("""param($dir)
Add-Type -AssemblyName System.Speech
$f = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(16000,[System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen,[System.Speech.AudioFormat.AudioChannel]::Mono)
foreach ($v in 'David','Zira') { $k = 0; foreach ($w in 'Hello, Pip!','Lucky Little Dice!','Rainbow butterfly!','Marco','Market','Hello there','I want to go home now') {
 $s = New-Object System.Speech.Synthesis.SpeechSynthesizer; $s.SelectVoice("Microsoft $v Desktop")
 $s.SetOutputToWaveFile("$dir\\$k-$v.wav",$f); $s.Speak($w); $s.Dispose(); $k++ } }
""")
	file.close()
	assert(OS.execute("powershell",["-NoProfile","-ExecutionPolicy","Bypass","-File",folder+"\\say.ps1",folder]) == 0)
	var said := []
	var took := func(w,_s,source): if source=="voice": said.append(w)
	mic.word.connect(took)
	mic._reset()
	mic.mode = "high"
	assert(mic.words.start(["hello pip","lucky little dice","rainbow butterfly","marco"],engine))
	var until := Time.get_ticks_msec()+15000
	while mic.words.state=="starting" and Time.get_ticks_msec()<until:
		mic.words.poll(); OS.delay_msec(20)
	assert(mic.words.state=="ready" and mic.words.engine==engine)
	var right := {}
	var waits := []
	for how in [["normal",.5,.001],["quiet",.06,.0005],["noisy",.5,.02]]:
		right[how[0]] = 0
		mic.floor_level = how[2]   # as measured in that room
		mic._reset()
		for voice in ["David","Zira"]:
			for k in 7:
				said.clear()
				var pcm := FileAccess.get_file_as_bytes("user://spoken2/%d-%s.wav" % [k,voice]).slice(46)
				var frames := noise(.3,how[2])
				var last := 0
				for i in pcm.size()/2:
					var s: float = pcm.decode_s16(i*2)/32768.0
					if absf(s)>.02: last = frames.size()
					for r in 3:
						var x: float = s*how[1]+randfn(0,how[2])
						frames.append(Vector2(x,x))
				frames.append_array(noise(1.3,how[2]))
				var first := -1.0
				var begin := Time.get_ticks_usec()
				for n in frames.size()/960:
					while (Time.get_ticks_usec()-begin)/1e6<n*.02/(1.0 if how[0]=="normal" and k<4 else 3.0):
						OS.delay_msec(1)
					mic.feed(frames.slice(n*960,n*960+960),48000)
					mic.hear_words()
					if first<0 and not said.is_empty(): first = (n*960-last)/48000.0
				for n in 20:
					OS.delay_msec(10); mic.hear_words()
				var want: Array = [["hello pip"],["lucky little dice"],["rainbow butterfly"],["marco"],[],[],[]][k]
				if said==want: right[how[0]] += 1
				else: print("    ",engine," ",how[0]," ",voice," ",k,": ",said)
				if how[0]=="normal" and k<4 and first>=0: waits.append(snappedf(first,.01))
	print("  ",engine," right out of 14: ",right,"  seconds after the word ends: ",waits)
	if engine=="vosk":
		assert(right.normal==14 and right.quiet>=13 and right.noisy>=13)
	mic.word.disconnect(took)
	var pid: int = mic.words.pipe.pid
	mic.words.stop()
	for n in 100:              # it was fed faster than real time, so it has some catching up to do
		if not OS.is_process_running(pid): break
		OS.delay_msec(100)
	assert(not OS.is_process_running(pid))
	for name in DirAccess.get_files_at("user://spoken2"):
		DirAccess.remove_absolute(folder+"\\"+name)
	DirAccess.remove_absolute(folder)
