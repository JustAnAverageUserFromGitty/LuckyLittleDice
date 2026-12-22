extends RefCounted
## Quaternius Universal Animation Library (CC0, assets/m032/anim) sampled as a layer over June's
## procedural pose. Rotations come out as model-space deltas from each bone's rest, so the T-pose
## rest of the library never matters: the spine chain uses local deltas, the arms use bone
## directions measured in the chest's frame and become wrist targets for June's own IK.
const PATH:="res://assets/m032/anim/UAL1_Standard.glb"
const CHAIN:={"Spine":["pelvis","spine_01"],"Chest":["spine_01","spine_03"],"Neck":["spine_03","neck_01"],"Head":["neck_01","Head"]}
var _scene:Node
var sk:Skeleton3D
var anims:={}
var _tracks:={}
var _rest_rot:={}
var _rest_pos:={}
var _order:Array[int]=[]

func _init():
	_scene=load(PATH).instantiate()
	var scene:=_scene
	sk=scene.find_children("*","Skeleton3D",true,false)[0]
	var player:AnimationPlayer=scene.find_children("*","AnimationPlayer",true,false)[0]
	for n in ["Idle","Idle_Talking"]:
		anims[n]=player.get_animation(n)
	for i in sk.get_bone_count():
		_rest_rot[i]=sk.get_bone_rest(i).basis.get_rotation_quaternion()
		_rest_pos[i]=sk.get_bone_rest(i).origin
	# Parents before children.
	var seen:={}
	while _order.size()<sk.get_bone_count():
		for i in sk.get_bone_count():
			if seen.has(i):continue
			var p:=sk.get_bone_parent(i)
			if p<0 or seen.has(p):
				seen[i]=true
				_order.append(i)

## The library scene never enters the tree, so it is freed with this layer.
func _notification(what:int):
	if what==NOTIFICATION_PREDELETE and is_instance_valid(_scene):_scene.free()

func _track(a:Animation,bone:int,kind:int)->int:
	var key:=str(a.get_instance_id())+":"+str(bone)+":"+str(kind)
	if not _tracks.has(key):
		_tracks[key]=a.find_track(NodePath("Armature/Skeleton3D:"+sk.get_bone_name(bone)),kind)
	return _tracks[key]

## Returns {"Spine":Quaternion,... (local deltas), "LeftWrist":Vector3, "RightWrist":Vector3 (unit
## directions upper/lower arm, chest frame)} for a weighted mix of clips at time t.
func sample(t:float,mix:Dictionary)->Dictionary:
	var rot:={}
	var pos:={}
	for i in _order:
		var local:Quaternion=_rest_rot[i]
		var at:Vector3=_rest_pos[i]
		var total:=0.
		var blended:=Quaternion.IDENTITY
		var first:=true
		for n in mix:
			var w:float=mix[n]
			if w<=.001:continue
			var a:Animation=anims[n]
			var tr:=_track(a,i,Animation.TYPE_ROTATION_3D)
			var q:Quaternion=local if tr<0 else a.rotation_track_interpolate(tr,fposmod(t,a.length))
			total+=w
			blended=q if first else blended.slerp(q,w/total)
			first=false
		if not first:local=blended
		var p:=sk.get_bone_parent(i)
		if p<0:
			rot[i]=local
			pos[i]=at
		else:
			rot[i]=rot[p]*local
			pos[i]=pos[p]+rot[p]*at
	var delta:={}
	for i in _order:
		delta[i]=rot[i]*sk.get_bone_global_rest(i).basis.get_rotation_quaternion().inverse()
	var out:={}
	for label in CHAIN:
		var pair:Array=CHAIN[label]
		var a:Quaternion=delta[sk.find_bone(pair[0])]
		var b:Quaternion=delta[sk.find_bone(pair[1])]
		out[label]=(a.inverse()*b).normalized()
	var chest:Quaternion=delta[sk.find_bone("spine_03")]
	for s in [["Left","_l"],["Right","_r"]]:
		var u:Vector3=pos[sk.find_bone("upperarm"+s[1])]
		var l:Vector3=pos[sk.find_bone("lowerarm"+s[1])]
		var h:Vector3=pos[sk.find_bone("hand"+s[1])]
		out[s[0]+"Upper"]=chest.inverse()*(l-u).normalized()
		out[s[0]+"Lower"]=chest.inverse()*(h-l).normalized()
	return out
