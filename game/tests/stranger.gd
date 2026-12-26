extends SceneTree
## Somebody who has never seen the room, and plays it with the real keys. All he goes by is what the room shows him:
## goal() (the mark, the light, the hint), task() and the words by the E. He feels his way round what is in the way.
##   -s tests/stranger.gd -- ROOM PERSONA [seed N] [gentle] [shots] [tell] [trail]
##   follow   does what he is told                         tap      only ever taps E       click   only ever uses the mouse
##   carry    picks up everything and goes on with it      roam     goes everywhere else first, tries every prompt he passes
##   crouch   never stands up   run  always runs           slow     stands about for long times and looks at the floor and the ceiling
## FAIL stuck: nothing new has happened for LONG seconds, although he did what the room asked. FAIL far: he is outside the place.
const LONG:=100.
const CELL:=.20
var args:=OS.get_cmdline_user_args()
var m
var r
var id:=""
var who:="follow"
var dice:=RandomNumberGenerator.new()
var result=null
var down:={}
var grid:={}                                  # cells he has bumped into: Vector2i -> when
var path:=[]
var path_to:=Vector2.INF
var path_at:=-9.
var last_at:=Vector2.INF
var bump:=0.
var sig:=""
var new_at:=0.
var log_:=[]
var offer:=""
var offer_at:=0.
var tries:={}                                 # words -> [taps, holds, clicks]
var let_go:=-1.                               # when the key he holds is let go again
var held_key:=KEY_NONE
var spot:=Vector3.INF                         # where he strays to
var spot_until:=0.
var stray_at:=6.
var pause_:=0.
var gaze:=Vector2.ZERO
var gaze_until:=0.
var drawn:=0
var near_for:=0.
var side_until:=0.
var side:=1
var frames:=0
var begun:=0
var odd:={}
var over:=""
var wedges_:=[]
var best_:=99.
var best_of:=Vector3.INF
var best_at:=0.
var reached:=-9.
var bumped_:=-9.
var busy_was:=false
var burst:=false                              # watch.gd: every picture now

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	id=args[0]
	if args.size()>1:who=args[1]
	var s:=args.find("seed")
	dice.seed=int(args[s+1]) if s>=0 else hash(id+who)
	seed(dice.seed)
	run()

func key(code:Key,on:bool):
	if down.get(code,false)==on:return
	down[code]=on
	var e:=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=on
	Input.parse_input_event(e)
func mouse(on:bool):
	if down.get("mouse",false)==on:return
	down["mouse"]=on
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=on
	Input.parse_input_event(e)
func still():for k in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_SHIFT]:key(k,false)

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	if args.has("gentle"):m.menus.flashes_ok=false
	if not m.fears.open_room(id,true):
		print("FAIL does not open")
		quit(1)
		return
	r=m.meta.hall
	if args.has("gentle"):r.mild=true
	if args.has("dump"):load("res://tests/scene_dump.gd").new().watch(r)
	r.done.connect(func(x):result=x)
	while not r.visible:await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	begun=Time.get_ticks_msec()
	while is_instance_valid(r) and not r.closed:
		wedges_=r.wedges
		await process_frame
		if not is_instance_valid(r) or r.closed:break
		frames+=1
		# Nobody looks at the picture: every tenth is enough, and the rest of the time goes into playing.
		RenderingServer.render_loop_enabled=frames%10==0 or burst
		if not live():
			still()
			continue
		if not steered():one(1./30.)
		unfair(1./30.)
		if over=="" and r.t-new_at>(LONG if id!="F014" else 170.):over="stuck"
		if Time.get_ticks_msec()-begun>int(1000*float(OS.get_environment("LIMIT") if OS.get_environment("LIMIT")!="" else "150")):over="time"
		if over!="":
			await finish(over)
			return
	RenderingServer.render_loop_enabled=true
	print("SAID ",log_)
	for k in odd:print("ODD ",k,"  ",odd[k])
	if is_instance_valid(r) and not r.wedges.is_empty():print("ODD wedged ",r.wedges)
	if not wedges_.is_empty():print("ODD wedged ",wedges_)
	print("PASS stranger %s %s: %s, %d s of play in %d s"%[id,who,result,frames/30,(Time.get_ticks_msec()-begun)/1000])
	quit()

