extends RefCounted
## Developer rehearsal only. No game RNG, input capture or event launches.
const MEMORY:="friendship_v1"
signal ritual(leader:int,partner:int,missing:bool)
signal motion(seat:int,gesture:String)
signal departure(seat:int,reason:String,memories:Dictionary)
const GAP:=25.
const HANDS:=4
# Each pair has a small recurring subject. Second exchanges refer back to the first.
const PAIRS:=[
	[0,4,"Want to hear the end?","Could we start over?"],
	[1,2,"Give that a ten!","Out of six? ...Ten."],
	[3,4,"*nudges a pencil over*","You can sit here."],
	[2,0,"That story had four endings.","Five. I left one at home."],
	[1,3,"Hold still for the picture!","*licks the lens*"],
	[2,4,"I left a blank in my notes.","Is it my size?"],
	[0,1,"Once upon a time...","Wait! I do the trumpet."],
	[3,2,"*drops a stick*","One. Good. Go get two."],
	[1,4,"Want a crown too?","A little one. For my pocket."],
	[0,3,"You know this bit, don't you?","*thumps twice*"]]
const AGAIN:=[
	["Once upon a...","Wait. Let me tell it."],
	["Did you keep my ten?","In ink."],
	["*puts a paw on the page*","There. Now we both signed."],
	["You brought the fifth ending!","I knew you'd count."],
	["Look! You came out blurry.","*wags even faster*"],
	["I saved you that space.","I wrote us in."],
	["Ready for your solo?","Prrrra! ...Go on."],
	["*drops two sticks*","You remembered!"],
	["Still got that crown?","I'm wearing it."],
	["How does it end?","*thumps twice*"]]
# Alternate openers keyed to the hand. Callbacks still resolve the same subject.
const SPECIAL:={
	"pair":[2,"*sets two pencils side by side*","One each?"],
	"two":[7,"*brings two pairs of sticks*","Four! Just two next time."],
	"small":[3,"Four in a row. End of story.","You're missing the fifth."],
	"large":[6,"All five, in order. Maestro?","Ta-da-da-DA!"],
	"full":[5,"Full house. I kept a blank.","For me?"],
	"five":[1,"Five of us! Give that a ten!","You can have eleven."]}
const PIP:=[
	["Go on. I'm listening!","I love when you two do that."],
	["Did I miss a bit?","Can I sit between you?"],
	["I thought that was our joke.","Save a little for me, okay?"],
	["Tell me first next time.","I'll pick who goes next."]]

var enabled:=false
var slot_id:=-1
var elapsed:=0.
var hands:=0
var next_hand:=2
var next_time:=0.
var bonds:Dictionary={}
var heard:Dictionary={}
var reactions:=[]
var winner:=[]
var hand:=""
var queued:=-1
var wait:=0.
var expires:=0.
var panel:Panel
var rows:Array[Label]=[]
var active:=-1
var age:=0.
var pip_line:=""
var said:=0
var turn:=0
var frame:=0.
var touched:=false
var leader:=-1
var partner:=-1
var missing:=false
var last_ritual:=-3
var rotation:=0
var acknowledged:Dictionary={}

func configure(m,on:bool):
	enabled=on and OS.is_debug_build()
	reset(m)
	if enabled and not panel:build(m)

func reset(m):
	clear_pose(m)
	dismiss()
	slot_id=m.hz.get_instance_id() if m.hz else -1
	elapsed=0.
	hands=0
	next_hand=2
	next_time=0.
	bonds.clear()
	heard.clear()
	reactions.clear()
	winner.clear()
	said=0
	turn=0
	frame=0.
	leader=-1
	partner=-1
	missing=false
	last_ritual=-3
	rotation=0
	acknowledged.clear()
	if not enabled or not m.hz:return
	var saved=m.hz.answers.get(MEMORY)
	if not saved is Dictionary:return
	# Only completed exchanges count. Seat IDs survive changes in catalogue order.
	for k in PAIRS.size():
		var count=saved.get(pair_key(k))
		if (count is int or count is float) and count>0:
			bonds[k]=clampi(int(count),1,2)
	var seen=saved.get("heard")
	if seen is Array:
		for i in PIP.size():
			for j in PIP[i].size():
				if "%d.%d"%[i,j] in seen:heard[PIP[i][j]]=true
	var total=saved.get("said")
	if total is int or total is float:said=clampi(int(total),0,10000)
	turn=said%PAIRS.size()

