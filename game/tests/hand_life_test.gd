extends SceneTree
## Are the hands of the 3D rooms alive? No window needed. A pretend arm writes down what every joint does while he reaches,
## holds and lets go: the fingers must arrive one after another, the wrist after the arm, and nothing may stand perfectly still;
## and yet a hand that holds something must end exactly on it.   -s tests/hand_life_test.gd
class Paper extends Node3D:
	var fore:=.26
	var upper:=.30
	var bend:={}
	var at:=Transform3D()
	func _turn(bone:String,b:float,_out:float,_round:=0.):bend[bone]=-b
	func reach(t:Transform3D,_s:Vector3,_p:Vector3):at=t
var bad:=0
func ok(yes:bool,what:String):
	print("ok   " if yes else "FAIL ",what)
	if not yes:bad+=1
func _init():
	var m=preload("res://scripts/cinema/arm_motion.gd").new()
	var a:=Paper.new()
	m.setup(a,1.)
	const DT:=1./60.
	var t:=10.
	for i in 60:
		m.rest()
		m.step(t,DT)
		t+=DT
	var how:=Basis.from_euler(Vector3(.3,.4,-.2))
	var to_:=Vector3(.1,-.2,-.45)
	var grip:=[[.7,.9,.5],[.75,.95,.5],[.8,.95,.55],[.85,1.,.6],[.3,.4,.4]]
	var got:={}
	var hand_at:=-1.
	var wrist_at:=-1.
	var past:=0.
	# He reaches and closes on it.
	for i in 150:
		var u:=i*DT
		m.rest()
		m.aim(1.,to_,how,.1,.1,0.,0. if u<.8 else 1.)
		if u>.8:m.close_on(grip,1.)
		m.step(t,DT)
		if hand_at<0. and a.at.origin.distance_to(to_)<.03:hand_at=u
		var off:float=a.at.basis.get_rotation_quaternion().angle_to(how.get_rotation_quaternion())
		if wrist_at<0. and off<.06:wrist_at=u
		if wrist_at>0. and u<.8:past=maxf(past,off)
		for f in 5:for k in 3:
			var n:String=(["index","middle","ring","little","thumb"][f])+str(k)
			if u>.8 and not got.has(n) and absf(a.bend[n]-grip[f][k])<.15*grip[f][k]:got[n]=u-.8
		t+=DT
	print("hand there after ",snappedf(hand_at,.01),"  wrist after ",snappedf(wrist_at,.01),"  swings on by ",snappedf(past,.001)," rad")
	print("closed after ",got)
	ok(got.size()==15 and got.values().max()<.55,"every joint gets there, in time")
	ok(got.index1<got.index0 and got.index0<got.index2 and got.little1<got.little0 and got.little0<got.little2,"middle joint first, tip last")
	ok(got.little1-got.index1>=.08,"not all fingers at once, the little one last")
	ok(past>.004 and past<.25,"the wrist settles instead of stopping dead")
	ok(a.at.origin.distance_to(to_)<.002,"the hand is where it holds")
	# He holds on, for a while.
	var least:={}
	var most:={}
	var off_:=0
	for i in 720:
		m.rest()
		m.aim(1.,to_,how,.1,.1,0.,1.)
		m.close_on(grip,1.)
		m.step(t,DT)
		for n in a.bend:
			least[n]=minf(least.get(n,9.),a.bend[n])
			most[n]=maxf(most.get(n,-9.),a.bend[n])
		if a.bend.index1<grip[0][1]*.985 and a.bend.little1<grip[3][1]*.985:off_+=1
		t+=DT
	var range_:=[]
	for n in ["index1","middle1","ring1","little1","thumb1"]:range_.append(snappedf(most[n]-least[n],.001))
	print("while holding, each finger moves by ",range_," rad; index and little loose together in ",off_," frames")
	ok(range_.min()>.012 and range_.max()<.12,"it shifts its grip, only a little")
	ok(off_<20,"never lets go with all of them")
	# exact curls (a rope, a needle)
	for i in 90:
		m.rest()
		m.aim(1.,to_,how,.1,.1,0.,1.)
		m.shape(Vector4(.46,.52,.62,.70),.42,0.,1.)
		m.step(t,DT)
		t+=DT
	ok(absf(a.bend.index1-1.6*.46*.92)<.03 and absf(a.bend.little0-1.35*.70*1.06)<.03,"exact curls stay exact")
	# open and idle: nothing is ever still
	var moved:=0
	var before:={}
	for i in 240:
		m.rest()
		m.aim(1.,to_,how,.3,.3)
		m.step(t,DT)
		var any:=false
		for n in a.bend:any=any or absf(a.bend[n]-before.get(n,-9.))>.00005
		moved+=int(any)
		before=a.bend.duplicate()
		t+=DT
	ok(moved>=239,"an open hand is never quite still")
	a.free()
	print("PASS hand life" if bad==0 else "%d FAILED"%bad)
	quit(bad)