## While something has his eyes he lets it: a hand on a mouse does not pull against that. His feet do what they did.
func steered()->bool:
	var s:Variant=r.get("shock")
	return s is Object and s.get("eyes_for")!=null and s.eyes_for>0.

## What no player forgives: hit again before he could do anything, and feet that go another way than he looks.
var hits:=[]
var struck_:=0
var wrong_for:=0.
var had_:=0
var had_at:=-99.
var feet_at:=Vector2.INF
func unfair(dt:float):
	var s:Variant=r.get("shock")
	if s is Object and s.get("struck")!=null and s.struck!=struck_:
		struck_=s.struck
		hits.append(r.t)
		if hits.size()>2 and hits[-1]-hits[-3]<11.:odd["hit three times in 11 s, the last one at %d s"%r.t]=hits.size()
	# Caught, let go, and caught again: the same fright twice in a row is none (F095).
	var had:=0
	for w in [r,r.get("hunt"),r.get("big"),r.get("it")]:
		if not w is Object:continue
		for n in ["caught","downs","hits","caught_n"]:
			var v_:Variant=w.get(n)
			if v_ is int:had+=v_
	if had>had_:
		if r.t-had_at<10.:odd["caught again after %.1f s at %d s"%[r.t-had_at,r.t]]=had
		had_at=r.t
	had_=had
	var c:=at2()
	if feet_at!=Vector2.INF and Input.is_key_pressed(KEY_W) and not Input.is_key_pressed(KEY_S):
		var v:=(c-feet_at)/dt
		wrong_for=wrong_for+dt if v.length()>.5 and v.normalized().dot(Vector2(-sin(r.yaw),-cos(r.yaw)))<-.3 else 0.
		if wrong_for>.6:odd["walks backwards with W at %d s"%r.t]=snappedf(wrong_for,.1)
	feet_at=c

func finish(why:String):
	RenderingServer.render_loop_enabled=true
	still()
	print("SAID ",log_)
	for k in odd:print("ODD ",k,"  ",odd[k])
	if is_instance_valid(r) and not r.wedges.is_empty():print("ODD wedged ",r.wedges)
	var c:Vector3=r.cam.position
	print("WHERE %s at (%.2f %.2f %.2f) yaw %.2f pitch %.2f  offered '%s'  goal %s  task %s  sig %s  bumped %d  holds %s  room t %.1f, nothing new since %.1f"%[id,c.x,c.y,c.z,r.yaw,r.pitch,r.offered,r.goal(),r.task(),sig,grid.size(),loose_()!=null and r.loose.held!=null,r.t,new_at])
	print("TRIED ",tries)
	var ways_:=[]
	for k in 8:
		var q:=at2()+Vector2.from_angle(k*PI*.25)*.12
		ways_.append("%d:%.2f"%[k*45,r._collide(r.cam.position,q).distance_to(at2())])
	print("BLOCKS  free ways %s  path %s  marked %s"%[ways_,path.slice(0,5),grid.keys().slice(-8)])
	if "glasses" in r:
		for q in r.glasses:
			var d:Dictionary=r.glasses[q]
			print("GLASS %s told %s seen %.1f looked into %s seen from here %s run %s far %.2f"%[q,d.told,d.seen,r.looking_into(q,d.get("near",1.9),d.get("narrow",.8)),d.glass.visible_at(r.cam.global_position-Vector3(0,.3,0),0.),d.get("run"),d.glass.global_position.distance_to(r.cam.global_position)])
	var all_:=[]
	for q in r.get_property_list():
		if not q.usage&PROPERTY_USAGE_SCRIPT_VARIABLE or q.name in ["loose","fright","seen","steps","ear","view","cam"]:continue
		var v=r.get(q.name)
		if typeof(v)==TYPE_OBJECT or v==null:continue
		var w:=str(v)
		if w.length()<260:all_.append(q.name+"="+w)
	print("KNOWS ","  ".join(all_))
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://stranger_%s_%s.jpg"%[id,who])
	print("FAIL ",why," stranger ",id," ",who)
	quit(1)

func live()->bool:return r.t>=r.controls_at and r.exiting<0. and not r.room_paused
func loose_():return r.loose
func has_(n:String)->bool:return n in r

