extends "res://scripts/rooms/hands.gd"
## A hand with fingers as long as a forearm is wide (tools/long_hand.py), on the same bones as his own.
## It moves the way hands are known to move (docs/core/Claude-hand-notes.md):
##   the middle joint starts, then the knuckle, and the last joint follows the middle one at seven tenths of it
##   a finger closes until a bone of it touches. That bone stays, and the ones beyond it go on round
##   no finger goes alone: its neighbours give a little, the ring finger most and the first finger least
##   it opens wider than the thing it is reaching for, widest at seven tenths of the way
## wrap(): round a leg. creep(): on its fingertips. Then step().
const NAMES:=["index","middle","ring","little","thumb"]
const PAD:=[.0062,.0052,.0042]                # half as thick as the finger is there
const LAST:=.057                              # from the last joint to the end of the finger
const GIVE:=[.10,.24,.32,.22,.0]              # how much of a neighbour's movement each one makes
const LATE:=[.13,.07,.03,.0,.19]              # the little finger is there first, the thumb lies over it
var bend:=[]                                  # five fingers, three joints
var vel:=[]
var want:=[]
var out:=[0.,0.,0.,0.,0.]
var out_to:=[0.,0.,0.,0.,0.]
var hold:=[]                                  # where wrap() found each joint must stop
var firm:=0.                                  # 1 closed round it
var lifts:=[0.,0.,0.,0.,0.]                   # a finger that comes off
var stiff:=1.
var t:=0.
var closing:=-9.
var loose_:=0.
var _links_:=[]
var _hand:Transform3D

func make(which:int)->Node3D:
	scene=preload("res://assets/night/long_hand.glb")
	super(which)
	upper=.44
	for f in 5:
		var one:=[]
		for k in 3:one.append(bones.get_bone_rest(bones.find_bone(NAMES[f]+str(k))))
		_links_.append(one)
		var rest_:=[.18,.30,.20] if f<4 else [.10,.15,.15]
		bend.append(rest_.duplicate())
		want.append(rest_.duplicate())
		hold.append(rest_.duplicate())
		vel.append([0.,0.,0.])
	_hand=model.transform*_above(bones)*_rest("hand")
	return self

## Where a finger is with these three bends: [points, the way its pads face].
func chain(palm:Transform3D,f:int,b:Array,side_:=0.)->Array:
	var at:Transform3D=palm*_hand
	var pts:=[]
	var pads:=[]
	for k in 3:
		at=at*_links_[f][k]
		at.basis=at.basis*Basis(Quaternion(Vector3.BACK,side_ if k==0 else 0.)*Quaternion(Vector3.RIGHT,-b[k]))
		pts.append(at.origin)
		pads.append(-at.basis.z.normalized())
	pts.append(at.origin+at.basis.y.normalized()*LAST)
	return [pts,pads]

## The first bone that reaches into a round thing: a point on its axis, the way it runs, how thick.
func _touches(palm:Transform3D,f:int,b:Array,side_:float,c:Vector3,axis:Vector3,r:float,ease_:=0.)->int:
	var q:=chain(palm,f,b,side_)
	for k in 3:
		for i in 7:
			var p:Vector3=q[0][k].lerp(q[0][k+1],i/6.)
			if (p-c).slide(axis).length()<r+PAD[k]-ease_:return k
	return -1

## How every joint of every finger must stand to lie round it, found by closing them the way a hand closes.
func wrap(palm:Transform3D,c:Vector3,axis:Vector3,r:float):
	axis=axis.normalized()
	for f in 5:
		var side_:float=(f-1.5)*.05 if f<4 else 0.
		out_to[f]=side_
		var b:=[-.10,.10,.06] if f<4 else [-.25,.05,.05]
		var most:=[1.35,1.75,1.25] if f<4 else [.95,.9,.8]
		var free:=0
		for i in 400:
			var n:=b.duplicate()
			if free==0:
				n[0]+=.016
				n[1]+=.013
				n[2]+=.0091
			elif free==1:
				n[1]+=.016
				n[2]+=.0112
			else:n[2]+=.014
			for k in 3:n[k]=minf(n[k],most[k])
			if n==b:break
			var m:=_touches(palm,f,n,side_,c,axis,r)
			if m<0:
				b=n
				continue
			free=maxi(free+1,m+1)
			if free>2:break
		hold[f]=b

