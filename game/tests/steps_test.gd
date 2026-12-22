extends SceneTree
## Steps and clothes (rooms/steps.gd) while really walking in a 3D room: each step is heard as the foot takes the weight, no recording
## twice running, slower is quieter and further apart, a lifted foot is put down when he stops, and a wall muffles. -- [surfaces]
## With "surfaces": walks over every surface in turn, old boots first and then the new steps, for a film with sound.
const Steps:=preload("res://scripts/rooms/steps.gd")
var r
var heard:=[]
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)
func hold(code:Key,down:bool):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=down
	Input.parse_input_event(k)
	Input.flush_buffered_events()
func secs(s:float):
	var to:float=r.t+s
	while r.t<to:await process_frame
class Bare extends "res://scripts/rooms/alpha_room.gd":
	var log_:=[]
	func _init():crossing_in=false
	func _build():
		setup("a0a0a0",.01)
		bounds=Rect2(-2,-60,4,62)
		block(Vector3(0,-.1,-28),Vector3(4,.2,64),"77736a","brick")
	func _footfall():
		super()
		log_.append([t,sin(2.*tread),last_sole,going])
	func _frame(dt:float):walk(dt)
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	load("res://scripts/rooms/room.gd").leave_mouse=true
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	r=Bare.new()
	m.meta.hall=r
	m.meta.add_child(r)
	m.fears.ready_room(r,"F051")
	r.start(m)
	while not r.visible or r.t<.3:await process_frame
	if "surfaces" in OS.get_cmdline_user_args():
		await tour()
		return
	for s in Steps.SURFACES:
		var from:String=Steps.SURFACES[s].get("from",s)
		check(r.steps.family("res://audio/steps/%s/"%from).size()>=3,s+" has recordings")
	for k in ["creak","cloth","rustle","bed","rope_creak","wash"]:check(r.steps.family("res://audio/foley/"+k).size()>=6,k)
	hold(KEY_W,true)
	await secs(7.)
	var walked:Array=r.log_.duplicate()
	check(walked.size()>=15,"steps while walking: %d"%walked.size())
	for i in range(1,walked.size()):
		check(walked[i][1]<-.80,"the foot lands as the body is lowest: %s"%walked[i][1])
		check(walked[i][2]!=walked[i-1][2],"never the same one twice running")
	hold(KEY_SHIFT,true)
	await secs(1.)
	r.log_.clear()
	await secs(5.)
	var slow:Array=r.log_.duplicate()
	check((slow[-1][0]-slow[0][0])/(slow.size()-1)>1.3*(walked[-1][0]-walked[2][0])/(walked.size()-3),"careful steps come slower")
	check(slow[-1][3]<walked[-1][3]*.7,"and are softer")
	hold(KEY_SHIFT,false)
	await secs(.9)
	hold(KEY_W,false)
	var n:int=r.log_.size()
	await secs(1.2)
	var after:int=r.log_.size()
	check(after-n<=1,"at most one foot comes down after he stops")
	await secs(1.5)
	check(r.log_.size()==after and not is_zero_approx(r.tread),"and then it is quiet")
	var there:Vector3=r.cam.position+Vector3(0,0,-6)
	check(r.behind_wall(there)==0.,"nothing in between")
	r.walls=[Rect2(-2,r.cam.position.z-3.,4,.2)]
	check(r.behind_wall(there)>.5 and r.behind_wall(r.cam.position+Vector3(0,0,-1))==0.,"a wall is in the way of what is behind it")
	r._at(r.SOLES[0],there,-10.)
	check(r.view.get_child(-1).attenuation_filter_cutoff_hz<3000.,"and takes the top off")
	print("PASS steps. %.2f s between steps, %.2f careful"%[(walked[-1][0]-walked[2][0])/(walked.size()-3),(slow[-1][0]-slow[0][0])/(slow.size()-1)])
	r._finish(false)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
func tour():
	for kind in [["concrete","concrete"],["steel","grate"],["wood","wood"],["carpet",""],["gravel",""],["grass",""]]:
		r.cam.position.z=0.
		if kind[1]!="":
			r.say("%s, before"%kind[0].to_upper(),3.6)
			for i in 6:
				r._at(load("res://audio/boots/%s%d.wav"%[kind[1],i%5]),r.cam.position-Vector3.UP*1.3,-18.,r.ear.randf_range(.93,1.03))
				await secs(.43)
			await secs(1.4)
		r.ground=kind[0]
		r.say("%s, now"%kind[0].to_upper(),5.)
		hold(KEY_W,true)
		await secs(4.)
		hold(KEY_W,false)
		await secs(1.3)
	r.say("The same step behind a wall",3.)
	r.ground="wood"
	r.walls=[Rect2(-2,r.cam.position.z-2.,4,.2)]
	for i in 5:
		r.steps.land(r,"wood",r.cam.position+Vector3(0,-1.3,-4.),1.8)
		await secs(.5)
	await secs(1.)
	print("PASS tour")
	r._finish(false)
	quit()
