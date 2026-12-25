extends "res://tests/scopo_play.gd"
## The last ten seconds of F051: the line behind door 04, his hand on a shoulder, and the one on his.   -s tests/stairs_end.gd -- shots
## Every hand lies on the shoulder it is meant for, nobody stands in the air, and nobody turns his head further than a neck goes.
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
	check(m.fears.open_room("F051",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<2.5:await process_frame
	r.title_out=-9.
	r.marks=3
	r.redraw_marks()
	r._make_horde()
	await wait(.2)
	r._clear_horde()
	r.cam.position=Vector3(0,r.eye,-.6)
	r.yaw=PI
	r.pitch=0.
	for i in 4:await process_frame
	r.offered="Open 04"
	r._press(KEY_E)
	check(r.opening,"the door opens")
	var shots_:=[2.0,3.6,4.35,4.8,5.3,5.8,7.05,7.12,7.2,7.35,7.5,7.7,7.9,8.1,8.25]
	var off_:=0.
	var mine_:=0.
	var his:=0.
	var hang:=0.
	var turn:=0.
	while alive() and r.went<r.DARK+.4:
		await process_frame
		if not shots_.is_empty() and r.went>=shots_[0]:
			await shot("end_%.2f"%shots_.pop_front())
		if r.went<1.:continue
		var wrist:=func(q)->Vector3:return q.bones.global_transform*q.bones.get_bone_global_pose(q._id.hand_r).origin
		if r.went>r.TOUCHES+.1 and r.went<r.DARK:mine_=maxf(mine_,wrist.call(r.me_).distance_to(r._shoulder(r.queue_[0])))
		if r.went>r.LANDS+.1 and r.went<r.DARK:his=maxf(his,wrist.call(r.next_).distance_to(r._shoulder(r.me_)))
		for i in r.queue_.size():
			var q=r.queue_[i]
			if i+1<r.queue_.size():
				var hand:Vector3=q.bones.global_transform*q.bones.get_bone_global_pose(q._id.hand_r).origin
				off_=maxf(off_,hand.distance_to(r._shoulder(r.queue_[i+1])))
			hang=maxf(hang,absf(q.position.y-r._over_there(q.position.z)))
			turn=maxf(turn,absf(q.nod.y)+absf(q.lean.y))
	print("SPEED line fps ",Engine.get_frames_per_second())
	print("MINE %.3f HIS %.3f"%[mine_,his])
	check(mine_<.15 and his<.13,"his hand lies on a shoulder, and there is one on his")
	print("OFF %.3f HANG %.3f TURN %.2f"%[off_,hang,turn])
	check(off_<.20,"every hand lies on the next shoulder: %.2f"%off_)
	check(hang<.01,"they stand on the stairs")
	check(turn<1.45,"no neck goes further than a neck: %.2f"%turn)
	var to:float=r.t+4.
	while alive() and r.exiting<0. and r.t<to:await process_frame
	check(not alive() or r.exiting>=0.,"and that is the end of it")
	print("PASS stairs end")
	quit()
