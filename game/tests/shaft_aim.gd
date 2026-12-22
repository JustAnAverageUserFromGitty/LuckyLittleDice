extends "res://tests/shaft_play.gd"
## The zoom and the stretching drop belong to one thing only: looking down into the shaft. -- [shots]
func held(what:String,at:Vector3,p:Vector3,down:=false):
	r.pull=0.
	r.tunnel=0.
	await go(at)
	await look(p,.5)
	var least:=99.
	var most:=0.
	var most_fov:=0.
	var to:float=r.t+(18. if down else 4.)
	while r.t<to:
		least=minf(least,r.cam.fov)
		most_fov=maxf(most_fov,r.cam.fov)
		most=maxf(most,r.drawn)
		await process_frame
	print("AIM %s: fov %.1f to %.1f, pull %.2f, stretch %.2f, lean %.2f, height of view %.2f"%[what,least,most_fov,r.pull,most,r.over_rail,-r.cam.global_basis.z.y])
	await shot(what)
	if down:check(most_fov>84. and most>.3,"%s works"%what)
	else:check(least>62.5 and most_fov<63.5 and r.pull<.02 and most<.02 and r.over_rail<.02,"%s leaves the view alone"%what)

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	quiet()
	check(m.fears.open_room("F014",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	await arrive(2.5)
	r.saw_at=-9999.
	var rail:=Vector3(1.05,0,-2.95)
	await held("ahead",rail,Vector3(9,1.4,-3))
	await held("across and a little down",rail,Vector3(9,-4,-3))
	await held("sideways along the rail",rail,Vector3(1.6,-.2,2.))
	await held("floor",Vector3(0,0,-1.),Vector3(.1,0,-1.5))
	await held("floor by the rail",rail,Vector3(.6,0,-2.6))
	await held("gauge",Vector3(1.02,0,-2.74),r.dial.global_position)
	await held("page",Vector3(.55,0,-3.7),r.PAGE)
	await held("down",rail,BELOW,true)
	await look(Vector3(1.6,-.2,2.),.3)
	await wait(1.2)
	check(r.cam.fov<66. and r.drawn<.2,"lets go when he looks aside: %s, %s"%[r.cam.fov,r.drawn])
	r.to_stage(r.SOUND1)
	await go(Vector3(1.02,0,-2.74))
	await look(r.dial.global_position,.4)
	await press("Let the line down")
	await wait(.8)
	check(r.gaze>.6,"the button takes his head down: %s"%r.gaze)
	r.forced=0.
	await look(r.dial.global_position,.5)
	await wait(1.)
	var least:=0.
	for i in 150:
		await process_frame
		least=maxf(least,r.cam.fov)
	check(r.running and least<63.5 and r.pull<.02,"gauge while it runs: %s, %s"%[least,r.pull])
	await look(BELOW,.8)
	await wait(7.)
	check(r.cam.fov>70.,"opens while the weight goes down: %s"%r.cam.fov)
	print("PASS aim")
	quit()
