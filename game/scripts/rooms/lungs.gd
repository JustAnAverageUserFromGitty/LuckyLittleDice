extends AudioStreamPlayer
## His own breath, one at a time: ten in, ten out, all of them the user's, never the same one twice in a row. It used to be
## twelve seconds that went round. How fast follows from how much there is of it, and his chest and head move with what is heard.
##   step(dt, much, bearing)      much 0..1.  Not called while the room is paused, so nothing goes on
const DIR:="res://audio/breath/"
var ins:=[]
var outs:=[]
var odds:=RandomNumberGenerator.new()
var in_:=false
var next:=0.
var t:=0.
var last:=[-1,-1]
var began:=0.
var long_:=1.
var fast:=0.
var said:=[]                                  # tests: [when, "in3"]

func _init():
	for i in 10:
		for q in [["in",ins],["out",outs]]:
			var path:String=DIR+q[0]+str(i)+".wav"
			if ResourceLoader.exists(path):q[1].append(load(path))

## In the place of a room's old breath loop: loops.breath, everything else about it stays.
static func into(room):
	if not room.loops.has("breath"):return
	var l:Dictionary=room.loops.breath
	var p=load("res://scripts/rooms/lungs.gd").new()
	p.bus=l.p.bus
	p.volume_db=-80.
	l.p.get_parent().add_child(p)
	l.p.queue_free()
	l.p=p
	l.db-=2.                                     # single breaths stand out more than the old loop did

func step(dt:float,much:float,bearing=null):
	t+=dt
	if much<.02 or ins.is_empty() or outs.is_empty():
		next=minf(next,t)
		if much<.02:return
	fast=lerpf(fast,much,1.-exp(-dt*.9))
	if t>=next:
		in_=not in_
		var all:=ins if in_ else outs
		var n:=odds.randi()%all.size()
		if n==last[int(in_)]:n=(n+1+odds.randi()%(all.size()-1))%all.size()
		last[int(in_)]=n
		stream=all[n]
		# In is quicker than out, and after out there is a small rest. The more afraid, the less of it.
		var each:=lerpf(1.55,.62,fast)*odds.randf_range(.93,1.09)
		long_=each*(.88 if in_ else 1.08)
		pitch_scale=clampf(stream.get_length()/maxf(long_,.1)*.92,.86,1.28)
		began=t
		next=t+long_+(odds.randf_range(.02,.07) if in_ else lerpf(.55,.03,fast)*odds.randf_range(.6,1.3))
		play()
		said.append([t,("in" if in_ else "out")+str(n)])
		if said.size()>400:said.pop_front()
	if bearing!=null:
		var u:=clampf((t-began)/long_,0.,1.)
		var to:=-PI*.5+PI*u if in_ else PI*.5+PI*u
		bearing.air=bearing.air+angle_difference(bearing.air,to)*(1.-exp(-dt*9.))
