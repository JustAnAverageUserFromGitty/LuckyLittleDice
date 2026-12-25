extends "res://tests/scopo_play.gd"
## Somebody plays F051 with the real keys, and knows what he does.   -s tests/stairs_play.gd -- good|stand|flee|slow [gentle] [shots]
##   good   down as fast as he can, every job, the locked door, the run, he turns round, the door
##   stand  stands still once somebody is after him, until he is caught, and then plays on
##   flee   at the end he runs and never turns round
##   slow   walks, and takes his time before each job
const EXPECT:={"good":true,"stand":true,"flee":true,"slow":true}
var how:="good"
var gaps:=[]
var soft:=false
func _process(_dt:float)->bool:return false

func walk_(to:float,fast:=false):
	var P=r.Place
	var p:Vector3=P.on_path(to)
	# To the gate he goes on the side where it opens.
	if fmod(to+1.,1.)>.50 and fmod(to+1.,1.)<.63:p.x=maxf(p.x,.85)
	var d:Vector3=p-r.cam.position
	r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.22)
	r.pitch=lerpf(r.pitch,-.12,.1)
	var on:bool=absf(angle_difference(r.yaw,atan2(-d.x,-d.z)))<.7
	hold(KEY_W,on)
	hold(KEY_SHIFT,fast and on)
func still_():
	hold(KEY_W,false)
	hold(KEY_SHIFT,false)

## What he does at a gate, and pictures of it.
func _job(id:String):
	still_()
	var from:float=r.t
	key(KEY_E)
	await process_frame
	check(not r.job.is_empty(),id+" begins")
	var next:=.30
	var ends:=8. if id=="Shut it" else 1.
	while alive() and (not r.job.is_empty() or id=="Shut it" and r.t-from<1.) and r.t-from<ends+7.:
		if args.has("shots") and r.t-from>=next:
			next+=.32 if id in ["Draw the bolt","Shut it"] else .24
			await shot("n%d_%s_%03d"%[r.number,id.replace(" ","_"),int((r.t-from)*100)])
		else:await process_frame
	check(r.job.is_empty(),id+" ends")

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
	soft=args.has("gentle")
	if soft:m.menus.flashes_ok=false
	seed(hash(how))
	check(m.fears.open_room("F051",true),"opens")
	r=m.meta.hall
	r.ear.seed=hash(how)+(args.size())
	while not r.visible:await process_frame
	while r.t<r.controls_at+.3:await process_frame
	check(r.soft==soft,"gentle or not")
	var stood:=false
	var last:=[0,5]
	var t0:float=r.t
	var wait_:=0.
	var over:=r.t+260. as float
	var shot_n:=-1
	while alive() and not r.opening:
		check(r.t<over,"not for ever: stage %s number %d at %.2f"%[r.stage,r.number,r.at_])
		await process_frame
		if not alive():break
		if not args.has("shots"):RenderingServer.render_loop_enabled=Engine.get_process_frames()%10==0
		if [r.floors_,r.number,r.stage,r.caught_n]!=last:
			last=[r.floors_,r.number,r.stage,r.caught_n]
			print("PLAY %.0f:%s %d gap %.2f"%[r.t-t0,r.stage,r.number,r.at_-r.w])
		if r.stage=="count" and r.after>0.:gaps.append(r.at_-r.w)
		check(r.cam.position.is_finite() and absf(r.cam.position.y-r.eye-r.Place.low(r.at_))<1.2,"he is on the stairs: %.2f at %.2f"%[r.cam.position.y,r.at_])
		if args.has("shots") and int(r.t*1.4)!=shot_n and (r.eyes_shot() if r.has_method("eyes_shot") else r.shock.eyes_for>0. or r.down.dark or r.at_>.46 and r.at_<.5 or r.at_>.70 and r.at_<.8):
			shot_n=int(r.t*1.4)
			await shot("n%d_way_%03d"%[r.number,int(r.at_*100)])
			continue
		if not r.held_at.is_empty():
			still_()
			if r.stage=="face" and r.held_at.has("look"):r.yaw+=.02*sin(r.t*1.7)
			continue
		if r.offered=="Open the door":
			still_()
			if r.stage in ["nought","open"]:key(KEY_E)
			continue
		if how=="stand" and not stood and r.after>0. and r.t-r.after>4.:
			still_()
			if r.caught_n>0:stood=true
			check(r.t-r.after<40.,"whoever stands about is caught up with")
			continue
		if r.offered!="":
			still_()
			wait_+=1./30.
			if wait_>(.05 if how!="slow" else .6):
				wait_=0.
				await _job(r.offered)
			continue
		match r.stage:
			"first","count":
				var gate:Dictionary=r.down.gates[1]
				if gate.kind=="shut" and gate.a>1. and r.down.bars_at<0. and r.at_>.66 and r.at_<.8 and not soft:still_()
				elif r.at_>.54 and r.at_<.60 and gate.a<.96:walk_(.575)
				else:walk_(r.at_+.08,how!="slow")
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
	print("TOOK %.0f s, %d floors, caught %d, ran past %d, hits %d"%[r.t-t0,r.floors_,r.caught_n,r.ran,r.shock.struck])
	if how=="good":check(r.caught_n==0,"whoever keeps going is not caught")
	if how=="stand" and not soft:check(r.caught_n>=1,"caught")
	if how=="flee" and not soft:check(r.ran_out>=1,"running is no use")
	var to_:float=r.t+30.
	while alive() and r.t<to_:await process_frame
	check(not alive(),"and it ends")
	print("PASS stairs play ",how)
	quit()

func _to_door():
	still_()
	r.yaw=lerp_angle(r.yaw,PI,.2)
