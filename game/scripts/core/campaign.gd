extends Node
## The story's 3D rooms: when each one may be offered, and what became of it. On in the full game since 2026-12-23 (begin), and
## F9 "Campaign test" switches the older, slower trial on and off. Never serialize the switch, the selected device or a player's words.
const Memories=preload("res://scripts/core/memories.gd")
const KEY="campaign_test_v1"
const REPORT="user://campaign_report.json"
var ROUTES:Array=["F001","MARCO","M008","F095","F014"]     # the trial. The story has all of them (core/memories.gd)
const INTRO_HANDS:=12
const PHOTO_HANDS:=3
const TITLES={"F001":"Workshop","MARCO":"Arcade","M008":"Boat","F095":"Mirror","F014":"Shaft"}
const DIVE=preload("res://scripts/rooms/dive/out_of_reach.gd")
var m
var enabled:=false
var story:=false            # the game itself, not the trial
var made:Node=null           # the next room, made while he is still playing
var made_id:=""
var asked_for:=""
var old_clock:=false
var slot
var rng:=RandomNumberGenerator.new()
var launching:=""
var pending:=""
var leading:=false              # Pip is saying it: the room comes next
var current:=""
var scene_node
var saved_at:=0.
var last_boundary:=""
var last_block:=""
var manual:=false
var quiet:=0.
var survey:=preload("res://scripts/core/playtest.gd").new()

func setup(game):
	m=game
	survey.campaign=self
	add_child(survey)
	process_mode=Node.PROCESS_MODE_ALWAYS
	m.events.started.connect(_major)
	m.events.finished.connect(func(id,result,_data):
		if live():note(id,result))
	m.events.live.left.connect(func(result):
		if live():note("eyes",result))
	set_process(false)

func live()->bool:
	return enabled and slot!=null and slot==m.hz and slot.answers.has(KEY) and not m.meta.tour and not m.menus.title.visible

## The full game starts with this. A test that brings its own main loop doesn't, unless it says so (-- story).
func begin():
	if m.demo!=null or enabled:return
	if Engine.get_main_loop().get_script()!=null and not OS.get_cmdline_user_args().has("story"):return
	story=true
	ROUTES=Memories.ids()
	old_clock=m.clock.enabled
	m.clock.enabled=true
	enabled=true
	set_process(true)

func configure(on:bool):
	story=false
	ROUTES=["F001","MARCO","M008","F095","F014"]
	unmake()
	if not OS.is_debug_build() or on==enabled:return
	if on:
		old_clock=m.clock.enabled
		m.clock.enabled=true
		enabled=true
		if m.hz and not m.menus.title.visible:bind_slot()
	else:
		survey.close(false)
		if live():m._save()
		m.flashes.trial_end()
		enabled=false
		m.clock.enabled=old_clock
		slot=null
		pending=""
		manual=false
		m.flashes.calm=m.L.calm(m.legacy_story()) if not old_clock else m.flashes.calm
	set_process(on)

func bind_slot():
	unmake()
	if slot!=m.hz:m.flashes.trial_begin()
	survey.close(false)
	survey.settle=0
	survey.last_us=0
	slot=m.hz
	current=""
	pending=""
	manual=false
	scene_node=null
	quiet=0.
	last_block=""
	last_boundary=""
	var a:Dictionary=slot.answers
	if not a.get(KEY) is Dictionary:
		a[KEY]={"seconds":0.,"due":rng.randf_range(1200.,1800.),"resolved":{},"starts":{},"spent":{},"log":[],"delays":{},"frames":0,"frame_ms":0.,"slow_frames":0,"in_flight":""}
	var d:=data()
	if not d.has("room_due"):d.room_due=float(d.seconds)+(0. if d.resolved.is_empty() else 300.)
	saved_at=d.seconds
	if d.in_flight!="":
		note(d.in_flight,"interrupted")
		d.in_flight=""
	var ledger:Dictionary=m.clock.data(a,m.legacy_story())
	m.clock.start(ledger,m.played_runs())
	m.flashes.calm=ledger.get("relief",false)
	sync()

func data()->Dictionary:
	return slot.answers[KEY]

func note(id:String,status:String):
	var d:=data()
	if status in ["major","changed","discovered"]:survey.milestone(id,status)
	d.log.append([int(d.seconds),id,status])
	if d.log.size()>256:d.log.pop_front()

func delay(reason:String):
	if reason==last_block:return
	last_block=reason
	var counts:Dictionary=data().delays
	counts[reason]=int(counts.get(reason,0))+1

