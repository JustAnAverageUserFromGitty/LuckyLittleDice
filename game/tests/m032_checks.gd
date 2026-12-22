extends SceneTree
const Seq=preload("res://scripts/cinema/sequence.gd")
const Actor=preload("res://scripts/cinema/june_actor.gd")
var hits:=[]
var issues:=0
func check(condition:bool,msg:String):
	if not condition:
		push_error(msg)
		issues+=1
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m032/"):
		quit(2)
		return
	call_deferred("run")
func run():
	var q:=Seq.new()
	root.add_child(q)
	q.at(.1,func():hits.append("first"))
	q.at(.1,func():hits.append("second"))
	q.at(.7,func():hits.append("late"))
	q.start(1.,func(r):hits.append(r))
	q.advance(.15)
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=KEY_ESCAPE
	q._input(e)
	e.keycode=KEY_ENTER
	q._input(e)
	q.advance(.45)
	check(q.held and q.running and is_equal_approx(q.time,.15),"Escape and Enter")
	q.pause(false)
	q.advance(.3)
	q.pause(true)
	q.skip()
	q.finish("leave")
	check(hits==["first","second","skip"],"duplicate callbacks")
	hits.clear()
	q.start(.9,func(r):hits.append(r))
	q.advance(.5)
	q.advance(.5)
	check(hits==["first","second","late","complete"],"complete")
	var listener:=Node3D.new()
	root.add_child(listener)
	var sound:=preload("res://scripts/cinema/ocean_audio.gd").new()
	root.add_child(sound)
	sound.setup(q,listener)
	for i in 240:sound.step(1./60.,.015,0.)
	check(sound.turns==0,"ordinary looking")
	for i in 90:sound.step(1./60.,.103,0.)
	check(sound.turns==1,"continuous turn should fire once")
	for i in 45:sound.step(1./60.,0.,0.)
	for i in 10:sound.step(1./60.,-.104,0.)
	check(sound.turns==2,"second distinct turn")
	q.start(148.,func(r):hits.append(r))
	var player=q.sound(listener,sound.whale,-30.)
	await physics_frame
	await physics_frame
	check(player.playing,"3D audio started")
	for mark in [1.,14.,22.,70.,83.,120.,125.,132.]:
		while q.time<mark:q.advance(minf(.25,mark-q.time))
		e.keycode=KEY_ESCAPE
		q._input(e)
		var tick:=sound.tick
		sound.step(.1,1.,1.)
		q.advance(.3)
		e.keycode=KEY_ENTER
		q._input(e)
		check(q.held and q.time==mark and tick==sound.tick,"held at "+str(mark))
		check(player.stream_paused,"audio held at "+str(mark))
		q.pause(false)
		check(not player.stream_paused,"audio resume")
	q._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	q.advance(.1)
	check(q.time==132. and player.stream_paused,"unfocused")
	q._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	q.finish("leave")
	print("M032 turn events ",sound.turns,". Eight pause locations")
	var actor:=Actor.new()
	root.add_child(actor)
	print("bones ",actor.bones.get_bone_count()," head ",actor.point("Head")," foot ",actor.point("LeftFoot"))
	check(actor.map.get_skeleton_bone_name("LeftHand")=="LeftHand","map")
	var totals:={}
	var blended:={}
	var meshes:=actor.find_children("*","MeshInstance3D",true,false)
	for obj in meshes:
		var arrays:Array=obj.mesh.surface_get_arrays(0)
		var weights:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
		var joints:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
		var skin:Skin=obj.skin
		var count:=weights.size()/4
		for v in count:
			var sum:=0.
			for j in range(v*4,v*4+4):
				sum+=weights[j]
				if weights[j]<.001:continue
				var label:=str(skin.get_bind_name(joints[j]))
				if label=="":label=actor.bones.get_bone_name(skin.get_bind_bone(joints[j]))
				totals[label]=int(totals.get(label,0))+1
				if weights[j]<.99:blended[label]=true
			check(absf(sum-1.)<.002,"unnormalized weight")
	for joint in ["RightShoulder","RightLowerArm","RightHand","LeftLowerLeg","Neck","RightIndexProximal","RightThumbDistal"]:
		check(blended.has(joint),"no skin falloff on "+joint)
	print("M032 weighted bones ",totals.size()," with blending ",blended.size())
	for rate in [0.,.92,2.1]:
		var last:Vector3
		var max_slide:=0.
		var low:=10.
		for i in 120:
			var t:=i/60.
			var d:float=rate*t
			actor.position.z=d
			actor.pose(t,d,rate,.25,.7,sin(t*4.),.7,1. if rate==0. else 0.,0.)
			var foot:=actor.point("LeftFoot")
			low=minf(low,foot.y)
			var ph:=fposmod(actor.travel,1.)
			if i>0 and ph>.06 and ph<actor.stance-.06:
				max_slide=maxf(max_slide,absf(foot.z-last.z))
			last=foot
		print(rate," min ankle ",low," slide ",max_slide,"/frame. hands ",actor.point("LeftHand"),actor.point("RightHand"))
		check(low>.066 and low<.101 and max_slide<.005,"foot contact")
	q.queue_free()
	sound.queue_free()
	listener.queue_free()
	actor.queue_free()
	for i in 6:await process_frame
	print("M032 issues ",issues)
	quit(1 if issues else 0)
