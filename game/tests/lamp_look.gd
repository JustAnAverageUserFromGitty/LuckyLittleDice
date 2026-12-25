extends "res://tests/scopo_play.gd"
## The edges of shadows, twice from the same place: as the room has them, and with lamps that have no size of their own.
##   -s tests/lamp_look.gd -- ROOM shots        user://scopo_NN_lamp_ROOM_<view>_<a|b>.jpg
func run():
	var id:String=args[0]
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
	while r.t<1.5:await process_frame
	r.controls_at=0.
	r.title_out=-9.
	if r.get("veil")!=null:r.veil.modulate.a=0.
	var lamps:Array=r.view.find_children("*","Light3D",true,false).filter(func(l):return l.light_size>0. and l.shadow_enabled)
	var was:=lamps.map(func(l):return [l.light_size,l.shadow_blur])
	print("LAMPS ",id," ",lamps.size()," ",was)
	var from:float=r.yaw
	for v in 3:
		r.yaw=from+[0.,1.2,-1.2][v]
		r.pitch=-.25
		r.last_view=Vector2(r.pitch,r.yaw)
		await wait(.4)
		for k in 2:
			for i in lamps.size():
				lamps[i].light_size=0. if k else was[i][0]
				lamps[i].shadow_blur=1.7 if k else was[i][1]
			for i in 4:await process_frame
			await shot("lamp_%s_%d_%s"%[id,v,"ab"[k]])
	print("PASS lamps ",id)
	quit()