func sync():
	var d:=data()
	var a:Dictionary=slot.answers
	var wounds:=int(a.get("wounds",0))
	if wounds>int(d.get("wounds",0)):
		note("face_"+str(wounds),"changed")
		quiet=0.
	d.wounds=wounds
	var facts:=[]
	if a.get("group_photo",false):facts.append("photo")
	if slot.meta.has("admitted"):facts.append("admission")
	if a.get("fake_end",false) or slot.meta.has("fakeend"):facts.append("credits")
	if slot.meta.has("devlog"):facts.append("archive")
	for id in facts:
		if not d.get("facts",[]).has(id):
			if id=="photo":d.photo_hand=int(a.m013.hands)
			note(id,"discovered")
			quiet=0.
	d.facts=facts
	if a.get("water_break_seen",false) and not d.resolved.has("F001"):d.resolved.F001="completed"
	if a.get("m008_complete",false):d.resolved.M008="completed"
	for id in ROUTES:
		if id in ["F001","M008"]:continue
		if m.fears.room_done(id) and not d.resolved.has(id):
			var result:String=m.fears.book().found[id].get("outcome","completed")
			if result in ["completed","skipped"]:d.resolved[id]=result

# An ordinary hand counts even on a losing streak. No idle time, forced losses or round gate.
static func hand_floor(hands:int)->float:
	return minf(38.,1.+hands*.32)

func scored():
	if not live():return
	var d:Dictionary=m.clock.data(slot.answers,m.legacy_story())
	d.credit=maxf(d.credit,hand_floor(d.hands))

static func unlocked(id:String,facts:Array)->bool:
	match id:
		"F001":return "photo" in facts
		"MARCO","M008":return "photo" in facts and "admission" in facts
		"F095":return unlocked("MARCO",facts) and "credits" in facts
		"F014":return unlocked("F095",facts) and "archive" in facts
	return false

## The story's own gate: what he has found, and for the last one also how much of the rest he has seen.
func open(id:String)->bool:
	var d:=data()
	if not story:return unlocked(id,d.facts)
	var need:String=Memories.fact(id)
	if need!="last":return need in d.facts
	if not "archive" in d.facts or m.arc_stage()<Memories.LAST_STAGE:return false
	var left:=ROUTES.filter(func(o):return o!=id and not d.resolved.has(o) and int(d.starts.get(o,0))==0 and allowed(o))
	return left.is_empty() or d.resolved.size()>=Memories.ENOUGH and left.all(func(o):return d.get("put_off",{}).has(o))

func room_due()->float:
	return float(data().room_due if story else data().due)

func allowed(id:String)->bool:
	if id=="M008":return m.fears.taste().eligibility(DIVE.TAGS)!="avoid"
	return m.fears.allows(id)

# The first unresolved visit uses the same slot's hands and discoveries across losses.
func opening()->bool:
	return live() and data().resolved.is_empty()

func introductions()->Array:
	var met:=[]
	for i in 5:
		if slot.meta.has("love_%d"%i) or int(slot.answers.get("story_%d"%i,0))>0:met.append(i)
	return met

func newcomer(met:Array)->int:
	# Prefer the saved seat, then a friend with an unused opening line.
	var seat:=int(slot.answers.get("last_seat",-1))
	for i in [seat,1,3,0,2,4]:
		if i>=0 and i<5 and not i in met and not slot.gone(i):return i
	return -1

func intro_wait()->String:
	var d:=data()
	var hands:=int(slot.answers.m013.hands)
	if not "photo" in d.facts:return "group photo"
	var met:=introductions()
	if met.size()<2 and newcomer(met)>=0:return "friend introductions %d/2"%met.size()
	var goal:=maxi(INTRO_HANDS,int(d.get("photo_hand",0))+PHOTO_HANDS)
	goal=maxi(goal,int(d.get("intro_after",0)))
	if hands<goal:return "hands %d/%d"%[hands,goal]
	return ""

func introduce()->bool:
	if m.phase!="play" or quiet<8. or slot.answers.m013.gap>0. or m.flashes.recovering():return false
	var met:=introductions()
	var hands:=int(slot.answers.m013.hands)
	if met.size()>=2 or hands<(3 if met.is_empty() else 7):return false
	var i:=newcomer(met)
	if i<0:return false
	m.friends.talk(i)
	note("friend_"+str(i),"introduced")
	data().intro_after=hands+1
	quiet=0.
	m._save()
	return true

func candidate()->String:
	var d:=data()
	if opening() and (intro_wait()!="" or m.phase!="play"):return ""
	var best:=""
	for id in ROUTES:
		if (m.phase=="shop")!=(id=="M008"):continue
		if not open(id) or d.resolved.has(id) or not allowed(id) or not built(id):continue
		if not story:return id
		# One he was already in, or put off, waits until he has met the others.
		if best=="" or _turn(id)<_turn(best):best=id
	return best

