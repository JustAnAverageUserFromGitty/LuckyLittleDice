extends RefCounted
## Everybody in the street is heard from where they are, doing what they are doing. A voice belongs to one person, speaks only while
## that person speaks, and stops in the middle of a word when they notice him. Steps come from the feet that take them.
const GROWN_M:=["talk_m","talk_m2","talk_m3","talk_m4"]
const GROWN_F:=["talk_f","talk_f2","talk_f3","talk_f4"]
const DEEDS:={"sweep":["broom",3,2.51,-7.],"read":["page",3,5.2,-9.],"wash":["sponge",3,1.25,-9.],"bag":["paper",2,1.9,-15.],"eat":["paper",2,6.1,-15.],"phone":["tick",1,2.3,-20.]}
var r
var town
var talkers:=[]                             # {f, p, say: Callable, k}
var feet:={}                                # Folk -> metres since the last step
var next:={}
var spoke:=0                                # for the tests

func _init(room):
	r=room
	town=room.town
	var groups:=[]
	for f in town.folk:
		if f.kind=="talk":_voice(f,f.o.get("part",0),2,f.p.odds.randf()*0.,true)
		elif f.kind=="eat":
			var g=null
			for q in groups:
				if q[0].p.seat.distance_to(f.p.seat)<2.6:g=q
			if g==null:
				g=[]
				groups.append(g)
			g.append(f)
	for g in groups:
		for i in g.size():_voice(g[i],i,g.size(),g[0].p.odds.randf()*5.,false)

func _voice(f,part:int,of:int,shift:float,by_clock:bool):
	var who:String=f.p.get_child(0).scene_file_path.get_file().get_basename()
	var child:=who in ["boy","girl"]
	var all:=GROWN_F if who.begins_with("woman") else GROWN_M
	var file:String="kid%d"%(talkers.size()%3) if child else all[talkers.size()%4]
	var s:AudioStreamWAV=load("res://audio/place/"+file+".wav").duplicate()
	s.loop_mode=AudioStreamWAV.LOOP_FORWARD
	s.loop_end=int(s.get_length()*s.mix_rate)
	var p:=AudioStreamPlayer3D.new()
	p.stream=s
	p.unit_size=2.5
	p.max_distance=60.
	p.attenuation_filter_cutoff_hz=5200.
	p.bus=r.sound_bus
	p.pitch_scale=f.p.odds.randf_range(.95,1.06)
	p.volume_db=-80.
	r.view.add_child(p)
	p.play(f.p.odds.randf()*s.get_length()*.9)
	talkers.append({"f":f,"p":p,"part":part,"of":of,"shift":shift,"clock":by_clock,"k":0.})

func frame(dt:float):
	var ears:Vector3=r.cam.position
	var quiet:bool=r.stage not in ["wake","house","street","park"] or r.hushed()
	for q in talkers:
		var f=q.f
		var far:float=f.p.global_position.distance_to(ears)
		var turn:int=int(floorf(f.u/4.6))%2 if q.clock else int(floorf((r.t+q.shift)/3.9))%q.of
		var speaks:bool=turn==q.part and not f.noticed and not quiet and far<45.
		q.k=move_toward(q.k,1. if speaks else 0.,dt*(14. if f.noticed else 5.))
		if q.k<=0.:
			if q.p.volume_db>-79.:q.p.volume_db=-80.
			continue
		q.p.position=f.p.head()
		if r.t>=q.get("ask",-99.):              # is there a wall between? Four times a second will do
			q.ask=r.t+.25
			q.wall=r.behind_wall(q.p.position)
		var db:float=-7.-9.*float(q.wall)
		q.p.volume_db=db+linear_to_db(maxf(.0001,q.k*r.game.sfx.sfx_vol*(1.-r.black)))
		if q.k>.5:spoke+=1
	for f in town.folk:
		if quiet or f.noticed or not f.p.visible:continue
		var at:Vector3=f.p.global_position
		var far:float=at.distance_to(ears)
		if far>19.:continue
		if f.p.velocity>.45:
			# A step for every step's length they have gone. Runners land harder, children are lighter.
			var run:bool=f.p.velocity>2.
			feet[f]=feet.get(f,0.)+f.p.velocity*dt
			if feet[f]>(1.05 if run else .68)*f.k:
				feet[f]=0.
				var on:="concrete" if absf(at.x)<6.6 and at.z>-70. or absf(at.x)<1.1 else "grass"
				r._at(load("res://audio/steps/%s/%d.wav"%[on,randi()%3]),at+Vector3(0,.05,0),(-7. if run else -14.)+(0. if f.k>.8 else -4.),randf_range(.92,1.08)*(1. if f.k>.8 else 1.22))
				if run and f.k>.8 and far<9.:r._at(load("res://audio/scopo/pant%d.wav"%(randi()%2)),f.p.head(),-20.,1.15)
		if DEEDS.has(f.kind):
			var d:Array=DEEDS[f.kind]
			if not next.has(f):next[f]=r.t+randf()*d[2]
			if r.t>=next[f]:
				next[f]=r.t+d[2]*(1. if f.kind=="sweep" else randf_range(.7,1.6))
				r._at(load("res://audio/place/%s%d.wav"%[d[0],randi()%d[1]]),at+f.p.global_basis.z*.5+Vector3(0,.05 if f.kind=="sweep" else .95,0),d[3],randf_range(.93,1.07))
