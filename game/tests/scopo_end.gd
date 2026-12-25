extends "res://tests/scopo_play.gd"
## The end of Scopophobia: hands on every window, the door giving way, and all of it open.   -s tests/scopo_end.gd -- [shots] [gentle] [away]
## Nobody stands in anybody, in a wall or in him; whoever comes from nowhere does it out of his sight; and it ends in the dark.
func _process(_dt:float)->bool:return false

func run():
	var gentle:=args.has("gentle")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.taste().set_limit("motion","gentle" if gentle else "standard")
	if gentle:m.menus.flashes_ok=false
	check(m.fears.open_room("SCOPO",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<2.5:await process_frame
	check(r.mild==gentle,"gentle or not")
	r.title_out=-9.
	r.lid.visible=false
	for q in r.town.kit.blinds:q.node.show()
	r.speed_spot({"stage":"window"})
	var shots_:=[2.4,5.2,8.8,9.7,10.6,11.6,12.8,13.0,13.6,14.4,15.2,15.7,16.6,17.4,18.0,19.1,20.4,21.2,22.2,22.42,22.52,22.65,22.8,23.0,23.2,23.4,23.55]
	var last:={}
	var pops:={}
	var bad:={}
	while alive() and r.stage=="window":
		await process_frame
		var u:float=r.t-r.at_
		if args.has("away") and u>16. and u<20.:r.yaw+=.03
		if not shots_.is_empty() and u>=shots_[0]:await shot("in_%.2f"%shots_.pop_front())
		if not alive() or r.stage!="window" or r.coming_in==null or Engine.get_process_frames()%3!=0:continue
		var up:Array=r.town.folk.filter(func(f):return f.p.visible)
		for i in up.size():
			var a:Vector3=up[i].p.global_position
			var f_=up[i]
			if last.has(f_) and a.distance_to(last[f_])>.8 and u<12.:
				if not r.coming_in._out_of_sight(a,1.) or not r.coming_in._out_of_sight(last[f_],1.):pops["%.2f %s to %s cam %s yaw %.2f"%[u,last[f_].snappedf(.1),a.snappedf(.1),r.cam.position.snappedf(.1),r.yaw]]=true
			last[f_]=a
			if u<r.coming_in.OPENS:
				if r._inside(a)=="mine":bad["%s in the house %.1f"%[a.snappedf(.1),u]]=true
				if not r._free(Vector2(a.x,a.z),.10):bad["%s in something"%a.snappedf(.1)]=true
			if Vector2(a.x-r.cam.position.x,a.z-r.cam.position.z).length()<.34:bad["in him %.1f"%u]=true
			for k in range(i+1,up.size()):
				var d:float=a.distance_to(up[k].p.global_position)
				if d<.34 and u>13.3 and u<r.coming_in.OPENS+.5:bad["two at %s %.2f"%[a.snappedf(.1),d]]=true
	print("POPS ",pops.keys())
	print("BAD ",bad.size()," ",bad.keys().slice(0,14))
	var c=r.coming_in if alive() else null
	if c!=null:print("GLASS ",c.at_glass.filter(func(q):return q.there).size(),"/",c.at_glass.size()," DOOR ",c.at_door.size()," REST ",c.rest.size()," struck ",c.struck," kicks ",c.kicks)
	if c!=null:check((c.struck==0 and c.kicks==0) if gentle else c.struck>20 and c.kicks==12,"they strike it, or in the gentle one they don't")
	check(pops.is_empty(),"nobody comes from nowhere while he looks")
	check(bad.is_empty(),"nobody stands in anything")
	var to:float=Time.get_ticks_msec()+9000.
	while alive() and r.exiting<0. and Time.get_ticks_msec()<to:await process_frame
	check(not alive() or r.exiting>=0.,"and that is the end of it")
	print("PASS scopo end")
	quit()
