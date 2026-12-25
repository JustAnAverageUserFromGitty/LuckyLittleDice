extends "res://tests/f013_play.gd"
## His feet from his own eyes, with the real keys: every way he can go, looking down. They point where he looks, never like \ /.
##   -s tests/feet_down.gd -- feet [shots]
var worst:={}
func play():
	await until(func():return r.t>.5,20,"the start")
	r.done_.merge({"face":true})
	on_bridge(3.)
	r.to("path")
	var ways:=[["ahead",[KEY_W]],["right",[KEY_D]],["left",[KEY_A]],["slant_r",[KEY_W,KEY_D]],["slant_l",[KEY_W,KEY_A]],["back",[KEY_S]],["back_r",[KEY_S,KEY_D]]]
	for w in ways:
		put(Vector3({"right":-.9,"left":.9,"slant_r":-.9,"slant_l":.9,"back_r":-.9}.get(w[0],0.),1.62,6. if w[0]!="back" else 4.),Vector3(0,0,0))
		r.yaw=0.
		r.pitch=-1.12
		await wait(.6)
		for k in w[1]:hold(k,true)
		await wait(.35)
		var most:=0.
		var close:=9.
		var n:=0
		var until_:float=r.t+.95
		while r.t<until_:
			await process_frame
			r.pitch=-1.12
			var man=r.figure_below.man
			for i in 2:
				var f=man.feet[i]
				most=maxf(most,absf(angle_difference(f.yaw,r.yaw)))
				# and the shoe as it is seen: 21 degrees of it are in the model, on its own side
				var way_:Vector3=man.global_basis*man._spun(["LeftFoot","RightFoot"][i])*Vector3(sin(deg_to_rad(21.))*(i*2-1),0,-cos(deg_to_rad(21.)))
				if f.u>=1.:most=maxf(most,absf(angle_difference(atan2(-way_.x,-way_.z),r.yaw)))
			var side:Vector3=Basis(Vector3.UP,-r.yaw)*(man.feet[1].at-man.feet[0].at)
			close=minf(close,side.x)
			n+=1
			if n in [4,9,14,19] and args.has("shots"):await shot("%s_%d"%[w[0],n])
		for k in w[1]:hold(k,false)
		print("FEET %-8s turned away at most %.0f degrees, side by side at least %.0f cm"%[w[0],rad_to_deg(most),close*100.])
		worst[w[0]]=[most,close]
		await wait(.4)
	for id in worst:
		check(worst[id][0]<deg_to_rad(12.),"%s: feet straight ahead"%id)
		check(worst[id][1]>.03,"%s: no foot across the other"%id)
	print("PASS feet_down")
	quit(0)
