extends "res://tests/scopo_play.gd"
## What comes at random, made to come: -s tests/fright_test.gd -- ROOM shots x [gentle]
## The quiet ones: as many steps as they should be, bare feet that stop where they should, a figure that is gone when he looks.
## Each kind the room has comes once; the figure is gone again within half a second and never nearer than an arm; gentle shows nobody.
const Fright:=preload("res://scripts/rooms/fright.gd")
func _process(_dt:float)->bool:
	# What is heard in the room, once each: [when, which, where]
	if r!=null and is_instance_valid(r) and "view" in r:
		for q in r.view.get_children():
			if q is AudioStreamPlayer3D and q.stream!=null and not heard.has(q.get_instance_id()):heard[q.get_instance_id()]=[r.t,q.stream.resource_path.get_file().get_basename(),q.position]
	return false
var heard:={}
func how_often(what:String)->int:return heard.values().filter(func(q):return q[1].begins_with(what)).size()
func times(what:String)->Array:return heard.values().filter(func(q):return q[1].begins_with(what)).map(func(q):return q[0])
func run():
	var id:String=args[0]
	var gentle:=args.has("gentle")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.taste().set_limit("motion","gentle" if gentle else "standard")
	if gentle:m.menus.flashes_ok=false
	if not m.fears.allows(id):                   # with these settings nobody is ever sent there
		print("PASS fright ",id," is not offered")
		quit()
		return
	check(m.fears.open_room(id,true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.5:await process_frame
	if id=="F001":                               # his head is turned for him at first, and that stops a breath at his ear
		while r.t<r.INTRO_END+.5:await process_frame
	check(r.fright!=null,"the room has frights")
	var f=r.fright
	var may:Callable=f.how.may
	f.how.may=func():return true
	r.controls_at=0.
	r.title_out=-9.
	if "lid" in r and r.lid!=null:r.lid.visible=false
	if r.has_method("speed_spot"):r.speed_spot({"at":Vector3(0,0,-9),"to":Vector3(0,1.6,-14),"stage":"hall"})
	var kinds:={}
	for k in f.how.kinds:kinds[k]=true
	if f.mine!=null:for k in f.mine.names():kinds[k]=true
	if gentle:
		var never:Array=["face","glimpse"]+(f.mine.shown() if f.mine!=null else [])
		for k in never:kinds.erase(k)
		for i in 200:check(not f._pick() in never,"and nobody is ever chosen")
	check(gentle==(f.man==null) or not "face" in f.how.kinds,"nobody is even built in the gentle version")
	if args.has("just"):
		for k in kinds.keys():if k!=args[args.find("just")+1]:kinds.erase(k)          # one kind only
	for k in kinds:
		Fright.soon=k
		f.next=0.
		f.left=1
		f.kind=""
		f.at=-9.
		r.line_until=-9.
		var n:int=f.log_.size()
		var to:float=r.t+9.
		if f.mine!=null and k in f.mine.names():
			heard={}
			f.left=0                             # not before the test has put him where it should happen
			f.kind=""
			await call("own_"+k+("_shade" if k=="late" and id=="F002" else ""),f,f.mine,id)
			var until:float=r.t+16.
			while f.at>0. and r.t<until:await process_frame
			check(f.at<0.,k+" is over")
			await wait(1.2)
			audible(k)
			print("OWN ",id," ",k," ",f.log_[-1] if not f.log_.is_empty() else "")
			continue
		if k in ["steps","rush","glimpse","far","moved"]:
			await call("quiet_"+k,f,n,id)
			continue
		while f.log_.size()==n and r.t<to:
			r.yaw+=.075                         # he looks round
			await process_frame
		check(f.log_.size()==n+1 and f.log_[-1][0]==k,"%s comes, got %s job %s scare %s hushed %s"%[k,f.log_,r.get("job"),r.scare,r.hushed()])
		if k=="face":
			await process_frame
			check(f.man.visible,"there it is")
			await process_frame
			await process_frame
			await process_frame
			await shot("face_"+id)
			var near:=9.
			while r.t-f.at<.5 and f.at>0.:
				if f.man.visible:near=minf(near,f.man.head().distance_to(r.cam.position))
				await process_frame
			check(not f.man.visible and near>.22,"gone again, nearest %.2f"%near)
			print("NEAREST ",near)
		if k=="ear":
			await wait(1.5)
			print("EAR ",f.ear," ",f.ear.volume_db if f.ear else 0," ",f.log_," ",f.at," ",r.t)
			check(f.ear!=null and f.ear.volume_db>-20.,"at his ear")
			for i in 60:
				r.yaw+=.08
				await process_frame
			check(f.ear==null,"stops when he looks")
		await wait(3.)
		check(f.at<0.,k+" is over")
		var bus:=AudioServer.get_bus_index(r.sound_bus)
		check(AudioServer.get_bus_volume_db(bus)>-1.,"the room can be heard again after "+k)
	print("PASS fright ",id," ",f.log_)
	quit()

func audible(k:String):check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(r.sound_bus))>-1.,"the room can be heard again after "+k)

