extends "res://tests/campaign_sprint.gd"
var departures:=[]
var gestures:=[]
var verified:=false
func run():
	seed(125)
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	var b=m.friendship
	assert(not b.enabled and not m.campaign.enabled)
	var baseline:=OS.get_cmdline_user_args().has("baseline")
	m.menus.toggle_dev()
	for option in m.menus.dev_panel.find_children("*","CheckButton",true,false):
		if option.text=="Friendship preview":option.button_pressed=not baseline
	m.menus.toggle_dev()
	assert(b.enabled!=baseline)
	b.motion.connect(func(i,g):gestures.append([i,g]))
	b.departure.connect(func(i,why,mem):departures.append([i,why,mem]))
	m.target=10000
	m.cur=[0,0,1,2,3]
	m.held=[true,true,false,false,false]
	m.powers.double=true
	seed(123)
	m.do_score()
	assert(m.score>0 and not m.powers.double)
	print("RESULT ",JSON.stringify([board(),m.powers.charge,randf()]))
	var tip:=OS.get_cmdline_user_args().has("tip")
	if OS.get_cmdline_user_args().has("live") or tip:
		if not tip:m.hz.answers.power_tip=true
		for i in 2:
			await create_timer(4.).timeout
			m.cur=[0,0,0,0,0]
			m.do_score()
			print("Hand ",b.hands," queued ",b.queued," ",m.bubble_lbl.text)
		for i in 70:
			await create_timer(.1).timeout
			if b.panel.visible and b.rows[1].visible:break
		if tip:
			assert(not b.panel.visible and b.bonds.is_empty() and "charged up" in m.bubble_lbl.text)
		else:
			assert(b.panel.visible and b.rows[1].visible and b.bonds.has(1))
			print("LIVE ",b.rows[0].text," / ",b.rows[1].text)
	elif baseline:
		assert(b.hands==0 and gestures.is_empty())
	else:
		assert(gestures.size()==5 and b.hands==1)
		await check_preview(b)
		assert(verified)
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS friendship")
	quit()

func check_preview(b):
	await create_timer(2.).timeout
	var state:=board()
	var r:={"t":"pair","idx":[3,4]}
	m.held=[true,true,false,false,false]
	b.observe(m,r,true)
	m.held.fill(false)
	assert(b.reactions==["kept","kept","miss","celebrate","celebrate"])
	b.queue_chat(m)
	assert(b.queued==2)
	m.bubble_lbl.visible_characters=-1
	b.tick(m,.8)
	assert(b.active==2 and b.rows[0].visible and not b.rows[1].visible)
	assert(b.panel.mouse_filter==Control.MOUSE_FILTER_IGNORE)
	b.tick(m,1.3)
	b.tick(m,1.4)
	assert(b.rows[1].text.ends_with("One each?") and b.rows[2].visible)
	assert(b.bonds=={2:1})
	if OS.get_cmdline_user_args().has("capture"):
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("user://friendship.png")==OK)
	m.say("Story interruption.")
	assert(not b.panel.visible)
	b.queue_chat(m)
	assert(b.queued==-1)
	b.elapsed+=26.
	b.queue_chat(m)
	assert(b.queued==-1)
	for i in 4:b.observe(m,r,false)
	b.queue_chat(m)
	assert(b.queued>=0)
	m.hz.replaced[b.PAIRS[b.queued][0]]=true
	b.tick(m,.9)
	assert(b.queued==-1 and b.active==-1)
	m.hz.replaced.fill(false)
	b.start(m,2)
	assert(b.pip_line=="" and b.rows[1].text.ends_with("both signed."))
	b.tick(m,1.3)
	b.leaving(m,3,"door")
	assert(departures==[[3,"door",{4:{"pair":2,"exchanges":2}}]])
	assert(board()==state)
	var idle:=[]
	var celebrate:=[]
	for i in 5:
		idle.append(b.idle_pose(i,.24))
		celebrate.append(b.reaction_pose(i,.33,"celebrate"))
		assert(idle.count(idle.back())==1 and celebrate.count(celebrate.back())==1)
	m.menus.flashes_ok=false
	b.tick(m,.1)
	assert(not b.touched)
	for k in b.PAIRS.size():
		b.bonds.clear()
		b.hand=""
		for j in 2:
			b.start(m,k)
			for row in b.rows:
				assert(row.get_minimum_size().x<=328.,row.text)
			b.tick(m,1.3)
		assert(b.bonds[k]==2)
	for combo in b.SPECIAL:
		b.bonds.clear()
		b.hand=combo
		b.start(m,b.choose(m))
		for row in b.rows:assert(row.get_minimum_size().x<=328.,row.text)
	b.dismiss()
	b.said=0
	b.heard.clear()
	m.flashes.calm=false
	m.hz.answers.story=40
	assert(b.response(m)==b.PIP[0][0])
	m.hz.answers.group_photo=true
	m.hz.meta.append("admitted")
	assert(b.response(m)==b.PIP[1][0])
	m.hz.meta.append("fakeend")
	assert(b.response(m)==b.PIP[2][0])
	m.hz.meta.append("devlog")
	assert(b.response(m)==b.PIP[3][0])
	for k in b.PAIRS.size():b.bonds[k]=2
	b.winner=[1,2]
	b.said=21
	assert(b.choose(m)>=0)
	b.start(m,b.choose(m))
	assert(b.pip_line==b.PIP[3][0])
	b.tick(m,2.7)
	assert(b.heard.has(b.PIP[3][0]))
	m.flashes.calm=true
	assert(b.response(m)=="")
	m.hz=m.Horror.new()
	b.tick(m,.1)
	assert(b.hands==0 and b.bonds.is_empty() and b.said==0)
	b.configure(m,false)
	assert(not b.touched and not b.panel.visible)
	verified=true
