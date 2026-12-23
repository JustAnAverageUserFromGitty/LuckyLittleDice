extends RefCounted
## What people do with themselves while nothing happens: a hand to the back of the neck, a hold on their own arm, a look at the
## watch, a knee that won't keep still, a long breath out. Now and then, each in their own time, and never the same twice in a row.
##   var f:=Fidgets.new(person, seed)     how: {"kinds": [...], "restless": 1.}  more restless: sooner and longer
##   f.step(dt, may); person.step(dt); f.after()
## Not `may`: somebody has seen something. Whatever they were at stops where it is, and only then the hand goes slowly down.
## Touching oneself goes with being uneasy (docs/core/Claude-human-moments.md), so the uneasy ones do it more.
const STANDING:=["neck","arm","watch","breath"]
const SITTING:=["neck","arm","watch","breath","knee","knee"]
const LONG:={"neck":[1.6,3.],"arm":[4.,9.],"watch":[1.1,1.9],"breath":[2.6,3.4],"knee":[3.5,9.]}
var p
var how:={}
var odds:=RandomNumberGenerator.new()
var kind:=""
var last:=""
var side:=1
var u:=0.                                     # since it began
var long_:=0.
var w:=0.                                     # how far the hand has come up
var next:=0.
var t:=0.
var before={}                                 # what that hand was doing
var stopped:=-1.                              # since when they hold still
var count:={}                                 # tests
static var ear:=Callable()                    # the room listens: (kind, person, seconds until it can be heard)

func _init(person,seed_:=0,how_:={}):
	p=person
	how=how_
	odds.seed=hash(seed_)+7
	next=odds.randf_range(1.5,14.)

func busy()->bool:return kind!=""

## Once around person.step: before it, and after it.
func after():
	p.lean-=_on[0]
	p.nod-=_on[1]
	_on=[Vector3.ZERO,Vector3.ZERO]

## Everything back at once, unseen.
func drop():
	if kind!="":_end()

func step(dt:float,may:=true):
	_step(dt,may)
	_on=[_leant,_nodded]
	p.lean+=_leant
	p.nod+=_nodded

var _on:=[Vector3.ZERO,Vector3.ZERO]
func _step(dt:float,may:bool):
	t+=dt
	if kind=="":
		if may and t>next and p.velocity<.05 and p.steps_.is_empty():_begin()
		return
	if may and p.velocity<.2:stopped=-1.
	elif stopped<0.:stopped=0.
	if stopped>=0.:
		stopped+=dt
		if p.velocity>.2:long_=minf(long_,u)
	if stopped<0. or p.velocity>.2:u+=dt
	elif stopped>.8:long_=minf(long_,u)          # held still for a moment, then it sinks
	var out:bool=u>=long_
	var pace:float=(.55 if kind=="arm" else 1. if kind=="neck" else .75)*(1. if stopped<0. else .45)
	w=move_toward(w,0. if out else 1.,dt/pace*.62 if not out else dt/pace*.75) if stopped<0. or out else w
	call("_"+kind,smoothstep(0.,1.,w))
	if out and w<=0.:_end()

func _begin():
	var all:Array=how.get("kinds",STANDING if p.pose=="stand" else SITTING if p.pose=="chair" else ["breath"])
	kind=all[odds.randi()%all.size()]
	if kind==last and all.size()>1:
		kind=all[odds.randi()%all.size()]
	side=1 if odds.randf()<.4 else -1
	if kind=="watch":side=1
	if kind in ["neck","arm","watch"] and not _free(side):
		side=-side
		if kind=="watch" or not _free(side):kind="breath"
	if kind=="arm" and not _free(-side):kind="breath"
	last=kind
	count[kind]=count.get(kind,0)+1
	var q:Array=LONG[kind]
	long_=odds.randf_range(q[0],q[1])*how.get("restless",1.)
	u=0.
	w=0.
	stopped=-1.
	before=p.hands.get(side)
	if ear.is_valid() and kind in ["neck","arm","breath"]:ear.call(kind,p,0. if kind!="breath" else long_*.40)

## A hand that holds something is not free. In his lap it is.
func _free(s:int)->bool:
	return not p.hands.has(s) or p.pose=="chair" and not how.get("holding",false)

func _end():
	if kind in ["neck","arm","watch"]:
		if before==null:p.hands.erase(side)
		else:p.hands[side]=before
	if kind=="knee" and p.feet.has(side) and p.feet[side].has("was"):
		p.feet[side].at=p.feet[side].was
		p.feet[side].erase("was")
	_leant=Vector3.ZERO
	_nodded=Vector3.ZERO
	kind=""
	next=t+odds.randf_range(6.,24.)/maxf(.2,how.get("restless",1.))