func quiet_steps(f,n:int,_id:String):
	for stop in 3:
		for i in 45:
			r.going=1.6
			await process_frame
		check(f.log_.size()==n+1 and f.kind=="steps","somebody walks with him")
		var heard:int=f.count
		for i in 40:
			r.going=0.
			await process_frame
		check(f.count==heard+1,"and goes on when he stops, %d"%f.count)
	for i in 40:
		r.going=0.
		await process_frame
	check(f.at<0. and f.log_[-1].has("three"),"three times, then it is over %s"%[f.log_[-1]])
	audible("steps")

func quiet_rush(f,n:int,_id:String):
	for turns in [false,true]:
		f.left=1
		f.next=0.
		f.kind=""
		f.at=-9.
		# It waits until nobody in the room is saying anything.
		var until_:float=r.t+15.
		await process_frame
		while f.at<=0. and r.t<until_:await process_frame
		check(f.kind=="rush" and f.at>0.,"it sets off")
		var from:float=r.yaw
		while f.at>0. and f.stopped==0.:
			if turns and r.t-f.at>1.2:r.yaw=from+PI*smoothstep(1.2,1.5,r.t-f.at)
			await process_frame
		var far:float=f.log_[-1][-1]
		check(far<.7 if not turns else far>2. and far<9.,"stops at %.1f m, he %s"%[far,"turned round" if turns else "didn't"])
		await wait(3.8)
		check(f.at<0.,"over")
		audible("rush")
	print("RUSH ",f.log_)

func quiet_glimpse(f,n:int,id:String):
	var places=f.how.spots
	r.set_process_input(false)
	var shown:=0
	for q:Vector3 in (places.call() if places is Callable else places):
		# Stand 4.5 m away from it, wherever there is floor, and look past it.
		var ok:=false
		for a in 24:
			var p:=Vector2(q.x,q.z)+Vector2.from_angle(TAU*a/24.)*4.5
			if p.clamp(r.bounds.position,r.bounds.end)!=p or r._collide(Vector3(p.x,r.cam.position.y,p.y),p).distance_to(p)>.05 or r.behind_wall(q)>0. and false:continue
			var y:float=r.cam.position.y
			r.cam.position=Vector3(p.x,y,p.y)
			if r.behind_wall(q)>0.:continue
			var to:=Vector3(q.x-p.x,0,q.z-p.y)
			r.yaw=atan2(-to.x,-to.z)+deg_to_rad(34.)
			r.pitch=0.
			f.left=1
			f.next=0.
			f.kind=""
			f.at=-9.
			f.log_.resize(n)
			for i in 5:await process_frame
			if f.at>0. and f.spot==q:
				ok=true
				break
		if not ok:
			print("NOWHERE to see ",q," from")
			continue
		shown+=1
		check(f.man.visible,"somebody stands there")
		await shot("glimpse_%s_%d"%[id,shown])
		var y0:float=r.yaw
		for i in 12:
			r.yaw=lerp_angle(y0,y0-deg_to_rad(34.),(i+1)/12.)
			await process_frame
		check(not f.man.visible and f.log_[-1].has("looked"),"and not when he looks %s"%[f.log_[-1]])
		await wait(.6)
		check(f.at<0.,"over")
	check(shown>0,"at least one place")
	audible("glimpse")

func quiet_far(f,n:int,_id:String):
	for i in 4:await process_frame
	check(f.log_.size()==n+1,"a scream")
	await wait(4.5)
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(r.sound_bus))<-30.,"and nothing after it")
	await wait(3.4)
	audible("far")

## He walks away from where he stood. Something he can't see is set down there, upright, on the floor, and stays.
func quiet_moved(f,n:int,id:String):
	for i in 600:
		if r.t>(r.controls_at+2. if id!="F095" else 16.) and r.eye>1.:break
		await process_frame
	r.set_process_input(false)
	var y:float=r.cam.position.y
	var done:=false
	for i in 400:
		var p:Vector2=r.bounds.position+r.bounds.size*Vector2(fposmod(i*.618034,1.),fposmod(i*.754878,1.))
		var a:=i*2.4
		var q:Vector2=p+Vector2(-sin(a),-cos(a))*2.4
		var free:=true
		for k in 7:
			var s:Vector2=p.lerp(q,k/6.)
			if not r.bounds.has_point(s) or r._collide(Vector3(s.x,y,s.y),s).distance_to(s)>.03:free=false
		if not free or r.eye<1.:continue
		f.trail=[[r.t-3.,Vector3(p.x,y-r.eye,p.y)]]
		r.cam.position=Vector3(q.x,y,q.y)
		r.yaw=a
		r.cam.rotation=Vector3(0,a,0)
		if not f._trail():continue
		var where:Vector3=f.spot
		var b=f.thing
		f.left=1
		f.next=0.
		f.kind=""
		f.at=-9.
		for w in 330:
			r.line_until=-9.
			r.cam.position=Vector3(q.x,r.cam.position.y,q.y)
			r.yaw=a
			f.trail=[[r.t-3.,Vector3(p.x,r.cam.position.y-r.eye,p.y)]]
			await process_frame
			if f.at>0.:break
		check(f.at>0. and f.kind=="moved","it is moved")
		where=f.spot
		b=f.thing
		await wait(1.2)
		var off_:=Vector2(b.global_position.x-where.x,b.global_position.z-where.z).length()
		print("MOVED ",id," ",b.get_meta("kind")," off by %.2f, %.2f above the floor"%[off_,b.global_position.y-where.y])
		check(off_<(.12 if b.get_meta("kind")!="ball" else .6) and b.linear_velocity.length()<.3,"and stands where he stood")
		check(b.global_basis.y.y>.95 or b.get_meta("kind")=="ball","upright")
		r.yaw=a+PI
		r.pitch=-.35
		await wait(.4)
		await shot("moved_%s"%id)
		await wait(.6)
		done=true
		break
	check(done,"somewhere in the room this can happen")
	check(f.log_.size()>=n,"noted")

