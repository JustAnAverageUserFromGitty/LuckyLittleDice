extends SceneTree
## Where every bone is when somebody sits, for tools/drape_people.py, which lays their shorts and skirts over the thighs.
## -s tests/sit_bones.gd     user://sit_bones.json
const People:=preload("res://scripts/rooms/people.gd")
## name: [people.sit kind, height of the hips over the floor, legs crossed]
const POSES:={"chair":["chair",.50,false],"bed":["chair",.78,false],"floor":["floor",.125,false],"cross":["floor",.105,true]}
const WHO:={"man_jog":["chair"],"woman_dress":["chair","floor"],"man_gown":["chair","bed"],"boy":["chair","cross"],"girl":["chair","floor"]}
func _initialize():
	var out:={}
	# on a swing: tests ask for the height of the hips over the feet that they have there
	for who in WHO:
		out[who]={}
		for pose in WHO[who]:
			var p:Node3D=People.new()
			root.add_child(p)
			p.make(who,{"seed":4})
			p.sit(POSES[pose][0],Vector3(0,POSES[pose][1] if not (who in ["boy","girl"] and pose=="chair") else .35,0),0.,0.,{"cross":POSES[pose][2]})
			for i in 90:
				p.step(1./60.)
				await process_frame
			var b:Skeleton3D=p.bones
			var g:={}
			for i in b.get_bone_count():
				var m:=b.get_bone_global_pose(i)
				g[b.get_bone_name(i)]=[m.basis.x.x,m.basis.y.x,m.basis.z.x,m.origin.x,m.basis.x.y,m.basis.y.y,m.basis.z.y,m.origin.y,m.basis.x.z,m.basis.y.z,m.basis.z.z,m.origin.z]
			out[who][pose]={"bones":g,"floor":(b.global_transform.affine_inverse()*Vector3.ZERO).y}
			p.queue_free()
			await process_frame
	var f:=FileAccess.open("user://sit_bones.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("PASS sit_bones")
	quit()
