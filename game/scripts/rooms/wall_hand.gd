extends RefCounted
## Close to a wall his free hand goes to it: the fingers trail along, or, where it is really tight or he has just stopped short, the
## whole palm rests on it for a moment. Then it comes off again, and for a while he doesn't. Nobody touches every wall they pass.
##   worker.gd asks: feels_walls() must be true (a room says where), step(dt) each frame, plans() goes into grasp().
const Touch:=preload("res://scripts/rooms/touch.gd")
const HIGH:=-.185                             # the hand against his eyes: where he sees it himself, at the edge
const AHEAD:=.56
const FAR:=.60                                # from the middle of him to the wall. Further than that he would have to want to
var room
var probe
var side:=0
var k:=0.
var on:=false
var until:=0.
var rest:=2.                                  # not again before this
var next:=0.
var at:=Vector3.ZERO                          # on the wall
var out:=Vector3.ZERO                         # away from it
var id:=0.
var brushed:=0.
var times:=0                                  # tests
var cost:=0

func _init(r):
	room=r
	probe=Touch.new(r)

func _free(s:int)->bool:
	return not room.holds.has(s) and (room.job.is_empty() or room.job.side!=s and not room.job.has("other")) and not (room.loose!=null and is_instance_valid(room.loose.held) and room.loose.hands().has(s))

## Three points of the wall beside him on this side: {} if it is not there, not flat or not upright.
func _wall(touch,from:Vector3,right:Vector3,ahead:Vector3)->Dictionary:
	var p:Array[Vector3]=[]
	for q: Vector2 in [Vector2(0,.07),Vector2(-.08,-.05),Vector2(.08,-.05)]:
		var a:=from+ahead*q.x+Vector3.UP*q.y
		var d:float=touch.depth(a,a+right*(FAR+.12))
		if d<.10:return {}
		p.append(a+right*d)
	# A frame, a shelf, a switch coming up under his fingers: he takes the hand off before it.
	for q: Vector2 in [Vector2(.17,.0),Vector2(.24,.05),Vector2(.10,.13)]:
		var b:=from+ahead*q.x+Vector3.UP*q.y
		var e:float=touch.depth(b,b+right*(FAR+.12))
		if e<0. or absf(b.distance_to(b+right*e)-(p[0]-from).dot(right))>.03+.45*absf(q.x):return {}
	var n:Vector3=(p[1]-p[0]).cross(p[2]-p[0]).normalized()
	if n.dot(right)>0.:n=-n
	if absf(n.y)>.12 or n.dot(-right)<.80:return {}
	var middle:=(p[0]+p[1]+p[2])/3.
	return {"at":middle,"out":n,"far":(middle-from).dot(right)}

func step(dt:float):
	var moving:bool=room.going>.35
	var flat_:=Basis(Vector3.UP,room.yaw)
	var ok:bool=room.feels_walls() and room.job.is_empty() and room.scare<0. and room.exiting<0. and room.arms_go()<=.01
	if room.t>next and ok and (on or room.t>rest and moving):
		next=room.t+(.07 if on else .16)
		var seen:=_look(flat_)
		if on and seen.is_empty():on=false
		elif not seen.is_empty():
			if not on:
				if k>.02 and side!=seen.side:return
				# Tight: always. Else only now and then.
				if seen.far>.40 and room.odds.randf()>.22:return
				on=true
				side=seen.side
				id=room.t
				until=room.t+room.odds.randf_range(1.3,3.4)
				times+=1
				at=seen.at
				out=seen.out
				brushed=0.
			goal=seen.at
			facing=seen.out
	if on and (not ok or room.t>until or not _free(side)):on=false
	if on:
		# It follows him in a slide, a little behind, and never faster than a hand goes over a wall.
		var was:=at
		at=at.lerp(goal,1.-exp(-dt*9.))
		out=out.lerp(facing,1.-exp(-dt*7.)).normalized()
		rest=room.t+room.odds.randf_range(2.5,8.)
		if k>.9:
			brushed+=at.distance_to(was)
			if brushed>.42:
				brushed=0.
				_sound(clampf(room.going/1.7,.3,1.))
	k=move_toward(k,1. if on else 0.,dt/(.55 if on else .42))
	if k<=0.:side=0

var goal:=Vector3.ZERO
var facing:=Vector3.ZERO
func _look(flat_:Basis)->Dictionary:
	var began:=Time.get_ticks_usec()
	var ahead:=-flat_.z
	var best:={}
	for s: int in ([side] if side!=0 else [1,-1]):
		if not _free(s):continue
		var right:=flat_.x*s
		var from:Vector3=room.cam.position+Vector3(0,HIGH,0)+ahead*AHEAD
		if room.feels[1].listed>=0.:                # one list of the room is enough
			probe.nodes=room.feels[1].nodes
			probe.listed=room.t
		probe.gather(from+right*.36,.40)
		var w:=_wall(probe,from,right,ahead)
		if w.is_empty() or w.far>FAR or w.far<.16:continue
		w.side=s
		if best.is_empty() or w.far<best.far:best=w
	cost=maxi(cost,Time.get_ticks_usec()-began)
	return best

func plans()->Dictionary:
	if k<=0. or side==0 or not _free(side):return {}
	# Fingers forward and up, as an arm that is a little bent brings them. The palm bears on it only when he stands.
	var ahead:=Vector3.UP.cross(out)*side
	if ahead.dot(-Basis(Vector3.UP,room.yaw).z)<0.:ahead=-ahead
	var still:=1.-smoothstep(.2,.9,room.going)
	var tips:=(ahead*lerpf(.80,.42,still)+Vector3.UP*lerpf(.62,.90,still)).normalized()
	return {side:{"aim":at,"raise":smoothstep(0.,1.,k),"grip":0.,"id":id,"tips":tips,"top":out,"back":.030,"over":lerpf(.030,.021,still),"bends":_fingers(still),"fingers":.08,"thumb":.14,"spread":.30}}

## Walking, only the tips are on it, each a little differently, and they give as they go over it. Standing, all of the hand lies flat.
func _fingers(still:float)->Array:
	var all:=[]
	for f in 5:
		var give:float=.05*sin(brushed*21.+f*1.7)+.03*sin(room.t*1.3+f*2.1)
		var light:=[-.13+give,-.03+give*.6,-.10] if f<4 else [-.05,-.10,-.10]          # 0 is the model's own rest, which is bent
		var flat_:Array=Touch.STRAIGHT if f<4 else [-.12,-.15,-.12]
		all.append([lerpf(light[0],flat_[0],still),lerpf(light[1],flat_[1],still),lerpf(light[2],flat_[2],still)])
	return all

func _sound(much:float):
	if room.hushed():return
	var path:="res://audio/hands/brush%d.wav"%(room.odds.randi()%4)
	if ResourceLoader.exists(path):room._at(load(path),at+out*.02,lerpf(-20.,-13.,much),room.odds.randf_range(.92,1.08))