# ---------------------------------------------------------------- what belongs to one fear alone (rooms/frights/)

func put(x:float,z:float,yaw:float,pitch:=0.):
	r.cam.position=Vector3(x,r.cam.position.y,z)
	r.yaw=yaw
	r.trunk=yaw
	r.pitch=pitch
	r.last_view=Vector2(pitch,yaw)
	r.nape=Vector2.ZERO
	for i in 3:await process_frame
func begins(f,k:String,seconds:=12.,each:=Callable()):
	r.set_process_input(false)
	var to:float=r.t+seconds
	f.kind=""
	f.at=-9.
	f.next=0.
	f.left=1
	while f.at<=0. and r.t<to:
		r.line_until=-9.
		if each.is_valid():each.call()
		await process_frame
	check(f.at>0. and f.kind==k,"%s comes"%k)
	for i in 2:await process_frame               # only now has it done anything
func to_him(own)->float:
	var z:Vector3=own.one.global_basis.z*Vector3(1,0,1)
	return rad_to_deg(z.angle_to((r.cam.position-own.one.global_position)*Vector3(1,0,1)))

func own_tray(f,own,id:String):
	await put(-1.,-5.4,PI)
	await begins(f,"tray")
	for i in 14:
		r.yaw+=PI/14.
		r.pitch=lerpf(0.,-.55,i/13.)
		await process_frame
	await wait(.5)
	await shot("own_tray_%s_0"%id)
	await wait(own.SPIN-.8)
	await shot("own_tray_%s_1"%id)
	check(how_often("clang_glass")==1 and how_often("clink")>2,"steel falls")
	check(own.one.visible and to_him(own)<3.,"one lies there and points at him: %.1f"%to_him(own))

func own_roll(f,own,id:String):
	own.spin={}
	await put(-.6,-3.2,0.,-.30)
	await begins(f,"roll")
	await wait(.8)
	check(how_often("pin")>2,"it can be heard turning")
	await shot("own_roll_%s_0"%id)
	await wait(own.SPIN-.6)
	await shot("own_roll_%s_1"%id)
	check(to_him(own)<3. and absf(own.one.global_position.y)<.1,"and it stops with its point at him: %.1f"%to_him(own))
	# He looks away, goes round it and looks again.
	var p:Vector3=own.one.global_position
	r.yaw+=PI
	await wait(.3)
	await put(p.x+1.1,p.z+.9,r.yaw)
	await wait(.3)
	var d:Vector3=p-r.cam.position
	r.yaw=atan2(-d.x,-d.z)
	r.pitch=-.6
	await wait(.2)
	check(to_him(own)<4.,"still: %.1f"%to_him(own))
	await shot("own_roll_%s_2"%id)

func own_tip(f,own,id:String):
	await put(-1.,-4.,0.)
	await begins(f,"tip",9.,func():r.yaw+=.09)
	for i in 6:await process_frame
	await shot("own_tip_%s"%id)
	var near:=9.
	while r.t-f.at<.55 and f.at>0.:
		if own.one.visible:near=minf(near,(own.one.global_transform*Vector3(0,0,r.kit.SYRINGE_TIP*own.K)*1.).distance_to(r.cam.global_position))
		await process_frame
	check(near>.12 and near<.2 and not own.one.visible,"never nearer than a hand is wide, and gone: %.3f"%near)

func own_drops(f,_own,_id:String):
	await put(-1.,-4.,0.)
	await begins(f,"drops")
	await wait(4.5)
	var w:=times("drip")
	check(w.size()>9 and w[-1]-w[-2]<(w[1]-w[0])*.6,"faster and faster: %d, %.2f then %.2f"%[w.size(),w[1]-w[0],w[-1]-w[-2]])
	for i in 20:
		r.yaw+=PI/20.
		await process_frame
	await wait(.3)
	var n:int=times("drip").size()
	await wait(.8)
	check(times("drip").size()==n and f.log_[-1].has("looked"),"and none when he looks")

func own_wheels(f,own,id:String):
	for turns in [false,true]:
		f.at=-9.
		await put(-.6,-3.5,0.)
		await begins(f,"wheels")
		var from:float=r.yaw
		while f.at>0. and own.stopped<0.:
			if turns and r.t-f.at>1.4:r.yaw=from+PI*smoothstep(1.4,1.7,r.t-f.at)
			await process_frame
		var far:float=f.log_[-1][-1]
		check(far<.7 if not turns else far>2. and far<10.,"stops at %.1f m, he %s"%[far,"turned round" if turns else "didn't"])
		await wait(3.6)

