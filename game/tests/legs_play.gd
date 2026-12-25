extends "res://tests/f013_play.gd"
## The bridge and his legs: looking down makes him slow, then his knees give, the rail helps. And the glass effect is only there through glass.
##   -s tests/legs_play.gd -- legs [shots]
func deep_()->float:
	var d=r.place.stone.get_shader_parameter("deeper")
	return d if d!=null else 0.
func play():
	await until(func():return r.t>.5,20,"the start")
	on_bridge(-9.)
	r.hit_at=1.
	r.look_done={13:true,29:true}
	# Past the rail there is no glass: nothing stretches.
	r.cam.position=Vector3(1.7,1.62,-9.)
	r.yaw=-PI*.5
	r.pitch=-.62
	await wait(3.)
	print("LEGS past the rail: deeper %.3f, glass %s"%[deep_(),r._through_glass()])
	check(deep_()<.01,"no glass, no glass effect")
	await at("past_the_rail")
	r.cam.position=Vector3(0,1.62,6.)
	r.to("path")
	r.pitch=-1.
	r.yaw=0.
	await wait(1.)
	check(deep_()<.01 and r.shaky<.05,"on the boards nothing happens")
	r.to("bridge")
	r.cam.position=Vector3(0,1.62,-12.)
	r.pitch=.1
	hold(KEY_W,true)
	await wait(1.6)
	var fast:float=r.going
	hold(KEY_W,false)
	r.pitch=-1.
	var from:float=r.t
	await wait(3.)
	print("LEGS after 3 s: shaky %.2f deeper %.2f"%[r.shaky,deep_()])
	await at("three_seconds")
	await wait(2.)
	hold(KEY_W,true)
	await wait(1.2)
	var slow:float=r.going
	hold(KEY_W,false)
	await until(func():return r.weak,14,"his knees give")
	print("LEGS gave way after %.1f s of looking down. pace %.2f, after 6 s %.2f m/s"%[r.t-from,fast,slow])
	await wait(.8)
	await at("knees_gone")
	check(slow<fast*.85,"slower the longer he looks")
	hold(KEY_W,true)
	await wait(1.)
	print("LEGS weak pace %.2f, eyes at %.2f"%[r.going,r.cam.position.y])
	check(r.going<.6,"he can hardly walk")
	hold(KEY_W,false)
	from=r.t
	r.pitch=-.3
	hold(KEY_D,true)
	await until(func():return not r.held.is_empty(),12,"a hand on the rail")
	hold(KEY_D,false)
	print("LEGS at the rail after %.1f s"%(r.t-from))
	await wait(1.)
	await at("rail_held")
	await until(func():return not r.weak,8,"the rail helps")
	print("LEGS stands again after %.1f s"%(r.t-from))
	print("PASS legs_play")
	quit(0)
