extends SceneTree
## How long every picture takes on the way from the table into a 3D room: -s tests/way_in_time.gd -- demo ID shots x   (in real time, alone, no --fixed-fps)
var m
var id:="SCOPO"
var hist:=[]
var was:=0
var note:=""
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var a:=OS.get_cmdline_user_args()
	id=a[1]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.tut=-1
	process_frame.connect(tick)
	note="start"
	for r in m.demo.ROOMS:
		if m.demo.ROOMS[r][0]==id:m.round_n=r
	for i in 90:await process_frame
	note="table"
	for r in m.demo.ROOMS:
		if m.demo.ROOMS[r][0]==id:m.round_n=r
	m.start_round()
	note="made while he plays"
	var wait:=float(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size()>2 and OS.get_cmdline_user_args()[2].is_valid_float() else 40.
	var since:=Time.get_ticks_msec()
	while Time.get_ticks_msec()-since<wait*1000. and not (is_instance_valid(m.demo.made) and m.demo.made.made_ready):await process_frame
	note="table"
	await create_timer(1.5).timeout
	m.do_roll()
	while not m.demo.leading:await process_frame
	note="pip speaks"
	while not is_instance_valid(m.meta.hall):await process_frame
	note="still table"
	var r=m.meta.hall
	while not r.visible:await process_frame
	note="way in"
	while is_instance_valid(r.from_table) and not r.from_table.over:await process_frame
	note="room"
	await create_timer(4.).timeout
	process_frame.disconnect(tick)
	var order:=[]
	var by:={}
	for h in hist:
		if not by.has(h[0]):
			by[h[0]]=[]
			order.append(h[0])
		by[h[0]].append(h[1])
	for k in order:
		var v:Array=by[k]
		var sum:=0.
		var slow:=[]
		var at:=0.
		for x in v:
			sum+=x
			at+=x
			if x>34.:slow.append("%d@%.1f"%[x,at/1000.])
		print("TIME %s: %.1f s, %d pictures, %.0f a second, %d over 34 ms: %s"%[k,sum/1000.,v.size(),v.size()*1000./sum,slow.size()," ".join(slow.slice(0,45))])
	print("PASS timed")
	quit()

func tick():
	var now:=Time.get_ticks_usec()
	if was:hist.append([note,(now-was)/1000.])
	was=now
