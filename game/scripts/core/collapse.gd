extends RefCounted
## Rehearsal only. The existing friend director owns when a seat disappears.
signal goodbye_started(seat:int,concept:String,reason:String,partners:Dictionary)
signal goodbye_finished(seat:int,mask:int)
signal imitation(seat:int,attempt:int)
const KEY:="collapse_v1"
const CONCEPT:=["bye_window","bye_mirror","bye_error","bye_door","strings"]
const ARC:=[
	["We're all in this together!"],
	["Did I miss a bit?"],
	["I thought that was our joke."],
	["Just a little display bug.","I can still see the seat."],
	["The only friend you need is me.","Only me."],
	["I left time for the cheer.","It's very long."],
	["He wrote down forty percent.","She said nobody saw.","I counted your turns, too."],
	["You can stop here.","We'll still be friends."]]
# Survivor first, then the person they miss. Generic lines never invent a shared joke.
const CALLBACK:={
	"4:3":"*slides a pencil over*",
	"1:2":"Give that a...",
	"0:4":"Once upon a...",
	"2:1":"I kept your ten. In ink.",
	"2:4":"I left a blank.",
	"3:0":"*thumps twice*",
	"1:3":"Hold still for the...",
	"4:1":"*checks the little crown*",
	"0:1":"That's your cue.",
	"3:2":"*waits beside two sticks*"}
const FALLBACK:=["Where was I?","Ready? One, two...","One space too many.","*listens*","*looks over*"]
const COPY:=["Once upon a time...","Give that a ten!","In order, everyone!","Woof?!","...h-hi."]

var enabled:=false
var slot:=-1
var pending:Dictionary={}
var age:=0.
var wait:=0.
var expiry:=0.
var showing:=false
var echo:TextureRect
var alternate:=false
var hidden:Dictionary={}
var last_mask:=-1

func empty_seats(m,bits:int):
	# Reserve the original space and leave the scoring die and power controls alone.
	for i in 5:
		var icon:TextureRect=m.friend_icons[i]
		if bits & (1<<i):
			if not hidden.has(i):hidden[i]=icon.self_modulate.a
			icon.self_modulate.a=0.
		elif hidden.has(i):
			icon.self_modulate.a=hidden[i]
			hidden.erase(i)

func configure(m,on:bool):
	cancel(m)
	empty_seats(m,0)
	enabled=on and OS.is_debug_build() and m.friendship.enabled
	slot=m.hz.get_instance_id()
	alternate=false
	if enabled and not echo:
		echo=TextureRect.new()
		echo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		echo.mouse_filter=Control.MOUSE_FILTER_IGNORE
		echo.size=Vector2(24,24)
		echo.pivot_offset=Vector2(12,20)
		echo.position=Vector2(297,51)
		echo.hide()
		m.friendship.panel.add_child(echo)
	refresh_photo(m)

func refresh_photo(m):
	last_mask=mask(m)
	m.sfx.set_absences(losses(m).size(),last_mask if enabled else -1)          # each friend has an instrument (audio.gd)
	if m.props and m.props.nodes.has("group"):
		m.props.nodes.group.texture=m.props.group_tex()

func absent(m,i:int)->bool:
	return enabled and m.hz!=null and m.friends!=null and m.hz.gone(i) and m.friends.died(i) and m.arc.false_normal<=0.

func mask(m)->int:
	if not enabled:return 0
	var bits:=0
	for i in 5:
		if absent(m,i):bits|=1<<i
	return bits

func losses(m)->Array:
	var gone:=[]
	for i in 5:
		if absent(m,i):gone.append(i)
	return gone

func attenuation(m)->float:
	return 1.6*losses(m).size() if enabled else 0.

func state(m)->Dictionary:
	var d=m.hz.answers.get(KEY)
	return d if d is Dictionary else {}

func begin(m,i:int,reason:String):
	cancel(m)
	var partners:={}
	var b=m.friendship
	for k in b.bonds:
		var p:Array=b.PAIRS[k]
		if p[0]==i or p[1]==i:partners[p[1] if p[0]==i else p[0]]=b.bonds[k]
	goodbye_started.emit(i,CONCEPT[i],reason,partners)

func finish(m,i:int):
	# friends.die saves immediately after this callback. Never mark a preview film complete.
	var d:=state(m)
	d["left_%d"%i]=true
	m.hz.answers[KEY]=d
	refresh_photo(m)
	goodbye_finished.emit(i,mask(m))

func settled(m,i:int,j:int)->bool:
	return state(m).get("rest_"+str(i)+":"+str(j),false)

