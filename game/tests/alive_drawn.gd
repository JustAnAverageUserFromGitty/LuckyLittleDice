extends SceneTree
## The drawn Pip with muscles next to the sprites it replaces. -- shots
const Faces:=preload("res://scripts/pip_faces.gd")
const A:=preload("res://scripts/art.gd")
var m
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
	var kinds:=["normal","happy","worried","sad","blank","giggle","wink","surprised","pout","smirk","shy","sleepy","content","down","wince","doubt"]
	var all:=Image.create_empty(230*8,230*4,false,Image.FORMAT_RGB8)
	for x in kinds.size():
		V.held=kinds[x]
		V.blink_at=V.t+9.
		var to:float=m.t_time+1.6
		while m.t_time<to:
			m.glow=80.
			V.want=Vector2.ZERO
			V.want_at=V.t+1.
			await process_frame
		await RenderingServer.frame_post_draw
		var im:Image=root.get_texture().get_image()
		var f:float=im.get_width()/640.
		im=im.get_region(Rect2i(Vector2i((m.pip_rect.position-Vector2(4,6))*f),Vector2i.ONE*int(76*f)))
		im.convert(Image.FORMAT_RGB8)
		im.resize(230,230,Image.INTERPOLATE_NEAREST)
		all.blit_rect(im,Rect2i(0,0,230,230),Vector2i(x%8*230,x/8*2*230))
		var old:Image=(Faces.get_it(kinds[x]) if Faces.FACES.has(kinds[x]) else A.pip(kinds[x])).get_image()
		old.resize(204,204,Image.INTERPOLATE_NEAREST)
		old.convert(Image.FORMAT_RGB8)
		all.blit_rect(old,Rect2i(0,0,204,204),Vector2i(x%8*230+13,(x/8*2+1)*230+13))
	print("form ",V.form)
	all.save_png("user://drawn.png")
	quit()
