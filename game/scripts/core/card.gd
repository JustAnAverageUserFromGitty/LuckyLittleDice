extends RefCounted
## Lets the graphics card's driver finish the programs for everything new before a picture needs them. (the user, 2026-12-23: "insane lag spike")
## On a new player's computer the driver translates every program once more for its own card, a quarter to half a second each, and the picture
## waits for whatever it needs. In one room that was seventeen seconds of standing still, in pieces. Godot can do it on other processor threads,
## but only starts when some 3D picture is drawn, and then this very picture waits. So an empty one is drawn first: it starts the work and needs none.
## Godot also has to know how finely edges are smoothed, or it makes all of them for the wrong kind of picture: Graphics.take tells it.
static var eye: SubViewport
static var done := -1             # how many programs had been asked for when all of them were last finished

## Starts the work and does not wait.
static func start() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or DisplayServer.get_name() == "headless": return
	if not is_instance_valid(eye):
		eye = SubViewport.new()
		eye.size = Vector2i(2,2)
		eye.own_world_3d = true
		eye.add_child(Camera3D.new())
		tree.root.add_child(eye)
	eye.render_target_update_mode = SubViewport.UPDATE_ONCE

## After putting things into a 3D world, before drawing them: await this. Two pictures if there was nothing new.
static func settle(limit := 8.) -> void:
	if DisplayServer.get_name() == "headless": return
	var tree := Engine.get_main_loop() as SceneTree
	start()
	await RenderingServer.frame_post_draw
	if asked() == done: return              # nothing new since the last time everything was finished, not only nothing of mine
	var from := Time.get_ticks_msec()
	while Time.get_ticks_msec()-from < limit*1000.:
		# Something of the game's own may be busy on one thread for long. That is no reason to wait.
		var now := asked()
		var need := maxi(1,OS.get_processor_count()-(1 if Time.get_ticks_msec()-from > 2500 else 0))
		var gate := Gate.new()
		gate.need = need
		var task := WorkerThreadPool.add_group_task(gate.stand,need,need,true,"is the card done")
		while not WorkerThreadPool.is_group_task_completed(task): await tree.process_frame
		WorkerThreadPool.wait_for_group_task_completion(task)
		if gate.full:
			done = now
			return
		for i in 3: await tree.process_frame

static func asked() -> int:
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH)+RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE)

## Nobody tells when the work is done. But if every thread has time to stand here at once, none of them is working. At most 12 ms.
class Gate:
	var need := 1
	var here := 0
	var full := false
	var lock := Mutex.new()
	func stand(_i: int) -> void:
		lock.lock()
		here += 1
		if here >= need: full = true
		lock.unlock()
		var until := Time.get_ticks_usec()+12000
		while not full and Time.get_ticks_usec() < until: OS.delay_usec(300)
		lock.lock()
		here -= 1
		lock.unlock()
