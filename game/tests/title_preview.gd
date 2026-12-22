extends SceneTree
const Portrait=preload("res://scripts/title_portrait.gd")
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func snap(id:String):
	for i in 6:await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("user://"+id+".png")==OK)

func run():
	var m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	var menu=m.menus
	m.hz.answers["blood"]=2.
	m.hz.answers["wrapped"]=true
	m.hz.answers["wounds"]=1
	m._rebuild_faces()
	assert(m.morph._shown())
	menu.show_title()
	var jun:String=menu.jun_btn.text
	# Preview the proposed debug layout without moving the live button.
	for b in menu.title.find_children("*","Button",true,false):
		if b.text=="Story Tour":b.hide()
	var empty:=[{},{},{}]
	Portrait.apply(menu,empty)
	await snap("Fresh")
	assert(not m.morph.fx.visible and not m.morph._shown())
	assert(menu.file_btns.all(func(b):return b.text.ends_with("New File")))
	var fresh=menu.title_pip.texture.get_image().get_data()
	var slots:=[{"runs":17,"best":26,"horror":{"answers":{"wounds":1,"sewn":1}}},
		{"runs":12345,"best":1234,"horror":{"answers":{"wounds":6,"sewn":6,"rip_stage":10}}},{}]
	for i in 2:
		var file:=FileAccess.open(menu.file_path(i+1),FileAccess.WRITE)
		file.store_string(JSON.stringify(slots[i]))
		file.close()
	menu.show_title()
	Portrait.apply(menu,slots)
	var last=fresh
	for i in 3:
		var button:Button=menu.file_btns[i]
		button.mouse_entered.emit()
		await snap(["Hybrid","Late","NewSlot"][i])
		var pixels=menu.title_pip.texture.get_image().get_data()
		assert(pixels!=last)
		if i==2:assert(pixels==fresh)
		last=pixels
		var width:=button.get_theme_font("font").get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size")).x
		assert(width+8<=button.size.x and not button.get_global_rect().intersects(menu.jun_btn.get_global_rect()))
		if i<2:
			assert(FileAccess.get_file_as_string(menu.file_path(i+1))==JSON.stringify(slots[i]))
			assert(not button.get_global_rect().intersects(menu.erase_btns[i].get_global_rect()))
		button.mouse_exited.emit()
		assert(menu.title_pip.texture.get_image().get_data()==fresh)
		for j in 5:await process_frame
	var erased:={"runs":4812,"horror":{"pname":"W".repeat(55),"answers":{"ended":"erased"}}}
	Portrait.apply(menu,[erased,{},{}])
	assert(menu.file_btns[0].tooltip_text==Portrait.label_for(1,erased))
	assert(menu.file_btns[0].text.ends_with("4812 runs"))
	assert(menu.file_btns[0].mouse_entered.get_connections().size()==2)
	assert(menu.jun_btn.text==jun and jun.begins_with("JUN"))
	assert(Portrait.face({"horror":{"answers":{"wrapped":true,"wounds":1}}}).get_image().get_data()==fresh)
	menu.title.hide()
	assert(m.morph._shown())
	print("PASS title overlay, three portraits, new slot, text bounds, JUN and slot integrity")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
