extends SceneTree
## The three proposals on the real table, at the size you see them, and every odd moment. -- shots
var m
func secs(s:float):
	var to:float=m.t_time+s
	while m.t_time<to:
		m.glow=80.
		await process_frame
func pic(big:=230)->Image:
	await RenderingServer.frame_post_draw
	var im:Image=root.get_texture().get_image()
	var f:float=im.get_width()/640.
	im=im.get_region(Rect2i(Vector2i((m.pip_rect.position-Vector2(4,6))*f),Vector2i.ONE*int(76*f)))
	im.convert(Image.FORMAT_RGB8)
	im.resize(big,big,Image.INTERPOLATE_NEAREST)
	return im
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock,m.morph]:
		if n is Node:n.set_process(false)
	m.do_roll()
	while m.busy:
		m.glow=80.
		await process_frame
	var V=m.alive
	var e:=InputEventMouseMotion.new()
	e.position=Vector2(600,200)
	root.push_input(e,true)
	var kinds:=["normal","happy","worried","sad","giggle","surprised","smirk","wince","sleepy","doubt"]
	var all:=Image.create_empty(230*kinds.size(),230*3,false,Image.FORMAT_RGB8)
	for d in 3:
		V.preview={"final":true,"design":d,"after":false}
		for x in kinds.size():
			V.held=kinds[x]
			V.blink_at=V.t+9.
			await secs(1.5)
			all.blit_rect(await pic(),Rect2i(0,0,230,230),Vector2i(x*230,d*230))
		if d==0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://table.png")
	all.save_png("user://last.png")
	V.held=""
	var odd:Array=V.ODD.slice(8)
	all=Image.create_empty(170*12,170*odd.size(),false,Image.FORMAT_RGB8)
	V.preview={"final":true,"design":1,"after":true}
	m.say("I like it when it's quiet. You can stay as long as you want.","happy")
	for y in odd.size():
		await secs(.5)
		V.odd_next=99.
		V.play_odd(odd[y])
		for x in 12:
			await secs(.6)
			all.blit_rect(await pic(170),Rect2i(0,0,170,170),Vector2i(x*170,y*170))
		V.odd=""
		V.bent={}
		print(odd[y])
	all.save_png("user://odd.png")
	quit()
