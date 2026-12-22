extends "res://tests/house_play.gd"
var mode:String=OS.get_cmdline_user_args()[0]
## Fixed-step. Render initial frames, avoid drawing thousands of unseen frames.
var start_ms:=0

func run():
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.seen_shop=true
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.clock.focused=true
	m.campaign.configure(true)
	RenderingServer.render_loop_enabled=false
	start_ms=Time.get_ticks_msec()
	if mode=="full":
		print("REOPEN ",m.campaign.report().outcomes," at ",m.campaign.report().campaign_seconds)
		await preload("res://tests/campaign_route.gd").drive(self,m,self)
		assert(m.campaign.export_report())
		assert(m.morph.wounds()>0)
		for id in m.campaign.ROUTES:assert(m.campaign.data().resolved.get(id)=="completed")
	else:
		m.hz.answers.merge({"group_photo":true,"fake_end":true},true)
		m.hz.meta.append_array(["admitted","fakeend","devlog"])
		m.campaign.sync()
		for id in m.campaign.ROUTES:
			if mode!="all" and mode!=id:
				m.campaign.data().resolved[id]="skipped"
				continue
			m.phase="shop" if id=="M008" else "play"
			m.bubble_lbl.visible_characters=-1
			m.campaign.manual=true
			m.campaign.opportunity()
			assert(m.campaign.pending==id)
			await visit(id)
			if m.fears.active:m.fears.abort()
	print("RESULT ",m.campaign.data().resolved," wall ",(Time.get_ticks_msec()-start_ms)*.001," game ",m.campaign.report().campaign_seconds)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

func visit(id:String):
	var prior:=board()
	var at:=Time.get_ticks_msec()
	m.menus.marco_echo_test="echo" in OS.get_cmdline_user_args()
	m.meta._answer(0)
	r=m.campaign.scene_node
	assert(is_instance_valid(r))
	print("START ",id)
	await process_frame
	RenderingServer.force_draw()
	await process_frame
	while not r.visible:
		RenderingServer.force_draw()
		await process_frame
	print("READY ",id)
	if id=="F001":
		m.menus.flashes_ok=false
		assert(r._walk_motion()==0.)
		m.menus.flashes_ok=true
		assert(r._walk_motion()==1.)
	m.clock.focused=true
	if "unfocused" in r:r._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	match id:
		"F001":await workshop()
		"MARCO":await arcade()
		"M008":await swim()
		"F095":
			r.done.connect(func(v):result=str(v))
			await play_house(prior)
		"F014":await shaft()
	for i in 1600:
		if not is_instance_valid(r):break
		await process_frame
	print("END ",id," ",m.campaign.data().resolved," seconds ",m.campaign.data().spent.get(id)," wall ",(Time.get_ticks_msec()-at)*.001)
	if id=="MARCO" and m.campaign.data().log.back()[2]=="caught":
		assert(not is_instance_valid(r) and board()==prior and m.campaign.data().starts.MARCO<8)
		print("CAUGHT retry")
		return
	assert(not is_instance_valid(r) and m.campaign.data().resolved.get(id)=="completed")
	if id=="F001":
		var expected:Array=str_to_var(prior)
		assert(m.fears.active.id=="F001" and m.fears._goal_before==expected[3])
		expected[3]=maxi(10,roundi(expected[3]*m.fears.active.goal_scale()/10.)*10)
		assert(str_to_var(board())==expected)
	else:assert(board()==prior)

func frames(count:int):
	for i in count:await process_frame

func face(point:Vector3):
	var delta:Vector3=point-r.cam.position
	r.yaw=atan2(-delta.x,-delta.z)
	r.pitch=clampf(atan2(delta.y,Vector2(delta.x,delta.z).length()),-1.0,1.)
	await frames(8)

func walk_to(x:float,z:float):
	for i in 900:
		if not is_instance_valid(r):break
		var diff:=Vector2(x-r.cam.position.x,z-r.cam.position.z)
		if diff.length()<.15:break
		var stop:bool="warning" in r and r.warning>=0 and r.warning<3.65
		r.yaw=atan2(-diff.x,-diff.y)
		hold(KEY_W,not stop)
		Input.flush_buffered_events()
		await process_frame
	hold(KEY_W,false)
	Input.flush_buffered_events()
	if not alive():return
	assert(Vector2(x-r.cam.position.x,z-r.cam.position.z).length()<.25,"walk to %s at %s"%[Vector2(x,z),r.cam.position])

