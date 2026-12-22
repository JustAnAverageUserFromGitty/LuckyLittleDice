extends Node3D
## All clocks take active seconds from the caller. No polling of mouse position.
var tick:=0.
var gain:=1.
var cooldown:=0.
var rate:=0.
var armed:=true
var turns:=0
var breath:=1.8
var distant:=8.
var call_number:=0
var stroke:=0.
var current:=0.
var rng:=RandomNumberGenerator.new()
var whale:AudioStream
var burst:AudioStream
var wash:AudioStream
var bank
var listening:Node3D
var base:=Vector3.ZERO

func setup(sequence,ears:Node3D):
	bank=sequence
	listening=ears
	base=global_position
	rng.randomize()
	var path:="res://assets/m032/pacific.wav"
	whale=AudioStreamWAV.load_from_file(path) if FileAccess.file_exists(path) else load(path)
	burst=water(true)
	wash=water(false)

func water(bubbles:bool)->AudioStream:
	var wave:=AudioStreamWAV.new()
	wave.mix_rate=22050
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	var pcm:=PackedByteArray()
	var count:=21000 if bubbles else 11200
	pcm.resize(count*2)
	var low:=0.
	var high:=0.
	var values:=PackedFloat32Array()
	values.resize(count)
	for i in count:
		var n:=rng.randf_range(-1.,1.)
		low+=.025*(n-low)
		high+=.12*(n-high)
		values[i]=(high-low)*sin(PI*i/count)*(.32 if bubbles else .83)
	if bubbles:
		for k in 21:
			var onset:=rng.randi_range(90,count-2100)
			var freq:=rng.randf_range(330.,1700.)
			for i in 1900:
				var u:=i/22050.
				values[i+onset]+=.13*sin(TAU*freq*u*(1.+u*2.7))*exp(-76.*u)*smoothstep(0,.002,u)
	for i in count:pcm.encode_s16(2*i,int(28000*clampf(values[i],-.96,.96)))
	wave.data=pcm
	return wave

func emit_local(stream,db:float,pitch:float,x:=0.):
	if gain>0.:bank.sound(listening,stream,db+linear_to_db(gain),pitch,Vector3(x,-.18,-.34))

func reset_turn():
	rate=0.
	armed=true
	cooldown=.35

## User input angle over this frame, in radians. Require a new acceleration after settling.
func step(dt:float,user_angle:float,swim_speed:float):
	if dt<=0 or dt>.25 or bank.held or bank.suspended:return
	tick+=dt
	rate=lerpf(rate,absf(user_angle)/dt,1.-exp(-dt*18.))
	cooldown-=dt
	if rate<.72:armed=true
	if armed and cooldown<=0 and rate>3.55:
		armed=false
		cooldown=1.65
		turns+=1
		emit_local(wash,-22.,rng.randf_range(1.12,1.42),signf(user_angle)*.24)
	current=lerpf(current,swim_speed,1.-exp(-dt*5))
	stroke-=dt
	if current>.48 and stroke<=0:
		emit_local(load("res://audio/dive/stroke_%d.wav"%rng.randi_range(1,3)),-15.+minf(4.,current*2),rng.randf_range(.85,1.05))
		stroke=rng.randf_range(1.25,2.7)
	breath-=dt
	if breath<=0:
		# Breathing and its bubbles now come from rooms/dive/sound.gd.
		breath=rng.randf_range(4.5,7.)
	distant-=dt
	if distant<=0:
		var source:=listening.global_position+Vector3(rng.randf_range(-8.,8.),-4.,-9.)
		var sound:AudioStream=whale
		var pitch:float=[.88,1.12,1.4][call_number%3]
		if gain>0:bank.sound(self,sound,1.+linear_to_db(gain),pitch,to_local(source))
		call_number+=1
		distant=rng.randf_range(34.,71.)
