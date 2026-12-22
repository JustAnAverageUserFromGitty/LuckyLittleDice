extends SceneTree
## One instrument for each friend: starts with the collapse preview, loses the right one, keeps the place, and leaves the ordinary tunes alone.
var m
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
		assert(false,what)
func until(f:Callable,what:String):
	for i in 7000:
		if f.call():return
		OS.delay_msec(2)
		await process_frame
	check(false,what)
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	var s=m.sfx
	s.cat_try=0
	await until(func():return s.tracks.has("jazz"),"tunes are made")
	for t in ["jazz","shop","intense"]:
		var plain=s.tracks[t]
		m.phase="shop" if t=="shop" else "play"
		m.round_n=6 if t=="intense" else 1
		m._pick_music()
		await until(func():return s.music.stream==plain,"plain "+t)
		s.set_absences(0,0)
		await until(func():return s.music.stream is AudioStreamSynchronized and s.music.playing,"band "+t)
		check(s.track==t+"~" and absf(s.music.stream.get_sync_stream(0).get_length()-plain.get_length())<.01,"same length "+t)
		s.set_absences(2,0b01010)
		await until(func():return s.music.stream.get_sync_stream_volume(1)<=-59. and s.music.stream.get_sync_stream_volume(3)<=-59.,"Tilly and Biscuit stop")
		for i in [0,2,4,5]:check(s.music.stream.get_sync_stream_volume(i)==0.,"the others go on %d"%i)
		s.set_absences(5,31)
		await until(func():return s.music.stream.get_sync_stream_volume(4)<=-59.,"only Pip")
		check(s.music.stream.get_sync_stream_volume(5)==0.,"Pip plays on")
		s.set_absences(0)
		await until(func():return s.music.stream==plain,"and back "+t)
		check(s.playing_trim==0.,"level as before")
		s._mask=0
	print("PASS friend music")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
