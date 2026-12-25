extends SceneTree
## How thick the arm is, all round it: prints the two tables in rooms/arm_chart.gd. After a new model of the arm, once:
##   -s tests/arm_map.gd
const Hands:=preload("res://scripts/rooms/hands.gd")
const N:=20
func _init():
	var h=Hands.new()
	root.add_child(h)
	h.make(1)
	var into:Transform3D=h.model.transform*h._above(h.bones)
	var wrist:Vector3=into*h._rest("hand").origin
	print("WRIST ",wrist," fore ",h.fore," forearm axis ",(into.basis*h._rest("forearm").basis.y).normalized())
	var hand_:=[]
	for i in 10:hand_.append(_row())
	var arm_:=[]
	for i in 14:arm_.append(_row())
	var fo:Transform3D=h._rest("forearm").affine_inverse()
	for part in h.model.find_children("*","MeshInstance3D",true,false):
		var a:Array=part.mesh.surface_get_arrays(0)
		var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var b:PackedInt32Array=a[Mesh.ARRAY_BONES]
		var w:PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		var per:=b.size()/v.size()
		for i in v.size():
			var best:=0
			for k in per:if w[i*per+k]>w[i*per+best]:best=k
			var bind:int=b[i*per+best]
			var name_:String=part.skin.get_bind_name(bind)
			if name_=="":name_=h.bones.get_bone_name(part.skin.get_bind_bone(bind))
			if str(part.name).begins_with("Hand") and (name_=="hand" or name_.ends_with("0")):
				var p:Vector3=into*v[i]
				var s:=int(floor((p.z+.095)/.0154))
				if s<0 or s>=10:continue
				_put(hand_[s],atan2(p.y+.002,p.x),Vector2(p.x,p.y+.002).length())
			elif not str(part.name).begins_with("Hand") and name_=="forearm":
				var p:Vector3=fo*v[i]
				var s:=int(floor(p.y/.02))
				if s<0 or s>=14:continue
				_put(arm_[s],atan2(p.z,p.x),Vector2(p.x,p.z).length())
	for q in [["HAND",hand_],["SLEEVE",arm_]]:
		print("const ",q[0],":=[")
		for row in q[1]:print("\t[",",".join(row.map(func(x):return str(int(round(x*1000.))))),"],")
		print("]")
	quit()
func _row()->Array:
	var r:=[]
	for i in N:r.append(0.)
	return r
func _put(row:Array,a:float,far:float):
	var i:=int(fposmod(a/TAU,1.)*N)%N
	row[i]=maxf(row[i],far)
