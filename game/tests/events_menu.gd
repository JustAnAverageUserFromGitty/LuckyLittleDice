extends SceneTree
## Every major sequence and the live eyes, started from its own F9 button.
func key(code:Key):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=true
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
	await create_timer(1.).timeout
	var names:={}
	for id in m.events.list():names[m.events.info(id).title]=id
	names["Real eyes (slow, as in play)"]="live"
	names["Real eyes (quick look)"]="live"
	var pressed:=0
	for title in names:
		key(KEY_F9)
		await process_frame
		for b in m.menus.dev_panel.find_children("*","Button",true,false):
			if b.text!=title:continue
			b.pressed.emit()
			pressed+=1
		await process_frame
		var ok:bool=m.events.live.on if names[title]=="live" else m.events.active==names[title]
		if not ok or m.menus.dev_panel.visible:
			print("FAIL button ",title)
			quit(1)
			return
		for i in 10:await process_frame
		if names[title]=="live":m.events.live.stop()
		else:key(KEY_F9)                # F9 also stops a running scene
		for i in 3:await process_frame
		if m.scene() or m.events.live.on:
			print("FAIL still there ",title)
			quit(1)
			return
	print("PASS menu ",pressed," buttons")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