## What would be different if he had got somewhere.
func state()->String:
	var a:=[]
	for n in ["tries","phase","stage","act","notch","marks","height","on","put_n","box","cycle","floor_n","leg","freed","wrongs","full","has_can","written","unlocked","told_","taken","step_i","shown_n","tried_ward","back","warning","fixed","visits","at_lamp"]:
		if n in r:
			var v=r.get(n)
			if v is float:v=int(v/2.) if n=="height" else (v>=0.)
			if v is Dictionary or v is Array:v=v.size()
			a.append(v)
	for n in ["done_","told","log_lines"]:if n in r and (r.get(n) is Dictionary or r.get(n) is Array):a.append(r.get(n).size())
	if "chores" in r and r.chores!=null and r.chores.has_method("now"):a.append(r.chores.now())
	if "tasks" in r and r.tasks!=null and r.tasks.has_method("left"):a.append(r.tasks.left())
	if "wing" in r and r.wing!=null and "leg" in r.wing:a.append(r.wing.leg)
	var g:Dictionary=r.goal()
	a.append(g.get("say",""))
	return str(a)

func one(dt:float):
	var s:=state()
	if s!=sig:
		if sig!="":log_.append("%.0f:%s"%[r.t,str(r.phase if "phase" in r else (r.stage if "stage" in r else ""))])
		if log_.size()>1 and log_[-1].get_slice(":",1)==log_[-2].get_slice(":",1):log_.remove_at(log_.size()-1)
		sig=s
		new_at=r.t
		tries.clear()
		if args.has("tell"):print("NEW %.1f %s"%[r.t,s])
	if not r.cam.position.is_finite():
		over="nowhere"
		return
	if args.has("trail") and frames%90==0:print("TRAIL %.0f  %.1f %.1f  %s %s"%[r.t,r.cam.position.x,r.cam.position.z,"strays" if spot!=INF_ else "",r.offered])
	if args.has("trail") and id=="F051" and frames%12==0:print("STAIRS %.1f at %.2f he %.2f %s gate %s  %s  %s  yaw %.1f"%[r.t,r.at_,r.w,r.stage,r.down.kind_of(r.number),r.offered,"job" if not r.job.is_empty() else "",r.yaw])
	if args.has("trail") and id=="TRYPANO" and frames%30==0 and r.stage in ["door","needles"]:print("AT %.1f  %.2f %.2f  %s going %.2f  yaw %.2f  goal %s  offer %s keys %s task %s"%[r.t,r.cam.position.x,r.cam.position.z,r.stage,r.going,r.yaw,r.goal().at,r.offered,down.keys().filter(func(k):return down[k]).map(func(k):return OS.get_keycode_string(k)),r.task()])
	if args.has("trail") and id=="F042" and frames%8==0 and r.hunted():print("CHASED %.1f  me %.1f %.1f  she %.1f %.1f  gap %.1f pace %.1f  %s  %s %.1f %.1f %s going %.1f  shift %s"%[r.t,r.cam.position.x,r.cam.position.z,r.her.at.x,r.her.at.z,r._gap(),r.her.speed,r.falls.get("what",""),r.goal().get("name",""),r.goal().get("via",r.goal().get("at",INF_)).x,r.goal().get("via",r.goal().get("at",INF_)).z,r.goal().get("now",false),r.going,down.get(KEY_SHIFT,false)])
	if args.has("tell") and frames%15==0 and str(r.get("stage"))=="chase":
		var w:Vector3=r.town.stranger.global_position
		print("CHASE %.1f me %.1f %.1f  him %.1f m  offered '%s'  %s via %s far, %s"%[r.t,r.cam.position.x,r.cam.position.z,Vector2(w.x-r.cam.position.x,w.z-r.cam.position.z).length(),r.offered,r.goal().get("name","-"),snappedf(at2().distance_to(Vector2(r.goal().get("via",r.cam.position).x,r.goal().get("via",r.cam.position).z)),.1),r.hunt.get("mode","")])
	hands(dt)
	if r.scare>=0.:
		still()
		return
	if r.get("falls") is Dictionary and r.falls.get("what","")=="caught":
		still()
		return
	legs(dt)

# ---------------------------------------------------------------- his hands

