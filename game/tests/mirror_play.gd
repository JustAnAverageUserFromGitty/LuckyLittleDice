extends "res://tests/alpha_test.gd"
## Plays the whole of "Next in the Mirror" with the real keys and prompts.
##   -s tests/mirror_play.gd -- F095 [look|film|gentle|wrong]
## look saves a picture at every step, film walks at a person's pace for a recording, wrong picks his drawer first.
var looking:=false
var film:=false
var n:=0

func shoot(id:String):
	if not looking:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://look_%02d_%s.png"%[n,id])
	n+=1

func hold(code:Key,down:bool):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)

## Turn toward a point the way a person does: start, travel, settle.
func face(p:Vector3,seconds:=.7):
	var d:Vector3=p-r.cam.position
	await aim_at(atan2(-d.x,-d.z),atan2(d.y,Vector2(d.x,d.z).length()),seconds)

func aim_at(y:float,q:float,seconds:=.7):
	var y0:float=r.yaw
	var q0:float=r.pitch
	var steps:=maxi(2,int(seconds*30.*(1.5 if film else .5)))
	for i in steps:
		var k:=smoothstep(0.,1.,(i+1.)/steps)
		r.yaw=lerp_angle(y0,y,k)
		r.pitch=lerpf(q0,q,k)
		await process_frame

## Walk with the W key, looking where he goes or keeping his eyes on something.
func go(x:float,z:float,near:=.10):
	var tries:=0
	hold(KEY_W,true)
	while Vector2(x-r.cam.position.x,z-r.cam.position.z).length()>near and tries<400:
		var want:=atan2(-(x-r.cam.position.x),-(z-r.cam.position.z))
		r.yaw=lerp_angle(r.yaw,want,.16)
		r.pitch=lerpf(r.pitch,-.08,.1)
		if absf(angle_difference(r.yaw,want))>1.:hold(KEY_W,false)
		else:hold(KEY_W,true)
		tries+=1
		await process_frame
	hold(KEY_W,false)
	assert(tries<400,"could not walk to %s %s, stuck at %s"%[x,z,r.cam.position])

## Round the crate, between it and the table.
func drawer_at(side:int):
	await go(.15,-1.75)
	await go(side*.85,-1.75 if side<0 else -1.45)

func press(words:String,wait:=true):
	var tries:=0
	while r.offered!=words and tries<200:
		tries+=1
		await process_frame
	assert(r.offered==words,"wanted '%s', was offered '%s' at %s stage %d"%[words,r.offered,r.cam.position,r.stage])
	if film:await frames(16)
	key(KEY_E)
	if not wait:return
	await process_frame
	var i:=0
	while is_instance_valid(r) and not r.job.is_empty() and i<400 and r.job.hold<1e8:
		i+=1
		if looking and i%9==0:await shoot(words.to_snake_case().left(14))
		await process_frame

func pause_here():
	key(KEY_ESCAPE)
	var was:=[r.t,r.cam.position,r.stage,r.sheet_up,r.centre.position]
	await frames(6)
	assert(r.room_paused and [r.t,r.cam.position,r.stage,r.sheet_up,r.centre.position]==was)
	key(KEY_ESCAPE)

## The man in an honest glass is exactly where you are, and the picture of a point lands where optics says.
func honest():
	var worst:=0.
	for p in [Vector3(-1.2,0,1.4),Vector3(.9,0,-1.),Vector3(.1,0,-1.9),Vector3(-1.5,0,-.4)]:
		r.cam.position=Vector3(p.x,r.eye,p.z)
		await frames(3)
		for q in [Vector3(.62,1.98,2.5),Vector3(1.5,1.2,-1.97),Vector3(-.4,1.,0.),Vector3(1.9,1.5,1.)]:
			if not r.glass.visible_at(q,-.02):continue
			# Straight line from the eye to the mirrored point, against the mirror camera's own picture of the real point.
			var there:Vector3=r.glass.other_side(q)
			var u:float=(r.glass.global_position.z-r.cam.global_position.z)/(there.z-r.cam.global_position.z)
			var hit:Vector3=r.cam.global_position.lerp(there,u)-r.glass.global_position
			var uv:=Vector2(hit.x/r.glass.wide.x+.5,.5-hit.y/r.glass.wide.y)
			var pic:Vector2=r.glass.eye.unproject_position(q)/Vector2(r.glass.picture.size)
			worst=maxf(worst,Vector2(1.-pic.x-uv.x,pic.y-uv.y).length())
		if r.actor:assert(r.actor.global_position.distance_to(r.cam.global_position)<.001)
	print("Honest mirror: worst error ",snappedf(worst*1920.,.01)," px of 1920")
	assert(worst<.002)