func workshop():
	while r.t<r.INTRO_END+.3:await process_frame
	for item in [[0,-5.4,"light"],[0,-11.2,"page"],[-2.95,-8.75,"breaker"],[0,-10,""],[0,-19.8,"pin"],[0,-19.8,"water"],[0,-1.1,"desk"]]:
		await walk_to(item[0],item[1])
		if item[2]=="":continue
		print("JOB ",item[2])
		if r.chores.SPOT.has(item[2]):await face(r.chores.SPOT[item[2]])
		for j in 300:
			if r.chores.reach()==item[2]:break
			await process_frame
		assert(r.chores.reach()==item[2])
		key(KEY_E)
		await frames(5)
		while r.sip>=0:await process_frame

func arcade():
	while not r.intro.ended or r.t<r.controls_at:await process_frame
	if r.echo_mode:
		for z in [-1.,-5.9]:
			await walk_to(0,z)
			key(KEY_M)
			await frames(36)
			assert(r.echo_until>r.t)
			await face(Vector3(r.echo_point.x,1.55,r.echo_point.y))
			key(KEY_E)
			await frames(10)
		await walk_to(0,-1.)
	else:
		for pair in [[0,-2],[-7.7,-2],[-7.7,-3.6],[-7.7,-15.9],[0,-16.6],[7.7,-16.6],[7.7,-11.8],[7.7,-2],[0,-1.4]]:
			await walk_to(pair[0],pair[1])
			if not alive() or r.taken>=0:return
			for task in r.tasks.list:
				if not task.done and r.cam.position.distance_to(task.at)<1.45:
					await face(task.at)
					if not alive() or r.taken>=0:return
					key(KEY_E)
					await frames(4)
	assert(r._at_door())
	key(KEY_E)

func swim():
	if "intro" not in OS.get_cmdline_user_args():
		key(KEY_ESCAPE)
		r.sequence.skip()
	for frame in 5200:
		if r.take==null and not r.settling:break
		if r.unfocused:r._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		if frame%600==0:print("opening ",r.sequence.time," ",r.sequence.held)
		await process_frame
	for i in 36000:
		if r.scene!="Dive":break
		var here:Vector3=r.cam.position
		if not r.collected:
			var goal:Vector3=r.line_at(r.line_progress(here)+4.)
			var diff:=goal-here
			r.yaw=atan2(-diff.x,-diff.z)
			r.pitch=0.
			r.autopilot=Vector3(0,diff.y,-Vector2(diff.x,diff.z).length())
			if here.distance_to(r.DROP)<2.15:
				r.autopilot=Vector3.ZERO
				key(KEY_E)
		elif here.distance_to(r.BOAT)<3.2:key(KEY_E)
		if r.unfocused:r._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		if i%1200==0:print("swim ",i," ",here," ",r.reached)
		await process_frame
	assert(r.collected and r.scene=="Ending")

func shaft():
	while r.t<r.controls_at+2.6:await process_frame
	await walk_to(1.05,-2.95)
	var below:=Vector3(2.9,-9,-3)
	await face(below)
	r.pitch=-1.
	var prev:=-1
	for i in 10000:
		if not is_instance_valid(r) or r.stage>=r.LOST:return
		if r.stage==r.LOOK and r.meet<0:
			r.yaw=-PI/2
			r.pitch=-1.
			if i%500==0:print("gaze ",r.cam.position," ",r.gaze," ",r.saw_at)
		if r.stage!=prev:
			prev=r.stage
			print("SHAFT ",prev)
			match prev:
				r.BOLT,r.BOLT2:
					await walk_to(1.05,-2.95)
					await face(r.TIN)
				r.SOUND1,r.SOUND2,r.SOUND3:
					await walk_to(1.05,-2.95)
					await face(r.WINCH+Vector3(-.05,.95,-.3))
				r.WRITE1,r.WRITE2:
					await walk_to(.6,-3.3)
					await face(r.PAGE)
		if r.offered!="" and r.job.is_empty():
			if r.offered=="Brake":
				if r.landed:
					await frames(33)
					key(KEY_E)
					await face(r.WINCH+Vector3(0,1.1,-.3))
			else:
				var action:String=r.offered
				print("ACTION ",action)
				key(KEY_E)
				await frames(12)
				if action=="Write it down":
					await frames(150)
					await walk_to(1.05,-2.95)
					await face(r.WINCH+Vector3(-.2,.8,-.3))
				elif action=="Let the line down":
					await face(below)
					r.pitch=-1.
		await process_frame
	assert(false,"shaft stuck")
