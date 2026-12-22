extends "res://tests/campaign_sprint.gd"
## Inherits the isolated-profile guard. No gameplay save paths.
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.clock.focused=true
	m.bubble_lbl.visible_characters=-1
	c=m.campaign
	m.round_n=10
	assert(not c.enabled and m.meta._hall_due())
	c.configure(true)
	var d:Dictionary=c.data()
	var ledger:Dictionary=m.hz.answers.m013
	d.seconds=d.due+1.
	c.quiet=25.
	c.opportunity()
	assert(c.pending=="" and not c.window() and c.intro_wait()=="group photo")
	m.round_n=1
	d.seconds=10.
	ledger.hands=3
	c.opportunity()
	assert(c.introductions().size()==1)
	c.opportunity()
	assert(c.introductions().size()==1 and c.pending=="")
	m.bubble_lbl.visible_characters=-1
	c.quiet=10.
	ledger.hands=7
	c.opportunity()
	assert(c.introductions().size()==2)
	ledger.hands=11
	ledger.story=3
	ledger.credit=25.
	m.hz.answers.group_photo=true
	c.sync()
	m.clock.present(m,ledger)
	assert(ledger.story==3 and ledger.credit==25.)
	print("PASS Round 10 and deadline cannot bypass intro, two existing friends, story credit retained")
	ledger.hands=13
	assert(c.candidate()=="")
	ledger.hands=14
	m.bubble_lbl.visible_characters=-1
	m.phase="shop"
	c.quiet=25.
	c.opportunity()
	assert(c.pending=="")
	m.phase="play"
	m.fears.taste().set_limit("dark","avoid")
	assert(c.candidate()=="")
	m.fears.taste().set_limit("dark","standard")
	assert(c.candidate()=="F001")
	m.cur[0]=2
	c.quiet=21.
	c.opportunity()
	assert(c.pending=="")
	c.quiet=22.
	m.busy=true
	c.opportunity()
	m.busy=false
	m.flashes.calm=true
	c.opportunity()
	m.flashes.calm=false
	m.bubble_lbl.visible_characters=1
	c.opportunity()
	m.bubble_lbl.visible_characters=-1
	assert(c.pending=="")
	c.opportunity()
	assert(c.pending=="F001" and d.seconds<d.due)
	m.meta._answer(1)
	m.hz=m.Horror.new()
	m._load()
	c.bind_slot()
	d=c.data()
	ledger=m.hz.answers.m013
	assert(d.offer_after==18 and d.photo_hand==11 and c.introductions().size()==2)
	m.bubble_lbl.visible_characters=-1
	c.quiet=30.
	ledger.hands=17
	c.opportunity()
	assert(c.pending=="")
	ledger.hands=18
	c.opportunity()
	assert(c.pending=="F001")
	m.meta._answer(2)
	assert(not c.opening() and d.resolved.F001=="skipped")
	assert(d.due-d.seconds>=1200. and d.due-d.seconds<=1800.)
	print("PASS safe offer, avoidance, settled roll, Later persisted, Skip schedules next variable window")
	m.hz.meta.append("admitted")
	c.sync()
	m.cur[0]=-1
	m.round_n=10
	m.bubble_lbl.visible_characters=-1
	c.quiet=30.
	ledger.credit=ledger.story
	c.opportunity()
	assert(c.pending=="")
	d.seconds=d.due
	c.opportunity()
	assert(c.pending=="") # One invitation per hand.
	ledger.hands+=1
	c.opportunity()
	assert(c.pending=="MARCO")
	m.meta._answer(1)
	print("PASS later encounter respects deadline even on Round 10")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
