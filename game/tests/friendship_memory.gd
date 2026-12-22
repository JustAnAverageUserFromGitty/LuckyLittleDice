extends "res://tests/campaign_sprint.gd"
# Run write then read in the same disposable profile, in separate Godot processes.
var cues:=[]
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	var b=m.friendship
	assert(not b.enabled and not m.campaign.enabled)
	b.configure(m,true)
	b.ritual.connect(func(i,j,gone):cues.append([i,j,gone]))
	var before:=board()
	if OS.get_cmdline_user_args().has("write"):
		assert(b.bonds.is_empty() and not m.hz.answers.has(b.MEMORY))
		b.start(m,0)
		b.tick(m,.8)
		m.say("Interruption")
		assert(not m.hz.answers.has(b.MEMORY))
		b.start(m,1)
		b.tick(m,1.4)
		assert(b.bonds=={1:1} and b.heard.is_empty())
		b.tick(m,1.4)
		assert(b.heard.has(b.PIP[0][0]))
		b.configure(m,false)
		assert(b.bonds.is_empty() and board()==before)
		print("PASS interruption, completed Tilly and Mags exchange, Pip heard")
	else:
		assert(b.bonds=={1:1} and b.said==1 and b.heard.has(b.PIP[0][0]))
		b.start(m,1)
		assert(b.rows[0].text.ends_with("Did you keep my ten?") and b.rows[1].text.ends_with("In ink."))
		b.tick(m,1.4)
		b.configure(m,false)
		b.configure(m,true)
		assert(b.bonds=={1:2} and b.response(m)==b.PIP[0][1])
		print("PASS process restart, retry, callback and preview toggle")
		m.menus.flashes_ok=true
		for k in b.PAIRS.size():
			var a:int=b.PAIRS[k][0]
			var d:int=b.PAIRS[k][1]
			for i in [a,d]:
				var j:int=d if i==a else a
				b.bonds={k:1}
				b.acknowledged.clear()
				b.rotation=i
				b.hands+=3
				b.observe(m,{"idx":[i,j],"t":"pair"},false)
				assert(cues.back()==[i,j,false])
				var n:=cues.size()
				b.observe(m,{"idx":[i,j],"t":"pair"},false)
				assert(cues.size()==n)
				m.hz.fade[j]=3
				m.hz.meta.append("died_%d"%j)
				b.hands+=3
				b.observe(m,{"idx":[i,j],"t":"pair"},false)
				assert(cues.size()==n+1 and cues.back()==[i,j,true] and not b.pair_ok(m,k))
				assert(b.ritual_pose(i,j,.9,true).length()>.1 and b.ritual_pose(i,j,.9,false).length()<.001)
				m.hz.fade[j]=0
				m.hz.meta.erase("died_%d"%j)
		assert(board()==before)
		print("PASS all 20 directions, living and absent partners, spacing and board")
		m.menus.flashes_ok=false
		b.hands+=3
		b.observe(m,{"idx":[0,1,2,3,4],"t":"five"},true)
		assert(b.leader==-1 and cues.size()==40)
		m.menus.flashes_ok=true
		b.acknowledged.clear()
		b.bonds={1:2,2:1}
		m.hz.fade[3]=3
		m.hz.meta.append("died_3")
		var five:={"idx":[0,1,2,3,4],"t":"five"}
		b.observe(m,five,true)
		b.queue_chat(m)
		assert(cues.back()==[4,3,true] and b.special_for(m)==-1 and b.queued==-1)
		b.hands+=3
		b.observe(m,five,true)
		assert(not b.missing and b.leader in [1,2])
		print("PASS Nib waits for Biscuit before the stronger pair, then living friends resume")
		m.hz=m.Horror.new()
		b.tick(m,.1)
		assert(b.bonds.is_empty() and b.heard.is_empty())
		m.hz.answers[b.MEMORY]={"1-2":"bad","said":[],"heard":23}
		b.reset(m)
		assert(b.bonds.is_empty() and b.said==0)
		print("PASS reduced effects, fresh file and malformed data")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