func is_loose()->bool:return loose_()!=null and str(r.loose.offering)!="" and r.offered==r.loose.offering

var turned:=0

func hands(_dt:float):
	if let_go>0. and r.t>=let_go:
		if held_key==KEY_NONE:mouse(false)
		else:key(held_key,false)
		let_go=-1.
	if let_go>0.:return
	var j:Dictionary=r.task()
	if j.has("key"):
		var k:Key=OS.find_keycode_from_string(j.key) if j.key!="SHIFT" else KEY_SHIFT
		if j.words in ["Hold","Hold it!","Hold the door"]:
			if not args.has("nohold"):press(k,.5,who=="click" and k==KEY_E)
			return
		if k!=KEY_E and k!=KEY_W and r.t-offer_at>1. and turned<4 and (k!=KEY_S or r.t-new_at>12.):      # he tries it a few times, and then goes on
			offer_at=r.t
			turned+=1
			press(k,.3)
			return
	var o:String=r.offered
	if busy_was and r.get("job") is Dictionary and r.job.is_empty():seen_way.clear()      # his hands have just done something: he looks again what is open
	busy_was=r.get("job") is Dictionary and not r.job.is_empty()
	if o!=offer:
		turned=0
		offer=o
		offer_at=r.t
	if o=="":return
	var wait_:float={"roam":.5,"slow":2.2,"tap":.35}.get(who,.7)
	if o=="Brake":wait_=9.
	if r.t-offer_at<wait_:return
	if o in ["Shut the door","Close the door"] and not ("hut" in str(r.goal().get("say","")) or "hut" in str(r.task().get("words",""))):return
	if is_loose():
		var wants:bool=o=="Pick up" and who in ["carry","roam"]
		if o!="Pick up" and who!="carry":wants=true          # he holds something: away with it
		if o=="Pick up" and tries.get("Pick up",[0,0,0])[0]>4:wants=false
		if not wants:return
	offer_at=r.t
	if not tries.has(o):tries[o]=[0,0,0]
	var n:Array=tries[o]
	var how:={"tap":0,"click":2}.get(who,0 if (n[0]+n[1]+n[2])%3<2 else 1) as int
	n[how]+=1
	if how==0 and n[0]==7 and not is_loose():odd["tap does nothing: "+o]=odd.get("tap does nothing: "+o,0)+1
	if how==2 and n[2]==7 and not is_loose():odd["click does nothing: "+o]=odd.get("click does nothing: "+o,0)+1
	# Whoever has tapped in vain eight times holds it, sooner or later.
	if n[0]+n[2]>8:how=1 if who!="click" else 3
	match how:
		0:press(KEY_E,.09)
		1:press(KEY_E,3.2)
		2:press(KEY_E,.09,true)
		3:press(KEY_E,3.2,true)

func press(k:Key,s:float,by_mouse:=false):
	if by_mouse:mouse(true)
	else:key(k,true)
	held_key=KEY_NONE if by_mouse else k
	let_go=r.t+s

# ---------------------------------------------------------------- his legs

func at2()->Vector2:return Vector2(r.cam.position.x,r.cam.position.z)
func cell(p:Vector2)->Vector2i:return Vector2i(floori(p.x/CELL),floori(p.y/CELL))
func mid(c:Vector2i)->Vector2:return (Vector2(c)+Vector2(.5,.5))*CELL