func pair_key(k:int)->String:
	var a:int=PAIRS[k][0]
	var b:int=PAIRS[k][1]
	return "%d-%d"%[mini(a,b),maxi(a,b)]

func remember(m):
	if not enabled or slot_id!=m.hz.get_instance_id():return
	var data:={"said":said,"heard":[]}
	for k in bonds:data[pair_key(k)]=mini(2,bonds[k])
	for i in PIP.size():
		for j in PIP[i].size():
			if heard.has(PIP[i][j]):data.heard.append("%d.%d"%[i,j])
	m.hz.answers[MEMORY]=data
	m._save()

func build(m):
	panel=Panel.new()
	panel.name="FriendConversation"
	panel.position=Vector2(89,9)
	panel.size=Vector2(342,82)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel",m._box(m.PANEL,m.PANEL,0,3))
	panel.hide()
	m.stage.add_child(panel)
	for i in 3:
		var row:=Label.new()
		row.position=Vector2(7,3+i*25)
		row.size=Vector2(328,24)
		row.mouse_filter=Control.MOUSE_FILTER_IGNORE
		row.add_theme_font_size_override("font_size",16)
		row.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		panel.add_child(row)
		rows.append(row)

func dismiss():
	queued=-1
	active=-1
	if panel:panel.hide()

func available(m,i:int)->bool:
	return not m.hz.gone(i) and not m.hz.replaced[i] and not m.friends.died(i) and not m.quiet(i) and m.friend_icons[i].visible

func pair_ok(m,k:int)->bool:
	return available(m,PAIRS[k][0]) and available(m,PAIRS[k][1])

func observe(m,r:Dictionary,won:bool):
	if slot_id!=m.hz.get_instance_id():reset(m)
	dismiss()
	if m.tut>=0 or m.scene() or m.staring or m.morph.watching:return
	hands+=1
	frame=0.
	reactions.clear()
	winner=r.idx.duplicate()
	hand=r.t
	for i in 5:
		var gesture:String=("celebrate" if won else "score") if i in winner else ("kept" if m.held[i] else "miss")
		reactions.append(gesture)
		if available(m,i):motion.emit(i,gesture)
	choose_ritual(m)

# A shared beat follows a score. Leave the second beat empty after a goodbye.
func choose_ritual(m):
	leader=-1
	partner=-1
	missing=false
	if hands-last_ritual<3 or not m.menus.flashes_ok:return
	var best:=-1
	for n in 5:
		var i:=(rotation+n)%5
		if not available(m,i):continue
		for k in PAIRS.size():
			var pair:Array=PAIRS[k]
			if i!=pair[0] and i!=pair[1]:continue
			var j:int=pair[1] if i==pair[0] else pair[0]
			var gone:bool=m.friends.died(j) and m.hz.gone(j) and m.arc.false_normal<=0.
			if gone:
				if i not in winner and j not in winner:continue
			elif not bonds.has(k) or not available(m,j) or i not in winner or j not in winner:continue
			# Prefer established bonds, even if only one side is still present.
			var weight:=int(bonds.get(k,0))*2+int(gone)
			if gone:
				if m.collapse.enabled and m.collapse.settled(m,i,j):continue
				var last:int=acknowledged.get(j,-100)
				if hands-last<9:continue
				if last<0:weight+=10
			if weight<=best:continue
			best=weight
			leader=i
			partner=j
			missing=gone
	if leader<0:return
	last_ritual=hands
	rotation=(leader+1)%5
	if missing:acknowledged[partner]=hands
	ritual.emit(leader,partner,missing)

func special_for(m)->int:
	if not SPECIAL.has(hand):return -1
	# Never say "Five of us!" when the dice outnumber the friends.
	if hand=="five":
		for i in 5:
			if m.hz.gone(i) or m.friends.died(i) or m.hz.replaced[i]:return -1
	return SPECIAL[hand][0]