## Puts the end of a finger on a point: how far the finger is folded gives the distance, the knuckle the direction.
func tip(palm:Transform3D,f:int,to:Vector3)->Array:
	var base:Transform3D=palm*_hand*_links_[f][0]
	var goal:Vector3=base.affine_inverse()*to
	var lo:=.02
	var hi:=1.55
	var d0:=Vector3.ZERO
	for i in 11:
		var c:=(lo+hi)*.5
		d0=_end(f,c)
		if d0.length()>goal.length():lo=c
		else:hi=c
	var c1:=(lo+hi)*.5
	# The knuckle: up and down first, and then to the side.
	var flat:=Vector2(d0.y,d0.z)
	var z:=clampf(goal.z/maxf(flat.length(),.001),-.98,.98)
	var a:=asin(z)-atan2(d0.z,d0.y)
	var bent:=Basis(Quaternion(Vector3.RIGHT,a))*d0
	var s:=clampf(atan2(goal.y,goal.x)-atan2(bent.y,bent.x),-.42,.42)
	return [[clampf(-a,-.75,1.45),c1,c1*.70],s]

func _end(f:int,c:float)->Vector3:
	var at:=Transform3D(Basis(Quaternion(Vector3.RIGHT,0.)),Vector3.ZERO)
	for k in [1,2]:
		at=at*_links_[f][k]
		at.basis=at.basis*Basis(Quaternion(Vector3.RIGHT,-(c if k==1 else c*.70)))
	return at.origin+at.basis.y.normalized()*LAST

func grab(on:bool):
	firm=1. if on else 0.
	closing=t

## open: how far the hand stands open when it isn't holding on, 0..1.
func step(dt:float,open:=.5,tips:={}):
	t+=dt
	# What comes off takes its neighbours a little way with it.
	var up:=[0.,0.,0.,0.,0.]
	for f in 5:
		up[f]=lifts[f]
		if f<4:
			var by:=0.
			for g in [f-1,f+1]:
				if g>=0 and g<4:by=maxf(by,lifts[g])
			up[f]=maxf(up[f],by*GIVE[f])
	for f in 5:
		var due:bool=t-closing>LATE[f]
		var on:float=(firm if due else 1.-firm)*(1.-up[f])
		var wide:=[-.12-.30*open,.55-.40*open,.38-.28*open] if f<4 else [-.10-.30*open,.30-.2*open,.2-.1*open]
		for k in 3:
			var goal:float=lerpf(wide[k]+.05*sin(t*(1.3+.37*f)+f*1.7+k*.6),hold[f][k]-loose_*[.05,.10,.07][k],on)
			if tips.has(f):goal=tips[f][0][k]
			want[f][k]=goal
			# The middle joint first, then the knuckle, and the last one after it.
			var w:float=[15.,20.,13.][k]*[1.1,1.,.92,.95,.9][f]*stiff*(1.7 if tips.has(f) else 1.)
			var left:=minf(dt,.1)
			while left>.0001:
				var h:=minf(left,.008)
				left-=h
				vel[f][k]+=((goal-bend[f][k])*w*w-vel[f][k]*1.75*w)*h
				bend[f][k]+=vel[f][k]*h
			# It can't be pressed into what it holds.
			if not tips.has(f) and on>.98 and bend[f][k]>hold[f][k]+.02:
				bend[f][k]=hold[f][k]+.02
				vel[f][k]=minf(0.,vel[f][k])
		out[f]=lerpf(out[f],tips[f][1] if tips.has(f) else out_to[f]*(1.+open*(1.-on)*2.),1.-exp(-dt*16.))
		for k in 3:_turn(NAMES[f]+str(k),-bend[f][k],out[f] if k==0 else 0.)
