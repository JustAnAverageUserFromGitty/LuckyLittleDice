extends CanvasLayer
## Debug-only, click-through. No calls to scheduling, random draws or save initializers.
var label:=Label.new()
var refresh:=0.

func _ready():
	layer=120
	visible=false
	process_mode=Node.PROCESS_MODE_ALWAYS
	label.position=Vector2(5,5)
	label.size.x=630
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font",ThemeDB.fallback_font)
	label.add_theme_font_size_override("font_size",11)
	label.add_theme_color_override("font_color",Color("e0f6ff"))
	var panel:=StyleBoxFlat.new()
	panel.bg_color=Color("111523f2")
	panel.set_content_margin_all(6)
	label.add_theme_stylebox_override("normal",panel)
	add_child(label)

func _process(dt):
	if not visible:return
	var f=get_parent()
	if not f.m.hz or f.m.menus.title.visible:
		hide()
		return
	refresh-=dt
	if refresh<=0:
		refresh=.2
		label.text=describe(f.m)

static func duration(seconds:float)->String:
	var s:=ceili(maxf(0.,seconds))
	return "%d:%02d"%[s/60,s%60]

static func line(title:String,blocks:Array)->String:
	return title+"   "+("eligible" if blocks.is_empty() else " / ".join(blocks))

# Director.prefs() repairs missing fields in-place. Inspect limits without initializing a slot.
static func allowed(m,id:String)->bool:
	var prefs=m.hz.answers.get("prefs",{})
	var taste=m.fears.Preferences.new()
	if prefs is Dictionary and prefs.get("limits") is Dictionary: taste.limits=prefs.limits
	if id=="M008":return taste.eligibility(m.campaign.DIVE.TAGS)!="avoid"
	var mode:String=taste.eligibility(m.fears.Registry.info(id))
	return mode=="standard" or (mode=="gentle" and id in m.fears.Registry.GENTLE)

static func workshop(m)->bool:
	return not m.hz.answers.get("water_break_seen",false) and (m.campaign.launching=="F001" or (
		not m.meta.tour and m.round_n==m.fears.Registry.CAMPAIGN.F001.round and allowed(m,"F001")))

