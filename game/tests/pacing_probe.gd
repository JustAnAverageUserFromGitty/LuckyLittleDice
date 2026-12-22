extends SceneTree
const Probe=preload("res://scripts/core/pacing_probe.gd")

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func run():
	var m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.runs=13
	var a:Dictionary=m.hz.answers
	var f=m.flashes
	var p=m.morph
	f.calm=false
	assert(not m.clock.enabled and not m.campaign.enabled and m.srun()==36)
	f.dread=79.
	f.beat(1.,1.)
	assert(f.relaxing)
	f.beat(1.,201.)
	f.quiet_until=f._now()+6.
	a.big_at=Time.get_unix_time_from_system()-119
	var original:Dictionary=a.duplicate(true)
	var text:=Probe.describe(m)
	print(text)
	assert("missing group photo" in text and "cooldown 43:" in text and a==original)
	assert(not f.can_beat() and not f.big_ok() and not p.due())
	a.group_photo=true
	assert(m.arc_stage()==4 and not p.due() and "missing admission" in Probe.describe(m))
	m.hz.meta.append("admitted")
	assert(m.arc_stage()==5 and p.due() and p.can_offer() and not f.big_ok())
	f.quiet_until=0.
	assert(f.can_beat() and f.relaxing)
	f._dread_tick(788.)
	assert(f.relaxing)
	f._dread_tick(1.)
	assert(not f.relaxing)
	a.rip_stage=5
	assert(not p.due() and "need false credits" in Probe.describe(m))
	a.erase("rip_stage")
	f.calm=true
	assert(not p.due() and "calm run" in Probe.describe(m))
	f.calm=false
	a.wrapped=true
	assert(not p.due() and "bandages" in Probe.describe(m))
	a.wrapped=false
	p.last_t=Time.get_ticks_msec()
	assert(p.due() and not p.can_offer() and "offer gap" in Probe.describe(m))
	f.big_mark()
	assert(f.last_major_debug.ends_with(".run") and f.last_major_stamp==a.big_at)
	assert(not f.big_ok() and p.due())
	m.clock.focused=true
	m.campaign.configure(true)
	a.m013.gap=15.
	original=a.duplicate(true)
	text=Probe.describe(m)
	print(text)
	assert("First memory" in text and "story gap" in text and not p.due() and a==original)
	a.m013.gap=0.
	assert(not f.big_ok() and p.due())
	a.m013.gap=15.
	var key:=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_F7
	root.push_input(key)
	await process_frame
	assert(f.pacing_probe.visible and f.pacing_probe.label.text!="" and f.pacing_probe.label.size.y<350)
	root.push_input(key)
	assert(not f.pacing_probe.visible)
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS F7, Run 13 gates, cooldown independence, recovery and campaign")
	quit()
