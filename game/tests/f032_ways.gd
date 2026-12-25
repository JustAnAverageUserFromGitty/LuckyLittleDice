extends "res://tests/scopo_play.gd"
## F032: wherever her drawers can be pushed to, he must get from June's house to the hatch, and to the window before that.
## Every place they fit in, 16 turns, every 8 cm, instead of a few games with luck.   -s tests/f032_ways.gd
func _process(_dt:float)->bool:return false

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room("F032",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.:await process_frame
	var Attic:=preload("res://scripts/rooms/f032_attic.gd")
	r.set_process(false)
	for i in 3:r.place.real["box%d"%i].position=Attic.PLACES[i][0]
	r.done_.unfold=true
	r.unfolded=1.
	r.parts.screen=r.TRUE_.duplicate()
	r.slides=[]
	r._solids(false)
	var rest:Array=r.solid.duplicate()
	print("THINGS ",rest)
	check(r.gets_through(r.floor_(rest,r.bounds),r.bounds,r.FEET,Vector2(-.62,-1.52)),"there is a way without the drawers")
	var shut_in:=0
	for part in [["run",Vector2(-.62,-1.52)],["puzzle",Vector2(.2,-5.3)]]:
		r.phase=part[0]
		var n:=0
		var shut:=0
		var moved:=0
		var slow_:=0.
		var worst:=0.
		var ex:=[]
		var h:Rect2=Attic.HATCH.grow(.05)
		var hole:PackedVector2Array=r._rect(h.position.x,h.position.y-.55,h.end.x,h.end.y)
		for k in 8:
			for ix in 41:
				for iz in 48:
					var at:=Vector2(-1.62+.08*ix,-3.8+.08*iz)
					var turn:=PI*k/8.
					if not r._fits("chest",at,turn):continue
					var c:PackedVector2Array=r._shape("chest",at,turn)[0]
					if part[0]=="run" and not Geometry2D.intersect_polygons(c,hole).is_empty():continue
					n+=1
					if not r.gets_through(r.floor_(rest+[r._around(c)],r.bounds),r.bounds,r.FEET,part[1]):
						moved+=1
						r.parts.chest=[at,turn]
						var from_:=Time.get_ticks_usec()
						var q:Vector2=await r.aside(at,turn)
						slow_=maxf(slow_,(Time.get_ticks_usec()-from_)/1000.)
						worst=maxf(worst,q.distance_to(at))
						c=r._shape("chest",q,turn)[0]
						if not r._fits("chest",q,turn):ex.append(["does not fit",at,turn,q])
					if not r.gets_through(r.floor_(rest+[r._around(c)],r.bounds),r.bounds,r.FEET,part[1]):
						shut+=1
						if ex.size()<6:ex.append([at,k])
		print("WAYS %s: %d places, %d of them move aside, by %.2f m at most, %d still shut him in, answer after %.1f ms  %s"%[part[0],n,moved,worst,shut,slow_,ex])
		shut_in+=shut+ex.size()
	print("PASS ways" if shut_in==0 else "FAIL ways")
	quit()