## A fear of the list that has no room yet is not offered.
func built(id:String)->bool:return id=="M008" or preload("res://scripts/fears/registry.gd").room_path(id)!=""

func _turn(id:String)->int:
	return int(data().starts.get(id,0))*10+int(data().get("put_off",{}).get(id,0))

func settled_opening()->bool:
	# As for the story clock, prefer an empty hand. Fast players sometimes start
	# rolling again before the last line finishes. A settled roll is also safe.
	return opening() and m.phase=="play" and quiet>=22. and not m.busy and not m.anim_lock

func safe()->bool:
	if not live() or m.phase not in ["play","shop"] or m.tut>=0 or m.busy or m.anim_lock or m.staring or m.pending!="":return false
	if m.scene() or m.menus.blocking_menu() or m.fears.active!=null or m.events.live.on or current!="" or is_instance_valid(m.dive_room):return false
	if m.bubble_lbl.visible_characters!=-1 or (m.voice and m.voice.talking) or m.mic.live:return false
	return m.clock.focused and not get_tree().paused and not m.flashes.calm and (m.phase=="shop" or m.cur[0]<0 or settled_opening())

func reserve(id:String):
	var d:=data()
	d.due=d.seconds+rng.randf_range(1200.,1800.)
	if story:
		var gap:float=rng.randf_range(Memories.GAP[0],Memories.GAP[1]) if id in ROUTES else Memories.AFTER_BIG
		d.room_due=maxf(d.room_due,d.seconds+gap)
	note(id,"major")
	quiet=0.

func _major(id:String):
	if live():reserve(id)

func window()->bool:
	return live() and not opening() and not m.flashes.recovering() and data().seconds>=data().due and quiet>=8. and slot.answers.m013.gap<=0. and safe() and m.clock.essential(m)==""

func _process(dt:float):
	if not enabled or not m.hz or m.menus.title.visible or m.meta.tour:
		survey.last_us=0
		return
	if slot!=m.hz or not slot.answers.has(KEY):bind_slot()
	if not m.clock.focused or get_tree().paused or (DisplayServer.get_name()!="headless" and m.get_window().mode==Window.MODE_MINIMIZED):
		survey.last_us=0
		return
	var d:=data()
	if current!="":
		if not is_instance_valid(scene_node):
			finish(current,"interrupted")
			return
		var held:bool=not scene_node.visible or ("room_paused" in scene_node and scene_node.room_paused) or ("resting" in scene_node and scene_node.resting)
		if "sequence" in scene_node and scene_node.sequence:held=held or scene_node.sequence.held or scene_node.sequence.suspended
		survey.tick(dt,not held)
		if held or dt>.5:return
		d.spent[current]=float(d.spent.get(current,0.))+dt
	else:
		var active:bool=m.tut<0 and not m.menus.blocking_menu() and not is_instance_valid(m.dive_room)
		survey.tick(dt,active)
		if not active or dt>.5:return
		if m.scene() or m.phase!="play" or m.busy or m.flashes.calm or m.bubble_lbl.visible_characters!=-1:
			survey.blocked("scene" if m.scene() else ("calm" if m.flashes.calm else ("roll" if m.busy else ("dialogue" if m.phase=="play" else m.phase))))
		if m.phase not in ["play","shop"] or m.scene():return
		d.seconds+=dt
		sync()
		if d.seconds-saved_at>=30.:
			saved_at=d.seconds
			m._save()
		quiet+=dt
		if story:make_next()
		if not safe():
			delay("busy_or_calm")
		else:
			opportunity()
	d.frames+=1
	d.frame_ms+=dt*1000.
	if dt>.03334:d.slow_frames+=1

