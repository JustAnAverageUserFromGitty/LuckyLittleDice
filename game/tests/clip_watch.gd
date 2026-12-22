extends Node
## Rides along in any 3D play test when the arguments contain "clip": counts the frames in which a bone of a hand is inside something.
## Every number is one bone in one frame, by what it went through. A person sees a clip from about 3 frames on.
var r
var touch
var frames:=0
var bad:=0
var by:={}
var poses:={}
var seen:={}
func _snap(id:String):
	await RenderingServer.frame_post_draw
	get_tree().root.get_texture().get_image().save_jpg('user://'+id+'.jpg')
func watch(room):
	r=room
	touch=load("res://scripts/rooms/touch.gd").new(room)
	process_priority=1000
	room.add_child(self)
func _process(_d):
	if not is_instance_valid(r) or r.closed or not "arms" in r:return
	var plan:Dictionary=r.grasp()
	for side in r.arms:
		var a=r.arms[side]
		if not a.arm.visible or not plan.has(side) or plan[side].raise<.3:continue
		frames+=1
		var hits:Array=touch.through(a.arm)
		if hits.size()>0:bad+=1
		if hits.size()>0 and OS.get_cmdline_user_args().has("tell") and plan[side].raise>.9:print("   TELL %.2f "%r.t,hits.map(func(h):return h[0])," clear ",snappedf(plan[side].get("clear",0.),.001)," push ",snappedf(r.felt.get(side,{}).get("push",0.),.001)," miss ",(r.felt.get(side,{}).get("palm",Transform3D()).origin-a.arm.global_position).snappedf(.001)," sunk ",snappedf(touch.pressed(a.arm.global_transform),.001))
		var tag:=str(r.phase if "phase" in r else (r.act if "act" in r and r.act!="" else r.get("stage")))
		for h in hits:
			if OS.get_cmdline_user_args().has("where") and not seen.has("at "+h[1]):
				seen["at "+h[1]]=1
				for q in touch.near:
					var b:AABB=q[1].affine_inverse()*q[0].get_meta("box")
					if touch.what(b.position,b.position)=="" and str(q[2].get_parent().name)+"/"+str(q[2].get_index())==h[1] and b.grow(.02).has_point(a.arm.global_position):print("   WHAT ",h[1]," ",b," hand ",a.arm.global_position)
			var k:="%s  %s > %s%s"%[tag,h[0],h[1],"" if plan[side].raise>.97 else "  (on the way)"]
			by[k]=by.get(k,0)+1
		if plan[side].raise>.98 or plan[side].raise<.6 and plan[side].raise>.45:
			var id:=str(plan[side].get("id",tag))+str(side)+("w" if plan[side].raise<.7 else "")
			if not seen.has(id):seen[id]=r.t
			for wait_ in [.0 if id.ends_with("w") else .35,.9]:
				if r.t-seen[id]>wait_ and not seen.has(id+str(wait_)) and OS.get_cmdline_user_args().has("shots") and (wait_<.5 or not id.ends_with("w")):
					seen[id+str(wait_)]=1
					_snap("hand_%03d_%s_%s"%[int(r.t*2.),tag,"L" if side<0 else "R"])
		if plan[side].raise>.98:
			var c:=[]
			for f in ["index","middle","ring","little","thumb"]:
				var i:int=a.arm.bones.find_bone(f+"1")
				c.append(snappedf(a.arm.bones.get_bone_pose_rotation(i).angle_to(a.arm.bones.get_bone_rest(i).basis.get_rotation_quaternion()),.1))
			poses[str(tag)+" "+str(side)]=c
func _exit_tree():
	var keys:=by.keys()
	keys.sort_custom(func(a,b):return by[a]>by[b])
	print("CLIP %d of %d hand frames"%[bad,frames])
	print("     solved %d grips, %.1f ms each, longest %.1f ms, on the main thread %.1f ms at worst"%[touch.solves,touch.spent/1000./maxi(touch.solves,1),touch.longest/1000.,touch.gathering/1000.])
	for k in keys.slice(0,26):print("   %4d  %s"%[by[k],k])
	for k in poses:print("   POSE ",k,"  ",poses[k])
