extends "res://tests/scopo_play.gd"
## Somebody in the street (SCOPO) at work, from close by: do the hands touch what they work on?  Three moments busy, one after noticing him.
##   -s tests/folk_hands.gd -- wash shots      user://scopo_NN_<kind>_<n>_<side>.jpg     prints how far each wrist is from where it wants to be
const SIDES:=[Vector3(1.05,.55,.1),Vector3(-1.0,.35,.75)]
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room("SCOPO",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.5:await process_frame
	r.title_out=-9.
	r.lid.position.y=2000.
	var eye_:=Camera3D.new()
	eye_.fov=46.
	eye_.near=.02
	r.view.add_child(eye_)
	eye_.make_current()
	var who:Object
	for f in r.town.folk:if f.kind==args[0]:who=f
	check(who!=null,"somebody does that")
	for f in r.town.folk:
		var sk:Skeleton3D=f.p.bones
		print("ANKLE ",f.kind,"  ",snappedf(sk.get_bone_global_rest(sk.find_bone("foot_l")).origin.y*sk.global_basis.get_scale().y,.001),"  size ",f.p.look.get("size",1.),"  ",f.p.pose," floor ",f.o.get("floor",0.)," at ",f.p.global_position)
	var off:={}
	var b:Skeleton3D=who.p.bones
	var is_:={}
	b.skeleton_updated.connect(func():for s in [1,-1]:is_[s]=b.global_transform*b.get_bone_global_pose(b.find_bone("hand_l" if s>0 else "hand_r")).origin)
	for n in 4:
		who.noticed=n==3
		who.since=0.
		for i in 50:
			await process_frame
			if n<3:who.noticed=false
			for side in who.p.hands:
				var want:Vector3=who.p.hands[side].at.origin
				if i>30 and is_.has(side):off[[n,side]]=snappedf(maxf(off.get([n,side],0.),want.distance_to(is_[side])),.001)
		var c:Vector3=who.o.get("on",who.p.global_position+Vector3(0,1,0))
		for k in SIDES.size():
			eye_.global_position=c+SIDES[k]
			eye_.look_at(c)
			eye_.make_current()
			for i in 2:await process_frame
			await shot("%s_%d_%d"%[args[0],n,k])
	print("PASS folk ",args[0],"  wrist from where it wants to be [moment, side]: ",off)
	quit()
