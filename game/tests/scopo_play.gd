extends SceneTree
## Plays Scopophobia from the bed to the cut, with the real keys and prompts.
##   chase: starts at the man who turns. walk: ends there. robe: hides in the wardrobe. breathes: is heard in there
##   heard: the microphone gives him away after the man has stopped
##   scopo_play -- [shots] [film] [gentle] [caught] [odd] [heard]     caught: lets himself be reached once. odd: pauses in the middle of things
var m
var r
var args:=OS.get_cmdline_user_args()
var film:=false
var result:=""
var n_shot:=0
var slowest:=0.
var stuck:=0
var shown_:=0

func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		print("Needs a disposable profile.")
		quit(2)
		return
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	film=args.has("film")
	seed(7)
	call_deferred("run")

func check(ok:bool,what:String):
	if ok:return
	print("FAIL ",what)
	quit(1)
	assert(false,what)

func board()->String:return var_to_str([m.cur,m.held,m.score,m.target,m.hands,m.rolls,m.round_n,m.runs,m.coins,m.dice])
func key(code:Key,down:=true):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	r._input(e)
func hold(code:Key,down:bool):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)
func offered(words:String,at,limit:=5.):
	var to:float=r.t+limit
	while alive() and r.offered!=words and r.t<to:await look(at,.1)
	check(r.offered==words,"prompt '%s', got '%s', stage %s at %s looking %s job %s"%[words,r.offered,r.stage,r.cam.position,-r.cam.global_basis.z,r.job.size()])
func alive()->bool:return is_instance_valid(r) and not r.closed
func wait(s:float):
	var to:float=r.t+s
	while alive() and r.t<to:await process_frame
func shot(id:String):
	if not args.has("shots") or args.has("nopics"):return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://scopo_%02d_%s.jpg"%[n_shot,id],.92)
	n_shot+=1
func turn(p:Vector3,k:float):
	var d:Vector3=p-r.cam.position
	r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),k)
	r.pitch=lerpf(r.pitch,atan2(d.y,Vector2(d.x,d.z).length()),k)
func look(p,s:=1.):
	var to:float=r.t+s
	while alive() and r.t<to and r.job.is_empty():
		turn(p.call() if p is Callable else p,.07 if film else .2)
		await process_frame

## Walk there by the room's own grid. `eyes`: what he looks at on the way (Callable or Vector3), else ahead. until: stop early.
func go(to:Vector3,near:=.5,eyes=null,until:=Callable()):
	var path:=[]
	var again:=0.
	var last:Vector3=r.cam.position
	var still:=0.
	while alive() and Vector2(to.x-r.cam.position.x,to.z-r.cam.position.z).length()>near:
		if until.is_valid() and until.call():break
		if r.scare>=0. or r.stage=="caught":
			hold(KEY_W,false)
			await process_frame
			path=[]
			continue
		if path.is_empty() or r.t>again:
			again=r.t+.6
			path=Array(r.grid.get_point_path(r._cell(r.cam.position),r._cell(to),true))
		var me:=Vector2(r.cam.position.x,r.cam.position.z)
		while path.size()>1 and me.distance_to(path[0])<.75:path.pop_front()
		if path.is_empty():break
		var d:Vector2=path[0]-me
		var want:=atan2(-d.x,-d.y)
		if eyes!=null:
			# walk along the way, looking elsewhere: strafe
			turn(eyes.call() if eyes is Callable else eyes,.07)
			var rel:=angle_difference(r.yaw,want)
			hold(KEY_W,absf(rel)<1.2)
			hold(KEY_S,absf(rel)>1.95)
			hold(KEY_A,rel>.4 and rel<2.74)
			hold(KEY_D,rel<-.4 and rel>-2.74)
		else:
			r.yaw=lerp_angle(r.yaw,want,.12 if film else .22)
			r.pitch=lerpf(r.pitch,-.03,.08)
			hold(KEY_W,absf(angle_difference(r.yaw,want))<.7)
		# a shut door in the way
		if r.offered=="Open the door" and r.stage not in ["house","home"] and not (not r.unlocked and r._near(r.DOOR,2.6)):
			for k in [KEY_W,KEY_A,KEY_D,KEY_S]:hold(k,false)
			key(KEY_E)
			await process_frame
			while alive() and not r.job.is_empty():await process_frame
			await wait(.25)
		still+=1./30.
		if r.cam.position.distance_to(last)>.35:          # trembling on the spot is standing still too
			still=0.
			last=r.cam.position
		if still>6.:
			stuck+=1
			print("STUCK at ",r.cam.position," to ",to," stage ",r.stage," offered ",r.offered," path ",path.slice(0,3))
			check(false,"walks to %s"%to)
		await process_frame
	for k in [KEY_W,KEY_A,KEY_D,KEY_S]:hold(k,false)

