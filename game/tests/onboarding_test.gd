extends SceneTree
# Launch with an isolated APPDATA under .wipe-check/onboarding/<unique id>.
# Each step runs in a new process sharing only this disposable directory.
var m
var ui
var step: String

class SyntheticMic extends "res://scripts/voice_input/microphone.gd":
	func open(_list := []) -> bool:
		live = allowed
		return live
	func close() -> void:
		live = false
		super()
	func _process(_dt: float) -> void:
		pass

func _init():
	var dir := OS.get_user_data_dir().replace("\\","/")
	var expected := ProjectSettings.globalize_path("res://../.wipe-check/onboarding/").simplify_path().replace("\\","/").trim_suffix("/")+"/"
	if not dir.begins_with(expected) or OS.get_cmdline_user_args().size()!=1:
		printerr("Refusing to use a non-test profile")
		quit(2)
		return
	step = OS.get_cmdline_user_args()[0]
	call_deferred("run")

func press(panel, label: String):
	for b in panel.find_children("*","Button",true,false):
		if b.text==label and b.is_visible_in_tree():
			b.pressed.emit()
			return
	assert(false,"Missing button "+label)

func run():
	var remembered := step in ["reset","return","calibrated"]
	if step=="reset":
		assert(FileAccess.file_exists("user://slot1.json"))
		assert(FileAccess.file_exists("user://settings.json"))
	if step=="clean":
		for file in ["settings.json","slot1.json","slot2.json","slot3.json","save.json","legacy-import.done","pip_memory.json"]:
			assert(not FileAccess.file_exists("user://"+file),file)
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	ui=m.menus
	ui.outside_ok=false
	ui.apps_ok=false
	assert(ui.asked_privacy==remembered and m.mic.asked==remembered)
	assert(not m.mic.live)
	press(ui.warning,"I understand")
	await process_frame
	assert(ui.warning.visible!=remembered)
	if ui.warning.visible: press(ui.warning,"Start")
	await process_frame
	assert(ui.title.visible)
	if step=="reset":
		ui.toggle_dev()
		ui._confirm_wipe()
		ui._erase_progress()
		print("PASS reset requested")
		return
	ui.file_btns[0].pressed.emit()
	for i in 45: await process_frame
	var o=ui.opening
	if remembered:
		assert(not o.visible and not ui.mic_panel.visible and not ui.mic_test.visible)
		assert(m.mic.allowed==(step=="calibrated"))
		if step=="calibrated": assert(m.mic.mode=="auto" and not m.mic.measured.is_empty())
	else:
		assert(o.is_visible_in_tree() and o.list.size()==5 and o.small.text.contains("Optional"))
		if step=="clean":
			for i in 5:
				o.row.get_child(1).pressed.emit()
				while o.locked: await process_frame
			press(o,"Start the game")
		else:
			press(o,"Skip all")
		await process_frame
		assert(not o.visible and ui.mic_panel.is_visible_in_tree() and ui.blocking())
		assert(not m.mic.live and not m.mic.allowed)
		if step=="clean":
			# Exercise the same calibration and persistence without opening an input device.
			m.mic.free()
			m.mic = SyntheticMic.new()
			m.add_child(m.mic)
			ui.mic_test.mic = m.mic
			m.mic.calibration_stage.connect(ui.mic_test._stage)
			m.mic.calibration_done.connect(ui.mic_test._done)
			press(ui.mic_panel,"Enable mic and calibrate")
			assert(ui.mic_test.is_visible_in_tree() and ui.blocking())
			assert(m.mic.calibration.running())
			for i in 4:
				assert(m.mic.calibration.stage==i)
				assert(ui.mic_test.mascot.phase==["silence","whisper","speech","loud"][i])
				m.mic.calibration.feed([.001,.01,.06,.2][i],2.1)
			assert(not m.mic.calibration.running() and m.mic.mode=="auto")
			press(ui.mic_test,"Play")
		elif step=="keyboard":
			var key := InputEventKey.new()
			key.keycode = KEY_M
			key.pressed = true
			Input.parse_input_event(key)
			Input.flush_buffered_events()
			await process_frame
			assert(not m.mic.allowed)
		else:
			press(ui.mic_panel,"Skip - Use the M key")
		assert(m.mic.asked and not m.mic.live and not ui.blocking())
		assert(not ui.intro_mic)
		m.quit_to_menu()
		# Persistent memory can affect the story, never the fresh slot's questions.
		m.meta.G["total_runs"] = 75
		ui.file_btns[1].pressed.emit()
		await process_frame
		assert(o.is_visible_in_tree() and o.list.size()==5)
		press(o,"Skip all")
		assert(not ui.mic_panel.visible and not ui.mic_test.visible)
		if step=="keyboard":
			ui.open_mic()
			press(ui.mic_panel,"Set up and test")
			assert(ui.mic_test.visible and not m.mic.live)
			press(ui.mic_test,"Back")
			assert(ui.mic_panel.visible and not ui.mic_test.visible)
	print("PASS ",step," questions, microphone and settings")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
