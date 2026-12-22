extends "res://tests/hall_fears_play.gd"
## The hand that has his foot, and nothing before it: -s tests/held_sheet.gd -- F071 [shots] [film] [side] [speed]
## Puts him under the shelves and pictures it every quarter of a second. Fails if a finger of the hand that holds him is in his leg or not on it.
func wall():
	due=1
	await until(func():return r.phase=="timer",8.,"control")
	r.wreck.show()
	r.wreck.position.y=0.
	r.spill.hide()
	r.fell=9.5
	r.gap=1.4
	r.gap_to=1.4
	r._set_gap()
	r.light(0,false,false)
	r.light(1,false,false)
	r.light(2,true,false)
	r.cam.position=Vector3(0,r.eye,-5.35)
	r.yaw=PI
	r.to("back")
	hold(KEY_W,true)
	await until(func():return r.tugged>=0.,20.,"the pull")
	hold(KEY_W,false)
	var next:=0.
	var worst:=0.
	var off:=0.
	var took:=[]
	var last:=0
	if args.has("speed"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps=0
	while alive() and r.tugged>=0.:
		var u:float=r.tugged
		var now:=Time.get_ticks_usec()
		if u>1.5 and last>0:took.append((now-last)/1000.)
		last=now
		if args.has("side"):
			r.cam.position=r.held.to_global(Vector3(-.75,.45,-.95))
			r.cam.look_at(r.held.to_global(r.held.ankle+Vector3(0,.03,.08)))
		if u>1.5 and u<5.:
			var h=r.held.a
			var axis:Vector3=(r.held.knee-r.held.ankle).normalized()
			for f in 4:
				var near:=9.
				var c:Array=h.chain(h.transform,f,h.bend[f],h.out[f])
				for k in 3:for i in 7:near=minf(near,((c[0][k] as Vector3).lerp(c[0][k+1],i/6.)-r.held.ankle).slide(axis).length()-r.held.THICK)
				worst=minf(worst,near)
				if h.lifts[f]<.02:off=maxf(off,near)
		if u>=next and not args.has("speed"):
			await shot("held%.2f"%u)
			next+=.25
		await process_frame
	took.sort()
	if args.has("speed"):print("SPEED held fps ",roundi(1000./took[took.size()/2])," median, worst1% ",snappedf(took[int(took.size()*.99)],.1)," ms")
	print("GRIP deepest ",snappedf(worst,.0001)," farthest ",snappedf(off,.0001))
	check(worst>-.004,"a finger goes into his leg: %s"%worst)
	check(off<.022,"a finger that holds him is off him: %s"%off)
	check(r.tugged<0. and absf(r.cam.position.x-r.tug_x)<.05,"he is back where he was")
	print("PASS held")
	quit()
