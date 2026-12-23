extends "res://tests/friend_music_test.gd"
## The cat in the music follows the story, leaves with the first goodbye, and stays gone. Two starts in one profile: "first", then "again".
func has_cat()->bool:
	var s=m.sfx
	for k in s.tracks:
		if (k.begins_with("cat_") or k.begins_with("meow_")) and s.music.stream==s.tracks[k]:return true
	return false
func plain(t:String,what:String):
	m.phase="shop" if t=="shop" else "play"
	m.round_n=1
	m.hands=3
	m._pick_music()
	await until(func():return m.sfx.music.stream==m.sfx.tracks[t] and m.sfx.music.playing,what)
	await until(func():return m.sfx._mix_worker==null,"a tune already being made is finished")
	await create_timer(1.2).timeout                  # and no cat turns up a moment later
	check(not has_cat() and m.sfx._mix_worker==null,what+", and it stays")
func stage(sr:int):
	m.hz.answers["group_photo"]=true
	m.hz.answers["fake_end"]=true
	for k in ["admitted","devlog"]:
		if not m.hz.meta.has(k):m.hz.meta.append(k)
	m.runs=0
	m.hz.answers["story"]=float(sr)
	m.clock.data(m.hz.answers,sr).story=sr
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var again:="again" in OS.get_cmdline_user_args()
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.tut=-1
	var s=m.sfx
	await until(func():return s.tracks.has("jazz"),"tunes are made")
	if again:
		check(m.hz.meta.has("cat_gone_1"),"saved in the slot")
		check(s.cat_left==0,"gone at the next launch")
		await plain("jazz","table after a new launch")
		await plain("shop","shop after a new launch")
		m.start_file("user://test_save_2.json")
		m.new_run()
		check(s.cat_left==3,"a completely fresh save has the innocent music")
		m.phase="play";m.round_n=1;m.hands=3;m._pick_music()
		await until(func():return has_cat() and s.music.playing,"and it is really playing")   # the first tune, or one of the new songs (cat_songs.py)
		m.start_file("user://test_save.json")
		m.new_run()
		check(s.cat_left==0,"the old save still has none")
		await plain("jazz","old save")
		print("PASS cat_story again")
		quit()
		return
	check(s.cat_left==3,"early game: half of the tune")
	m.phase="play";m._pick_music()
	await until(func():return s.music.stream==s.tracks.get("cat_jazz"),"early table")
	var seen:=[]
	for sr in [1,4,8,12,20,30]:
		stage(sr)
		m._apply_uncanny()
		seen.append([m.arc_stage(),s.cat_left])
	print("stage and cat: ",seen)
	check(seen.map(func(x):return x[1])==[3,3,3,2,1,0],"less and less with the story")
	stage(12)
	m._apply_uncanny()
	check(s.cat_left==2 and not m.hz.meta.has("cat_gone_1"),"running low is not the same as gone")
	m.busy=false
	m.hz.fade[0]=3
	m.friends.die(0)
	check(m.friends.busy,"the goodbye is running")
	m._apply_uncanny()
	check(s.cat_left==2,"not before the goodbye is over")
	await until(func():return not m.friends.busy,"goodbye over")
	check(m.hz.meta.has("cat_gone_1") and s.cat_left==0,"gone with the first friend")
	await plain("jazz","table: the same tune without the cat")
	await plain("shop","shop does not bring it back")
	m.hz.fade[0]=0;m.hz.replaced[0]=true
	m._rebuild_faces();m._apply_uncanny()
	await plain("jazz","a friend brought back does not bring it back")
	m.hz.answers["wounds"]=3
	m._rebuild_faces()
	m.hz.answers["wounds"]=0;m.hz.answers["sewn"]=0;m.hz.answers["wrapped"]=false;m.glow=100.
	m._rebuild_faces();m._apply_uncanny()
	await plain("jazz","healing Pip does not bring it back")
	m.arc.false_normal=5.
	m._rebuild_faces();m._apply_uncanny()
	check(s.dark==0. and s.cat_left==0,"nor does the day when everything looks normal")
	m.arc.false_normal=0.
	stage(1)
	m._apply_uncanny()
	check(s.cat_left==0,"nor an earlier stage")
	stage(12)
	s.set_music_distort(1);s.set_music_distort(0)
	m.hz.answers["losses"]=int(m.hz.answers.get("losses",0))+1
	m.new_run()
	check(s.cat_left==0,"nor losing and starting again")
	await plain("jazz","next run")
	m._save()
	print("PASS cat_story first")
	quit()
