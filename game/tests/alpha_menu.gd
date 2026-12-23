extends SceneTree

func key(code:Key):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=true
	root.push_input(k,true)
	k.pressed=false
	root.push_input(k,true)

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	key(KEY_F9)
	await process_frame
	assert(m.menus.dev_panel.visible and not m.menus.peripheral_test and not m.menus.marco_echo_test)
	var buttons:={}
	for c in m.menus.dev_panel.find_children("*","BaseButton",true,false):
		if c.text in ["Workshop: peripheral","Marco: echo relays","Mirror","Shaft","Stairs"]:
			buttons[c.text]=c
			assert(c.is_visible_in_tree() and not c.disabled)
	assert(buttons.size()==5)
	buttons["Workshop: peripheral"].button_pressed=true
	assert(m.menus.peripheral_test and not m.menus.marco_echo_test)
	buttons["Marco: echo relays"].button_pressed=true
	assert(m.menus.marco_echo_test and not m.clock.marco and not m.clock.enabled and not m.clock.dive)
	buttons.Mirror.pressed.emit()
	await create_timer(.9).timeout
	var room=m.meta.hall
	assert(is_instance_valid(room) and m.fears.room_id=="F095" and not m.menus.dev_panel.visible)
	# With --fixed-fps the clock runs ahead of the disk: wait until the room is really there. Before that Esc is only remembered (room_prep.gd).
	for k in 900:
		if room.t>room.controls_at:break
		await process_frame
	key(KEY_ESCAPE)
	assert(room.room_paused)
	key(KEY_L)
	await create_timer(3.).timeout
	assert(not is_instance_valid(room) and m.fears.room_id=="" and not m.fears.room_done("F095"))
	print("PASS F9 controls, preview and cancellation")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