# What this adds to the back and the head goes on top of what the room gave them, and comes off again in after().
var _leant:=Vector3.ZERO
var _nodded:=Vector3.ZERO
func _body(back:Vector3,head:Vector3):
	_leant=back
	_nodded=head

func _bone(n:String)->Vector3:
	return p.global_transform.affine_inverse()*(p.bones.global_transform*p.bones.get_bone_global_pose(p._id[n]).origin)

## The middle of the palm at `at`, in their own space; which way the fingers go and the back of the hand looks.
func _put(k:float,at:Vector3,fingers:Vector3,back:Vector3,grip:float,pole:Vector3,arc:=Vector3.ZERO):
	var f:=fingers.normalized()
	var b:=back.slide(f).normalized()
	var to:=Transform3D(Basis(b.cross(-f),b,-f),at-f*.082+b*.022)
	var plan:={"local":to,"grip":grip,"w":k,"pole":pole}
	if before!=null:
		var from:Transform3D=before.local if before.has("local") else p.global_transform.affine_inverse()*(before.at as Transform3D)
		plan.local=from.orthonormalized().interpolate_with(to,k)
		plan.w=before.get("w",1.)
		plan.grip=lerpf(before.get("grip",.3),grip,k)
		plan.pole=(before.get("pole",pole) as Vector3).lerp(pole,k)
	plan.local.origin+=arc*sin(PI*k)
	p.hands[side]=plan

## The back of the neck: up past the ear, flat on it, and two or three slow rubs. The head goes down to meet it.
func _neck(k:float):
	var n:=_bone("neck_01").lerp(_bone("Head"),.45)
	var rub:=sin(u*5.3)*smoothstep(.75,1.,w)*(1. if stopped<0. else 0.)
	_put(k,n+Vector3(side*.030+.012*rub,.006*rub,-.075),Vector3(-side*.86,-.18,-.30),Vector3(side*.18,.10,-1.),.34,Vector3(side*1.,lerpf(-.35,.18,k),lerpf(-.25,.55,k)),Vector3(side*.14,0,.40))      # round in front of the shoulder, or the elbow has to flip
	_body(Vector3(.03,0,0)*k,Vector3(.20,-side*.06,side*.05)*k)

## Hold of their own arm, as somebody does who doesn't know where else to put it.
func _arm(k:float):
	var o:="r" if side>0 else "l"
	var at:=_bone("lowerarm_"+o).lerp(_bone("hand_"+o),.30)
	var slow:=sin(u*2.1)*smoothstep(.8,1.,w)*(1. if stopped<0. else 0.)
	var along:=(_bone("hand_"+o)-_bone("lowerarm_"+o)).normalized()
	_put(k,at+along*.022*slow+Vector3(side*.012,0,.052),Vector3(-side*1.,.16,-.22),Vector3(side*.05,.10,1.),.46,Vector3(side*.9,-.7,-.2),Vector3(0,.02,.10))
	_body(Vector3(.035,0,0)*k,Vector3(.10,0,0)*k)

## A look at the watch: the wrist comes up and turns, the eyes go to it, and it is still not time.
func _watch(k:float):
	var c:=_bone("spine_03")
	_put(k,c+Vector3(-.03,-.10,.30),Vector3(-1.,.12,.10),Vector3(-.05,.90,-.45),.42,Vector3(.9,-.6,.1),Vector3(.03,-.02,.07))
	_body(Vector3.ZERO,Vector3(.36,.05,0)*smoothstep(.25,.95,k))

## In, a little more than usual, held, and out through everything.
func _breath(_k:float):
	var c:=clampf(u/maxf(long_,.1),0.,1.)
	var full:=smoothstep(0.,.38,c)*(1.-smoothstep(.50,.95,c))
	var empty:=smoothstep(.55,.90,c)*w
	_body(Vector3(-.050*full+.045*empty,0,0),Vector3(-.05*full+.10*empty,0,0))

## Up on the ball of the foot, four or five times a second, without knowing it.
func _knee(k:float):
	if not p.feet.has(side) or not p.feet[side].has("at"):return
	var f:Dictionary=p.feet[side]
	if not f.has("was"):f.was=f.at
	var up:=(.5-.5*cos(u*TAU*(4.3+.5*sin(u*.7))))*k*(1. if stopped<0. else 0.)
	var was:Transform3D=f.was
	f.at=Transform3D(was.basis*Basis(Vector3.RIGHT,.17*up+.10*k),was.origin+Vector3(0,.017*up+.014*k,0))