func own_snap(f,_own,_id:String):
	await begins(f,"snap")
	await wait(1.6)
	check(how_often("blind_snap")==1 and how_often("rope_creak")==2,"pulled twice, and then it snaps")

func front(n:String,far:float)->void:
	var g:Node3D=r.glasses[n].glass
	var p:Vector3=g.global_position+g.global_basis.z*far
	await put(p.x,p.z,atan2(g.global_basis.z.x,g.global_basis.z.z))
func rested():
	while r.t<16.:await process_frame
	r.stage=r.HOUSE

func own_taps(f,own,id:String):
	await rested()
	await front("crack",2.6)
	r.yaw+=PI
	await begins(f,"taps",9.,func():r.yaw+=.02)
	var g:Node3D=r.glasses[own.glass].glass
	await wait(1.)
	check(how_often("glass")>=3,"three knocks at the %s"%own.glass)
	var d:Vector3=g.global_position-r.cam.position
	r.yaw=atan2(-d.x,-d.z)
	r.pitch=0.
	await wait(.5)
	var n:=how_often("glass")
	await shot("own_taps_%s"%id)
	await wait(1.5)
	check(how_often("glass")==n and (f.log_[-1].has("looked") or r.glasses[own.glass].has("pressed")),"silent when he looks %s"%[f.log_[-1]])

func own_back(f,own,id:String):
	await rested()
	await front("bath",.95)
	await begins(f,"back",9.,func():r.going=0.)
	var him=r.glasses[own.glass].him
	var n:float=r.glasses[own.glass].glass.global_basis.z.angle_to(Vector3.BACK)
	await wait(.75)
	await shot("own_back_%s_0"%id)
	await wait(1.)
	await shot("own_back_%s_1"%id)
	check(own.pose.size()>0 and absf(angle_difference(own.odd(own.glass,r.pose_now()).yaw,r.yaw))>3.,"it shows him its back")
	while f.at>0.:await process_frame
	await wait(.1)
	check(own.pose.is_empty() and r.lens.material.get_shader_parameter("fault")==0.,"and then its face")

func own_behind(f,_own,id:String):
	await rested()
	await front("bath",.95)
	await begins(f,"behind",9.,func():r.going=0.)
	for i in 5:await process_frame
	check(f.man.visible,"somebody is in there")
	await shot("own_behind_%s"%id)
	var here:=0
	for q in f.man.find_children("*","GeometryInstance3D",true,false):if q.layers&r.cam.cull_mask:here+=1
	check(here==0,"and not in the room")
	await wait(.6)
	check(not f.man.visible,"gone")

func own_cracks(f,own,id:String):
	await rested()
	await front("photos",1.)
	r.yaw+=PI*.6
	await begins(f,"cracks")
	await wait(1.2)
	check(how_often("crack")==1,"it is heard")
	r.yaw-=PI*.6
	await wait(.5)
	await shot("own_cracks_%s"%id)
	check(r.glasses.photos.faces[own.burst.i].get_shader_parameter("crack")==1.,"and seen")

## The stairs: on the landing, nobody near him, and the floor below as it was.
func on_landing():
	r.stage="count"
	r.change=""
	r.place.clear()
	r.w=r.at_-1.3
	await put(.35,-.40,0.,-.5)

func own_falls(f,own,id:String):
	await on_landing()
	await begins(f,"falls")
	var past:=0
	var fast:=[]
	var was:float=own.fell
	var to:float=r.t+16.
	while f.at>0. and r.t<to:
		await process_frame
		if own.ball!=null and own.ball.visible and was>0. and own.fell<=0.:
			past+=1
			fast.append(own.speed)
			if past==2:await shot("own_falls_%s"%id)
		was=own.fell
	check(past>=3,"past him, and past him again: %d"%past)
	check(fast[-1]>fast[0],"faster each time %s"%[fast])
	check(not own.ball.visible,"and then not any more")

func own_doors(f,_own,_id:String):
	await on_landing()
	await begins(f,"doors")
	await wait(4.3)
	var all:=heard.values().filter(func(q):return q[1].begins_with("slam"))
	check(all.size()==(6 if args.has("gentle") else 7),"one after another: %d"%all.size())
	check(all[5][0]-all[4][0]<(all[1][0]-all[0][0])*.5,"faster")

func own_cry(f,_own,_id:String):
	await on_landing()
	await begins(f,"cry")
	await wait(13.)
	check(how_often("far")==5,"five times: %d"%how_often("far"))

func own_echo(f,own,_id:String):
	await on_landing()
	await put(-r.Place.MID,-.70,0.)
	hold(KEY_W,true)
	await begins(f,"echo")
	await wait(2.2)
	hold(KEY_W,false)
	await wait(1.)                               # the step he was in the middle of still lands
	var his:=heard.size()
	var mine_:int=own.mine_.filter(func(q):return q>f.at-1.6).size()
	check(mine_>=3,"he took %d steps"%mine_)
	var most:=0
	while f.at>0. and own.n<1000:
		most=own.n
		await process_frame
	check(most==mine_*2 and own.n==1000 and heard.size()>his,"each of them twice more, and one that he never took: %d of %d"%[most,mine_*2])