static func describe(m)->String:
	var f=m.flashes
	var a:Dictionary=m.hz.answers
	var clock=m.clock
	var c=m.campaign
	var p=m.morph
	var ledger:Dictionary=a.get("m013",{})
	if clock.enabled and ledger.is_empty():return "F7   Waiting for story clock initialization"
	var stage:int=m.arc_stage()
	var wait:float=f.quiet_until-f._now()
	var lines:=["F7   PACING    Run %d    Story %d    Arc %d    %s"%[m.runs,m.srun(),stage,m.phase]]
	var drain:float=maxf(0.,f.dread-5.)
	var faster:=minf(drain/1.05,maxf(0.,f.rest_until-f._now()))
	lines.append("Dread %.1f / %d    "%[f.dread,f._ceiling(f.L.phase_of(m.srun()))]+(
		"RELAXING until <=5 and quiet ends   ~"+duration(maxf(wait,faster+(drain-faster*1.05)/.35))+" with no new beats" if f.relaxing else "not relaxing"))
	var beat:=[]
	if f.recovering():
		lines[-1]="Dread %.1f / %d    RELIEF  %s active left"%[f.dread,f._ceiling(f.L.phase_of(m.srun())),duration(f.recovery_left)]
		beat.append("relief")
	var essential:String=clock.essential(m)
	if essential!="":beat.append("story priority "+essential)
	if f.calm:beat.append("calm run")
	if wait>0:beat.append("quiet "+duration(wait))
	if m.phase=="shop":beat.append("safe shop")
	if m.scene():beat.append("menu or scene")
	lines.append(line("Ordinary beat",beat))
	var major:=[]
	if f.recovering():major.append("relief")
	if essential!="":major.append("story priority "+essential)
	if f.calm:major.append("calm run")
	if not c.enabled:
		var left:=2700.-(Time.get_unix_time_from_system()-float(a.get("big_at",0.)))
		if left>0:major.append("cooldown "+duration(left))
		lines.append(line("Major gate   45m wall clock",major))
	elif not c.live():
		lines.append("Campaign suspended / no active slot")
	else:
		var d:Dictionary=c.data()
		var first:bool=c.opening()
		if first:
			if c.intro_wait()!="":major.append(c.intro_wait())
			if m.phase!="play":major.append("return to board")
			if not c.manual and ledger.hands<d.get("offer_after",0):major.append("later until hand %d"%d.offer_after)
		elif d.due>d.seconds:major.append("active board "+duration(d.due-d.seconds))
		if c.quiet<8:major.append("recovery "+duration(8.-c.quiet))
		if ledger.gap>0:major.append("story gap "+duration(ledger.gap))
		if not c.safe():
			var blocked:=unsafe_reasons(m)
			if not blocked.is_empty():major.append(", ".join(blocked))
		lines.append(line("First memory   discoveries" if first else "Major gate   20-30m campaign",major))
		var invites:=[]
		var id:=""
		var excluded:=[]
		for room in c.ROUTES:
			if d.resolved.has(room):continue
			if (room=="M008")!=(m.phase=="shop"):
				excluded.append(room+" needs "+("shop" if room=="M008" else "board"))
			elif not c.unlocked(room,d.facts):
				excluded.append(room+" locked")
			elif not allowed(m,room):excluded.append(room+" avoided")
			else:
				id=room
				break
		if c.pending!="":invites.append("prompt "+c.pending)
		if not c.manual and not first:
			if c.last_boundary=="%s/%s/%s"%[m.played_runs(),ledger.hands,m.phase]:invites.append("same hand")
			var event:String=clock.pending(ledger,a,m.hz.meta.has("admitted"),m.hz.meta)
			if event!="":invites.append("pending "+event)
		else:invites.append("discovery route" if first else "manual request")
		if id=="":invites.append(", ".join(excluded) if not excluded.is_empty() else "all resolved")
		lines.append("Room  "+id+"   "+" / ".join(invites))
	var major_source:String=f.last_major_debug if f.last_major_stamp==a.get("big_at",0.) else "not recorded"
	lines.append("Latest beat this session   "+(f.last_beat_debug if f.last_beat_debug!="" else "none")+"     Last major   "+major_source)
	var auto:=[]
	if not major.is_empty() or (c.enabled and not c.live()):auto.append("major gate")
	if f.L.phase_of(m.srun())<4:auto.append("phase 4 required")
	if m.hz.meta.has("autoplay"):auto.append("already played")
	if f.idle<=9.:auto.append("idle >9s (%.1f)"%f.idle)
	if m.rolls<=0:auto.append("no rolls")
	if m.busy or m.phase!="play" or m.scene() or f.showing:auto.append("board busy")
	lines.append(line("Autoplay",auto))
	var puppet:=[]
	if not major.is_empty() or (c.enabled and not c.live()):puppet.append("major gate")
	if stage<8:puppet.append("need arc 8")
	if m.hz.meta.has("puppet"):puppet.append("already played")
	if m.friends.hands_this_run>=2:puppet.append("hand 2 passed")
	else:puppet.append("on hand 2 only (40%)")
	if m.phase!="play" or m.puppet.active:puppet.append("outside play or active")
	lines.append(line("Puppet",puppet))
	var face:=[]
	if p.busy:face.append("transformation running")
	if p.wrapped():face.append("bandages")
	if not a.get("wrap_due",[]).is_empty():face.append("wrapping pending")
	if not p.left():face.append("all parts changed" if p.shed()>=p.SHEDS else "the last piece has to heal")
	if not p.any_stage:
		if f.calm:face.append("calm run")
		if not a.get("group_photo",false):face.append("missing group photo")
		if not m.hz.meta.has("admitted"):face.append("missing admission")
		if stage<p.FIRST_STAGE:face.append("need arc 5")
		if stage>=10 and p.wounds()>0 and not clock.face_due(a,stage):face.append("resting before the next piece")
		if stage<10 and int(a.get("rip_stage",0))>=stage and (not clock.enabled or p.wounds()>0):
			face.append("stage used")
			if stage==5 and not (a.get("fake_end",false) or m.hz.meta.has("fakeend")):face.append("need false credits")
			if stage==7 and not m.hz.meta.has("devlog"):face.append("need Maker log")
		if clock.enabled:
			if ledger.gap>0:face.append("story gap "+duration(ledger.gap))
			if not clock.ready(m) or m.busy:face.append(", ".join(unsafe_reasons(m,true)))
	if p.sewn()<p.wounds():face.append("sewing first")
	if not p._shown():face.append("Pip off board or false normal")
	if m.phase!="play":face.append("outside play")
	if m.scene():face.append("menu or scene")
	if not p.due() and face.is_empty():face.append("morph.due false")
	lines.append(line("Pip face   independent of major timer",face))
	var natural:=[]
	if f.recovering():natural.append("relief")
	if essential!="":natural.append("story priority "+essential)
	if not face.is_empty():natural.append("face blocked")
	if m.skip_menu and not p.force:natural.append("test suppression")
	if is_instance_valid(p.wipe):natural.append("wipe")
	if p.itch_count<2:natural.append("itches %d/2"%p.itch_count)
	if p.itch_elapsed>=0:natural.append("scratching")
	if p.itch_rest>0:natural.append("settle "+duration(p.itch_rest))
	if m.busy:natural.append("busy")
	if p.next_at>=9999.:natural.append("not armed")
	elif p.next_at>p.run_t:natural.append("check "+duration(p.next_at-p.run_t))
	if wait>0:natural.append("quiet "+duration(wait))
	lines.append(line("Automatic   after face gates",natural))
	var offer:=[]
	if not face.is_empty():offer.append("face blocked")
	var delay:=90.-(Time.get_ticks_msec()-int(p.last_t))*.001
	if delay>=0 and not p.any_stage:offer.append("offer gap "+duration(delay))
	lines.append(line("Offer   after face gates",offer)+("   (35% at round start)" if not clock.enabled else ""))
	if clock.enabled:
		var queue:=[]
		var q:float=22. if m.cur[0]>=0 else 1.25
		if clock.quiet<q:queue.append("quiet "+duration(q-clock.quiet))
		if c.enabled and (m.bubble_lbl.visible_characters!=-1 or (m.voice and m.voice.talking)):queue.append("dialogue")
		if not c.enabled and workshop(m):queue.append("workshop priority")
		var next:String=clock.pending(ledger,a,m.hz.meta.has("admitted"),m.hz.meta)
		if next!="face":queue.append("next "+(next if next!="" else "none"))
		lines.append(line("Story route   after face gates",queue))
	return "\n".join(lines)

static func unsafe_reasons(m,story:=false)->Array:
	var reasons:=[]
	if m.phase not in ["play","shop"] or (story and m.phase!="play"):reasons.append("phase")
	if m.tut>=0:reasons.append("tutorial")
	if m.busy:reasons.append("busy")
	if m.anim_lock:reasons.append("animation")
	if m.staring:reasons.append("stare")
	if m.scene() or m.menus.blocking_menu():reasons.append("scene/menu")
	if m.fears.active!=null or is_instance_valid(m.dive_room) or m.campaign.current!="":reasons.append("encounter")
	if m.events.live.on:reasons.append("live event")
	if m.campaign.pending!="":reasons.append("invite")
	if not m.clock.focused:reasons.append("unfocused")
	if m.get_tree().paused:reasons.append("paused")
	if m.get_window().mode==Window.MODE_MINIMIZED:reasons.append("minimized")
	if not story:
		if m.pending!="":reasons.append("pending action")
		if m.bubble_lbl.visible_characters!=-1 or (m.voice and m.voice.talking):reasons.append("dialogue")
		if m.mic.live:reasons.append("mic active")
		if m.phase!="shop" and m.cur[0]>=0 and not m.campaign.settled_opening():reasons.append("hand active")
	return reasons
