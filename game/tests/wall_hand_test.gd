extends "res://tests/room_speed.gd"
## He walks close along walls: does a hand go to them, does it lie on them and not in them, does it come off again.
## -s tests/wall_hand_test.gd -- SCOPO|TRYPANO shots x        pictures user://wh_*.png
const AREA:={"SCOPO":[Rect2(-21.4,1.3,7.8,9.4),"house"],"TRYPANO":[Rect2(-4.4,-7.2,8.8,7.),"wait"]}
func key(k:int,down:bool):
	var e:=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=down
	Input.parse_input_event(e)
func run():
	var id:String=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	seed(5)
	m.fears.open_room(id,true)
	r=m.meta.hall
	while not r.visible:await process_frame
	var spots:Array=SPOTS[id] if not SPOTS[id].is_empty() else r.SPOTS
	r.speed_spot({"at":spots[0][1],"to":spots[0][2],"stage":AREA[id][1]})
	await create_timer(1.).timeout
	r.job={}
	r.holds.clear()
	var h=r.wall_hand
	var near=r.Touch.new(r)
	# places with a wall beside him and nothing in front of him
	var good:=[]
	var area:Rect2=AREA[id][0]
	for ix in int(area.size.x/.35):
		for iz in int(area.size.y/.35):
			for turn in 4:
				var at:=Vector3(area.position.x+ix*.35,r.eye,area.position.y+iz*.35)
				var b:=Basis(Vector3.UP,turn*PI*.5)
				for s in [1,-1]:
					near.gather(at+b.x*s*.4+Vector3(0,-.3,0),.6)
					var w:Dictionary=h._wall(near,at+Vector3(0,h.HIGH,0)-b.z*h.AHEAD,b.x*s,-b.z)
					if w.is_empty() or w.far>.50 or w.far<.30:continue
					var end:Vector2=Vector2(at.x,at.z)
					for i in 24:end=r._collide(Vector3(end.x,at.y,end.y),end-Vector2(b.z.x,b.z.z)*.06)
					if end.distance_to(Vector2(at.x,at.z))>1.2:good.append([at,turn*PI*.5,s,w.far])
	print("PLACES %d"%good.size())
	var rng:=RandomNumberGenerator.new()
	rng.seed=4
	var bad:=0
	var reached:=0
	var pics:=0
	var clips:={}
	var gaps:=[]
	var jump:=0.
	for n in 9:
		if good.is_empty():break
		var g:Array=good[rng.randi()%good.size()]
		r.cam.position=g[0]
		r.yaw=g[1]
		r.pitch=-.16
		r.last_view=Vector2(r.pitch,r.yaw)
		h.k=0.
		h.on=false
		h.side=0
		r.job={}
		key(KEY_W,true)
		var was:=Vector3.INF
		var done:=false
		for f in 85:
			h.rest=0.
			if not h.on and not done:h.next=0.
			await process_frame
			if r.wall_hand.side==0:
				was=Vector3.INF
				continue
			var arm=r.arms[h.side]
			var hand:Vector3=arm.at
			if was!=Vector3.INF:jump=maxf(jump,hand.distance_to(was)*30.)
			was=hand
			if h.k>=1. and h.on:
				var world:Vector3=(arm.arm.bones.global_transform*arm.arm.bones.get_bone_global_pose(arm.arm.bones.find_bone("hand"))).origin
				gaps.append((world-h.goal).dot(h.facing))
				near.gather(world,.3)
				var hits:Array=near.through(arm.arm)
				for q in hits:clips[str(q)]=clips.get(str(q),0)+1
				if not done and r.wall_hand.brushed>.05:
					done=true
					reached+=1
					if pics<6:
						r.view.get_texture().get_image().save_jpg("user://wh_%d_%s_%d.jpg"%[pics,id,h.side],.9)
						pics+=1
		key(KEY_W,false)
		await create_timer(.2).timeout
	gaps.sort()
	print("HAND reached %d of 9, times %d, wrist off the wall %.3f to %.3f m, fastest %.1f m/s, look costs at most %.1f ms"%[reached,h.times,gaps[0] if gaps else -1.,gaps[-1] if gaps else -1.,jump,h.cost/1000.])
	print("CLIPS ",clips)
	if reached<4:bad+=1
	for q in clips:
		if clips[q]>6:bad+=1
	print("PASS wall hand" if bad==0 else "FAIL wall hand")
	quit(bad)