func at_wall():
	while r.phase=="slide" and r.t<8.:await process_frame
	r.stand.position.x=r.NOTCH[2]
	r.notch=2
	r.to("count")
	await put(-.28,.45,0.)

func own_late_shade(f,own,id:String):
	await at_wall()
	await begins(f,"late",9.,func():
		r.going=.9
		r.cam.position.x=-.28+.25*sin(r.t*2.))
	for i in 3:await process_frame
	r.cam.position.x=.40
	await wait(.6)
	check(absf(own.place(r.own_at).x-r.cam.position.x)>.2,"his shadow stays: %.2f"%absf(own.place(r.own_at).x-r.cam.position.x))
	await shot("own_late_%s"%id)
	await wait(1.4)
	check(own.place(r.own_at).distance_to(r.own_at)<.01,"and comes after him")

func own_crosses(f,own,id:String):
	await at_wall()
	await begins(f,"crosses")
	while own.who!=null and absf(own.who.global_position.x)>.7:await process_frame
	await shot("own_crosses_%s"%id)
	check(own.who!=null and how_often("wood")>=3,"with steps: %d"%how_often("wood"))
	while f.at>0.:await process_frame
	check(not r.crowd[0][0].visible and absf(r.crowd[0][0].global_position.x)>3.,"gone, and back where he waits for the end")

func own_over(f,_own,id:String):
	await at_wall()
	await begins(f,"over",9.,func():r.going=0.)
	for i in 9:await process_frame
	await shot("own_over_%s"%id)
	await wait(1.6)
	check(not r.crowd[1][0].visible and is_equal_approx(r.glow_to,1.),"nobody, and the lamp burns")

func _in_the_hall():
	r.intro.skip() if r.intro.has_method("skip") else null
	while not r.intro.ended or r.t<r.controls_at+.5:await process_frame
	r.seeker.at=Vector2(-7.5,-17.)
	r.seeker.state="done"

func own_laugh(f,own,id:String):
	await _in_the_hall()
	await put(4.2,-2.0,0.)
	await faces(own._mid()-Vector3(0,.2,0))
	await shot("own_laugh_%s_0"%id)
	await begins(f,"laugh")
	var least:=9.
	var most:=-9.
	while r.t-f.at<own.STOPS-.3:
		least=minf(least,r.heads.yaw_[2])
		most=maxf(most,r.heads.yaw_[2])
		await process_frame
	check(most-least>1.2 and how_often("laugh")==1,"they turn from side to side and laugh: %.2f"%(most-least))
	await wait(1.4)
	for i in 5:
		var h:Node3D=r.heads.posts[i]
		var to:Vector3=(r.cam.position-h.global_position)*Vector3(1,0,1)
		check(h.global_basis.z.angle_to(to)<.35,"head %d is turned to him: %.2f"%[i,h.global_basis.z.angle_to(to)])
	await shot("own_laugh_%s_1"%id)
	r.cam.position=Vector3(7.3,r.cam.position.y,-3.0)
	await faces(own._mid()-Vector3(0,.1,0))
	await shot("own_laugh_%s_2"%id)

func own_honk(f,own,_id:String):
	await _in_the_hall()
	await put(0.,-3.,0.)
	await begins(f,"honk")
	check(how_often("honk")==1,"once")
	for q in heard.values():if q[1]=="honk":check(own.off(r.view.global_transform*q[2] if false else q[2])>100. and q[2].distance_to(r.cam.position)<1.5,"right behind him")

func own_balloon(f,own,id:String):
	await _in_the_hall()
	await put(0.,-3.,0.)
	await begins(f,"balloon",20.,func():r.yaw+=.03)
	var p:Vector3=own.toy.position
	check(p.distance_to(r.cam.position)>3.,"it comes from somewhere: %.1f m"%p.distance_to(r.cam.position))
	await faces(p)
	await wait(1.6)
	await shot("own_balloon_%s_0"%id)
	var near:=9.
	var to:float=r.t+20.
	while own.burst_at<0. and r.t<to:
		near=minf(near,own.toy.position.distance_to(r.cam.position))
		if near<1.35 and near>1.30:await shot("own_balloon_%s_1"%id)
		await process_frame
	check(own.burst_at>=0. and how_often("burst")==1,"it bursts, %.2f m from him"%near)
	for i in 6:await process_frame
	await shot("own_balloon_%s_2"%id)
	await wait(1.8)
	r.cam.position.z-=11.5
	for i in 40:
		r.yaw+=.12
		await process_frame
	check(not own.toy.visible,"and what is left of it is gone")

func own_gasp(f,own,_id:String):
	await put(0.,-.4,0.)
	await begins(f,"gasp")
	await wait(1.4)
	var bus:=AudioServer.get_bus_index(r.sound_bus)
	check(how_often("gasp")==2 and (own.calm() or AudioServer.get_bus_volume_db(bus)<-20.),"they draw in their breath, and nobody lets it out: %.0f dB"%AudioServer.get_bus_volume_db(bus))
	await wait(1.6)
	check(is_equal_approx(r.bulb_to,own.bulb_was),"the light is what it was")

