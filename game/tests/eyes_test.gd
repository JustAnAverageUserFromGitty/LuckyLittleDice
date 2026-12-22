extends SceneTree
## When he opens his eyes the camera filter has to be there from the first slit: -s tests/eyes_test.gd -- ROOM shots x
## The same frame twice, lids wide open and lids gone. Any part of the filter that came late would be the difference.
var m
var r
func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func grab()->Image:
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var im:Image=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im

func apart(a:Image,b:Image)->float:
	var n:=0
	var sum:=0.
	for x in range(int(a.get_width()*.2),int(a.get_width()*.8),5):
		for y in range(int(a.get_height()*.3),int(a.get_height()*.7),5):
			var p:=a.get_pixel(x,y)
			var q:=b.get_pixel(x,y)
			sum+=absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b)
			n+=3
	return sum/n

func run():
	var id:=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.open_room(id,true)
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<12.:await process_frame
	r.set_process(false)
	r.lid.material.set_shader_parameter("sleep",0.)
	r.lid.hide()
	var bare:Image=await grab()
	var again:Image=await grab()
	r.lid.material.set_shader_parameter("open",1.)
	r.lid.show()
	var lids:Image=await grab()
	var still:=apart(bare,again)
	var late:=apart(bare,lids)
	# and what it would be without the filter, so that the number means something
	var had:=[]
	for q in r.get_children():
		if q is ColorRect and q!=r.lid and q.material is ShaderMaterial and q.visible:
			had.append(q)
			q.hide()
	r.lid.hide()
	var none:Image=await grab()
	bare.save_png("user://eyes_%s_bare.png"%id)
	lids.save_png("user://eyes_%s_lids.png"%id)
	none.save_png("user://eyes_%s_nofilter.png"%id)
	print("EYES ",id," same picture twice ",snappedf(still,.0001)," lids open ",snappedf(late,.0001)," no filter ",snappedf(apart(bare,none),.0001)," filters ",had.size())
	if late>still*1.5+.004:print("FAIL the filter is not there while the lids are")
	else:print("PASS")
	quit()
