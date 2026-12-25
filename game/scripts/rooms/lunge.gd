extends RefCounted
## The last half second: somebody comes at his face. One way of doing it, for every room that ends like that (f051.gd, f094.gd).
##   Lunge.frame(man,cam,u,from,start,dt)   u: seconds since it began. from: level, from the camera to him. start: how far away he was
## He bends down to it, so that his face is where the player's is, whatever the difference in height. His head goes over to one side,
## too far. The hands come up open, with the palms to the player, and then they close over his eyes. That is the end of the picture:
## the room lays its veil over it with dark(u), and at OVER it is black.
const COMES:=.19
const SHUTS:=.27+HOLDS
const OVER:=.47+HOLDS
const HOLDS:=.42                                  # so long his face is there and nothing else: before December 2026 the whole of it was over in half a second

static func dark(u:float)->float:return smoothstep(SHUTS+.07,OVER,u)

static func frame(man,cam:Camera3D,u:float,from:Vector3,start:float,dt:float):
	from=(from*Vector3(1,0,1)).normalized()
	var fwd:=-from                                    # his way: to the player
	var right:=fwd.cross(Vector3.UP).normalized()
	var k:=clampf(u/COMES,0.,1.)
	var far:=lerpf(start,.43,k*k)-.05*smoothstep(COMES,OVER,u)
	# Nobody holds still at that. Fast and small, and not the same twice.
	var shiver:=Vector3(sin(u*83.),sin(u*97.+1.),sin(u*71.+2.))*.006*smoothstep(.08,.2,u)
	man.rotation.y=atan2(-from.x,-from.z)
	man.turning=false
	man.watch=null
	man.lean=Vector3(lerpf(.10,.66,k),0,.05)
	man.nod=Vector3(lerpf(0.,-.50,k),.06*sin(u*59.)*k,lerpf(0.,.46,smoothstep(.09,.21,u))+.05*sin(u*67.)*k)
	man.global_position=Vector3(cam.global_position.x,man.global_position.y,cam.global_position.z)+from*(far+.22*k)
	for s in [-1,1]:
		var out:=right*float(-s)
		# Up and open, beside his face; then past the player's cheeks and shut.
		var shut:=smoothstep(SHUTS,OVER-.03,u)
		var up_:=smoothstep(.0,.17,u)
		# The arms are ahead of him: they get there first.
		var there:Vector3=from*maxf(far-lerpf(.12,.40,up_),.20)+out*lerpf(.26,.165,up_)+Vector3.UP*lerpf(-.52,-.10,up_)
		var over:Vector3=from*.105+out*.066+Vector3.UP*-.05
		var f:Vector3=(Vector3.UP*lerpf(-.1,.74,up_)+fwd*lerpf(.9,.66,up_)+out*.13).normalized()
		f=f.slerp((Vector3.UP*.92-out*.36).normalized(),shut)
		var b:Vector3=(from*.8+Vector3.UP*.6+out*.22).slide(f).normalized()
		var wide:Array=[.24,.19,.23,.32,.16]
		var claw:Array=[.42,.40,.44,.50,.38]
		var curl:=[]
		for i in 5:curl.append(lerpf(wide[i]+.10*absf(sin(u*41.+i)),claw[i],shut))
		man.hands[s]={"at":Transform3D(Basis(b.cross(-f),b,-f),cam.global_position+there.lerp(over,shut)+shiver*float(s)),
			"w":smoothstep(0.,.10,u),"grip":.2,"curl":curl,"pole":Vector3(1.1*s,-.75,-.25)}
	man.step(dt,false)
	# His face where the player's eyes are. Below the picture nobody sees where his feet have gone.
	var target:Vector3=cam.global_position+from*far+Vector3(0,-.015,0)+shiver
	var off:Vector3=target-man.head()
	man.global_position+=Vector3(off.x,off.y,off.z)*smoothstep(0.,.13,u)
	man.step(0.,false)
