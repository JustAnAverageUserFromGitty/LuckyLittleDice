extends "res://tests/scopo_play.gd"
## Somebody plays F051 with the real keys, and knows what he does.   -s tests/stairs_play.gd -- good|bad|stand|flee [gentle] [shots] [film]
##   good   always right: five floors, the locked door, the run, he turns round, the door
##   bad    wrong three times first: passes by what has changed, turns back from what has not
##   stand  stands still until he is caught, and then plays on
##   flee   runs and never turns round
const EXPECT:={"good":true,"bad":true,"stand":true,"flee":true}
var how:="good"
var gaps:=[]
func _process(_dt:float)->bool:return false

func walk_(to:float,fast:=false):
	var P=r.Place
	var p:Vector3=P.on_path(to)
	var d:Vector3=p-r.cam.position
	r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.22)
	r.pitch=lerpf(r.pitch,-.12,.1)
	var on:bool=absf(angle_difference(r.yaw,atan2(-d.x,-d.z)))<.7
	hold(KEY_W,on)
	hold(KEY_SHIFT,fast and on)
func still_():
	hold(KEY_W,false)
	hold(KEY_SHIFT,false)

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	for k in EXPECT:if args.has(k):how=k
	var soft:bool=args.has("gentle")
	if soft:m.menus.flashes_ok=false
	seed(hash(how))
	check(m.fears.open_room("F051",true),"opens")
	r=m.meta.hall
	r.ear.seed=hash(how)+(args.size())
	while not r.visible:await process_frame
	while r.t<r.controls_at+.3:await process_frame
	check(r.soft==soft,"gentle or not")
	var wrong:=3 if how=="bad" else 0
	var stand_until:=60. if how=="stand" else 0.
	var last:=[0,5]
	var t0:float=r.t
	var look_:=0.
	var shot_at:=0.
	var over:=r.t+330. as float
	while alive() and not r.opening:
		check(r.t<over,"not for ever: stage %s number %d at %.2f"%[r.stage,r.number,r.at_])
		await process_frame
		if not alive():break
		if not args.has("film") and not args.has("shots"):RenderingServer.render_loop_enabled=Engine.get_process_frames()%10==0
		if [r.floors_,r.number,r.stage,r.caught_n]!=last:
			last=[r.floors_,r.number,r.stage,r.caught_n]
			print("PLAY %.0f:%s %d %s gap %.2f"%[r.t-t0,r.stage,r.number,r.change if r.change!="" else "-",r.at_-r.w])
			look_=0.
		if r.stage=="count":gaps.append(r.at_-r.w)
		if r.t>shot_at and args.has("film"):
			shot_at=r.t+.5
			await shot("f%03d_%s"%[int((r.t-t0)*2),r.stage])
		check(r.cam.position.is_finite() and absf(r.cam.position.y-r.eye-r.Place.low(r.at_))<1.2,"he is on the stairs: %.2f at %.2f"%[r.cam.position.y,r.at_])
		if not r.held_at.is_empty():
			still_()
			if r.stage=="face" and r.held_at.has("look"):r.yaw+=.02*sin(r.t*1.7)
			continue
		if r.offered=="Open the door":
			still_()
			if r.stage in ["nought","open"]:key(KEY_E)
			continue
		if stand_until>0.:
			still_()
			if r.caught_n>0:
				stand_until=0.
				continue
			elif r.t-t0<3.:walk_(r.at_+.08)
			check(r.t-t0<stand_until,"whoever stands about is caught up with")
			continue
		match r.stage:
			"first":walk_(r.at_+.08)
			"count":
				# He looks at everything on the landing before he decides.
				var back:bool=r.change!=""
				if wrong>0:back=not back
				if r.floors_>=1 and wrong>0 and r.misses>=3-wrong+1:wrong-=1
				if r.at_>.36 and look_<1.4:
					look_+=1./30.
					still_()
					r.yaw=lerp_angle(r.yaw,.0,.1)
				else:walk_(r.at_+(.08 if not back or r.deepest<.36 else -.08))
			"nought":walk_(0.) if absf(r.at_)>.02 or r.cam.position.z>.2 else _to_door()
			"run":
				if r.ran<2 or how=="flee":walk_(r.at_+.08,true)
				else:
					still_()
					var p:Vector3=r.Place.on_path(r.at_-.12)-r.cam.position
					r.yaw=lerp_angle(r.yaw,atan2(-p.x,-p.z),.25)
			"open":
				if absf(r.at_)<.05:_to_door()
				else:walk_(r.at_+(.08 if r.at_>.35 or r.at_<0. else -.08))
	still_()
	RenderingServer.render_loop_enabled=true
	gaps.sort()
	if not gaps.is_empty():print("GAP least %.2f middle %.2f"%[gaps[0],gaps[gaps.size()/2]])
	print("TOOK %.0f s, %d floors, %d wrong, caught %d, ran past %d, hits %d"%[r.t-t0,r.floors_,r.misses,r.caught_n,r.ran,r.shock.struck])
	if how=="good":check(r.misses==0 and r.floors_==5,"five right ones are enough")
	if how=="bad":check(r.misses==3,"three wrong ones: %d"%r.misses)
	if how=="stand" and not soft:check(r.caught_n>=1,"caught")
	if how=="flee" and not soft:check(r.ran_out>=1,"running is no use")
	var to_:float=r.t+30.
	while alive() and r.t<to_:
		await process_frame
		if alive() and args.has("film") and r.t>shot_at:
			shot_at=r.t+.4
			await shot("g%.1f"%r.went)
	check(not alive(),"and it ends")
	print("PASS stairs play ",how)
	quit()

func _to_door():
	still_()
	r.yaw=lerp_angle(r.yaw,PI,.2)
