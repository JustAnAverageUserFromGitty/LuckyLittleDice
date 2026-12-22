extends "res://tests/scopo_play.gd"
## The last act in the hospital by itself: -s tests/final_look.gd -- shots x [gentle]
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
	m.fears.taste().set_limit("motion","gentle" if args.has("gentle") else "standard")
	if args.has("gentle"):m.menus.flashes_ok=false
	check(m.fears.open_room("TRYPANO",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.:await process_frame
	r.speed_spot({"at":Vector3(24.,0,-50.2),"to":Vector3(24,1.2,-50.9),"stage":"exam"}) if false else null
	r.lid.hide()
	r.stage="exam"
	r.cam.position=Vector3(24.,r.eye,-50.1)
	r.yaw=0.
	r.lit=false
	r.fear_card.hide()
	r._lamp_begins()
	var g:float=r.GRAB
	for q in [4.8,7.2,g-.3,g-.05,g+.15,g+.6,g+1.2,g+2.0,g+2.6,r.SLIP-.05,r.SLIP+.12,r.SLIP+.4,r.CUT-.15,r.CUT-.06,r.CUT-.02]:
		while alive() and r.stage=="lamp" and r.t-r.at_<q:await process_frame
		if r.stage=="lamp":
			await shot("fin_%.2f"%q)
			# Where the arms of the one across from him are, seen from their own chest: x to their left, y up, z forward.
			var p=r.nurse.p
			var chest:Transform3D=p.bones.global_transform*p.bones.get_bone_global_pose(p._id.spine_03)
			var me:=Transform3D(p.global_basis.orthonormalized(),chest.origin).affine_inverse()
			var out_:=""
			for n in ["upperarm_l","lowerarm_l","hand_l","upperarm_r","lowerarm_r","hand_r"]:out_+=" "+n+str((me*(p.bones.global_transform*p.bones.get_bone_global_pose(p._id[n])).origin).snappedf(.01))
			print("ARMS %.2f chest %.2f clip %s"%[q,p._chest,p.clip],out_)
			var yaws:=""
			for n in ["pelvis","spine_01","spine_02","spine_03"]:
				var z_:Vector3=(me.basis*(p.bones.global_transform*p.bones.get_bone_global_pose(p._id[n])*p.bones.get_bone_global_rest(p._id[n]).affine_inverse()).basis).z
				yaws+=" %s %.0f"%[n,rad_to_deg(atan2(z_.x,z_.z))]
			print("YAWS %.2f"%q,yaws," lean ",p.lean.snappedf(.01)," at ",p.global_position.snappedf(.01)," still ",snappedf(p._still,.01))
	while r.stage=="lamp":await process_frame
	check(r.black==1.,"it cuts to black")
	print("NEAREST %.3f m"%r.closest)
	check(r.closest<.06 if not args.has("gentle") else r.closest>.2,"as near as it should")
	print("PASS final")
	quit()