func pause_here():
	if not args.has("odd"):return
	var was:=[r.t,r.cam.position,r.stage,r.town.stranger.global_position]
	key(KEY_ESCAPE)
	for i in 8:await process_frame
	check(r.room_paused and was==[r.t,r.cam.position,r.stage,r.town.stranger.global_position],"Escape stops everything")
	key(KEY_ESCAPE)
	await process_frame

func folk(kind:String,near:=Vector3.INF):
	var best=null
	for f in r.town.folk:
		if f.kind==kind and (best==null or near!=Vector3.INF and f.p.global_position.distance_to(near)<best.p.global_position.distance_to(near)):best=f
	return best

func run():
	var gentle:=args.has("gentle")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.cur=[3,2,1,4,0]
	m.held=[false,true,false,false,true]
	m.refresh()
	if film:await create_timer(1.6).timeout
	var before:=board()
	m.fears.taste().set_limit("motion","gentle" if gentle else "standard")
	if gentle:m.menus.flashes_ok=false
	check(m.fears.open_room("SCOPO",true),"opens")
	r=m.meta.hall
	if OS.get_cmdline_user_args().has("gauge"):root.add_child(load("res://tests/hand_gauge.gd").new().on(func():return r))
	if args.has("knobs"):
		var q=load("res://tests/knob_sheet.gd").new()
		q.room=func():return r
		q.every=OS.get_cmdline_user_args().has("every")
		root.add_child(q)
	r.done.connect(func(v):result=str(v))
	while not r.visible:await process_frame
	if args.has("chase"):                        # only from the man who turns
		await wait(7.2)
		r.speed_spot({"stage":"alone","at":Vector3(1.4,0,-92.),"to":r.town.stranger.head()})
		r.controls_at=0.
	else:
		await wait(6.2)
		await shot("title")
		await wait(3.6)
		await shot("bed")
		await pause_here()
		while r.stage=="wake":await process_frame
		check(r.t<24.,"up in time")
		await look(Vector3(-20.9,1.5,3.1),.9)
		await shot("bedroom")
		await go(Vector3(-14.75,0,6.05),.35)
		await shot("hall")
		await look(r.DOOR,.8)
		await offered("Open the door",r.DOOR)
		key(KEY_E)
		await wait(1.2)
		await shot("knob")
		while not r.job.is_empty():await process_frame
		check(r.doors.any(func(d):return d.name=="mine front" and d.to>.5),"his door opens")
		check(gentle!=r.across_.has("at"),"somebody stands across the road")
		await go(Vector3(-9.6,0,6.),.4)
		if not gentle:
			await look(r.across_.at+Vector3(0,1.2,0),1.)
			await shot("across")
			check(not r.across_.over and r.stage=="street","he stays while one looks")
		await look(Vector3(0,1.6,-30),1.)
		await shot("street")
		check(r.stage=="street" and r.notices.is_empty(),"nobody looks yet")
		check(r.across_.over and r.town.stranger.position.z<-100.,"and is gone when one looks away")
		var g=folk("water")
		await go(Vector3(-5.7,0,-5.),.5)
		await go(Vector3(-5.7,0,-13.),.5,func():return g.p.head())
		check(r.notices.size()>0 and r.notices[0][0]=="water","the gardener first, got %s"%[r.notices])
		await shot("gardener")
		await go(Vector3(-5.7,0,-19.),.5,func():return g.p.head())
		await shot("gardener2")
		await pause_here()
		await go(Vector3(4.6,0,-21.),.6,func():return folk("talk").p.head())
		await shot("talkers")
		await go(Vector3(6.6,0,-26.),.6,func():return folk("eat",Vector3(9.6,0,-25)).p.head())
		await look(func():return folk("eat",Vector3(9.6,0,-25)).p.head(),2.2)
		await shot("family")
		await go(Vector3(-5.9,0,-34.),.6,func():return folk("read",Vector3(-10,0,-35)).p.head())
		await look(func():return folk("read",Vector3(-10,0,-35)).p.head(),2.6)
		await shot("reader")
		await go(Vector3(-5.9,0,-46.),.6)
		await look(func():return folk("sweep").p.head(),1.6)
		await shot("sweeper")
		await go(Vector3(-3.,0,-46.),.5,Vector3(-14.,2.6,-52.))
		await shot("windows")
		print("NOTICED ",r.notices.map(func(q):return q[0]))
		var street:=r.notices.size() as int
		check(street>=7,"most of the street has noticed")
		await go(Vector3(0,0,-67.),.6)
		await go(Vector3(0,0,-74.),.6)
		await look(Vector3(-8,1.,-85),.9)
		await shot("park")
		check(r.notices.size()==street,"the park still plays")
		await go(Vector3(0,0,-81.),.5,Vector3(-8.,1.,-82.))
		while r.stage=="park":
			await look(Vector3(-9,1.,-80),1.4)
			if r.stage=="park" and n_shot<14:await shot("stopping")
			await look(Vector3(9,.8,-84),1.4)
		await shot("silent")
		await look(Vector3(-9,1.,-80),1.)
		await shot("swings")
	if args.has("walk"):
		print("PASS scopo walk, noticed ",r.notices.size())
		quit()
		return
	await go(Vector3(1.4,0,-107.),1.,func():return r.town.stranger.head(),func():return r.stage!="alone")
	check(r.stage=="turned","he turns")
	for c_ in ["Walk","Jog_Fwd","Sprint"]:print("PACE ",c_," ",snappedf(r.town.stranger.pace(c_),.01))
	print("TURNS at ",snappedf(r.town.stranger.global_position.distance_to(r.cam.position),.1))
	await wait(.45)
	await shot("turned")
	if args.has("start"):                       # stand and look at him come
		var feet_:=0
		var n_:=0
		var was_:=-9.
		while alive() and r.stage=="turned":await process_frame
		var a_:float=r.t
		while alive() and r.stage=="chase":
			turn(r.town.stranger.head(),.3)
			if r.hunt.get("trod",-9.)!=was_:
				was_=r.hunt.get("trod",-9.)
				feet_+=1
				print("STEP ",snappedf(r.t-a_,.01)," v ",snappedf(r.town.stranger.velocity,.1))
			if r.t-a_>.15*n_+1.05 and n_<16:
				print("AT ",snappedf(r.t-a_,.01)," far ",snappedf(r.town.stranger.global_position.distance_to(r.cam.position),.1)," v ",snappedf(r.town.stranger.velocity,.1)," ",r.town.stranger.clip)
				await shot("start%02d"%n_)
				n_+=1
			await process_frame
		check(feet_>=6,"he runs, %d steps"%feet_)
		print("PASS scopo start")
		quit()
		return
	if args.has("caught") and not gentle:
		while r.stage!="caught":await process_frame
		await wait(1.9)
		await shot("reached")
		while r.stage=="caught":await process_frame
		check(r.hits==1 and r.cam.position.distance_to(r.save_at)<.9,"back to the last quiet place")
	else:
		await wait(1.)
		if args.has("robe") or gentle:await go(Vector3(0,0,-86.),.7)
		await pause_here()
	await shot("run")
	# Out of the park and off the street, which is shut further up: behind the houses, and into something.
	if args.has("robe") or gentle:
		await go(Vector3(0,0,-66.5),.7)
		await look(Vector3(0,1.4,-24),.35)
		await shot("line")
	else:                                       # straight to where the mark points, as somebody would who has never been here
		while alive() and r.refuge.is_empty() or r.finder.mark<.6:await process_frame
	check(r.town.line.size()>=15,"they stand across the street, %d"%r.town.line.size())
	check(not r._free(Vector2(0.,-23.9),.2),"and nobody gets through")
	var robe:=args.has("robe")
	# The one he is shown, by the mark. (robe: the wardrobe, which nobody has to find.)
	if not gentle:
		check(not r.refuge.is_empty() and r.finder.urgent and r.finder.mark>.5 and r.task().words.begins_with("Hide"),"he is shown where, mark %s"%r.finder.mark)
	var h:Dictionary=r.town.hides.filter(func(q):return q.kind=="robe" and q.home=="left")[0] if robe else r.refuge if not gentle else r.town.hides[3]
	print("REFUGE ",h.kind," ",h.at.snappedf(.1)," from ",r.cam.position.snappedf(.1))
	var set_off:float=r.t
	await go(h.at,1.6 if h.kind=="shed" else .3,null,func():
		if r.t>set_off+1.6 and shown_<1:
			shown_=1
			shot("way1")
		if r.t>set_off+4. and shown_<2:
			shown_=2
			shot("way2")
		return false)
	if not gentle and not robe:check(r.refuge==h,"and it stays the same one")
	await shot("there")
	await go(h.at,.3)
	await offered("Hide",h.eye,6.)
	check(not args.has("caught") or r.hits==1,"one so far")
	key(KEY_E)
	await wait(2.2)
	check(not r.hid.is_empty(),"in there")
	check(r.hunt.mode=="sweep" and r.hunt.stops==[h],"he comes, and to this one, seen or not: "+r.hunt.mode)
	if args.has("odd"):                         # too early: he stays in there
		key(KEY_E)
		await wait(.4)
		check(not r.hid.has("out") and r.offered!="Come out","not yet")
	print("HIDES ",r.hunt.mode," far ",snappedf(r.town.stranger.global_position.distance_to(r.cam.position),.1)," hits ",r.hits)
	await shot("hidden")
	if args.has("heard"):                       # one sound in the silence
		while alive() and r.hunt.mode=="sweep" and not r.siege.quiet:
			hold(KEY_SHIFT,r.hunt.has("at_stop"))
			await process_frame
		check(r.siege.quiet,"he stopped")
		await wait(.6)
		r.hid.risk+=9.
		while alive() and r.stage!="caught":await process_frame
		await wait(1.88)
		hold(KEY_SHIFT,false)
		check(r.stage=="caught" and r.shock.bus_to==0. and r.shock.bus_now>-3.,"and one hears what comes: %s %s"%[r.shock.bus_to,r.shock.bus_now])
		while r.stage=="caught":await process_frame
		check(r.hid.is_empty() and r.siege.flying.is_empty() and r.siege.h.wreck.boards.all(func(q):return q.visible),"and the door is whole again")
		print("PASS heard")
		quit()
		return
	if args.has("breathes"):                    # he does not hold his breath
		var was:int=r.hits
		while alive() and r.stage!="caught" and r.hunt.mode!="fooled":
			await process_frame
		check(r.stage=="caught" and r.hits==was+1,"he is heard, got %s"%r.hunt.mode)
		for q in [.12,.5,.8,1.1,1.4,1.7,1.88,1.96]:
			while alive() and r.scare<q and r.stage=="caught":await process_frame
			await shot("eaten%.2f"%q)
		while r.stage=="caught":await process_frame
		check(r.cam.position.distance_to(r.save_at)<.6 and r.hid.is_empty(),"back to where he was well ahead")
		check(r.town.stranger.global_position.distance_to(r.cam.position)>14.,"with a start")
		await go(h.at,.3)
		await offered("Hide",h.eye,6.)
		key(KEY_E)
		await wait(2.2)
	var from:float=r.t
	var pics:=0
	while alive() and r.hunt.mode in ["sweep","drag","open"] and r.t-from<95.:
		var s=r.town.stranger
		var near_:bool=r.hunt.has("stops") and not r.hunt.stops.is_empty() and r.hunt.stops[0]==r.hid.h and (r.hunt.has("at_stop") or s.global_position.distance_to(h.door)<3.)
		hold(KEY_SHIFT,near_)
		turn(s.head()-Vector3(0,.28 if pics in [12,13] else .1,0),.08)
		if near_ and r.hunt.has("at_stop") and pics<SIEGE.size() and r.siege.time(r.t-r.hunt.at_stop)>SIEGE[pics]:
			pics+=1
			print("LISTENS at ",s.global_position.snappedf(.01)," door ",h.door.snappedf(.01)," eye ",h.eye.snappedf(.01)," yaw ",snappedf(r.yaw,.01)," of ",snappedf(h.yaw,.01))
			await shot("siege%.1f"%SIEGE[pics-1])
		if near_ and r.hunt.has("at_stop") and shown_quiet<QUIET.size() and r.t-r.hunt.at_stop>QUIET[shown_quiet]:
			shown_quiet+=1
			await shot("quiet%05.2f"%QUIET[shown_quiet-1])
		await process_frame
		if r.hunt.has("at_stop") and r.hunt.mode=="sweep" and r.t-r.hunt.at_stop<.03:print("AT THE DOOR after ",snappedf(r.t-r.hid.at,.1))
		if not r.hid.is_empty() and r.hunt.mode=="sweep":check(r.offered!="Come out","not while he is there")
		check(not r.hid.is_empty(),"he stays in there, stage %s mode %s"%[r.stage,r.hunt.mode])
	hold(KEY_SHIFT,false)
	print("SWEPT after ",snappedf(r.t-from,.1)," risk ",snappedf(r.hid.risk,.01)," air ",snappedf(r.hid.air,.01)," mode ",r.hunt.mode)
	check(r.hunt.mode=="fooled" and pics>0,"he came, tried everything, and went")
	check(r.hunt.has("decoy") and r.hunt.decoy!=r.hid.h,"and why")
	for h_ in r.town.hides:                     # every hiding place, and where he would be sent from there
		var hm:PackedVector2Array=r.grid.get_point_path(r._cell(h_.door),r._cell(r.DOOR),true)
		var line_:=[]
		for q in r.town.hides:
			if q==h_ or q.kind!="shed":continue
			var w_:PackedVector2Array=r.grid.get_point_path(r._cell(h_.door),r._cell(q.door),true)
			var nr:=99.
			for i in range(8,hm.size(),2):nr=minf(nr,hm[i].distance_to(Vector2(q.door.x,q.door.z)))
			line_.append("%s way %d end %.1f near home way %d"%[q.at.snappedf(1.),w_.size()*r.CELL,w_[-1].distance_to(Vector2(q.door.x,q.door.z)) if not w_.is_empty() else -1.,nr])
		print("DECOY ",h_.kind,h_.at.snappedf(1.)," home ",hm.size()*r.CELL,"  ","; ".join(line_))
	print("FOOLED by ",r.hunt.decoy.at.snappedf(.1)," ",snappedf(r.hunt.decoy.at.distance_to(r.cam.position),.1)," m away")
	if args.has("stays"):                       # and does not use it
		while alive() and r.hunt.mode=="fooled":await process_frame
		check(r.hunt.mode=="sweep" and not r.hid.is_empty(),"he comes back to him, got "+r.hunt.mode)
		var again:float=r.t
		while alive() and r.hunt.mode in ["sweep","open"] and r.t-again<60.:
			hold(KEY_SHIFT,r.hunt.has("at_stop") or r.town.stranger.global_position.distance_to(h.door)<3.)
			await process_frame
		hold(KEY_SHIFT,false)
		check(r.hunt.mode=="fooled" and r.hits==0,"and he can hold it once more, got %s hits %d"%[r.hunt.mode,r.hits])
		print("AGAIN after ",snappedf(r.t-again,.1)," air ",snappedf(r.hid.air,.01))
		print("PASS scopo stays")
		quit()
		return
	if args.has("fool"):                        # he gets out and watches it from there
		while alive() and r.offered!="Come out":await process_frame
		key(KEY_E)
		while alive() and not r.hid.is_empty():await process_frame
		print("OUT after ",snappedf(r.t-r.hunt.left,.1))
		var n_:=0
		var k_:Dictionary=r.hunt.decoy             # somebody who looks on from near by
		var o_:Vector3=((k_.door-k_.eye)*Vector3(1,0,1)).normalized()
		while alive() and r.hunt.mode=="fooled":
			turn(r.town.stranger.head()-Vector3(0,.3,0),.4)
			if r.hunt.has("there_at") and n_==0 and not film:   # six metres back along the way he came
				r.cam.position=k_.door+o_.cross(Vector3.UP)*(4.9 if not args.has("other") else -4.9)+o_*.5
				r.cam.position.y=r.eye
				r.cam.position=Vector3(r._cell(r.cam.position).x*r.CELL+r.bounds.position.x,r.eye,r._cell(r.cam.position).y*r.CELL+r.bounds.position.y)
				r.save_at=r.cam.position
				turn(k_.eye,1.)
				await process_frame
				await process_frame
			if r.hunt.has("there_at") and r.t-r.hunt.there_at>[.08,.6,.8,1.6,3.,4.1,4.45,4.65,4.9,5.3,5.8,6.35,7.2,7.6,99.][n_]:
				await shot("fool%02d"%n_)
				n_+=1
			elif not r.hunt.has("there_at") and n_==0 and fposmod(r.t,1.)<.034:await shot("runs%.0f"%(r.t-r.hunt.left))
			await process_frame
		print("KNOWS after ",snappedf(r.t-r.hunt.left,.1)," mode ",r.hunt.mode," he is ",snappedf(r.town.stranger.global_position.distance_to(r.cam.position),.1))
		check(r.hunt.mode=="run","and then he is after him again")
		print("PASS scopo fool")
		quit()
		return
	if args.has("short"):
		print("PASS scopo short")
		quit()
		return
	if not gentle:check(r.siege.quiet,"and stopped by himself")
	await shot("leaving")
	var left_:float=r.t
	while alive() and r.offered!="Come out" and r.t<left_+12.:await process_frame
	check(r.offered=="Come out" and r.task().words.contains("Get out"),"may come out")
	print("CLEAR after ",snappedf(r.t-left_,.1)," he is ",snappedf(r.town.stranger.global_position.distance_to(r.cam.position),.1))
	await wait(1.2)
	await shot("goes")
	key(KEY_E)
	while not r.hid.is_empty():await process_frame
	await wait(.5)
	check(r.finder.urgent and r.finder.named=="Home","and he is shown the way home")
	check(r.offered!="Hide","not back in again")
	await shot("home_way")
	if robe:
		await go(Vector3(-19.5,0,-29.),.45)
	# Home, the way he is shown, corner by corner.
	var off_:float=r.t
	while alive() and r.stage=="chase" and Vector2(r.cam.position.x-r.DOOR.x,r.cam.position.z-r.DOOR.z).length()>7. and r.t-off_<90.:
		var to_:Vector3=r._via(r.DOOR)
		await go(to_,.5,null,func():return r.route.distance_to(to_)>.4)
		await process_frame
	await go(Vector3(-7.,0,-1.6),.7)
	print("HOME after ",snappedf(r.t-off_,.1)," he is ",r.hunt.mode," ",snappedf(r.town.stranger.global_position.distance_to(r.cam.position),.1)," hits ",r.hits)
	await go(Vector3(-11.7,0,6.),.45)
	await offered("Open the door",r.DOOR)
	key(KEY_E)
	await wait(1.6)
	await shot("key")
	while not r.job.is_empty():await process_frame
	await wait(.4)
	check(r.unlocked and r.stage=="chase","the key turned, stage %s hits %d"%[r.stage,r.hits])
	print("KEY him ",snappedf(r.town.stranger.global_position.distance_to(r.cam.position),.1)," ",r.hunt.mode)
	await go(Vector3(-14.7,0,6.),.3)
	await look(Vector3(-13.5,1.3,6.),.35)
	await offered("Shut the door",Vector3(-13.5,1.3,6.))
	key(KEY_E)
	await wait(.3)
	check(r.home_shut,"shut")
	await wait(1.4)
	await shot("indoors")
	await wait(1.4)
	await go(Vector3(-14.7,0,3.4),.4)
	await look(r.WINDOW,.9)
	if r.offered!="Look outside":print("HOME ",r.stage," shut ",r.home_shut," him ",r.town.stranger.global_position," front ",r.doors.filter(func(q):return q.name=="mine front").map(func(q):return [q.open,q.to])," scare ",r.scare," hunt ",r.hunt)
	await offered("Look outside",r.WINDOW)
	key(KEY_E)
	await wait(1.7)
	await shot("blind")
	await wait(.75)
	await shot("blind2")
	await wait(1.4)
	await shot("blind3")
	await wait(1.6)
	await shot("window")
	await wait(2.)
	await shot("window2")
	await wait(4.)
	await shot("away")
	while alive():await process_frame
	while result=="":await process_frame
	check(result=="true","ends")
	await wait_real(1.2)
	await shot("table")
	check(board()==before,"the dice are as he left them")
	print("LOG ",r_log)
	print("HITS ",r_hits)
	print("DOORS nearest ",snappedf(nearest_door,.01),"  CHASE frames ",chase_frames," silent ",silent_frames)
	print("PEOPLE seen at once ",most_people,"  CLIPS ",clips.keys())
	check(clips.is_empty(),"somebody stands in somebody")
	check(door_bad=="","a door goes through him: "+door_bad)
	check(crowd_bad=="","he can see them come: "+crowd_bad)
	check(chase_frames>60 and silent_frames==0,"the chase is silent")
	print("PIP ",m.bubble_lbl.text)
	print("PASS scopo %s"%[" ".join(args)])
	if film:await create_timer(3.).timeout
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
const QUIET:=[5.7,6.2,6.6,7.1,7.8,8.2,8.62,19.5,20.5,21.6,22.9,23.1,23.2,23.3,23.4,23.5,23.8,24.6,25.3,25.55,25.65,25.75,25.82,25.9,26.0]
var shown_quiet:=0
const SIEGE:=[.12,1.0,1.6,3.6,4.5,4.8,5.9,6.25,6.7,7.7,8.2,8.8,9.8,10.4,11.0,12.2,12.9,13.25,13.9,14.8]
const Doors:=preload("res://scripts/rooms/doors.gd")
var nearest_door:=9.
var door_bad:=""
var crowd_bad:=""
var chase_frames:=0
var silent_frames:=0
var clips:={}
var most_people:=0
var r_log=[]
var r_hits:=0
func _process(_dt:float)->bool:
	if is_instance_valid(r) and "log_" in r and not r.closed and r.visible:
		# A door never goes through him.
		for d in r.doors:
			if absf(d.v)>.01:
				var g:float=Doors.gap(d,d.open,r.TURN,r.cam.position)
				nearest_door=minf(nearest_door,g)
				if g<.16:door_bad=str(d.name," ",snappedf(g,.01)," at ",r.stage)
		# The chase can be heard: the room isn't muted and its music plays.
		if r.stage=="chase" and not r.room_paused and r.scare<0. and r.t-r.at_>2.6 and r.hid.is_empty() and r.exiting<0.:
			var bus:=AudioServer.get_bus_index(r.sound_bus)
			chase_frames+=1
			if AudioServer.get_bus_volume_db(bus)<-3. or not r.loops.chase.p.playing or r.loops.chase.p.volume_db<-26.:silent_frames+=1
		# Nobody stands outside the window before he can no longer see out.
		if r.stage=="home":
			for q in r.town.kit.blinds:
				if not q.node.visible:crowd_bad="a blind is open"
			for d in r.doors:
				if d.name=="mine front" and d.open>0.:crowd_bad="the door still stands open"
	if is_instance_valid(r) and "voices" in r and r.visible and not r.closed and Engine.get_process_frames()%5==0:
		var up=r.town.folk.filter(func(f):return f.p.visible)
		most_people=maxi(most_people,up.size())
		for i in up.size():
			var a:Vector3=up[i].p.global_position
			if up[i].p.pose=="stand" and a.y<1.:
				for q:Rect2 in r.town.kit.solids:
					if minf(q.size.x,q.size.y)>.07 and q.grow(-.03).has_point(Vector2(a.x,a.z)):clips["%s inside something at %s, %s"%[up[i].kind,a.snappedf(.1),r.stage]]=true
				if Vector2(a.x-r.cam.position.x,a.z-r.cam.position.z).length()<.34:clips["%s in him at %s, %s"%[up[i].kind,a.snappedf(.1),r.stage]]=true
			for k in range(i+1,up.size()):
				if a.distance_to(up[k].p.global_position)<(.33 if r.stage in ["window","end"] else (.40 if up[i].p.pose=="stand" else .36)):clips["%s in %s at %s, %s %d+%d %s"%[up[i].kind,up[k].kind,a.snappedf(.1),r.stage,up[i].p.get_instance_id()%997,up[k].p.get_instance_id()%997,up[k].p.global_position.snappedf(.01)]]=true
	if is_instance_valid(r) and "log_" in r:
		r_log=r.log_
		if args.has("tell") and Engine.get_process_frames()%30==0:print(Time.get_ticks_msec()/1000," t ",snappedf(r.t,.1)," ",r.stage," ",r.cam.position.snappedf(.01)," fps ",Engine.get_frames_per_second())
		r_hits=r.hits
	return false
func wait_real(s:float):await create_timer(s).timeout
