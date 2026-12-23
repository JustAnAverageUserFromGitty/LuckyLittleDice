extends SceneTree
const Seq=preload("res://scripts/cinema/sequence.gd")
const Actor=preload("res://scripts/cinema/june.gd")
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
	actor.begin()
	print("bones ",actor.bones.get_bone_count()," head ",actor.head()," foot ",actor.point("foot_l"))
	# Her skin: every point hangs on bones that add up to one, and the joints bend instead of breaking.
	var blended:={}
	for obj in actor.find_children("*","MeshInstance3D",true,false):
		if obj.skin==null:continue
		var arrays:Array=obj.mesh.surface_get_arrays(0)
		var weights:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
		var joints:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
		var each:int=weights.size()/arrays[Mesh.ARRAY_VERTEX].size()
		for v in weights.size()/each:
			var sum:=0.
			for j in range(v*each,v*each+each):
				sum+=weights[j]
				if weights[j]<.01 or weights[j]>.99:continue
				var label:=str(obj.skin.get_bind_name(joints[j]))
				if label=="":label=actor.bones.get_bone_name(obj.skin.get_bind_bone(joints[j]))
				blended[label]=true
			check(absf(sum-1.)<.01,"unnormalized weight on "+str(obj.name))
	for joint in ["upperarm_r","lowerarm_r","hand_r","calf_l","index_01_r","thumb_03_r"]:
		check(blended.has(joint),"no skin falloff on "+joint)
	print("M032 bones with blending ",blended.size())
	# Standing still nothing slides; walking and running, a foot on the deck stays where it came down.
	var ground:=9.                             # how high the ball of the foot is when it carries her
	for rate in [0.,1.15,2.7]:
		actor.position=Vector3.ZERO
		actor.rotation.y=0.
		actor.velocity=0.
		actor.planted.clear()
		actor.turning=true
		if rate>0.:actor.walk_to(Vector3(0,0,30.),rate)
		var before:={}
		var all:=[]
		var carried:=0
		var low:=9.
		for i in 260:
			actor.step(1./60.)
			for side in ["l","r"]:
				var ball:Vector3=actor.point("ball_"+side)
				low=minf(low,actor.point("foot_"+side).y)
				if rate==0.:ground=minf(ground,ball.y)
				if i>120 and before.has(side) and ball.y<ground+.004 and before[side].y<ground+.004:
					carried+=1
					all.append(Vector2(ball.x-before[side].x,ball.z-before[side].z).length())
				before[side]=ball
		all.sort()
		# In a run a foot is only still between touching down and pushing off: the middle of all the frames near the ground counts.
		var worst:float=0. if all.is_empty() else (all[-1] if rate<2. else all[all.size()/2])
		print("June slides ",all.map(func(x):return snappedf(x*1000.,.1)) if rate>2. else "")
		print("June ",rate," m/s: lowest ankle ",snappedf(low,.001)," worst slide ",snappedf(worst*1000.,.1)," mm a frame, frames on the ground ",carried)
		check(carried>20,"no footfalls at "+str(rate))
		check(low>.01 and worst<(.004 if rate<2. else .016),"foot contact at "+str(rate))
	q.queue_free()
	sound.queue_free()
	listener.queue_free()
	actor.queue_free()
	for i in 6:await process_frame
	print("M032 issues ",issues)
	quit(1 if issues else 0)
