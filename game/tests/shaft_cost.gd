extends "res://tests/shaft_play.gd"
## Frame times in the shaft: looking across, looking down, both hands on the rope, and the blast. Run alone, without --fixed-fps.
func measure(what:String,seconds:float):
	var times:=[]
	var last:=Time.get_ticks_usec()
	var to:float=r.t+seconds
	while is_instance_valid(r) and r.t<to:
		await process_frame
		var now:=Time.get_ticks_usec()
		times.append((now-last)/1000.)
		last=now
	times.sort()
	var sum:=0.
	for x in times:sum+=x
	print("COST %s: mean %.2f ms, 99th %.2f, worst %.2f over %d frames"%[what,sum/times.size(),times[int(times.size()*.99)],times[-1],times.size()])

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room("F014",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	await arrive(3.)
	r.saw_at=-9999.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await measure("across",4.)
	await go(Vector3(1.05,0,-2.95))
	await look(BELOW,1.2)
	await measure("down",6.)
	r.paid=r.STOP
	r.to_stage(r.SOUND3)
	r._tighten()
	await wait(1.)
	await press("Grab the rope")
	await wait(1.)
	key(KEY_E)
	await measure("rope",3.)
	await stage_is(r.BLAST,20.)
	await measure("blast",5.)
	print("PASS cost window ",DisplayServer.window_get_size()," view ",r.view.size)
	quit()