func choose(m)->int:
	var special:=special_for(m)
	if special>=0 and not bonds.has(special) and pair_ok(m,special):return special
	var best:=-1
	var glance:=-1
	var weight:=-1
	for j in PAIRS.size():
		var k:=(turn+j)%PAIRS.size()
		var count:=int(bonds.get(k,0))
		if not pair_ok(m,k):continue
		var a:int=PAIRS[k][0]
		var b:int=PAIRS[k][1]
		# A friend sharing the score gets first refusal. On a miss a partner answers.
		var score:=int(a in winner)*3+int(b in winner)*2
		if score==0:continue
		if count>=2:
			if glance<0:glance=k
			continue
		if count==1 and said%3==2:score+=4
		if score>weight:
			best=k
			weight=score
	# A long session may have used all spoken exchanges before a new discovery.
	if best<0 and glance>=0 and mood_for(m)>0 and response(m,true)!="":return glance
	return best

func queue_chat(m):
	if missing:return
	if hands<next_hand or elapsed<next_time or reactions.is_empty() or m.tut>=0:return
	queued=choose(m)
	wait=.65
	expires=7.

func mood_for(m)->int:
	var stage:int=m.arc_stage()
	var mood:=0
	if stage>=5 and m.hz.meta.has("admitted"):
		mood=1
		if stage>=6 and (m.hz.meta.has("fakeend") or m.hz.answers.get("fake_end",false)):mood=2
		if stage>=7 and mood==2 and m.hz.meta.has("devlog"):mood=3
	return mood

func response(m,glance:=false)->String:
	if m.collapse.enabled:return ""
	var mood:=mood_for(m)
	if (not glance and said%2==1) or (m.flashes.calm and mood>0):return ""
	for line in PIP[mood]:
		if not heard.has(line):return line
	return ""

func start(m,k:int):
	active=k
	queued=-1
	age=0.
	turn=(k+1)%PAIRS.size()
	var pair:Array=PAIRS[k]
	var reply:Array=AGAIN[k] if bonds.has(k) else pair.slice(2)
	if not bonds.has(k) and special_for(m)==k:
		reply=SPECIAL[hand].slice(1)
	var glance:=int(bonds.get(k,0))>=2
	if glance:reply=["*looks over*","*looks back*"]
	pip_line=response(m,glance)
	for n in 2:
		var seat:int=pair[n]
		rows[n].text=m.FRIENDS[seat].n+"   "+reply[n]
		rows[n].add_theme_color_override("font_color",m.INK.lerp(m.FRIENDS[seat].c,.19))
		rows[n].visible=n==0
	rows[2].text="Pip   "+pip_line
	rows[2].add_theme_color_override("font_color",Color("ab3463"))
	rows[2].hide()
	panel.show()
	next_time=elapsed+GAP
	next_hand=hands+HANDS
	motion.emit(pair[0],"speak")

func leaving(m,i:int,reason:String):
	if slot_id!=m.hz.get_instance_id():reset(m)
	dismiss()
	leader=-1
	partner=-1
	clear_pose(m)
	var memories:={}
	for k in bonds:
		var a:int=PAIRS[k][0]
		var b:int=PAIRS[k][1]
		if i==a or i==b:memories[b if i==a else a]={"pair":k,"exchanges":bonds[k]}
	departure.emit(i,reason,memories)

func tick(m,dt:float):
	if not m.hz:return
	if slot_id!=m.hz.get_instance_id():reset(m)
	if m.menus.title.visible or m.phase not in ["play","shop"] or m.morph.watching or m.scene() or m.staring or m.tut>=0 or m.events.live.on:
		leader=-1
		partner=-1
		dismiss()
		clear_pose(m)
		reactions.clear()
		return
	if m.get_tree().paused or m.menus.dev_panel.visible:return
	elapsed+=dt
	frame+=dt
	if m.menus.flashes_ok:animate(m)
	else:clear_pose(m)
	if queued<0 and active<0:return
	if m.campaign.live() and (m.clock.essential(m)!="" or m.campaign.pending!=""):
		dismiss()
		return
	if queued>=0:
		expires-=dt
		if expires<=0 or not pair_ok(m,queued):
			dismiss()
			return
		if m.busy or m.anim_lock or m.voice.talking or m.bubble_lbl.visible_characters!=-1:return
		wait-=dt
		if wait<=0:start(m,queued)
		return
	if not pair_ok(m,active):
		dismiss()
		return
	age+=dt
	var changed:=false
	if age>=1.25 and not rows[1].visible:
		rows[1].show()
		motion.emit(PAIRS[active][1],"reply")
		bonds[active]=int(bonds.get(active,0))+1
		said+=1
		changed=true
	if age>=2.6 and pip_line!="" and not rows[2].visible:
		rows[2].show()
		heard[pip_line]=true
		changed=true
	if changed:remember(m)
	if age>= (5.5 if pip_line!="" else 4.2):dismiss()

