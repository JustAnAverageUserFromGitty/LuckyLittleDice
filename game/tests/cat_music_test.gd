extends "res://tests/friend_music_test.gd"
## The cat tunes in the game's own music system: on in the early game, ready without stopping the old tune, losing layers, dark ending, collapse preview, and away again.
func go(t:String):
	m.phase="shop" if t=="shop" else "play"
	m.round_n=6 if t=="intense" else 1
	m._pick_music()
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
	s.cat_try=3
	await until(func():return s.tracks.has("jazz"),"tunes are made")
	go("jazz")
	check(s.music.playing,"never silent while the cat tunes are made")
	await until(func():return s.tracks.has("cat_jazz") and s.tracks.has("cat_shop"),"both made without being asked")
	for t in ["jazz","shop"]:
		go(t)
		await until(func():return s.music.stream==s.tracks["cat_"+t] and s.music.playing,"cat "+t)
		check(s.tracks["cat_"+t].data.size()==s.tracks[t].data.size() and s.tracks["cat_"+t].loop_end==s.tracks[t].loop_end,"as long as the original "+t)
		check(s.tracks["cat_"+t].data!=s.tracks[t].data,"and there is a cat in it")
	go("jazz")
	var plain=s.tracks["jazz"]
	var cat=s.tracks["cat_jazz"]
	await until(func():return s.music.stream==cat,"table")
	s.music.seek(12.)
	await until(func():return s.music.get_playback_position()>12.,"further on")
	s.cat_try=0;s.set_track(s.want)
	await until(func():return s.music.stream==plain and s.music.playing,"off")
	check(s.music.get_playback_position()>11.9,"keeps its place %.2f"%s.music.get_playback_position())
	s.cat_try=3;s.set_track(s.want)
	await until(func():return s.music.stream==cat,"on")
	go("intense")
	await until(func():return s.music.stream==s.tracks["intense"],"no cat in late rounds")
	go("jazz")
	await until(func():return s.music.stream==cat,"back at the table")
	for left in [2,1]:
		s.cat_try=left
		for t in ["shop","jazz"]:
			go(t)
			await until(func():return s.tracks.has("cat_%s_%d"%[t,left]) and s.music.stream==s.tracks["cat_%s_%d"%[t,left]],"%s, cat %d"%[t,left])
			check(s.tracks["cat_%s_%d"%[t,left]].data.size()==s.tracks[t].data.size(),"same length")
	s.cat_try=3
	go("jazz")
	await until(func():return s.music.stream==cat,"half again")
	s.set_music_distort(1)
	await until(func():return s.music.stream==plain,"no cat when the music is wrong")
	s.set_music_distort(0)
	await until(func():return s.music.stream==cat,"and back")
	s.set_absences(3)
	await until(func():return s.tracks.has("jazz@3") and s.music.stream==s.tracks["jazz@3"],"three layers gone, and no cat")
	s.set_absences(0,0)
	await until(func():return s.music.stream is AudioStreamSynchronized,"the friends' own instruments win")
	s.set_absences(0)
	await until(func():return s.music.stream==cat,"cats again")
	check(s.playing_trim==0.,"level as before")
	# The cat's own songs: a turn each, the original first, and none of them once it sings less.
	var heard:=[]
	for r in 4:
		for t in ["jazz","shop"]:
			m.phase="shop" if t=="shop" else "play"
			m.round_n=r+1 if t=="jazz" else mini(r+1,3)
			m._pick_music()
			var name_:String=s.CAT_SONGS[t][(m.round_n-1+maxi(0,m.played_runs()-1))%s.CAT_SONGS[t].size()]
			var key:String="cat_"+t if name_=="" else "meow_"+name_
			await until(func():return s.tracks.has(key) and s.music.stream==s.tracks[key] and s.music.playing,"round %d: %s"%[r+1,key])
			if key not in heard:heard.append(key)
	check(heard.size()==7,"seven cat tunes in a run: %s"%[heard])
	for n in ["paws","fence","sill","nap","wait"]:
		var song:AudioStreamOggVorbis=s.tracks["meow_"+n]
		check(song.loop and song.get_length()>55.,"%s loops, %.2f s"%[n,song.get_length()])
	m.phase="play";m.round_n=2
	s.cat_try=2;m._pick_music();s.set_track(s.want)
	await until(func():return s.music.stream==s.tracks["cat_jazz_2"],"its own songs go first")
	s.cat_try=0;s.set_track(s.want)
	await until(func():return s.music.stream==s.tracks["jazz"],"and with it gone there is only the original")
	print("PASS cat music")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