func play_F095():
	var gentle:=mode.ends_with("_gentle") or "gentle" in OS.get_cmdline_user_args()
	looking="look" in OS.get_cmdline_user_args()
	film="film" in OS.get_cmdline_user_args()
	while r.t<(5.2 if film else 3.7):await process_frame
	assert(r.stage==r.DARK and r.soft==gentle and (r.actor==null)==gentle)
	if not looking and not film:
		var home:Vector3=r.cam.position
		await honest()
		r.cam.position=home
	await shoot("start")
	await go(-.75,-1.2)
	await face(r.SWITCH)
	await press("Switch on the lamps")
	await frames(40)
	await go(.15,-.9)
	await aim_at(0.,-.03)
	await shoot("lit")
	if film:
		await go(.65,-1.1)
		await aim_at(0.,-.03)
		await go(-.5,-1.)
		await aim_at(.1,0.)
		await frames(40)
	var odd:="odd" in OS.get_cmdline_user_args()
	if odd:
		await go(-.5,1.3)
		await face(r.KNOB)
		await press("Try the door")
		assert(r.door_open.x<.001 and r.stage==r.LOCKED)
	else:
		await go(-.95,-1.5)
		await face(r.LOCK)
		await press("Open the drawer")
		assert(r.stage==r.KEY)
		if not film:await pause_here()
	await go(.2,-1.1)
	await face(r.glass.other_side(r.KEY_AT))
	await shoot("key")
	if film:await frames(30)
	await go(.96,-1.5)
	await face(r.glass.other_side(r.KEY_AT),.5)
	await press("Reach behind the locker")
	assert(r.stage==r.UNLOCK)
	await go(-.95,-1.4)
	await face(r.LOCK)
	await press("Unlock the drawer")
	while r.stage!=r.PAPER or not r.job.is_empty():await process_frame
	await shoot("open")
	await press("Take the paper")
	await frames(20)
	await shoot("backwards")
	if film:await frames(50)
	await go(0.,-1.45)
	await aim_at(0.,-.1)
	await press("Hold it up to the glass",false)
	await frames(75)
	if not film:await pause_here()
	await shoot("read")
	if film:await frames(60)
	await press("Lay it down")
	assert(r.stage==r.CRATE)
	while r.held<0. or not r.job.is_empty():await process_frame
	# The glass only changes where nobody is looking, unless he never stops looking.
	if odd:
		await aim_at(.1,-.1)
		await frames(20)
		var was:bool=r.chair.visible
		await frames(460)
		assert(r.chair.visible)
		print("Stared: chair before ",was,", after ",r.chair.visible)
	await go(.5,-.9)
	await face(r.CRATE_AT,.8)
	await frames(6)
	assert(r.chair.visible and r.told.has("chair"))
	await aim_at(.25,-.12,.8)
	await shoot("chair")
	if film:await frames(45)
	await go(1.0,.95)
	await face(r.CRATE_AT)
	await press("Pick up the crate")
	assert(r.carrying=="crate")
	await frames(24)
	await shoot("carry")
	await go(-.1,.2)
	await aim_at(.1,-.05)
	await shoot("carry_glass")
	await go(-.4,-.55)
	await face(r.SPOT+Vector3(0,.6,0))
	await press("Set it down")
	assert(r.stage==r.PICK and r.solid.size()==2)
	await go(.35,-.75)
	await aim_at(0.,-.08)
	await frames(95)
	assert(r.choice!=0 and r.glass_bo.visible)
	await shoot("he_points")
	if "wrong" in OS.get_cmdline_user_args() or not film:
		await drawer_at(r.choice)
		await aim_at(0.,-.2)
		await press("Open the left drawer" if r.choice<0 else "Open the right drawer")
		assert(r.stage==r.PICK and r.contradictions==0)
	await go(0.,-.95)
	await drawer_at(-r.choice)
	await aim_at(0.,-.2)
	await press("Open the left drawer" if r.choice>0 else "Open the right drawer")
	assert(r.stage==r.BO and r.contradictions==1)
	await shoot("bo")
	await press("Take him out")
	await go(.2,-1.5)
	await aim_at(.1,-.12)
	await frames(10)
	await shoot("bo_glass")
	if film:await frames(30)
	await face(r.SPOT+Vector3(0,.3,0))
	await press("Sit him down")
	assert(r.stage==r.AGAIN)
	await aim_at(.1,-.04,.5)
	await frames(20)
	await shoot("he_stays")
	await frames(70)
	await shoot("he_stays")
	await frames(70)
	await shoot("he_looks")
	if film:await frames(40)
	await aim_at(PI,0.,1.)
	await frames(20)
	if r.actor:assert(r.trick=="" or r.t-r.trick_at<7.6)
	while r.trick!="":await process_frame
	await go(.1,-.7)
	await aim_at(0.,-.06,1.)
	await frames(80)
	assert(r.cue_at>0.)
	await shoot("again")
	await drawer_at(-r.choice)
	await aim_at(0.,-.2)
	await press("Open the left drawer" if r.choice>0 else "Open the right drawer")
	assert(r.stage==r.SLIP)
	await frames(50)
	await go(.2,-1.35)
	await face(Vector3(0,.76,-2.4))
	await press("Read the slip")
	await frames(30)
	await shoot("slip")
	if film:await frames(70)
	await press("Put it down")
	assert(r.stage==r.SIT)
	await aim_at(0.,0.,.6)
	await go(.3,-1.0)
	await aim_at(.1,-.02)
	await frames(60)
	if r.actor:assert(r.trick=="back")
	await shoot("his_back")
	if film:await frames(50)
	await face(r.SPOT+Vector3(0,.4,0))
	await press("Get down beside it",false)
	var i:=0
	while r.stage==r.SIT:
		i+=1
		if i%14==0:await shoot("end_"+r.trick)
		await process_frame
	assert(r.stage==r.DOOR)
	while not r.job.is_empty():await process_frame
	if r.actor:assert(not r.actor.visible)
	await go(.35,-.9)
	await aim_at(.15,-.02)
	await frames(25)
	await shoot("gone")
	if film:await frames(60)
	await go(-.5,1.3)
	await face(r.KNOB)
	await shoot("door")
	print("PACE ",r.log_lines," end ",snappedf(r.t,.1))
	await press("Open the door",false)
	for k in 90:
		if looking and k%15==14 and is_instance_valid(r):await shoot("leave")
		await process_frame