func clear_pose(m):
	if not touched:return
	for icon in m.friend_icons:
		RenderingServer.canvas_item_set_transform(icon.get_canvas_item(),icon.get_transform())
	touched=false

# Render after anim.gd. Leave node transforms, ability targets and Biscuit's pet area intact.
func animate(m):
	for i in 5:
		var icon:TextureRect=m.friend_icons[i]
		var pose:=Vector3.ZERO
		if available(m,i) and m.anim.turn_who!=i and not m.anim.dirty[i] and m.anim.sync_left<=0.:
			pose=idle_pose(i,elapsed)
			if frame<1.15 and not reactions.is_empty():pose+=reaction_pose(i,frame/1.15,reactions[i])
			if leader>=0 and frame<2.35:
				if i==leader:pose+=ritual_pose(i,partner,frame-.85,missing)
				elif i==partner and not missing:pose+=ritual_pose(i,leader,frame-1.5,false)
			if active>=0:
				var n:=0 if age<1.25 else 1
				if PAIRS[active][n]==i:pose.y-=2.*absf(sin((age-n*1.25)*8.))*maxf(0.,1.-(age-n*1.25))
		if m.friend_acts and m.friend_acts.busy(i):pose=m.friend_acts.pose(i)          # acted there instead
		var pivot:=Vector2(12,22)
		var motion_pose:=Transform2D(pose.x,Vector2(1.-pose.z*.65,1.+pose.z),0.,pivot+Vector2(0,roundf(pose.y))).translated_local(-pivot)
		RenderingServer.canvas_item_set_transform(icon.get_canvas_item(),icon.get_transform()*motion_pose)
	touched=true

static func ritual_pose(i:int,other:int,t:float,alone:bool)->Vector3:
	if t<=0. or t>=1.5:return Vector3.ZERO
	var lean:=smoothstep(0.,.24,t)*(1.-smoothstep(1.05 if alone else .32,1.5 if alone else .64,t))
	var angle:=(.17 if i<other else -.17)*lean
	var beat:=sin(PI*minf(1.,t/.6))
	match i:
		0:return Vector3(angle,2.*beat,-.09*beat) # bow
		1:return Vector3(angle,-4.*beat,.08*beat) # flourish
		2:return Vector3(angle,2.*absf(sin(TAU*minf(1.,t/.6))),0.) # count off
		3:return Vector3(angle+.15*sin(t*21.)*beat,-2.*beat,0.) # wag
		_:return Vector3(angle,-2.*lean,.08*lean) # peek up

static func idle_pose(i:int,t:float)->Vector3:
	match i:
		0:return Vector3(.055*sin(t*1.1),0.,.04*sin(t*1.1))
		1:return Vector3(.09*sin(t*2.4),-.9*absf(sin(t*2.4)),0.)
		2:return Vector3(.045*tanh(4.*sin(t*1.9)),0.,0.)
		3:return Vector3(.13*sin(t*10.)*pow(maxf(0.,cos(t*1.5)),4.),0.,.024*sin(t*4.))
		_:return Vector3(-.055,-1.5*pow(maxf(0.,sin(t*1.4)),6.),-.025)

static func reaction_pose(i:int,u:float,gesture:String)->Vector3:
	var envelope:=sin(PI*u)
	if gesture=="miss":return Vector3((i-2)*.04,1.,-.07)*envelope
	if gesture=="kept":return Vector3(-.09,0.,.045)*envelope
	var gain:=1. if gesture=="celebrate" else .6
	match i:
		0:return Vector3(-.16*sin(TAU*u),-2.,-.08*cos(TAU*u))*envelope*gain
		1:return Vector3(.22*sin(TAU*u),-5.*absf(sin(TAU*u)),.11)*envelope*gain
		2:return Vector3(0.,-2.,.1*sin(3.*TAU*u))*envelope*gain
		3:return Vector3(.21*sin(5.*TAU*u),-2.*absf(sin(3.*TAU*u)),.06)*envelope*gain
		_:return Vector3(.12,-3.*u,.13*u)*envelope*gain