func own_sits(f,own,id:String):
	r.phase="notice"
	await put(0.,-.4,PI)
	var was:int=r.taken()
	await begins(f,"sits",9.,func():r.phase="notice")
	var s:Vector2i=own.chosen
	print("SEAT ",s," mine ",r.MINE)
	check(r.taken()==was+1,"somebody sits down behind him, %s"%s)
	await wait(1.)
	await faces(r._seat_at(s)+Vector3(0,.55,0))
	await shot("own_sits_%s_0"%id)
	check(r.seats[s].down>.9,"the seat is down")
	var to:float=r.t+4.
	while not own.sat.is_empty() and r.t<to:await process_frame
	await wait(.25)
	await shot("own_sits_%s_1"%id)
	check(own.sat.is_empty() and r.taken()==was,"and then nobody sits there")

func own_lamps(f,own,id:String):
	r.phase="notice"
	await put(-1.2,-.4,0.)
	await faces(Vector3(-4.,1.95,-1.9))
	await begins(f,"lamps",9.,func():r.phase="notice")
	await wait(1.)
	await shot("own_lamps_%s"%id)
	check(r.cues.all(func(q):return q.k>.8),"three of them are on")
	await wait(4.4)
	check(r.cues[0].to==0. and r.cues[1].to==0. and r.cues[2].to==1.,"two go out, and the last stays")
	await wait(3.4)
	check(r.cues.all(func(q):return q.to==0.),"until nobody waits for it any more")

func own_up(f,own,id:String):
	await _attic_lit()
	await put(0.,-3.2,PI)
	await begins(f,"up")
	check(own.begging.size()>=5,"%d of them, behind him"%own.begging.size())
	await wait(.4)
	var i:int=own.begging[own.begging.size()/2]
	check(r.crowd.who[i].up>.8,"they hold up their arms")
	await faces(r.crowd.face(i))
	await shot("own_up_%s_0"%id)
	r.pitch=-.05
	r.cam.position=Vector3(.05,r.cam.position.y,-1.35 if r.crowd.face(i).z>-2. else -4.9)
	await faces(r.crowd.face(i))
	await shot("own_up_%s_1"%id)
	await wait(.6)
	for q in 4:
		await turns(PI*.5)
		await wait(.8)
	check(own.beg.is_empty() and r.crowd.who[i].up==0.,"and when he has looked away they hang again")

func inside(z:=-2.):
	while r.t<2.:await process_frame
	r.to("fetch")
	for i in 3:r.light(i,true,false)
	await put(0.,z,0.)

func own_settles(f,own,id:String):
	await inside()
	await begins(f,"settles")
	await wait(1.6)
	check(own.dust.emitting or how_often("dust")==1,"dust")
	await shot("own_settles_%s"%id)

func own_leans(f,_own,id:String):
	await inside()
	var was:float=r.gap
	await begins(f,"leans")
	await wait(1.4)
	check(was-r.gap>.05,"nearer: %.2f"%(was-r.gap))
	await shot("own_leans_%s"%id)
	await wait(8.2)
	check(absf(was-r.gap)<.01,"and back")

func own_locked(f,_own,_id:String):
	await begins(f,"locked")
	await wait(3.6)
	check(how_often("close")==1 and how_often("latch")==1,"shut, and locked")

# ---------------------------------------------------------------- spiders

func green():
	while r.t<5.:await process_frame
	r.done_.face=true
	r.falls={}
func at_u(f,u:float):
	while f.at>0. and r.t-f.at<u:await process_frame

func own_leaf(f,own,id:String):
	await green()
	await put(0.,-2.6,0.)
	await begins(f,"leaf")
	await at_u(f,3.5)
	var d:Vector3=own.leaf.position-r.cam.position
	r.yaw=atan2(-d.x,-d.z)
	r.pitch=atan2(d.y,Vector2(d.x,d.z).length())
	await wait(.25)
	await shot("own_leaf_%s_0"%id)
	await wait(.7)
	await shot("own_leaf_%s_1"%id)
	while f.at>0. and own.leaf.rotation.x!=2.9:await process_frame
	r.pitch=-1.
	await wait(.3)
	await shot("own_leaf_%s_2"%id)
	check(own.leaf.visible and own.leaf.position.y<.9,"it lies there, and it is a leaf: %.2f"%own.leaf.position.y)

func own_runs(f,own,id:String):
	await green()
	await put(0.,-1.6,0.,-.12)
	await begins(f,"runs")
	var far:=0.
	var was:Vector2=own.one.at
	var fast:=0.
	var stood:=0.
	var pics:=0
	while f.at>0.:
		await process_frame
		var v:float=(own.one.at-was).length()*30.
		was=own.one.at
		fast=maxf(fast,v)
		if v<.001:stood+=1./30.
		far+=v/30.
		if pics<3 and own.one.speed>.1 and far>[.28,.55,1.25][pics]:
			await shot("own_runs_%s_%d"%[id,pics])
			pics+=1
	check(far>1.6 and fast<1. and stood>.4,"across the floor %.2f m, at most %.2f m a second, stood %.1f s"%[far,fast,stood])

