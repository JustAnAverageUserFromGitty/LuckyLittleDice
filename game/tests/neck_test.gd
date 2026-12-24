extends SceneTree
## His neck (rooms/room.gd): upright he may turn as far as he likes, with his head down only as far as a chin goes.
##   -s tests/neck_test.gd -- F014|F013|F042|SCOPO...
var m
var r
var bad:=0
func _init():_run.call_deferred()
func check(ok:bool,what:String):
	print("ok   " if ok else "FAIL ",what)
	if not ok:bad+=1
func wait(s:float):
	var to:float=r.t+s
	while is_instance_valid(r) and r.t<to:await process_frame
func mouse(x:float,y:float,times:=1):
	for i in times:
		var e:=InputEventMouseMotion.new()
		e.screen_relative=Vector2(x,y)
		e.relative=e.screen_relative
		r._input(e)
		await process_frame
func _run():
	var id:String=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room(id,true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<r.controls_at+.3:await process_frame
	if "meet" in r:r.saw_at=-9999.
	if id=="F013":
		r.height=1.30
		while r.phase!="deck":await process_frame
		r.on=0
	if id=="F014":
		r.cam.position=Vector3(1.05,r.eye,-2.95)
		r.stand=r.cam.position
		r.yaw=-PI*.5
	await wait(.4)
	if id=="ROUTE9":
		# He sits at the table. The room holds him back, and that must not take his chest along: he can still look to both sides.
		await mouse(0,60,14)
		var ends:=[]
		for way in [-1.,1.,-1.]:
			await mouse(-60.*way,0,80)
			await wait(.1)
			ends.append(snappedf(angle_difference(-PI*.5,r.yaw),.01))
		check(ends[0]<-.55 and ends[1]>.55 and absf(ends[2]-ends[0])<.05,"seated, to both sides and back: %s"%[ends])
		print("PASS neck " if bad==0 else "FAIL neck ",id)
		quit(bad)
		return
	# upright: all the way round, and further
	r.pitch=0.
	var a:float=r.yaw
	await mouse(-60,0,60)
	check(r.yaw-a>TAU,"upright he turns right round: %.2f"%(r.yaw-a))
	r.yaw=a
	await mouse(0,60,14)
	await wait(.3)
	var down:float=r.pitch+r.lean
	check(down<-1.0,"his head is down: %.2f"%down)
	for way in [-1.,1.]:
		a=r.chest_at()
		await mouse(-60.*way,0,80)
		var far:float=(r.yaw-r.chest_at())*way
		check(far<=r.NECK+.001 and far>.6,"to one side, as far as a chin goes: %.0f degrees"%rad_to_deg(far))
		check(absf(angle_difference(a,r.chest_at()))<.1,"his chest stays where it was: %.2f"%angle_difference(a,r.chest_at()))
		var top:Vector3=r.cam.global_basis.y                 # straight down, the top of the picture says which way he is turned
		var seen:float=absf(angle_difference(atan2(-top.x,-top.z),r.yaw))
		check(seen<.35,"and the picture with it: %.2f"%seen)
	# up and down is still free, and looking up lets him go
	var y:float=r.yaw
	await mouse(0,-60,10)
	check(r.pitch>-.2,"up again: %.2f"%r.pitch)
	await mouse(-60,0,30)
	check(r.yaw-y>3.,"and round: %.2f"%(r.yaw-y))
	print("PASS neck " if bad==0 else "FAIL neck ",id)
	quit(bad)
