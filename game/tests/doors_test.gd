extends SceneTree
## Every hinged door of a room, from both sides: it opens away from him, never through him, and he never ends up in the leaf.
##   doors_test -- ID shots x
func _init():
	preload("res://scripts/rooms/fright.gd").off=true          # here only what is in the script may happen
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func run():
	var id:=OS.get_cmdline_user_args()[0]
	var Doors=load("res://scripts/rooms/doors.gd")
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.open_room(id,true)
	var r=m.meta.hall
	while not r.visible:await process_frame
	for i in 10:await process_frame
	r.set_process(false)
	var turn:float=r.TURN
	var bad:=[]
	var n:=0
	for d in r.doors:
		var was:float=d.open
		var c:Vector2=d.rect.get_center()
		var along_x:bool=d.rect.size.x>d.rect.size.y
		for side in [-1.,1.]:
			for off in [-.3,-.12,0.,.12,.3]:
				for back in [.42,.6,.95]:
					var at:=Vector3(c.x+(off if along_x else side*back),r.eye,c.y+(side*back if along_x else off))
					if not r._free(Vector2(at.x,at.z),.25):continue
					n+=1
					d.open=0.
					Doors.away(d,at)
					var o:=0.
					var near:=9.
					while o<1.:
						var next:float=minf(o+.02,1.)
						if not Doors.may(d,o,next,turn,at):break
						o=next
						near=minf(near,Doors.gap(d,o,turn,at))
					if o<.95:bad.append(["stops at %.2f"%o,d.get("name",""),at.snappedf(.01)])
					if near<.2:bad.append(["comes within %.2f"%near,d.get("name",""),at.snappedf(.01)])
					# and through it, to the other side, in his own small steps
					d.open=o
					d.to=o
					var p:=Vector2(at.x,at.z)
					var goal:=Vector2(c.x,c.y)+(Vector2(0,-side) if along_x else Vector2(-side,0))*.9
					var least:=9.
					for i in 200:
						# first to the middle of the opening, then on
						var free_:=d.rect.get_center() as Vector2
						var aim:Vector2=free_ if (p-free_).dot(Vector2(0,side) if along_x else Vector2(side,0))>.06 else goal
						var q:Vector2=p+(aim-p).limit_length(.03)
						p=r._collide(Vector3(p.x,r.eye,p.y),q)
						least=minf(least,Doors.gap(d,o,turn,Vector3(p.x,0,p.y)))
					if p.distance_to(goal)>.5 and r._free(goal,.27):bad.append(["cannot get through, left at %s"%p.snappedf(.01),d.get("name",""),at.snappedf(.01)])
					if least<.1:bad.append(["in the leaf %.2f"%least,d.get("name",""),at.snappedf(.01)])
		d.open=was
		d.to=was
	print("DOORS ",r.doors.size()," tries ",n," bad ",bad.size())
	for b in bad.slice(0,14):print("BAD ",b)
	print("PASS doors "+id if bad.is_empty() and n>0 else "FAIL doors "+id)
	quit(0 if bad.is_empty() else 1)