func ready_for(m,n:int,gone:Array)->bool:
	var a:Dictionary=m.hz.answers
	var tapes=a.get("presented_records",[])
	match n:
		0:return true
		1:return m.friendship.said>0 or not gone.is_empty()
		2:return m.friendship.said>=2 or not gone.is_empty()
		3:return not gone.is_empty()
		4:return gone.size()>=2 and m.hz.meta.has("admitted")
		5:return gone.size()==5
		6:return m.hz.meta.has("devlog") and tapes is Array and "maker_log" in tapes and "021" in tapes and "m01" in tapes
		7:return ready_for(m,6,gone) and "m03" in tapes
	return false

func offer(m)->bool:
	if not enabled:return false
	var b=m.friendship
	if b.hands<b.next_hand or b.elapsed<b.next_time or b.reactions.is_empty() or m.tut>=0:return false
	if m.scene() or m.flashes.calm or m.arc.false_normal>0. or m.events.live.on:return false
	var d:=state(m)
	var stage:=int(d.get("stage",0))
	var gone:=losses(m)
	var cue:Dictionary={}
	if b.missing and b.leader>=0 and b.partner in gone:
		var key:="%d:%d"%[b.leader,b.partner]
		var text:String=FALLBACK[b.leader]
		for k in b.bonds:
			var pair:Array=b.PAIRS[k]
			if b.leader in pair and b.partner in pair:text=CALLBACK.get(key,text)
		cue={"key":"rest_"+key,"lines":[text],"who":b.leader,"other":b.partner}
	elif alternate and stage>0 and gone.size()<5 and not b.missing:
		alternate=false
		return false
	elif stage in [4,5] and int(d.get("copies",0))<3 and not gone.is_empty():
		var attempt:=int(d.get("copies",0))
		var seat:int=gone[attempt%gone.size()]
		var lines:Array=[[COPY[seat]],[COPY[seat],"That's how it went, right?"],["Everyone together!","Hip, hip...","..."]][attempt]
		cue={"key":"copies","value":attempt+1,"lines":lines,"copy":seat}
	elif ready_for(m,stage,gone):
		cue={"key":"stage","value":stage+1,"lines":ARC[stage]}
	if cue.is_empty():return false
	pending=cue
	wait=.7
	expiry=7.
	return true

func cancel(m):
	if showing and m.friendship.panel:m.friendship.panel.hide()
	if echo:echo.hide()
	showing=false
	pending={}

func tick(m,dt:float):
	if not m.hz:return
	if slot!=m.hz.get_instance_id():
		configure(m,true)
		return
	if m.get_tree().paused or m.menus.dev_panel.visible:return
	var bits:=mask(m)
	if bits!=last_mask and not m.friends.busy:refresh_photo(m)
	empty_seats(m,0 if m.scene() or m.events.live.on else bits)
	if pending.is_empty():return
	var b=m.friendship
	if m.scene() or m.phase not in ["play","shop"] or m.staring or m.morph.watching or m.events.live.on or m.flashes.calm or m.arc.false_normal>0. or m.tut>=0 or b.active>=0:
		cancel(m)
		return
	if m.campaign.live() and (m.clock.essential(m)!="" or m.campaign.pending!=""):
		cancel(m)
		return
	if pending.has("who") and (not b.available(m,pending.who) or not absent(m,pending.other)):
		cancel(m)
		return
	if not showing:
		expiry-=dt
		if expiry<=0:
			cancel(m)
			return
		if m.busy or m.anim_lock or m.voice.talking or m.bubble_lbl.visible_characters!=-1:return
		wait-=dt
		if wait>0:return
		showing=true
		age=0.
		for row in b.rows:row.hide()
		b.panel.show()
		b.next_time=b.elapsed+b.GAP
		b.next_hand=b.hands+b.HANDS
		if pending.has("copy"):
			imitation.emit(pending.copy,pending.value)
			echo.texture=m.pip_rect.texture
			echo.visible=m.menus.flashes_ok and not m.alive.on()          # Pip does it properly (or doesn't) when Pip has a body
	age+=dt
	var lines:Array=pending.lines
	for i in lines.size():
		if age<i*1.45 or b.rows[i].visible:continue
		var row:Label=b.rows[i]
		var speaker:String=m.FRIENDS[pending.who].n if pending.has("who") else "Pip"
		row.text=(speaker+"   " if i==0 else "")+lines[i]
		row.add_theme_color_override("font_color",m.INK)
		row.show()
		if i==lines.size()-1:
			var d:=state(m)
			d[pending.key]=pending.get("value",true)
			m.hz.answers[KEY]=d
			alternate=true
			m._save()
	if echo.visible:
		var i:int=pending.copy
		var pose:Vector3=b.ritual_pose(i,4 if i<2 else 0,age-.25*pending.value,false)
		echo.rotation=pose.x*pending.value
		echo.position.y=51.+pose.y/pending.value
	if age>=3.+1.45*(lines.size()-1):cancel(m)
