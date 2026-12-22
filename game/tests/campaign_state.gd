extends SceneTree
var m
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func run():
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	assert(not m.hz.answers.has("group_photo") and not m.hz.meta.has("admitted"))
	assert(not m.morph.due() and not m.clock.enabled)
	for id in ["fakeend","devlog"]:
		m.meta.run_event(id)
		assert(m.meta.story_prelude and not m.hz.meta.has(id))
		m.meta.reset_ui()
		m._load()
		assert(not m.hz.meta.has(id))
	for i in 120:await process_frame
	assert(not m.meta.archive_visible() and not m.endings.active)
	print("PASS fresh profile and interrupted preludes")
	m.hz.answers.merge({"group_photo":true,"fake_end":true,"water_break_seen":true},true)
	m.hz.meta.append_array(["admitted","fakeend","devlog"])
	for i in 5:
		var losses:=int(m.hz.answers.get("losses",0))
		var story:int=m.srun()
		m._end_run("Test","%d %d")
		m._end_run("Test","%d %d")
		m.hz.answers.clear()
		m.hz.meta.clear()
		m._load()
		assert(int(m.hz.answers.losses)==losses+1 and m.srun()>=story)
		m.retry_after_loss()
		assert(m.hz.answers.group_photo and m.hz.answers.fake_end and m.hz.answers.water_break_seen)
		for id in ["admitted","fakeend","devlog"]:assert(m.hz.meta.has(id))
	print("PASS five repeated losses, duplicate callbacks, reload and retry")
	m.runs=40
	m.hz.answers={}
	m.hz.meta=[]
	for experimental in [false,true]:
		m.clock.enabled=experimental
		m.hz.answers={}
		m.hz.meta=[]
		assert(m.arc_stage()==2 and not m.morph.due())
		m.hz.answers.group_photo=true
		assert(m.arc_stage()==4 and not m.morph.due())
		m.hz.meta.append("admitted")
		assert(m.arc_stage()==5)
		m.hz.answers.merge({"rip_stage":5,"wounds":1,"sewn":1})
		assert(not m.morph.due())
		m.hz.answers.fake_end=true
		assert(m.arc_stage()==7)
		m.hz.meta.append("devlog")
		assert(m.arc_stage()==10)
		m._save()
		m._load()
		assert(m.arc_stage()==10)
	print("PASS early, admitted, credits, archive and late file gates on both clocks")
	m.clock.enabled=false
	m.hz.answers.erase("water_break_seen")
	for n in [1,9,10,11,26]:
		m.round_n=n
		assert(m.meta._hall_due()==(n==10))
		for id in ["F014","F051","F095","F999","MARCO","M008"]:
			for channel in ["offer","shop","workshop"]:
				assert(not m.fears.campaign_entry(id,channel))
	m.clock.dive=true
	assert(m.fears.campaign_entry("M008","shop") and not m.fears.campaign_entry("MARCO","offer"))
	m.clock.dive=false
	m.clock.marco=true
	assert(m.fears.campaign_entry("MARCO","offer") and not m.fears.campaign_entry("M008","shop"))
	m.clock.marco=false
	assert(not m.fears.begin("F014"))
	print("PASS workshop entry matrix and independent, default-off switches")
	# Simulate abrupt exit after returning from the workshop, before the dark hand.
	m.phase="play"
	m.busy=false
	m.round_n=10
	m.left_midrun=false
	m.hz.answers.erase("fears")
	m.hz.answers.water_break_seen=true
	m._save()
	m.hz=m.Horror.new()
	m._load()
	assert(m.killed and m.quit_ctx.round==10 and not m.meta._hall_due())
	assert(m.fears.owed("F001") and m.fears.resume())
	assert(not m.fears.resume())
	m.fears.abort()
	assert(m.fears.owed("F001"))
	m.fears.opened("MARCO",true)
	assert(m.fears.room_result("MARCO","completed",true)=="preview")
	assert(not m.hz.answers.has("marco") and not m.fears.room_done("MARCO"))
	m.fears.opened("MARCO")
	assert(m.fears.room_result("MARCO","cancelled")=="cancelled")
	assert(not m.hz.answers.has("marco") and not m.fears.room_done("MARCO"))
	print("PASS interrupted workshop migration, owed round, abort, preview and cancellation")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
