extends SceneTree
## After Nib is gone the next start opens June's file by itself, once and quietly: nothing jumps up over the warning or the title.
##   -s tests/june_row.gd        only in a profile of its own: it writes save slot 1
const SaveFile:=preload("res://scripts/save_file.gd")
var shots:=0
func _init():run()

func shot(n:String):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://june_%s.jpg"%n,.9)

func big_picture(m)->bool:
	var stack:=[m]
	while not stack.is_empty():
		var q=stack.pop_back()
		for c in q.get_children():if not c is Window:stack.append(c)
		if q is TextureRect and q.is_visible_in_tree() and q.size.x*q.scale.x>=200. and q.size.x<600. and q!=m.menus.title_pip:return true
	return false

func start():
	var m=load("res://main.tscn").instantiate()
	root.add_child(m)
	await create_timer(1.).timeout
	assert(m.menus.warning.visible)
	await shot("0_warning")
	assert(not big_picture(m))
	m.menus._finish_warning()
	return m

func run():
	if not ".wipe-check" in OS.get_user_data_dir():
		print("FAIL june_row: only in a profile of its own")
		quit(1)
		return
	SaveFile.write("user://slot1.json",{"runs":11,"horror":{"scare":1,"fade":[3,3,3,3,3]}})
	var m=await start()
	var was:String=m.menus.jun_btn.text
	assert(was.ends_with("4,812 runs"))
	await create_timer(.6).timeout
	assert(not big_picture(m) and m.menus.jun_btn.text==was)
	await create_timer(1.4).timeout
	assert(m.menus.jun_btn.text.ends_with("Loading..."))
	assert(not big_picture(m) and m.sfx.music.stream_paused)
	await shot("1_loading")
	await create_timer(2.).timeout
	assert(m.menus.jun_btn.text.ends_with("4,813 runs"))
	assert(not m.sfx.music.stream_paused)
	await shot("2_after")
	assert(int(SaveFile.read("user://slot1.json").horror.scare)==2)
	m.queue_free()
	await create_timer(.4).timeout
	# Never twice.
	m=await start()
	await create_timer(1.9).timeout
	assert(not "Loading" in m.menus.jun_btn.text)
	# And whoever opens his own file in the middle of it gets his music back.
	m.menus.play_scare()
	await create_timer(1.6).timeout
	assert(m.sfx.music.stream_paused)
	m.menus.title.hide()
	await create_timer(2.2).timeout
	assert(not m.sfx.music.stream_paused)
	print("PASS june_row: quiet, once, and nothing over the warning")
	quit()