func legs(dt:float):
	var g:Dictionary=r.goal()
	var j:Dictionary=r.task()
	if str(j.get("words","")) in ["Don't move","Lie still","Don't make a sound."]:
		still()
		return
	if j.get("key","")=="W":
		key(KEY_W,true)
		face(Vector3(r.cam.position.x,r.cam.position.y+1.,r.cam.position.z)+Vector3(-sin(r.yaw),0,-cos(r.yaw))*2.,.1)
		return
	var hurry:bool=g.get("now",false)
	key(KEY_CTRL,who=="crouch" and not hurry and r.t-new_at<30. or j.get("key","")=="CTRL" and not who in ["tap","click"])      # nobody holds it for ever
	# He strays.
	if spot==Vector3.INF and r.t>stray_at and not hurry and not j.has("key") and g.get("say","")!="Hide." and who in ["roam","carry","slow"]:
		stray_at=r.t+dice.randf_range(9.,20.)
		if who=="slow":
			pause_=r.t+dice.randf_range(3.,9.)
			gaze=Vector2(r.yaw+dice.randf_range(-3.,3.),[-1.1,1.1,-.6].pick_random())
		else:
			# Somewhere he can see and walk to, not the corridor behind the wall.
			for i in 6:
				spot=anywhere()
				var w:=find(at2(),Vector2(spot.x,spot.z))
				if w.size()<34 and (w.is_empty() or (w[-1] as Vector2).distance_to(Vector2(spot.x,spot.z))<.6):break
				spot=Vector3.INF
			spot_until=r.t+7.
	if pause_>r.t:
		still()
		r.yaw=lerp_angle(r.yaw,gaze.x,.06)
		r.pitch=lerpf(r.pitch,gaze.y,.06)
		return
	if spot!=Vector3.INF and (r.t>spot_until or hurry or at2().distance_to(Vector2(spot.x,spot.z))<.4):spot=Vector3.INF
	var aim:Vector3=INF_
	if spot!=Vector3.INF:aim=spot
	elif g.has("via"):aim=g.via
	elif g.has("at"):aim=g.at
	if aim==INF_:
		# Nothing to go by. He looks about him, and takes a few steps.
		if r.t>gaze_until:
			gaze_until=r.t+dice.randf_range(1.5,3.5)
			gaze=Vector2(r.yaw+dice.randf_range(-1.6,1.6),dice.randf_range(-.7,.4))
			side=dice.randi_range(0,2)
		r.yaw=lerp_angle(r.yaw,gaze.x,.08)
		r.pitch=lerpf(r.pitch,gaze.y,.08)
		key(KEY_W,side==0)
		key(KEY_D,false)
		return
	if j.get("key","")!="SHIFT":key(KEY_SHIFT,who=="run" or hurry)
	var to:=Vector2(aim.x,aim.z)
	var far:=at2().distance_to(to)
	var busy_:bool=offer!="" and not is_loose() and offer!="Shut the door"
	if busy_ and tries.has(offer) and tries[offer][0]+tries[offer][1]+tries[offer][2]>3 and far>.6:busy_=false
	if busy_ and spot==Vector3.INF:
		# E does something here: he stands and looks at it.
		still()
		face(aim,.12)
		near_for=0.
		return
	if far<best_-.15 or path_to==Vector2.INF or aim.distance_to(best_of)>.6:
		best_=far
		best_of=aim
		best_at=r.t
	elif r.t-best_at>14.:
		best_at=r.t
		reached=r.t+11.              # nearer than this he does not get
	if far<(.2 if g.has("via") else .55) or r.t<reached and spot==Vector3.INF:
		near_for+=dt
		key(KEY_W,false)
		# at the thing, straight on, up, down at his feet, behind him
		match int(near_for/2.6)%6 if near_for>5. else 0:
			0,2:face(aim,.12)
			1,4:r.pitch=lerpf(r.pitch,-.1,.12)
			3:
				r.yaw+=.07
				r.pitch=lerpf(r.pitch,-.1,.12)
			5:r.pitch=lerpf(r.pitch,-.95,.12)
		# It is right here and offers nothing: he shuffles about.
		if near_for>2.5:
			var u:=int((near_for-2.5)/.6)%4
			key(KEY_S,u==0)
			key(KEY_A,u==1)
			key(KEY_D,u==2)
			key(KEY_W,u==3)
		return
	for k in [KEY_S,KEY_A,KEY_D]:key(k,false)
	if far>1.6:near_for=0.
	walk_to(to,far,aim,dt)

const INF_:=Vector3.INF

func anywhere()->Vector3:
	var b:Rect2=r.bounds
	var c:=at2()
	var p:=Vector2(dice.randf_range(b.position.x,b.end.x),dice.randf_range(b.position.y,b.end.y))
	if p.distance_to(c)>4.:p=c+(p-c).normalized()*4.
	return Vector3(p.x,.6,p.y)

func face(p:Vector3,k:float):
	var d:Vector3=p-r.cam.position
	var flat:=Vector2(d.x,d.z).length()
	if flat>.1:r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),k)
	r.pitch=lerpf(r.pitch,clampf(atan2(d.y,maxf(flat,.05)),-1.1,1.1),k)

