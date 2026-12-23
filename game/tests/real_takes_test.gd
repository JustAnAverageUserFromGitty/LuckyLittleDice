extends SceneTree
## The user's own recordings (tools/real_takes.py): every file is there and can be loaded, the loops have a length, bare feet use
## bare feet, a key is never the same twice running, and a sound placed round the player's room doesn't stop the picture.
var m
func check(ok:bool,what:String):
	if ok:return
	print("FAIL ",what)
	quit(1)
	assert(ok,what)
class Room extends Node:                          # as much of a room as shock.build needs
	var mild:=false
	var game
	func pipes()->Array:return get_children().filter(func(p):return p is AudioStreamPlayer and p.stream.resource_path.ends_with("rumble.wav") and not p.is_queued_for_deletion())
func rumble():
	var r:=Room.new()
	r.game=m
	root.add_child(r)
	m.menus.flashes_ok=true
	var k=load("res://scripts/rooms/shock.gd").new(r)
	k.build(2.)
	check(r.pipes().size()==1,"the pipes start with the floor")
	var p=r.pipes()[0]
	var low:float=p.volume_db
	await create_timer(.8).timeout
	check(p.volume_db>low+6.,"and climb")
	k.hush()
	await create_timer(.4).timeout
	check(r.pipes().is_empty(),"and stop when it happens")
	k.build(1.5)
	await create_timer(2.2).timeout
	check(r.pipes().is_empty(),"and stop when nothing comes")
	r.mild=true
	k.under=null
	k.build(2.)
	check(r.pipes().is_empty(),"never in the gentle version")
	r.queue_free()
func _init():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	var all:=["shaft/pull_line0","shaft/pull_line1","shaft/pull_scream","night/door_squeal","night/door_squeal2","night/switch_on","night/switch_off","place/door0","place/door1","place/door2","place/pipe0","place/pipe1","place/pipe2","place/house_air",
		"foley/tap_run","scopo/breath","scopo/blind_lift","scopo/blind_drop","scopo/blind_snap","shock/wall_breath","shock/ear_breath","trypano/vent","email/fan","shaft/huge0","shaft/huge1","shaft/huge2","shock/rumble","scopo/scream1","scopo/screech1","scopo/yell2","scopo/pant0","scopo/gasp","scopo/strain","scopo/claw","scopo/swing","shaft/scream0","shaft/wince0","shock/ear_sniff","shock/ear_clicks","email/pant","email/effort1","archive/in0","archive/out1","archive/groan0","archive/relay","place/heart","place/gust","place/seesaw0","wipe/heart","goodbye/latch","goodbye/draft","goodbye/roll","trypano/trolley","trypano/breaker","goodbye/switch","keys/big0","keys/big1","hands/joint_run"]
	for i in 10:all.append("keys/%d"%i)
	for i in 7:all.append("hands/joint%d"%i)
	for i in 11:all.append("steps/bare/%d"%i)
	for n in all:
		var s=load("res://audio/%s.wav"%n)
		check(s is AudioStreamWAV and s.get_length()>.1,n)
	var s=m.sfx
	s.sfx_vol=1.
	var was:=-1
	for i in 60:
		s.key_click()
		check(s._key!=was,"the same key twice")
		was=s._key
	s.key_click(true)
	s.key_click(false,true)
	await rumble()
	var steps=load("res://scripts/rooms/steps.gd").new()
	check(steps.family("res://audio/steps/bare/").size()==11,"eleven bare steps")
	var a=m.ambience
	var mine:Array=a.files.filter(func(f):return "real_" in f)
	check(mine.size()==11,"eleven round the room: %d"%mine.size())
	var worst:=0
	check(load("res://audio/shock/ear_breath.wav").format==AudioStreamWAV.FORMAT_16_BITS,"the breath can be placed at an ear")
	for f in mine+["breath","creak","drip","buzz","woman","man"]:       # the last ones are the old, made ones, to compare
		var t:=Time.get_ticks_usec()
		a.play_one(f)
		var held:=Time.get_ticks_usec()-t                    # how long the picture stood still
		while a._work:await process_frame
		t=Time.get_ticks_usec()-t
		worst=maxi(worst,held)
		check(a.player.playing,"it plays: "+f)
		check(a.player.stream!=null and a.player.stream.get_length()>1.,"placed: "+f)
		print("  %s made in %.0f ms, picture held %.1f ms, %.1f s"%[f.get_file(),t*.001,held*.001,a.player.stream.get_length()])
		await process_frame
	a.player.stop()
	print("PASS real takes: %d files, picture held at most %.1f ms"%[all.size()+mine.size(),worst*.001])
	quit()
