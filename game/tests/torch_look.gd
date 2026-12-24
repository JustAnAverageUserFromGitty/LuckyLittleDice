extends "res://tests/trypano_play.gd"
## The hand round the pocket torch, large, in several poses: torch_look -- shots "p=Vector3(.19,-.225,-.40),Vector2(.20,.34),.95"
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.open_room("TRYPANO",true)
	r=m.meta.hall
	while not r.visible:await process_frame
	await wait(1.)
	r.speed_spot({"at":Vector3(3.4,0,-26.4),"to":Vector3(8,1.5,-26.4),"stage":"needles"})
	r.controls_at=0.
	await wait(6.)
	var was:Array=r.lamp_held.duplicate()
	var all:=[was]
	for a in args:
		if a.begins_with("p="):all.append(pose_(a.trim_prefix("p=")))
	for q in all:
		r.lamp_held=q
		await wait(1.6)
		await RenderingServer.frame_post_draw
		var i:Image=root.get_texture().get_image()
		i.get_region(Rect2i(i.get_width()*48/100,i.get_height()*48/100,i.get_width()*52/100,i.get_height()*52/100)).save_jpg("user://torch_%d.jpg"%n_shot,.92)
		n_shot+=1
	print("PASS torch")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
func pose_(a:String)->Array:
	var e:=Expression.new()
	e.parse("["+a+"]")
	return e.execute()
