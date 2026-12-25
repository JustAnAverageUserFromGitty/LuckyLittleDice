extends RefCounted
## How his arms go while he runs, seen from his own eyes: each with the other foot, the fist up in front of him with the forearm under it, and
## back past his ribs. One place for all rooms: worker.gd moves the arms of a room that has some, own_body.gd those of his body in the others.
##   tread: room.tread. side: -1 left, 1 right. Returns [where, how it is turned, how tightly it is shut], in the camera's own space
const THUMB:=1.12
static func pose(tread:float,side:int)->Array:
	var w:=sin(tread+(.35 if side>0 else .35+PI))
	var fwd:=.5+.5*w
	# It doesn't go to and fro on a line: up on the inside, down on the outside.
	var round_:=cos(tread+(.35 if side>0 else .35+PI))
	var place:=Vector3(side*(lerpf(.30,.165,fwd)+.018*round_),lerpf(-.46,-.155,smoothstep(0.,1.,fwd)),lerpf(-.12,-.415,fwd))
	# A loose fist, the thumb lying on the first finger (THUMB).
	var how:=Basis(Vector3.RIGHT,lerpf(-.15,.98,fwd))*Basis(Vector3.UP,side*.26*fwd)*Basis(Vector3.BACK,-side*(1.18+.14*w))
	return [place,how,.90+.05*cos(tread*2.+side)]