func walk_to(to:Vector2,far:float,aim:Vector3,dt:float):
	if path.is_empty() or path_to.distance_to(to)>.5 or r.t-path_at>(4. if path.size()<40 else 9.):
		path=find(at2(),to) if not (r.goal().get("now",false) and r.goal().has("via")) or bumped_>r.t else [to]      # who is chased runs at the mark
		path_to=to
		path_at=r.t
	while path.size()>1 and at2().distance_to(path[0])<CELL*.8:path.remove_at(0)
	var next:Vector2=path[mini(1,path.size()-1)] if not path.is_empty() else to
	if path.size()<=1:next=to
	var d:=next-at2()
	var want:=atan2(-d.x,-d.y)
	r.yaw=lerp_angle(r.yaw,want,.28)
	r.pitch=lerpf(r.pitch,clampf(atan2(aim.y-r.cam.position.y,maxf(far,.3)),-.9,.9) if far<2.2 else -.08,.1)
	var on:=absf(angle_difference(r.yaw,want))<.6
	key(KEY_W,on)
	# Bumped into something? Then that is where it stands.
	if on and last_at!=Vector2.INF:
		if at2().distance_to(last_at)<.012*(dt*30.):bump+=dt
		else:bump=maxf(0.,bump-dt*2.)
	last_at=at2()
	if bump>.45:
		bump=0.
		var ahead:=at2()+d.normalized()*(CELL*1.05)
		grid[cell(ahead)]=r.t
		bumped_=r.t+2.
		path=[]
		side_until=r.t+.35
		side=-1 if dice.randf()<.5 else 1
	if r.t<side_until:
		key(KEY_D,side>0)
		key(KEY_A,side<0)

## The way there, as somebody sees it who has eyes: walls, furniture and shut doors are where the room says he cannot go.
## If it cannot be reached, the way to the place from which it is nearest.
var seen_way:={}                              # [cell, cell] -> [when, open]
func open_(a:Vector2i,b:Vector2i)->bool:
	var k:=[a,b]
	if seen_way.has(k) and r.t-seen_way[k][0]<25.:return seen_way[k][1]
	var q:=mid(b)
	var ok:bool=r.bounds.has_point(q) and r._collide(Vector3(mid(a).x,r.cam.position.y,mid(a).y),q).distance_to(q)<.03 and not (grid.has(b) and r.t-grid[b]<20.)
	seen_way[k]=[r.t,ok]
	return ok

func find(a:Vector2,b:Vector2)->Array:
	var ca:=cell(a)
	var cb:=cell(b)
	var from:={ca:ca}
	var cost:={ca:0.}
	var heap:=[[0.,ca]]
	var best:=ca
	var near_:=1e9
	var n:=0
	while not heap.is_empty() and n<9000:
		n+=1
		var top:Array=heap[0]                      # a small binary heap
		var last_:Array=heap.pop_back()
		if not heap.is_empty():
			heap[0]=last_
			var i:=0
			while true:
				var c:=2*i+1
				if c>=heap.size():break
				if c+1<heap.size() and heap[c+1][0]<heap[c][0]:c+=1
				if heap[c][0]>=heap[i][0]:break
				var x=heap[c]
				heap[c]=heap[i]
				heap[i]=x
				i=c
		var at:Vector2i=top[1]
		var left:=Vector2(at).distance_to(Vector2(cb))
		if left<near_:
			near_=left
			best=at
		if at==cb:break
		for by in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1),Vector2i(1,1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(-1,-1)]:
			var to:Vector2i=at+by
			var c:float=cost[at]+Vector2(by).length()
			if cost.has(to) and cost[to]<=c+.001:continue
			if not open_(at,to):continue
			cost[to]=c
			from[to]=at
			heap.append([c+1.2*Vector2(to).distance_to(Vector2(cb)),to])
			var i:=heap.size()-1
			while i>0 and heap[(i-1)/2][0]>heap[i][0]:
				var x=heap[i]
				heap[i]=heap[(i-1)/2]
				heap[(i-1)/2]=x
				i=(i-1)/2
	var out:=[]
	var at:=best
	while at!=ca:
		out.push_front(mid(at))
		at=from[at]
	if best==cb:out.append(b)
	return out if not out.is_empty() else [b]
