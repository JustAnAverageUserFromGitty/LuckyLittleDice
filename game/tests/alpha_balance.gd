extends SceneTree
const Brain=preload("res://scripts/rooms/seeker.gd")
const Marco=preload("res://scripts/rooms/marco.gd")
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	# Match _make_polo's stand-in without constructing an entire unparented room.
	var duration:=1.05
	for trial in ["quiet","call","wait_one_stride"]:
		var spam:bool=trial!="quiet"
		var catches:=0
		var heard:=0
		var metres:=0.
		var played:=0.
		var sounds:=0
		var calls:=0
		var audible:=0.
		var drift:=0.
		var count:=0
		for j in 24:
			var s=Brain.new()
			s.place(Marco.START,Rect2(-8.3,-18.3,16.6,17.6),Marco.BLOCKS)
			s.patrol.assign(Marco.PATROL)
			s.config.again=s.config.pause+duration+.28
			s.ear.seed=771+j
			var p:Vector2=[Vector2(0,-1.2),Vector2(4,-5),Vector2(-4,-8),Vector2(-7.5,-11)][j%4]
			var tally:=[0,0]
			var fix:=[Vector2.ZERO,-100]
			s.answered.connect(func(a):
				tally[0]+=1
				fix[0]=a
				fix[1]=0)
			s.stepped.connect(func(_a,_w):tally[1]+=1)
			for k in 2700:
				if spam and k%9==0 and s.call_out(p):
					calls+=1
					if trial=="wait_one_stride" and tally[0]>0:
						s.answer+=s.config.wander
						s.cooldown+=s.config.wander
				var old:Vector2=s.at
				s.update(1./30.,p,0.)
				if tally[0]>0:
					if fix[1]/30.<duration:audible+=1./30.
					fix[1]+=1
					drift+=s.at.distance_to(fix[0])
					count+=1
				metres+=old.distance_to(s.at)
				played+=1./30.
				if s.state=="done":
					catches+=1
					break
			heard+=tally[0]
			sounds+=tally[1]
		if spam:print("Reply audible % ",snappedf(100.*audible/played,.1)," mean distance to last response in m ",snappedf(drift/maxi(1,count),.01))
		print(trial," caught ",catches,"/24, accepted ",calls,", replies ",heard,", m/min ",snappedf(metres*60./played,.1),", audible steps/min ",snappedf(sounds*60./played,.1))
	quit()
