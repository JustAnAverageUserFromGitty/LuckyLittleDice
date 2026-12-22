extends "res://tests/campaign_sprint.gd"
var b
var x
var calls:=[]
var copies:=[]
var completed:=0

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	m.flashes.calm=false
	b=m.friendship
	x=m.collapse
	assert(not b.enabled and not x.enabled and not m.campaign.enabled)
	m.menus.toggle_dev()
	for option in m.menus.dev_panel.find_children("*","CheckButton",true,false):
		if option.text=="Collapse preview":option.button_pressed=true
	m.menus.toggle_dev()
	assert(b.enabled and x.enabled)
	if "read" in OS.get_cmdline_user_args():
		assert(x.state(m).stage==8 and x.state(m).copies==3 and x.settled(m,4,3))
		assert(x.state(m).left_3 and x.mask(m)==31)
		print("PASS restart and survivor recall")
	elif "music" in OS.get_cmdline_user_args():
		await music()
		assert(completed==3)
	elif "live" in OS.get_cmdline_user_args():
		m.target=10000
		m.cur=[0,0,1,2,3]
		m.held=[true,true,false,false,false]
		m.powers.double=true
		seed(123)
		m.do_score()
		print("RESULT ",JSON.stringify([board(),m.powers.charge,randf()]))
		m.hz.answers.power_tip=true
		for i in 2:
			await create_timer(4.).timeout
			m.cur=[0,0,0,0,0]
			m.do_score()
		for i in 60:
			if x.showing:break
			await create_timer(.1).timeout
		print("Opening ",b.hands," ",m.bubble_lbl.text," ",x.pending)
		assert(x.showing and b.rows[0].text.ends_with(x.ARC[0][0]))
		print("PASS live score opening")
	else:
		rehearse()
		assert(completed==12)
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS collapse suite")
	quit()

func rehearsal_hand():
	b.elapsed+=30.
	b.hands+=5
	b.reactions=["score"]
	b.missing=false
	x.alternate=false
	m.bubble_lbl.visible_characters=-1

func show_cue():
	rehearsal_hand()
	assert(x.offer(m))
	x.tick(m,.8)
	assert(x.showing)
	x.tick(m,2.8)
	for row in b.rows:
		if row.visible:assert(row.get_minimum_size().x<=328.,row.text)
	print(b.rows[0].text)
	x.tick(m,4.)
	completed+=1

func lose(i:int):
	m.hz.fade[i]=3
	m.hz.meta.append("died_%d"%i)
	x.begin(m,i,"test")
	x.finish(m,i)

func rehearse():
	var before:=board()
	var photo=m.props.group_tex().get_image().get_data()
	x.goodbye_started.connect(func(i,id,_reason,p):calls.append([i,id,p]))
	x.imitation.connect(func(i,k):copies.append([i,k]))
	rehearsal_hand()
	assert(x.offer(m))
	paused=true
	x.tick(m,4.)
	assert(not x.showing)
	paused=false
	m.say("A story line.")
	assert(x.pending.is_empty() and x.state(m).is_empty())
	show_cue()
	b.said=2
	b.bonds={2:1}
	show_cue()
	show_cue()
	assert(x.state(m).stage==3)
	rehearsal_hand()
	assert(not x.offer(m))
	lose(3)
	x.tick(m,.1)
	assert(m.friend_icons[3].self_modulate.a==0.)
	assert(calls[0]==[3,"bye_door",{4:1}])
	assert(m.props.group_tex().get_image().get_data()!=photo and x.absent(m,3))
	show_cue()
	rehearsal_hand()
	b.leader=4
	b.partner=3
	b.missing=true
	assert(x.offer(m))
	x.tick(m,.9)
	assert("pencil" in b.rows[0].text and x.settled(m,4,3))
	x.tick(m,4.)
	completed+=1
	lose(1)
	show_cue()
	show_cue()
	show_cue()
	assert(copies==[[1,1],[3,2],[1,3]])
	rehearsal_hand()
	assert(not x.offer(m))
	m.hz.meta.append("admitted")
	rehearsal_hand()
	assert(x.offer(m))
	x.tick(m,.8)
	m.say("Stop")
	assert(x.state(m).stage==4)
	show_cue()
	for i in [0,2,4]:lose(i)
	assert(calls.size()==5 and x.attenuation(m)==8.)
	show_cue()
	rehearsal_hand()
	assert(not x.offer(m))
	m.hz.meta.append("devlog")
	m.hz.answers.tapes=["021","m01"]
	assert(not x.offer(m))
	for id in ["021","m01","maker_log"]:m.tapes.presented(id,m.hz)
	show_cue()
	rehearsal_hand()
	assert(not x.offer(m))
	m.hz.answers.tapes.append("m03")
	assert(not x.offer(m))
	m.tapes.presented("m03",m.hz)
	show_cue()
	rehearsal_hand()
	assert(not x.offer(m) and x.state(m).stage==8 and board()==before)
	x.configure(m,false)
	assert(m.friend_icons[3].self_modulate.a==1.)
	assert(m.props.group_tex().get_image().get_data()==photo and x.attenuation(m)==0.)
	print("PASS eight stages, interruption, five hooks, photo restoration and board")

func music():
	var s=m.sfx
	for i in 3000:
		if s.tracks.has("jazz"):break
		OS.delay_msec(10)
		await process_frame
	assert(s.tracks.has("jazz"))
	s.cat_try=0  # the soft cat has its own test
	for t in ["jazz","shop","intense"]:
		var original=s.tracks[t].data
		m.phase="shop" if t=="shop" else "play"
		m.round_n=6 if t=="intense" else 1
		m._pick_music()
		s.set_absences(5)
		for i in 2000:
			if s.track==t+"@5":break
			OS.delay_msec(10)
			await process_frame
		assert(s.track==t+"@5")
		await create_timer(.95).timeout
		assert(s.music.stream==s.tracks[t+"@5"] and s.music.playing)
		var mixed=s.music.stream.data
		assert(mixed.size()==original.size() and mixed!=original and s.playing_trim<0.)
		s.set_absences(0)
		await create_timer(.95).timeout
		assert(s.music.stream==s.tracks[t] and s.music.stream.data==original)
		print("PASS audio ",t," ",mixed.size()," bytes")
		completed+=1
