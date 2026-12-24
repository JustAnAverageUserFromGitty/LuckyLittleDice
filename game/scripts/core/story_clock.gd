extends RefCounted
## F9 experiment. State belongs to this slot's horror.answers. Switches are session-only.
const Lore = preload("res://scripts/lore.gd")
# Only existing authored scenes belong here. Optional prompts, desktop events and endings
# retain their own eligibility. No questions, microphone or external actions gate the story.
const DISCOVERIES:={"fakeend":15,"devlog":28}
const LOSS := 1.5
const HAND := .12
const CLEAR := .32
const REST := 4                  # rounds won between a healed face and the next piece, at the last stage
const GAP := 12.
const CALM_CLEARS := 12
var enabled := false
var dive := false
var marco := false
var focused := true
var last_tick := 0
var last_scene := false
var quiet := 0.
var session_run := -1

func data(a:Dictionary, legacy:int) -> Dictionary:
	if not a.get("m013") is Dictionary:
		a.m013={"story":maxi(1,legacy),"credit":float(maxi(1,legacy)),"seconds":0.,"hands":0,"clears":0,"gap":0.,"run":-1}
	return a.m013

func start(d:Dictionary, attempt:int):
	if int(d.run)!=attempt:
		d.run=attempt
		d.relief=attempt>1 and attempt%4==0
		d.run_clears=0
	session_run=attempt
	quiet=float(d.get("quiet",0.))
	last_tick=0
	last_scene=false

func score(d:Dictionary,won:bool):
	d.hands+=1
	d.credit+=HAND
	if won:
		d.credit+=CLEAR
		d.clears+=1
		d.run_clears=int(d.get("run_clears",0))+1

func loss(d:Dictionary):
	d.credit+=LOSS
	d.losses=int(d.get("losses",0))+1

func active(d:Dictionary,dt:float):
	if dt<=0 or dt>.5:return
	d.seconds+=dt
	d.gap=maxf(0.,d.gap-dt)
	quiet=minf(22.,quiet+dt)
	d.quiet=quiet

func face_due(a:Dictionary,st:int)->bool:
	# Older builds wrote rip_stage at the start of the scene. A cancelled first
	# change can therefore have a stage marker without any changed features.
	var count:=int(a.get("wounds",0))
	# No stage comes after the tenth. What is left of his face comes there, but only once he has been whole for a while.
	var again:=st>=10 and int(a.get("m013",{}).get("clears",0))-int(a.get("face_rest",-REST))>=REST
	const Morph:=preload("res://scripts/pip_morph.gd")
	var whole:=count>=Morph.PARTS.size()
	if whole:return again and int(a.get("sewn",0))>=count and int(a.get("shed",0))<Morph.SHEDS      # then the whole face, three times
	return st>=5 and (count==0 or int(a.get("rip_stage",0))<st or again)

## The story score still offers missing events. Only the visible stage is capped.
## Old saves recorded credits in either meta or answers.
func unlocked_stage(sr:int,a:Dictionary,admitted:bool,seen:Array)->int:
	var stage:=Lore.stage_of(sr,admitted)
	if not a.get("group_photo",false):return mini(stage,2)
	if not admitted:return mini(stage,4)
	if not (a.get("fake_end",false) or seen.has("fakeend")):return mini(stage,5)
	if not seen.has("devlog"):return mini(stage,7)
	return stage

func pending(d:Dictionary,a:Dictionary,admitted:bool,seen:Array=[]) -> String:
	if d.gap>0:return ""
	var sr:=int(d.story)
	if sr>=3 and not a.get("group_photo",false):return "photo"
	if sr>=11 and not admitted:return "admit"
	var st:=unlocked_stage(sr,a,admitted,seen)
	if a.get("wrapped",false) or not a.get("wrap_due",[]).is_empty():return ""
	if face_due(a,st):return "face"
	for key in DISCOVERIES:
		if sr>=DISCOVERIES[key] and not seen.has(key) and not (key=="fakeend" and a.get("fake_end",false)):return key
	if sr>=floori(d.credit):return ""
	return "advance"