func own_sleeve(f,own,id:String):
	await green()
	r.has_can=true
	await put(0.,-3.2,0.,-.55)
	await wait(1.)
	await begins(f,"sleeve")
	for i in 5:
		await at_u(f,[.30,.75,1.35,2.05,2.4][i])
		await shot("own_sleeve_%s_%d"%[id,i])
	check(own.his.all.visible or f.log_[-1].has("feels"),"it was on his hand")
	while f.at>0. and own.his.all.visible:await process_frame
	check(own.his.at.y>.10,"and went up his sleeve: %.2f"%own.his.at.y)
	r.has_can=false

func own_thread(f,own,id:String):
	await green()
	await put(0.,-2.2,0.,-.06)
	await begins(f,"thread")
	var near:=9.
	for i in 6:
		await at_u(f,[.24,.36,.62,1.3,1.95,2.25][i])
		await shot("own_thread_%s_%d"%[id,i])
		near=minf(near,(own.one.all.global_transform*own.one.body.origin).distance_to(r.cam.global_position))
	check(near>.13 and near<.45,"in front of his face, never nearer than a hand: %.2f"%near)
	# and it can't be walked through
	while f.at>0. and r.t-f.at<3.5:await process_frame
	check(not own.one.all.visible,"gone up again")

# ---------------------------------------------------------------- figures in a shop

func turns(to:float,frames:=14):
	var was:float=r.yaw
	for i in frames:
		r.yaw=was+to*(i+1.)/frames
		r.last_view.y=r.yaw
		await process_frame
func faces(p:Vector3,frames:=14):
	var e:Vector3=p-r.cam.position
	await turns(angle_difference(r.yaw,atan2(-e.x,-e.z)),frames)
	r.pitch=atan2(e.y,Vector2(e.x,e.z).length())
	await wait(.2)

func own_breath(f,own,id:String):
	var q:Dictionary=r.stock[1]
	await put(q.p.position.x+.25,q.p.position.z-1.05,0.)
	await faces(own._chest(q),2)
	await begins(f,"breath")
	var chest:int=q.p._id.spine_03
	var low:=9.
	var top:=-9.
	while f.at>0.:
		var y:Vector3=(own.d.p.bones.global_transform*own.d.p.bones.get_bone_global_pose(chest)).basis.get_euler()
		low=minf(low,y.x)
		top=maxf(top,y.x)
		if r.t-f.at>1. and r.t-f.at<1.04:await shot("own_breath_%s"%id)
		await process_frame
	check(own.d.p.calm==0. and how_often("exhale")==1,"it breathed once: chest %.4f"%(top-low))
	await wait(.3)
	var was:Transform3D=own.d.p.bones.get_bone_global_pose(chest)
	await wait(1.)
	check(was.is_equal_approx(own.d.p.bones.get_bone_global_pose(chest)),"and never again")

func own_part(f,own,id:String):
	await put(-5.1,1.75,-PI*.5)
	await begins(f,"part")
	await wait(1.2)
	check(own.part.visible and how_often("hand_drops")==1,"a hand drops")
	await faces(own.part.position)
	await shot("own_part_%s_0"%id)
	var was:Vector3=own.part.position
	await turns(PI)
	await wait(1.3)
	await faces(was)
	await shot("own_part_%s_1"%id)
	check(own.loose.get("turns",0)==1 and own.part.position.distance_to(was)>.1,"it points now")
	await turns(PI)
	await wait(1.4)
	check(own.loose.is_empty() and not own.part.visible,"and is back on its arm")

func own_topple(f,own,id:String):
	for i in [0,3]:
		f.at=-9.
		var q:Dictionary=r.stock[i]
		var way:Vector3=Vector3.RIGHT if i<3 else Vector3.BACK
		var p:Vector3=q.p.position*Vector3(1,0,1)+way*2.5+(Vector3(0,0,-.75) if i<3 else Vector3(-.55,0,0))
		var stood:Transform3D=q.p.global_transform
		await put(p.x,p.z,atan2(-way.x,-way.z))
		await begins(f,"topple",9.)
		await at_u(f,.75)
		if i==0:await turns(PI*.92,8)
		while f.at>0. and own.fallen.get("down",-9.)<0.:await process_frame
		var hit:float=r.t-f.at
		await faces(own.fallen.was.origin+way*1.2,6)
		await shot("own_topple_%s_%d"%[id,i])
		check(own.fallen.d==q,"the nearest one")
		check(own.way.is_equal_approx(way),"and along the passage, towards him: %s"%own.way)
		check(hit>.5 and hit<1.9 and how_often("topple")>=1,"it falls for %.2f s"%hit)
		var low:=9.
		for b in q.p.bones.get_bone_count():low=minf(low,(q.p.bones.global_transform*q.p.bones.get_bone_global_pose(b)).origin.y)
		check(low>-.02,"and lies on the floor, not in it: %.3f"%low)
		while f.at>0.:await process_frame
		await faces(q.p.head(),6)
		await shot("own_topple_%s_%d_head"%[id,i])
		await wait(.4)
		await turns(PI)
		await wait(1.3)
		check(own.fallen.is_empty() and q.p.global_transform.is_equal_approx(stood),"when he looks again it stands there")

# F032: June's dolls
func _attic_lit():
	if r.phase=="dark":
		r.place.bulb.to=1.
		r.to("chore")
		await wait(.6)