func opportunity():
	if pending!="" or not safe():return
	var d:=data()
	var ledger:Dictionary=slot.answers.m013
	var boundary:="%s/%s/%s"%[m.played_runs(),ledger.hands,m.phase]
	var first:=opening()
	if first:
		if introduce():return
		if intro_wait()!="" or m.phase!="play":
			delay("opening/discoveries")
			return
		if m.flashes.recovering() or quiet<8. or ledger.gap>0. or m.clock.essential(m)!="":
			delay("opening/recovery")
			return
		if not manual and ledger.hands<d.get("offer_after",0):return
	var id:=candidate()
	var target:=id if id!="" else "next_memory"
	if not manual and not first:
		if m.flashes.recovering():
			delay(target+"/relief")
			return
		if d.seconds<room_due():
			# Count a room once per eligible hand/shop boundary, never once per frame.
			if id!="" and boundary!=last_boundary and quiet>=8. and ledger.gap<=0. and d.get("last_miss","")!=boundary:
				if m.clock.pending(ledger,slot.answers,slot.meta.has("admitted"),slot.meta)=="":
					d.last_miss=boundary
					if not d.has("missed"):d.missed={}
					d.missed[id]=int(d.missed.get(id,0))+1
			delay(target+"/window")
			return
		if boundary==last_boundary or quiet<8. or ledger.gap>0:
			delay("recovery")
			return
		if m.clock.pending(ledger,slot.answers,slot.meta.has("admitted"),slot.meta)!="":
			delay(target+"/story")
			return
	if id=="":
		if not first and not manual and "admission" in d.facts and not d.get("eyes",false) and m.events.live.start({"gentle":true}):
			d.eyes=true
			reserve("eyes")
			return
		manual=false
		delay("prerequisites_or_boundary")
		return
	last_boundary=boundary
	if first:
		if not d.has("opening_hands"):
			d.opening_hands=ledger.hands
			d.opening_friends=introductions()
	last_block=""
	manual=false
	pending=id
	note(id,"offered")
	if story:lead(id)
	else:m.meta.ask("Visit memory — "+TITLES[id]+"?",["Visit","Later","Skip"],decide)

## It comes out of the game: he rolls, the dice land, Pip says one line, and the table itself turns into it (rooms/ui_in.gd). The demo does the same.
## The boat starts in the shop, where Pip finds the ticket.
const LATE:=30.                    # seconds he may go on playing while the room is finished
func lead(id:String):
	var from=slot
	var calm:=0.
	var waited:=0.
	while calm<(.9 if id!="M008" else .3):
		await get_tree().process_frame
		if pending!=id:return
		if slot!=from or not live() or m.menus.title.visible or m.phase=="over" or id=="M008" and m.phase=="play":
			pending=""                 # another file, a lost run, or he left the shop: it comes back later
			return
		var dt:=get_process_delta_time()
		waited+=dt
		var made_now:bool=not is_instance_valid(made) or made_id!=id or made.made_ready
		calm=calm+dt if _table_lies(id) and (made_now or waited>LATE) else 0.
	leading=true
	if is_instance_valid(made) and made_id==id:made.make_fast=true
	var line:=Memories.line(id)
	m.busy=true
	# The last time, every letter is where it belongs.
	var was:bool=m.meta.speaking
	m.meta.speaking=was or id==Memories.LAST
	m.say(line,"normal")
	m.meta.speaking=was
	await get_tree().create_timer(minf(3.6,1.2+line.length()*.045)).timeout
	while get_tree().paused:await get_tree().process_frame
	m.busy=false
	leading=false
	if pending!=id:return
	pending=""
	if slot==from:launch(id)

func _table_lies(id:String)->bool:
	if m.phase!=("shop" if id=="M008" else "play") or m.busy or m.anim_lock or m.staring or m.pending!="" or get_tree().paused or not m.clock.focused:return false
	if m.scene() or m.meta.asking or m.menus.blocking_menu() or m.fears.active!=null or m.events.live.on or m.mic.live or m.flashes.calm:return false
	if m.bubble_lbl.visible_characters!=-1 or m.voice and m.voice.talking:return false
	return id=="M008" or m.cur[0]>=0

func decide(index:int):
	if pending=="" or not live():return
	var id:=pending
	pending=""
	if index!=0:
		var first:=opening()
		if index==2:
			data().resolved[id]="skipped"
			if id=="F001":slot.answers.water_break_seen=true
			if first:data().due=data().seconds+rng.randf_range(1200.,1800.)
		elif first:
			data().offer_after=slot.answers.m013.hands+4
			quiet=0.
		if index==1:
			if not data().has("put_off"):data().put_off={}
			data().put_off[id]=int(data().put_off.get(id,0))+1
		note(id,"skipped" if index==2 else "deferred")
		data().due=maxf(data().due,data().seconds+180.)
		data().room_due=maxf(data().room_due,data().seconds+Memories.AFTER_BIG)
		m._save()
		return
	launch(id)

