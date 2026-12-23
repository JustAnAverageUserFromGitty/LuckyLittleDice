extends SceneTree
## The hand that shows the way in the demo, from the title to the second round, pressing what it points at: -s tests/demo_guide_test.gd -- demo [shots x] [room SCOPO|TRYPANO]  Pictures: user://guide.png
var m
var g
var sheet:=Image.create_empty(1920,1444,false,Image.FORMAT_RGB8)
var n:=0
var shots:=false
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	shots="shots" in OS.get_cmdline_user_args()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	g=m.demo.guide
	var a:=OS.get_cmdline_user_args()
	if "room" in a:
		await room(a[a.find("room")+1])
		return
	m.menus.show_title()
	await see("file")
	m.menus.title.hide()
	m.start_round()
	await see("roll")
	m.roll_btn.pressed.emit()
	while m.busy or m.cur[0]<0:await process_frame
	for i in 5:m.cur[i]=[2,0,2,5,3][i]     # a pair: something to keep, whatever fell
	m.refresh()
	await see("keep")
	var r=m._evaluate(m._cur_faces())
	assert(g.spots.size()==r.idx.size())
	for i in r.idx:                       # exactly what it points at
		await see("keep")
		assert(g.aim.is_equal_approx(m.die_rects[i].get_global_rect()) or g.spots.size()>1)
		m.hold(i)
		await wait(.4)
	if r.idx.size()==5:m.hold(4)          # a straight in one throw
	g.learnt().erase("again")
	await see("again")
	m.roll_btn.pressed.emit()
	await see("score")
	m.target=99999                      # no lucky win in one hand
	m.score_btn.pressed.emit()
	await see("bar")
	assert(g.note.get_global_rect().end.x<=640.)
	# Once learnt it stays away, and comes back when nothing happens.
	g.learnt().append("bar")
	await wait(3.)
	assert(not g.box.visible,"still pointing at something already learnt")
	await wait(9.)
	assert(g.box.visible and g.step=="roll","no help for somebody who is stuck")
	# A menu on top: the hand is gone.
	m.menus.open_settings(false)
	await wait(1.)
	assert(not g.box.visible,"pointing under a menu")
	m.menus.settings_panel.hide()
	paused=false
	m.coins=30
	m.target=100
	m.score=100
	m.phase="shop"
	m._gen_shop()
	m.refresh()
	for k in 20:
		if m.shop.any(func(x):return x.k=="c"):break
		m._gen_shop()
	await see("buy")
	var had:int=m.charms.size()
	for j in m.shop.size():
		if m.shop[j].k=="c":
			m.buy(j)
			break
	assert(m.charms.size()==had+1)
	await see("next")
	m.next_button.pressed.emit()
	await wait(.3)
	assert(m.phase=="play" and g.learnt().has("next"))
	# The first round is over, and so is the help: nothing for a stuck player, nothing after a loss, nothing at the title.
	assert(m.round_n==2)
	await wait(14.)
	assert(not g.box.visible and g.learnt().has("done"),"the hand is still there in round 2")
	m.phase="over"
	m.refresh()
	await wait(5.)
	assert(not g.box.visible)
	m.start_round()
	m.round_n=1                         # the next run
	await wait(12.)
	assert(not g.box.visible,"the tutorial starts again")
	if shots:sheet.save_png("user://guide.png")
	print("PASS the hand shows the way: ",g.learnt())
	quit()
## Inside a fear: the keys, once, as soon as you can walk.
func room(id:String):
	m.tut=-1
	m.start_round()
	assert(m.fears.open_room(id,true))
	var k:=0
	while (g.keys==null or g.keys.modulate.a<1.) and k<1500:
		await process_frame
		k+=1
	assert(g.keys!=null and g.keys.visible and not g.box.visible,"no keys shown")
	var h=m.meta.hall
	assert(h.t>=h.controls_at)
	print("keys shown at %.1f s, you can move at %.1f s"%[h.t,h.controls_at])
	if shots:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://keys.png")
	await wait(10.)
	assert(not g.keys.visible,"the keys stay on")
	print("PASS keys in ",id)
	quit()
func see(what:String):
	var k:=0
	while (g.step!=what or g.shown<1. or g.way<1.) and k<600:
		await process_frame
		k+=1
	assert(g.step==what and g.box.visible,"wanted %s, shows '%s'"%[what,g.step])
	assert(g.aim.grow(14).has_point(g.at),"%s: the finger is not on it"%what)
	assert(not g.note.get_global_rect().intersects(g.aim),"%s: the words cover it"%what)
	print(what,": ",g.words.text,"  after %.1f s"%(k/30.))
	if shots:await snap()
func snap():
	await wait(.3)
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	im.resize(640,360,Image.INTERPOLATE_LANCZOS)
	if n<12:sheet.blit_rect(im,Rect2i(0,0,640,360),Vector2i(n%3*640,n/3*361))
	n+=1
func wait(s:float):
	for k in int(s*30.):await process_frame
