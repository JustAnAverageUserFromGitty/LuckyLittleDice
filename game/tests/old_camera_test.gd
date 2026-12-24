extends "res://tests/hall_fears_play.gd"
## The sound of the old camera (rooms/old_camera.gd): it hisses, the tape slips, and every setting that should stop it does.
##   -s tests/old_camera_test.gd -- F002 [shots]
func shadows():
	var c=r.old_camera
	check(c!=null,"the room has it")
	m.menus.camera_filter=2
	m.menus.flashes_ok=true
	r.tape=true
	c.due=1e9
	await until(func():return c.level>=1.,6.,"the hiss")
	check(c.hiss.playing and absf(c.hiss.volume_db-c.HISS-linear_to_db(m.sfx.sfx_vol))<.1,"it hisses at the level it should")
	# paused
	pause_(true)
	check(c.hiss.stream_paused,"silent in a pause")
	pause_(false)
	check(not c.hiss.stream_paused,"and back after it")
	# the tape slips
	await until(func():return r.t>r.controls_at+4.2,12.,"the first seconds")
	c.due=0.
	await until(func():return c.slips==1,2.,"a slip")
	check(c.slip.playing and c.due>r.t+20.,"it is heard, and the next one is a while off")
	var most:=0.
	var from:float=r.t
	while c.from>=0. and r.t<from+3.:
		var f:=fault()
		if f>most+.05:
			most=f
			await shot("slip")
		await process_frame
	check(most>.15,"the picture tears: %.2f"%most)
	check(c.from<0. and fault()==0.,"and is whole again")
	# softer on Tape, none on Clean, none with the tape off (V), none when flicker is off
	m.menus.camera_filter=1
	await until(func():return absf(c.level-.55)<.01,4.,"softer")
	m.menus.camera_filter=0
	c.due=0.
	await until(func():return not c.hiss.playing,4.,"silence on Clean")
	check(c.slips==1,"no slip on Clean")
	m.menus.camera_filter=2
	await until(func():return c.level>=1.,4.,"back")
	r.tape=false
	await until(func():return not c.hiss.playing,4.,"silence without the tape")
	r.tape=true
	m.menus.flashes_ok=false
	c.due=0.
	await wait(.5)
	check(c.slips==1,"no slip with flicker off")
	m.menus.flashes_ok=true
	var was:float=m.sfx.sfx_vol
	m.sfx.sfx_vol=0.
	await wait(.2)
	check(c.hiss.volume_db<-70.,"the sound slider reaches it")
	m.sfx.sfx_vol=was
	print("LOG ",r.log_lines)
	print("PASS old camera")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
	await create_timer(30.).timeout               # the run it was made from does not go on

func fault()->float:
	var f=r.lens.material.get_shader_parameter("fault")
	return 0. if f==null else f

func pause_(on:bool):r.pause_room(on)
