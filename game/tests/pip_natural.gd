extends SceneTree
## Does Pip's face change come by itself? Someone plays the dice at an ordinary pace and never touches Pip, from the run where the
## change first becomes possible. Run in real time (no --fixed-fps: the quiet periods use the real clock). -- long|short [film] [seconds]
## film: for --write-movie. Held to real time, because the quiet periods use the real clock. Ends half a minute after the first change.
## Prints when each part came off, and what it was waiting for, second by second.
var m
var why:={}
var found:=[]
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func blocked()->String:
	var mo=m.morph
	if not m.hz.answers.get("group_photo",false) or not m.hz.meta.has("admitted"):return "photo or admission still to come"
	if mo.busy:return "changing"
	if m.phase!="play":return "not at the table"
	if not mo.due():return "not due in the story (stage %d, changed at %d, wrapped %s)"%[m.arc_stage(),int(m.hz.answers.get("rip_stage",0)),mo.wrapped()]
	if m.flashes.calm:return "calm run"
	if mo.itch_count<2:return "has not itched twice"
	if m.flashes._now()<m.flashes.quiet_until:return "quiet period"
	if m.scene():return "other scene"
	if not mo._built_up():return "itching, resting or dice rolling"
	if mo.run_t<mo.next_at:return "waiting for its next look"
	return "nothing"
func run():
	var long:bool="long" in OS.get_cmdline_user_args()
	var limit:=float(OS.get_cmdline_user_args()[-1])
	load("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	m.morph.force=true
	m.runs=4
	m.hz.answers.merge({"played":4,"group_photo":false,"story":0.},true)          # the photograph and the admission still have to happen, the ordinary way
	m.new_run()
	var film:bool="film" in OS.get_cmdline_user_args()
	var shown:=0
	var at_change:=0
	var began:=Time.get_ticks_msec()/1000.
	var act:=0.
	var tick:=0.
	var parts:int=m.morph.wounds()
	seed(4)
	while true:
		await process_frame
		if film:
			shown+=1
			while Time.get_ticks_msec()/1000.-began<shown/30.:OS.delay_msec(1)
		var now:=Time.get_ticks_msec()/1000.-began
		if now>limit or (film and not found.is_empty() and shown>at_change+900):break
		if now>tick:
			tick+=1.
			var w:=blocked()
			why[w]=why.get(w,0)+1
		if m.morph.wounds()>parts:
			parts=m.morph.wounds()
			found.append([int(now),m.runs,m.round_n])
			at_change=shown
			print("FRAME ",Engine.get_frames_drawn()," real ",snappedf(now,.1)," film ",snappedf(shown/30.,.1))
			print("CHANGE ",parts," after ",int(now)," s, run ",m.runs," round ",m.round_n,", waited on ",why)
			why={}
		if m.endings.active:                     # an ending waits for a click, like anyone would give it
			if now>act+3.:
				act=now
				if m.endings.choice_row.get_child_count()>0:m.endings.choice_row.get_child(-1).pressed.emit()
				else:m.endings._go=true
			continue
		if m.meta.asking and now>act+3.:
			act=now+2.
			m.meta._answer(0)
			continue
		if now<act or m.busy or m.scene():
			if now>act+25.:
				act=now
				var what:=[]
				for k in ["album","offer","props","meta","morph","spiral","friends","endings","memory","puppet","smack","tour","arc","events","menus"]:
					var n=m.get(k)
					if n!=null:what.append([k,n.get("visible") if k=="album" else null,n.get("active"),n.get("busy"),n.get("visiting"),n.call("blocking") if n.has_method("blocking") else null])
				print("STUCK ",int(now)," busy ",m.busy," phase ",m.phase," ",what.filter(func(x):return x.slice(1).any(func(v):return v is bool and v or v is String and v!="")))
			continue
		act=now+randf_range(1.4,3.4)
		match m.phase:
			"play":
				if m.cur[0]<0 or (m.rolls>0 and randf()<.6):m.do_roll()
				else:
					if long:m.score=maxi(m.score,int(m.target*.4))
					m.do_score()
			"shop":m.next_round()
			"over":
				act=now+4.
				m.new_run()
	print("END run ",m.runs," round ",m.round_n," waited on ",why)
	print(("PASS" if not found.is_empty() else "FAIL")," changes without touching Pip: ",found)
	m._finish_all() if m.has_method("_finish_all") else null
	quit()
