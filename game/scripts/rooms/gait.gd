extends RefCounted
## How a person's weight moves, for the one behind the camera. room.gd asks it every frame.
## Measured facts it keeps to: at an easy walk the body rises and falls about 4 to 5 cm and sways about 4 cm from
## side to side, once per two steps, over whichever foot carries it. Steps get longer with speed, not only quicker.
## Nobody is at full speed in the first instant, or stands still in the last. The head keeps its eyes on one point
## a few metres off while the body under it moves, so the picture stays calm. And no two steps are the same.
const WATCHED:=3.2                  # metres to the point the eyes hold on to

var vel:=Vector2.ZERO               # metres a second, x and z
var acc:=Vector2.ZERO
var quick:=15.                      # how soon he is at the pace he wants
var halt:=20.                       # and how soon he stands
var side_pace:=.86
var back_pace:=.72
var turning:=0.                     # arrow keys, radians a second
var uneven:=1.                      # this step beside the average one
var strong:=1.
var drift:=Vector3.ZERO             # the sway, kept out of the real position
var nod:=0.
var roll:=0.
var spent:=0.                       # 0 rested, 1 has been walking hard
var air:=0.
var stoop:=0.                       # metres he has bent down, and how far he wants to
var stoop_to:=0.
var stooping:=0.
var breath:=0.
var idle:=0.
var yaw_was:=0.
var yaw_rate:=0.
var last_at:=-9.
var rng:=RandomNumberGenerator.new()

var jolt:=0.
var fright:=0.                       # 1 just after something has hit him, gone in about twelve seconds
func _init():rng.seed=4711

## He ducks before he knows why, his shoulders come up, and it is in his breath and his hands long after.
func startle(k:float):
	fright=minf(1.,fright+k)
	stooping+=1.5*k
	jolt=(-1. if rng.randf()<.5 else 1.)*.045*k
	spent=minf(1.,spent+.55*k)

## Which way he wants to go, in his own terms: x right, y ahead. Returns this frame's step in the room.
func push(now:float,dt:float,wish:Vector2,pace:float,yaw:float,phase:float)->Vector2:
	if now-last_at>.12:
		vel=Vector2.ZERO             # his hands were busy, or a scene had him
		acc=Vector2.ZERO
		yaw_was=yaw
	last_at=now
	var want:=Vector2.ZERO
	if wish!=Vector2.ZERO:
		wish=wish.normalized()
		var k:=lerpf(1.,side_pace,absf(wish.x)) if wish.y>=0. else lerpf(back_pace,side_pace,absf(wish.x))
		want=Vector2(wish.x,-wish.y).rotated(-yaw)*pace*k
	# The weight is thrown forward first, then he goes: a spring without a bounce.
	var w:=quick if want!=Vector2.ZERO else halt
	var before:=vel
	var left:=minf(dt,.1)
	while left>.00001:
		var h:=minf(left,1./120.)
		left-=h
		acc+=((want-vel)*w*w-acc*2.*w)*h
		vel+=acc*h
	if want==Vector2.ZERO and vel.length()<.03:
		vel=Vector2.ZERO
		acc=Vector2.ZERO
	var spin:=angle_difference(yaw_was,yaw)/maxf(dt,.001)
	yaw_was=yaw
	yaw_rate=lerpf(yaw_rate,clampf(spin,-4.,4.),1.-exp(-dt*7.))
	# He slows a little as each foot lands and goes on over the top of it.
	return (before+vel)*.5*dt*(1.+.055*sin(2.*phase+.9)*strong)

## What the walls left of it.
func went(asked:Vector2,got:Vector2,dt:float):
	if dt<=0. or asked.length()<.00001:return
	if got.length()<asked.length()*.97:
		vel=got/dt
		acc=Vector2.ZERO

func step_length(pace:float)->float:
	var side:=absf(vel.rotated(yaw_was).normalized().x) if vel.length()>.05 else 0.        # sideways one takes smaller steps (maker.gd)
	return clampf(.66*pow(maxf(pace,.05),.42),.36,1.12)*uneven*lerpf(1.,.52,side*side)

func landed():
	uneven=rng.randf_range(.955,1.045)
	strong=rng.randf_range(.86,1.14)

## Where his head is. Returns the height above his standing eyes.
func head(dt:float,going:float,phase:float,yaw:float,much:float,held:bool)->float:
	var g:=clampf(going/1.35,0.,1.35)*(.7 if held else 1.)
	spent=lerpf(spent,clampf((going-.6)/2.2,0.,1.),1.-exp(-dt*(.10 if going>.6 else .06)))
	air+=dt*lerpf(1.55,3.4,maxf(spent*.8,fright))
	breath=sin(air)+.22*sin(2.*air+.6)
	idle+=dt
	var stood:=1.-clampf(going*2.2,0.,1.)
	# Lowest as the foot takes him, and he drops into it quicker than he climbs out.
	var up:=(sin(2.*phase)+.16*sin(4.*phase+.7))*.0185*g*strong
	var over:=sin(phase+PI*.25)*.0175*g
	# Standing is never still: the weight goes from one leg to the other.
	var rest:=(.0075*sin(idle*.47)+.0035*sin(idle*1.13+1.))*stood
	var into:=vel.rotated(yaw)
	var press:=acc.rotated(yaw)
	drift=Vector3(over+rest,0,.004*sin(idle*.71+2.)*stood)*much
	# Looking at one place while the head travels.
	nod=(-up/WATCHED*1.1+clampf(press.y,-9.,9.)*.0021+.0022*breath*(.5+spent))*much
	roll=(-over*.20-rest*.35-clampf(into.x,-2.,2.)*.0042-clampf(yaw_rate*clampf(going,0.,1.5),-3.,3.)*.0052)*much
	fright*=exp(-dt*.24)
	jolt*=exp(-dt*3.4)
	roll+=(jolt+fright*.0022*sin(idle*37.))*much
	drift+=Vector3(.0016*sin(idle*43.),0.,0.)*fright*much
	# Knees and back together, down and up again with some weight in it.
	var n:=minf(dt,.05)
	stooping+=((stoop_to-stoop)*46.-stooping*12.6)*n
	stoop=maxf(0.,stoop+stooping*n)
	nod-=stoop*.10*much
	return -stoop+(up+breath*lerpf(.0028,.0062,maxf(spent,fright)))*much+.0012*sin(idle*51.)*fright*much
