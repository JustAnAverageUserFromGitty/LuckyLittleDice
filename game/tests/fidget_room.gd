extends "res://tests/room_speed.gd"
## The waiting room for a minute, sped up: who does what, and nothing jumps. -s tests/fidget_room.gd -- TRYPANO shots x     user://fr_*.jpg
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	seed(9)
	m.fears.open_room("TRYPANO",true)
	r=m.meta.hall
	while not r.visible:await process_frame
	r.speed_spot({"at":Vector3(-1.,1.66,-5.4),"to":Vector3(-.6,.8,-.5),"stage":"wait"})
	var heard:=[0]
	var old: Callable=r._people_heard
	preload("res://scripts/rooms/fidgets.gd").ear=func(k,p,w):
		heard[0]+=1
		old.call(k,p,w)
	var was:={}
	var fast:=0.
	var most:=0
	var pics:=0
	var kinds:={}
	for f in 30*32:
		await process_frame
		var busy:=0
		for s in r.front:
			if s.fid==null or not s.p.visible:continue
			if s.fid.busy():
				busy+=1
				kinds[s.fid.kind]=kinds.get(s.fid.kind,0)+1
			for n in ["hand_l","hand_r"]:
				var at:Vector3=s.p.bones.get_bone_global_pose(s.p._id[n]).origin
				var k:String=str(s.p.get_instance_id())+n
				if was.has(k):fast=maxf(fast,at.distance_to(was[k])*30.)
				was[k]=at
		most=maxi(most,busy)
		if busy>=2 and f%45==0 and pics<4:
			r.view.get_texture().get_image().save_jpg("user://fr_%d.jpg"%pics,.9)
			pics+=1
	print("ROOM at once %d, frames %s, heard %d, fastest hand %.1f m/s"%[most,kinds,heard[0],fast])
	var ok:bool=most>=1 and kinds.size()>=3 and fast<4. and heard[0]>0
	print("PASS fidget room" if ok else "FAIL fidget room")
	quit(0 if ok else 1)
