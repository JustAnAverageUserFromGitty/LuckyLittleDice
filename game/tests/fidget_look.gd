extends "res://tests/people_look.gd"
## Every fidget as a row of pictures, standing and sitting, and in numbers: does the hand arrive, does it come off again, does
## nothing jump.  -s tests/fidget_look.gd -- shots x
const Fidgets:=preload("res://scripts/rooms/fidgets.gd")
func _initialize():
	root.size=Vector2i(1280,720)
	await process_frame
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("b9c4c8")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color.WHITE
	env.ambient_light_energy=.6
	cam.environment=env
	root.add_child(cam)
	var sun:=DirectionalLight3D.new()
	sun.rotation=Vector3(-.8,.5,0)
	root.add_child(sun)
	var bad:=0
	for pose in ["stand","chair"]:
		var all:=[]
		var kinds:=["neck","arm","watch","breath"]+(["knee"] if pose=="chair" else [])
		for i in kinds.size():
			var p=People.new()
			root.add_child(p)
			p.make(["man_shirt","woman_blouse","man_tee","woman_scrubs","man_gown"][i],{"seed":i})
			p.position=Vector3(i*1.05,0,0)
			if pose=="chair":p.sit("chair",Vector3(i*1.05,.50,0),0.)
			var f=Fidgets.new(p,i,{"kinds":[kinds[i]]})
			f.next=.8
			all.append([p,f,{"most":0.,"near":9.,"was":{}}])
		for frame in 60*9:
			for q in all:
				q[1].step(1./60.,true)
				q[0].step(1./60.)
				q[1].after()
				var s:int=q[1].side
				var b:Skeleton3D=q[0].bones
				for n in ["hand_l","hand_r","lowerarm_l","lowerarm_r"]:
					var at:Vector3=b.get_bone_global_pose(q[0]._id[n]).origin
					if q[2].was.has(n) and frame>20:
						var fast:=at.distance_to(q[2].was[n])
						if fast>q[2].most:q[2].at="%s frame %d w %.2f"%[n,frame,q[1].w]
						q[2].most=maxf(q[2].most,fast)
					q[2].was[n]=at
				if q[1].kind in ["neck","arm"] and q[1].w>.98:
					var mine:=b.get_bone_global_pose(q[0]._id["middle_01_"+("l" if s>0 else "r")]).origin
					var goal:=b.get_bone_global_pose(q[0]._id.neck_01).origin.lerp(b.get_bone_global_pose(q[0]._id.Head).origin,.45) if q[1].kind=="neck" else b.get_bone_global_pose(q[0]._id["lowerarm_"+("r" if s>0 else "l")]).origin.lerp(b.get_bone_global_pose(q[0]._id["hand_"+("r" if s>0 else "l")]).origin,.30)
					q[2].near=minf(q[2].near,mine.distance_to(goal))
			if frame in [70,110,150]:
				aim(Vector3(2.,1.45 if pose=="stand" else 1.2,3.6),Vector3(2.,1.05 if pose=="stand" else .75,0),42.)
				await shot("%s_%d"%[pose,frame])
				aim(Vector3(4.6,1.6,-2.9),Vector3(1.7,1.0 if pose=="stand" else .75,0),42.)
				if frame==150:await shot("%s_back"%pose)
		for q in all:
			var f=q[1]
			var name_:String=f.last
			print("FIDGET %s %-6s times %s  fastest %.1f m/s  nearest %.3f m  %s"%[pose,name_,f.count,q[2].most*60.,q[2].near,q[2].get("at","")])
			if q[2].most*60.>3.4 or f.count.is_empty():bad+=1
			if name_ in ["neck","arm"] and q[2].near>.15:bad+=1
			q[0].queue_free()
	# somebody looks: it stops where it is, then goes down, and leaves nothing behind
	var p=People.new()
	root.add_child(p)
	p.make("man_shirt",{"seed":3})
	var f=Fidgets.new(p,3,{"kinds":["neck"]})
	f.next=.1
	for i in 100:
		f.step(1./60.)
		p.step(1./60.)
		f.after()
	var held:float=f.w
	for i in 40:
		f.step(1./60.,false)
		p.step(1./60.)
		f.after()
	var still:bool=is_equal_approx(f.w,held)
	for i in 240:
		f.step(1./60.,false)
		p.step(1./60.)
		f.after()
	print("FIDGET noticed: held still %s, done %s, back %s, head %s, hands %d"%[still,not f.busy(),p.lean,p.nod,p.hands.size()])
	if not still or f.busy() or p.lean.length()>.001 or p.nod.length()>.001 or not p.hands.is_empty():bad+=1
	print("PASS fidgets" if bad==0 else "FAIL fidgets %d"%bad)
	quit(bad)