func own_winks(f,own,id:String):
	await _attic_lit()
	var i:=32
	await put(.17,-4.75,0.)
	await faces(r.crowd.face(i),4)
	await begins(f,"winks")
	check(own.who>=0,"one that he looks at: %d"%own.who)
	var shut_:=false
	i=own.who
	while f.at>0.:
		if r.crowd.who[i].shut>.9 and not shut_:
			shut_=true
			await shot("own_winks_%s"%id)
		await process_frame
	check(shut_ and r.crowd.who[i].shut<.1,"it shuts its eyes, and opens them")

func own_mama(f,own,id:String):
	await _attic_lit()
	await put(-.2,-3.0,0.)
	await begins(f,"mama")
	check(how_often("mama")==1 and own.off(r.crowd.face(own.who))>90.,"behind him one of them says it")
	await faces(r.crowd.face(own.who),8)
	await wait(.2)
	await shot("own_mama_%s"%id)
	check(own.off(r.crowd.face(own.who))<8.,"there she stands")

func own_shelf(f,own,id:String):
	await _attic_lit()
	for i in r.put_n+1 if r.put_n==0 else 0:
		r._box(i).transform=Transform3D(Basis(Vector3.UP,r.Attic.PLACES[i][1]),r.Attic.PLACES[i][0])
		r.put_n+=1
	r._solids()
	await put(-.1,-3.6,0.)
	await begins(f,"shelf")
	var i:int=own.who
	await wait(.6)
	await faces(r.crowd.who[i].p+Vector3(.2,.1,0),8)
	await shot("own_shelf_%s"%id)
	check(own.fallen==i and how_often("falls")==1 and r.crowd.who[i].lie!=0.,"one of them lies on the floor")
	while f.at>0.:await process_frame
	await wait(3.)
	await turns(PI)
	await wait(6.5)
	check(own.fallen<0 and r.crowd.at_home(i),"and stands on her shelf again when he has looked away")

# ---------------------------------------------------------------- sounds

func own_dog(f,_own,_id:String):
	await knocked()
	await begins(f,"dog")
	await wait(4.6)
	var w:=times("bark")
	check(w.size()==6 and absf((w[4]-w[3])-.36)<.07 and absf((w[2]-w[1])-.62)<.07,"it barks what he knocked: %s"%[w])
func knocked():
	r.round_=1
	r.beat.assign([0.,.36,.98])
	r.to("wall")
	r.since=r.t-3.
func own_pipes(f,_own,_id:String):
	await knocked()
	await begins(f,"pipes")
	while f.at>0.:await process_frame
	var w:=times("rung")
	check(w.size()==9,"three times through the house: %d"%w.size())
	check(f.log_[-1].has("over him"),"and the last time over his head")
func own_nothing(f,_own,_id:String):
	await knocked()
	await begins(f,"nothing")
	await wait(1.9)
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(r.sound_bus))<-30.,"nothing can be heard")
	await wait(.6)
	check(how_often("slam")==1,"then it comes")

# ---------------------------------------------------------------- heights

## Up on the deck, his hook on the first wire, on his way out.
func deck_():
	r.phase="deck"
	r.since=r.t
	r.on=0
	for q in ["three","first_truck","holds_it","whose"]:r.done_[q]=true
	r.cam.position=Vector3(89.6,r.eye,-10.)
	r.yaw=PI*.5
	r.pitch=-.22
	r.controls_at=0.
	for i in 4:await process_frame

func own_nut(f,own,id:String):
	await deck_()
	r.pitch=-.45
	await begins(f,"nut")
	await at_u(f,.7)
	check(own.nut.visible and own.nut.position.y>.0 and own.nut.position.y<.03,"it rolls on the grating, %.3f"%own.nut.position.y)
	await shot("own_nut_%s"%id)
	await at_u(f,1.75)
	check(own.nut.position.y<-.15 and own.nut.position.z<-10.37,"and over the edge")
	await shot("own_nut2_%s"%id)
	check(how_often("clink0")==0,"it has not landed yet")
	await at_u(f,3.7)
	check(not own.nut.visible and how_often("clink0")==1,"now it has")
	var fell_:float=times("clink0")[0]-f.at if f.at>0. else 0.
	check(fell_>3.3 and fell_<3.7,"after %.2f s"%fell_)

func own_gives(f,own,id:String):
	await deck_()
	hold(KEY_W,true)
	await wait(.6)
	await begins(f,"gives")
	await at_u(f,.2)
	var gentle_:bool=own.calm()
	check(own.low>.02 or gentle_,"the floor goes down, %.3f"%own.low)
	await shot("own_gives_%s"%id)
	hold(KEY_W,false)
	await at_u(f,3.1)
	check(own.low<.002,"and is where it was")

func own_crow(f,own,id:String):
	await deck_()
	await begins(f,"crow")
	var near:=9.
	for i in 14:
		near=minf(near,own.bird.global_position.distance_to(r.cam.global_position))
		if i in [4,7,9,11,13]:await shot("own_crow%d_%s"%[i,id])
		await process_frame
	check(near>.30 and near<.85,"past his face, %.2f m"%near)
	check(own.bird.position.y>-1.,"and out")
	await at_u(f,2.)
	check(not own.bird.visible,"gone")
