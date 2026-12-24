extends SceneTree
## A room closes while its helpers on the other cores are still working out his arms. They may not reach for anything that is gone.
## All cores are kept busy first, so that it happens every time and not once in a hundred.  -s tests/leaves_busy.gd -- F013   (a renderer)
class Ears extends Logger:
	var heard:=[]
	func _log_error(_f:String,_file:String,_line:int,code:String,why:String,_n:bool,_type:int,_t:Array[ScriptBacktrace]):heard.append(why if why!="" else code)
func _init():call_deferred("run")
func run():
	load("res://scripts/rooms/room.gd").leave_mouse=true
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	await create_timer(1.).timeout
	var ears:=Ears.new()
	OS.add_logger(ears)
	var bad:=0
	for id in OS.get_cmdline_user_args():
		var room=load(m.fears.Registry.room_path(id)).new()
		m.meta.add_child(room)
		m.fears.ready_room(room,id)
		room.make_fast=true
		room.start(m,true)
		var began:=Time.get_ticks_msec()
		while not room.made_ready and Time.get_ticks_msec()-began<20000:await process_frame
		room.go_on()
		while room.t<1.5 and Time.get_ticks_msec()-began<26000:await process_frame
		ears.heard.clear()
		var busy:=[]
		for i in OS.get_processor_count()*2:busy.append(WorkerThreadPool.add_task(func():OS.delay_msec(120),true))
		var asked:=0
		for i in 12:
			await process_frame
			asked=room.elbows.values().filter(func(e):return e.task>=0).size()
			if asked==2:break
			if i==3:                       # his hands are down here: he lifts them now
				for side in room.arms:
					room.arms[side].arm.visible=true
					room.elbows[side].set_meta("next",-9.)
					room._elbow(side,room.arms[side])
		room.queue_free()
		await process_frame
		await create_timer(.8).timeout
		for b in busy:WorkerThreadPool.wait_for_task_completion(b)
		var said:=ears.heard.filter(func(w):return not "leaked" in w)
		if asked==0 or not said.is_empty():bad+=1
		print("%s %s: closed with %d arms still being worked out, %d errors %s"%["PASS" if asked>0 and said.is_empty() else "FAIL",id,asked,said.size(),said.slice(0,2)])
	OS.remove_logger(ears)
	print("PASS leaves_busy" if bad==0 else "FAIL leaves_busy")
	quit(bad)
