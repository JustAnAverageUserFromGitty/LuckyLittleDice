extends RefCounted
## The camera is not in his head. It is a small one strapped to his chest, and it goes where his ribs go. From body camera footage the
## user sent on 2026-12-22, measured frame by frame: it rolls one to four degrees with every step (more than it nods), it is knocked
## when a foot lands and shakes out in a fifth of a second, it leans into turns, and it never once stands still.
## Measured again, closer (docs/core/Claude-camera-notes.md): no two steps weigh the same, one can be four times the next; and a body
## that stops tips forward over its feet and comes back.
## room.gd adds turn() to the camera in walk(). It scales with the camera movement setting and is off in the gentle version.
var kick:=Vector3.ZERO                       # pitch, yaw, roll, knocked by the foot, and how fast they go
var kick_v:=Vector3.ZERO
var drop:=0.                                 # metres down
var drop_v:=0.
var lean:=0.
var foot:=0.
var known:=false
var live:=0.
var pace:=0.                                 # how fast he was a moment ago
var tip:=0.
var tip_v:=0.
var strap:=0.                                # it slips a little on its strap, and is a little crooked from then on
var strap_to:=0.
var most:=0.                                 # for the tests: the largest roll
var rng:=RandomNumberGenerator.new()
func _init():rng.seed=5150

func turn(dt:float,t:float,tread:float,gait:float,going:float,yaw_rate:float,steady:bool,much:float)->Vector3:
	var run:=smoothstep(1.4,4.0,going)
	var hard:=gait*lerpf(.42,1.,run)*(.45 if steady else 1.)
	var f:=floorf(tread/PI-.75)
	if known and f!=foot and going>.25:
		# left, right: knocked the other way each time, and never twice the same
		var s:=1. if fposmod(f,2.)<1. else -1.
		var k:=hard*lerpf(.42,1.62,pow(rng.randf(),1.35))
		kick_v+=Vector3(-.62*k,.30*s*k*rng.randf_range(.4,1.2),.95*s*k)
		drop_v-=.26*k
		if rng.randf()<.16:strap_to=rng.randf_range(-.012,.012)
	foot=f
	known=true
	var left:=minf(dt,.1)
	while left>.0001:
		var h:=minf(left,.006)
		left-=h
		kick_v+=(-kick*(24.*24.)-kick_v*2.*.30*24.)*h
		kick+=kick_v*h
		drop_v+=(-drop*(26.*26.)-drop_v*2.*.38*26.)*h
		drop+=drop_v*h
		# Setting off, his chest is left behind and tips back. Stopping, it goes on without his feet.
		pace+=(going-pace)*(1.-exp(-h*5.5))
		tip_v+=((clampf(going-pace,-2.6,2.6)*.011-tip)*(9.5*9.5)-tip_v*2.*.42*9.5)*h
		tip+=tip_v*h
	lean=lerpf(lean,clampf(yaw_rate*.020,-.050,.050),1.-exp(-dt*5.))
	strap=lerpf(strap,strap_to,1.-exp(-dt*3.))
	live+=dt
	var u:=live
	# The ribs over the hips: over one foot, then over the other.
	var step_:=Vector3(.0085*sin(2.*tread+.5),.0075*sin(tread+.9),.0235*sin(tread+.2)+.0060*sin(3.*tread+1.1))*hard*1.25
	# Standing: breath, weight, and the small muscles.
	var calm:=(1.-.55*clampf(gait,0.,1.))*(.6 if steady else 1.)
	var drift:=Vector3(.0040*sin(u*1.45)+.0030*sin(u*.53+1.)+.0016*sin(u*2.9+.4),.0036*sin(u*.41+2.)+.0022*sin(u*1.13),.0052*sin(u*.37)+.0032*sin(u*.83+1.7))*calm
	var tremor:=Vector3(sin(u*51.)+.6*sin(u*67.+1.),sin(u*46.+2.),.8*sin(u*57.+.6))*.00042*(1.+1.4*hard)
	var out:=(step_+kick+drift+tremor+Vector3(tip*(.5 if steady else 1.),0,lean+strap))*much
	most=maxf(most,absf(out.z))
	return out
