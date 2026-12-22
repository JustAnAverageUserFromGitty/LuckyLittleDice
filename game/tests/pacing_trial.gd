extends SceneTree
## Run in an isolated profile. Synthetic samples exercise the real scheduler methods.
var m
var f
var c
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.mic.allowed=false
	m.menus.outside_ok=false
	m.tut=-1
	m.runs=13
	m.clock.focused=true
	m.bubble_lbl.visible_characters=-1
	f=m.flashes
	c=m.campaign
	f.calm=false
	assert(not c.enabled)
	f.dread=79.
	f.beat(0.,202.)
	assert(f.relaxing and f.dread==281.)
	f.quiet_until=0.
	for i in 3154:f._dread_tick(.25)
	assert(f.relaxing)
	f._dread_tick(.25)
	assert(not f.relaxing)
	print("Legacy isolated recovery from 281: 788.75s")
	# The same elapsed-time samples without replacing the machine clock.
	var a:Dictionary=m.hz.answers
	var blocked:=0
	for minute in range(5,61,5):
		a.big_at=Time.get_unix_time_from_system()-minute*60
		if not f.big_ok():blocked+=1
	assert(blocked==8)
	print("Legacy missed before first eligible major: ",blocked)
	a.big_at=Time.get_unix_time_from_system()
	var stamp:float=a.big_at
	var old_dread:float=f.dread
	c.configure(true)
	f.calm=false
	f.armed=true
	f.armed_t=0.
	f.beat(2.,100.)
	f.on_roll()
	assert(f.armed and f.recovering())
	f.flash()
	assert(not f.showing)
	f.armed=false
	f.big_mark()
	assert(a.big_at==stamp)
	c.configure(false)
	assert(not f.relaxing and f.dread==old_dread and not m.clock.enabled)
	c.configure(true)
	f.calm=false
	var d:Dictionary=c.data()
	var ledger:Dictionary=a.m013
	ledger.gap=0.
	a.group_photo=true
	m.hz.meta.append_array(["admitted","fakeend","devlog"])
	a.wounds=1
	a.rip_stage=m.arc_stage()
	d.resolved.F001="completed" # Exercise the variable scheduler after the introduction.
	c.sync()
	c.quiet=10.
	assert(c.safe() and m.clock.essential(m)=="")
	c.opportunity()
	c.opportunity()
	assert(c.report().cooldown_blocked_boundaries.get("MARCO",0)==1)
	c.rng.seed=39502
	var misses:=0
	var earliest:=61
	var latest:=0
	for i in 100:
		d.seconds=0.
		c.reserve("test")
		c.quiet=10.
		for minute in range(5,61,5):
			d.seconds=minute*60.
			if f.big_ok():
				earliest=mini(earliest,minute)
				latest=maxi(latest,minute)
				break
			misses+=1
	assert(earliest>=20 and latest<=30 and latest>earliest)
	print("Campaign 100 draws: first eligible minute ",earliest," to ",latest," missed ",misses/100.)
	var saved:float=f.recovery_duration
	for length in [60,90,120]:
		f.recovery_duration=length
		f.dread=79.
		f.beat(35.,202.)
		assert(f.relaxing and f.dread==80. and not f.can_beat() and not f.big_ok())
		var due:float=d.due
		f.story_beat(70.,40.)
		assert(d.due==due and a.big_at==stamp)
		m.clock.focused=false
		f._dread_tick(.5)
		m.clock.focused=true
		paused=true
		f._dread_tick(.5)
		paused=false
		assert(f.recovery_left==length)
		var held:=0
		for i in range(1,301):
			if i%30==0 and not f.can_beat():held+=1
			if f.relaxing:
				var before:float=f.dread
				f.incidental(6.)
				f.beat(100.,30.)
				assert(before==f.dread)
			f._dread_tick(.5)
			if i<length*2:assert(f.relaxing)
			else:assert(not f.relaxing and f.dread==0.)
		assert(held==length/15 and f.can_beat())
		print("Trial relief ",length,"s, blocked ambient checks ",held,"/10")
	f.recovery_duration=saved
	var old_due:float=d.due
	c._major("email")
	assert(d.due!=old_due and d.due-d.seconds>=1200. and d.due-d.seconds<=1800.)
	assert(a.big_at==stamp)
	c.quiet=10.
	d.seconds=d.due
	a.wounds=0
	a.rip_stage=0
	assert(m.clock.essential(m)=="face" and not f.big_ok())
	f.beat(35.,90.)
	a.wrapped=true
	assert(not m.morph.due())
	a.wrapped=false
	f.calm=true
	assert(not m.morph.due())
	f.calm=false
	ledger.gap=12.
	assert(not m.morph.due())
	ledger.gap=0.
	assert(m.morph.due() and f.relaxing and m.morph.itch_count==0)
	m.clock.quiet=22.
	m.clock.last_tick=Time.get_ticks_msec()
	m.clock.tick(m,.1)
	assert(m.morph.busy and d.due==d.seconds)
	print("PASS real story route started during relief, no clicks, preserved calm, healing and gaps")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