func launch(id:String):
	if not live() or id!=candidate() or current!="" or m.scene() or m.menus.blocking_menu():return
	launching=id
	match id:
		"F001":
			var there:Node=made if is_instance_valid(made) and made_id==id else null
			made=null
			made_id=""
			m.meta._start_hall(true,false,there)
			if there and m.meta.hall!=there:there.queue_free()
		"M008":
			var boat:Node=made if is_instance_valid(made) and made_id==id else null
			made=null
			made_id=""
			if boat:boat.make_fast=true
			m.open_dive("Shop",true,boat)
		_:
			var ready:Node=made if is_instance_valid(made) and made_id==id else null
			made=null
			made_id=""
			if ready:ready.make_fast=true
			if not m.fears.open_room(id,false,ready) and ready:ready.queue_free()
	launching=""
	if current=="":note(id,"launch_failed")

func started(id:String,node):
	if not live() or current!="" or not id in ROUTES:return
	current=id
	scene_node=node
	var d:=data()
	d.starts[id]=int(d.starts.get(id,0))+1
	d.in_flight=id
	survey.transition(id,"entry")
	reserve(id)
	note(id,"started")
	m._save()

func finish(id:String,outcome:String):
	if current!=id or not live():return
	var d:=data()
	if outcome in ["completed","skipped"] or story and int(d.starts.get(id,0))>=Memories.TRIES:d.resolved[id]=outcome
	elif opening():d.offer_after=slot.answers.m013.hands+4
	note(id,outcome)
	survey.transition(id,"exit")
	d.in_flight=""
	current=""
	scene_node=null
	quiet=0.
	m._save()
	if outcome in ["completed","caught"] and id!=Memories.LAST:survey.offer(id)

## The next room is made a little at a time while he plays, so that going in takes no time. (the same way the demo does it)
func make_next():
	if DisplayServer.get_name()=="headless":return
	var id:=""
	if is_instance_valid(m.meta.hall) or leading or pending!="" and not story:return
	for next in ROUTES:
		if data().resolved.has(next) or not open(next) or not allowed(next):continue
		if id=="" or _turn(next)<_turn(id):id=next
	if is_instance_valid(made):
		if made_id!=id:unmake()
		return
	if id=="" or m.phase!="play":return
	# Until he has been in one, the next comes a few hands later, whatever room_due says: so it is made at once.
	if not opening() and data().seconds<room_due()-Memories.MADE_EARLY:return
	var path:String={"F001":"res://scripts/hall.gd","M008":m.dive_path()}.get(id,m.fears.Registry.room_path(id))
	if path=="":return
	if asked_for!=id:
		asked_for=id
		if ResourceLoader.load_threaded_request(path)!=OK:made_id=""
		return
	if ResourceLoader.load_threaded_get_status(path)!=ResourceLoader.THREAD_LOAD_LOADED or m.busy or m.anim_lock:return
	var res=ResourceLoader.load_threaded_get(path)
	asked_for=""
	if res==null:return
	made=res.instantiate() if res is PackedScene else res.new()
	made_id=id
	if id=="M008":
		m.add_child(made)
		made.entry="Shop"
		made.mild=m.fears.taste().eligibility(DIVE.TAGS)=="gentle"
	else:
		m.meta.add_child(made)
		m.fears.ready_room(made,id)
	made.start(m,true)

func unmake():
	if is_instance_valid(made) and made!=m.meta.hall:made.queue_free()
	made=null
	made_id=""

func report()->Dictionary:
	if not live():return {}
	sync()
	var d:=data()
	var story:Dictionary=slot.answers.m013
	var total:float=d.seconds
	for seconds in d.spent.values():total+=float(seconds)
	return {"campaign_seconds":d.get("elapsed",0.),"focused_wall_seconds":d.get("wall_seconds",0.),"major_events":d.get("milestones",[]),
		"feedback":d.get("feedback",[]),"story_delay_frames":d.get("held_story",{}),"frame_spikes":d.get("spikes",[]),"peak_ms":d.get("peak_ms",0.),
		"transitions":d.get("memory",[]),"active_seconds":total,"active_board_seconds":d.seconds,"rounds_completed":story.clears,"runs_attempted":m.played_runs(),"hands":story.hands,
		"stage":m.arc_stage(),"discoveries":d.facts,"started":d.starts,"outcomes":d.resolved,"encounter_seconds":d.spent,
		"opening_hands":d.get("opening_hands",0),"opening_friends":d.get("opening_friends",[]),
		"cooldown_blocked_boundaries":d.get("missed",{}),"recovery_seconds":m.flashes.recovery_duration,
		"delays":d.delays,"timeline":d.log,"frames":d.frames,"mean_frame_ms":d.frame_ms/maxf(1.,d.frames),"over_33ms":d.slow_frames}

func export_report()->bool:
	if not OS.is_debug_build() or not live():return false
	var f:=FileAccess.open(REPORT,FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify(report(),"  "))
	f.flush()
	return f.get_error()==OK
