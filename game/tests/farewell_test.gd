extends "res://tests/friend_music_test.gd"
## The piano in the true ending: starts with it, only there, plays past the last line, a click leaves, title music comes back.
func to_sleep():                                      # click through Pip's lines until Pip sleeps
	for i in 4000:
		if m.endings.pip.modulate.r<.6 and m.endings.text.text=="":return
		m.endings._go=true
		await create_timer(.05).timeout
	check(false,"Pip falls asleep")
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
	m.text_speed=9999.
	var s=m.sfx
	var e=m.endings
	check(load(s.FAREWELL) is AudioStreamMP3 and absf(load(s.FAREWELL).get_length()-188.5)<.3 and not load(s.FAREWELL).loop,"whole piece, once")
	e.play("kind")
	while e.active:
		e._go=true
		if e.choice_row.get_child_count()>0:e._choice=0
		check(not s.farewell_playing(),"not in the other endings")
		await create_timer(.05).timeout
	await create_timer(.5).timeout
	m.menus.title.visible=false
	s.set_dark(.94);s.set_morph(.9)                   # as late as it gets
	e.play("away")
	await create_timer(.5).timeout
	check(s.farewell_playing(),"the piano")
	check(s.music.stream_paused,"and nothing under it")
	check(s.farewell.bus==&"Master" and s.farewell.pitch_scale==1.,"not slowed or muffled by the dark")
	var loud:float=s.farewell.volume_db
	s.music_vol=.4;s.apply_volume()
	check(s.farewell.volume_db<loud-5.,"follows the music slider")
	s.music_vol=.8;s.apply_volume()
	await to_sleep()
	await create_timer(8.).timeout
	check(e.active and s.farewell_playing() and e.hint.visible,"plays on while Pip sleeps, and says you can go")
	if "whole" in OS.get_cmdline_user_args():
		s.farewell.seek(186.)                         # to the end by itself
	else:
		e._go=true
	await until(func():return e.big.text=="Pip is asleep.","then the card")
	check(s.music.stream_paused,"still nothing under it")
	await create_timer(2.).timeout
	check(s.music.stream_paused,"not even while the piano fades")
	await until(func():return not e.active,"and the ending closes")
	check(e.has_seen("away"),"counted")
	await create_timer(1.5).timeout
	check(not s.farewell_playing() and not s.music.stream_paused and m.menus.title.visible,"title, with its own song")
	s.music_vol=0.;s.apply_volume()                   # music off: nobody waits for a silent piano
	m.menus.title.visible=false
	e.play("away")
	await to_sleep()
	await create_timer(1.5).timeout
	check(e.big.text!="","straight on with the music off")
	print("PASS farewell")
	quit()