## Protect the next quiet boundary from optional effects. The clock itself still
## checks dialogue, run relief, healing, input safety and the workshop.
func essential(m)->String:
	if not m.campaign.live():return ""
	var a:Dictionary=m.hz.answers
	if not a.has("m013"):return ""
	var event:=pending(a.m013,a,m.hz.meta.has("admitted"),m.hz.meta)
	return "" if event=="advance" else event

func advance(d:Dictionary,admitted:bool):
	var old:=Lore.stage_of(int(d.story),admitted)
	if old==10:
		d.story=floori(d.credit)
		return
	while d.story<floori(d.credit) and Lore.stage_of(int(d.story),admitted)==old:
		d.story+=1
		if DISCOVERIES.values().has(int(d.story)):break
	if old!=Lore.stage_of(int(d.story),admitted):d.gap=3.

func ready(m) -> bool:
	if m.meta.tour or m.campaign.enabled and (m.events.live.on or m.campaign.pending!=""):return false
	if not focused or m.phase!="play" or m.tut>=0 or m.staring or m.anim_lock:return false
	if m.scene() or m.menus.blocking_menu() or is_instance_valid(m.dive_room) or m.fears.active!=null:return false
	if m.get_tree().paused:return false
	return DisplayServer.get_name()=="headless" or m.get_window().mode!=Window.MODE_MINIMIZED

func tick(m,dt:float):
	if not enabled or m.hz==null:return
	var now:=Time.get_ticks_msec()
	var gap:=now-last_tick
	last_tick=now
	if not ready(m):
		if m.arc.busy or m.arc.admitting or m.morph.busy or m.endings.active or m.meta.archive_visible() or is_instance_valid(m.meta.hall):last_scene=true
		return
	var a:Dictionary=m.hz.answers
	var d:=data(a,m.legacy_story())
	if session_run!=m.played_runs():start(d,m.played_runs())
	if gap>500 or dt>.5:return
	if last_scene:
		d.gap=GAP
		last_scene=false
	active(d,dt)
	# Rolling is active play. Never interrupt the roll itself.
	if m.busy:return
	if m.campaign.enabled and (m.bubble_lbl.visible_characters!=-1 or (m.voice and m.voice.talking)):return
	if m.flashes.calm:
		if not d.get("relief",false) or int(d.get("run_clears",0))<CALM_CLEARS:return
		m.flashes.calm=false
		d.relief=false
		d.gap=GAP
		return
	if quiet<1.25 or (m.round_n==10 and m.meta._hall_due() and not m.campaign.enabled):return
	# Prefer empty hands. A continuous series of instant first rolls must not starve the queue.
	if m.cur[0]>=0 and quiet<22.:return
	present(m,d)

func present(m,d:Dictionary):
	var a:Dictionary=m.hz.answers
	var old:int=m.arc_stage()
	var event:=pending(d,a,m.hz.meta.has("admitted"),m.hz.meta)
	match event:
		"advance":
			# Keep earned credit while the player gets to know the table. Never
			# require acceptance of a room or hold an existing advanced save back.
			if m.campaign.opening() and old==2 and m.campaign.intro_wait()!="":return
			# Spend only as far as the next stage. Never skip a prerequisite.
			advance(d,m.hz.meta.has("admitted"))
			if m.arc_stage()!=old:
				m.spiral.on_new_run()
				m.tapes.unlock_for_stage(m.arc_stage())
				m._rebuild_faces()
			m._save()
		"photo":
			d.gap=GAP
			m.arc.group_photo()
		"admit":
			d.gap=GAP
			m.arc.admit()
		"face":
			if not m.morph._shown() or not m.morph.due():return
			m.morph.tear_next("",true)
			d.gap=GAP
		"fakeend","devlog":
			d.gap=GAP
			m.meta.run_event(event)
		_:return
	quiet=0.
	d.quiet=0.

func encounter(a:Dictionary,admitted:bool,id:String)->bool:
	if id=="dive":
		return dive and admitted and a.get("water_break_seen",false) and not a.get("m008_complete",false)
	return marco and a.get("group_photo",false) and admitted and not a.has("marco")
