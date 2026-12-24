extends RefCounted
## How a hand holds things. Every grip has two sides that press against each other, and one of them is the thumb or the palm:
##   pads(w)    between the thumb and the fingertips, w metres thick: a lid, a card, a bulb, a figurine
##   wrap(r)    the whole hand round a bar of radius r, the thumb over it the other way: a rung, a handle, a rail
##   edge(h)    fingertips flat against a side, the thumb on top, h above them: a box between two hands
##   side(w)    the thumb flat on the side of the bent first finger, w metres between them: a key, a ticket, the hem of a coat
##   press      fingertips flat on something, the thumb beside them
##   pen        a pencil: the first finger on it, the thumb beside it, the side of the middle finger under it, its back in the hollow of the thumb
## Each gives the bends of all joints: four fingers of three, and the thumb with five (three bends, out, round to face the fingers).
## The angles were found once by tools/hand_fit.py for this skeleton, so that every pad lies flat on what it holds. Sizes in between are blended.
## place() then puts the hand where those pads meet the thing, with the wrist where his forearm comes from.
# <tables>
const PADS:=[
	[.001, [[1.15, 0., -.25], [1.31, .05, -.223], [1.25, .07, -.211], [1.35, .18, -.151], [.35, -.2, -.35, -.74, 1.1]]],
	[.005, [[1.15, 0., -.25], [1.31, .05, -.223], [1.25, .07, -.211], [1.35, .18, -.151], [.35, -.2, -.35, -.74, 1.1]]],
	[.012, [[1.05, .03, -.214], [1.17, .13, -.159], [1.12, .16, -.142], [1.21, .2, -.12], [.35, -.24, -.35, -.71, 1.1]]],
	[.022, [[.9, .05, -.152], [1.05, .15, -.097], [1.01, .18, -.081], [1.06, .27, -.031], [.34, -.25, -.35, -.68, 1.1]]],
	[.035, [[.71, .04, -.058], [.89, .14, -.003], [.85, .16, .008], [.89, .22, .041], [.3, -.25, -.35, -.63, 1.1]]],
	[.05, [[.36, .19, .045], [.56, .31, .111], [.56, .27, .089], [.63, .29, .1], [.31, -.25, -.35, -.52, 1.1]]],
	[.065, [[.18, .13, .092], [.42, .29, .179], [.35, .33, .202], [.36, .39, .235], [.26, -.25, -.33, -.5, 1.1]]],
	[.08, [[.1, .1, .095], [.34, .3, .205], [.36, .31, .211], [.4, .33, .222], [.1, -.25, -.15, -.47, 1.1]]],
	[.095, [[.1, .1, .135], [.34, .24, .212], [.35, .24, .212], [.4, .33, .262], [-.07, -.15, -.05, -.51, 1.09]]]]
const EDGE:=[
	[.03, [[.26, .04, -.218], [.41, .02, -.229], [.47, .02, -.229], [.53, 0., -.24], [.35, .26, -.32, -.11, .41]], .22],
	[.042, [[.13, .02, -.219], [.21, .01, -.225], [.18, .03, -.214], [.33, .01, -.225], [.34, .17, -.27, -.09, .52]], .12],
	[.055, [[-.23, 0., -.25], [-.21, .08, -.206], [-.2, .01, -.244], [-.11, .04, -.228], [.34, .13, -.3, .08, .67]], -.05]]
const WRAP:=[
	[.004, [[.58, 1.78, .8], [1.34, 1.78, 0.], [1.4, 1.42, 0.], [1.42, 1.58, 0.], [.35, .58, .4, -.73, 1.1]], .025, -.024],
	[.009, [[.28, 1.74, .08], [.96, 1.58, .76], [1.04, 1.14, 1.1], [.94, 1.38, .34], [.35, .52, .27, -.77, 1.1]], .03, -.03],
	[.014, [[.24, 1.42, .12], [.84, 1.24, .7], [.92, .78, .98], [.8, 1.06, .38], [.35, .27, .42, -.83, 1.1]], .035, -.03],
	[.019, [[.34, 1.2, .12], [.92, .86, .74], [.98, .4, .96], [.92, .64, .52], [.28, .16, .54, -.92, 1.09]], .041, -.024],
	[.025, [[.3, .9, .2], [.8, .66, .6], [.88, .2, .82], [.8, .44, .5], [.27, .18, .46, -.97, 1.1]], .046, -.024],
	[.032, [[.24, .68, .16], [.72, .38, .66], [.78, .06, .68], [.68, .34, .38], [.19, .1, .41, -.99, 1.1]], .053, -.024],
	[.04, [[.2, .48, .14], [.62, .28, .5], [.68, 0., .48], [.6, .2, .32], [.06, .02, .37, -.99, 1.1]], .061, -.024],
	[.05, [[.02, .24, .1], [.36, .16, .42], [.42, 0., .14], [.3, .16, .24], [-.1, -.25, .06, -.55, 1.1]], .071, -.036]]
const SIDE:=[
	[0.003, [[0.84, 1.09, 0.6], [0.94, 1.23, 0.68], [1.02, 1.33, 0.73], [1.08, 1.39, 0.76], [0.19, 0.16, 0.1, -0.06, 0.55]]],
	[0.008, [[0.88, 1.1, 0.61], [0.98, 1.24, 0.68], [1.06, 1.34, 0.74], [1.12, 1.4, 0.77], [0.13, 0.15, 0.16, -0.08, 0.56]]],
	[0.014, [[0.93, 1.11, 0.61], [1.03, 1.25, 0.69], [1.11, 1.35, 0.74], [1.17, 1.41, 0.78], [0.06, 0.15, 0.22, -0.09, 0.57]]]]
# Found one finger at a time, then all three together. Then his place on the pencil, and the way it leans.
const PEN:=[[.28,1.5,-.108],[.762,.904,.352],[.90,1.14,.55],[.98,1.28,.66],[-.029,.819,-.042,-.234,1.2]]
const PEN_AT:=Vector3(-.031,-.0577,-.0365)
const PEN_LEANS:=Vector3(-.509,.850,.138)
# </tables>
const OBLIQUE:=.20                             # a bar runs from the first finger's root to the heel of the hand
const PAD:=.0070
const ALONG:=.62                               # where on the last bone the pad is

static func _blend(rows:Array,x:float)->Array:
	if x<=rows[0][0]:return rows[0]
	for i in range(1,rows.size()):
		if x<=rows[i][0]:
			var k:float=(x-rows[i-1][0])/(rows[i][0]-rows[i-1][0])
			var out:=[x,mix(rows[i-1][1],rows[i][1],k)]
			for j in range(2,rows[i].size()):out.append(lerpf(rows[i-1][j],rows[i][j],k))
			return out
	return rows[-1]

static func mix(a:Array,b:Array,k:float)->Array:
	var out:=[]
	for f in 5:
		var one:=[]
		for j in a[f].size():one.append(lerpf(a[f][j],b[f][j],k))
		out.append(one)
	return out

## kind: "pads", "side", "wrap", "press" or "edge". Returns {bends, y, z}
static func pose(kind:String,size:float)->Dictionary:
	if kind=="press":
		# The fingers of the box grip, on a table or along a strip of tape. The thumb rests beside them.
		var q:=_blend(EDGE,.050)
		return {"kind":kind,"size":size,"bends":q[1].slice(0,4)+[[.02,.16,.18,-.06,.10]],"y":q[2],"z":0.}
	if kind=="pen":return {"kind":kind,"size":size,"bends":PEN,"y":0.,"z":0.}
	var r:=_blend({"pads":PADS,"wrap":WRAP,"edge":EDGE,"side":SIDE}[kind],size)
	return {"kind":kind,"size":size,"bends":r[1],"y":r[2] if r.size()>2 else 0.,"z":r[3] if r.size()>3 else 0.}

## Where a finger's pad is, and which way it faces, in the palm's space.
static func pad(touch,arm,bends:Array,f:int)->Array:
	var c:Array=touch.chain(arm,Transform3D.IDENTITY,f,bends[f])
	return [c[0][2].lerp(c[0][3],ALONG)+c[1][2]*PAD,c[1][2]]

## The frame of a grip in the palm's space: its middle, and two directions that the thing has as well.
##   pen: x along it, to its blunt end   pads, side: x from the thumb to the fingers   wrap: x along the bar, towards the little finger   edge: x out of the wall
##   y: towards his wrist, for pads and wrap. For edge: up, out of the top.
static func frame(touch,arm,side:int,g:Dictionary)->Transform3D:
	var wrist:=Vector3(0,0,.059)
	match g.kind:
		"wrap":
			var c:=Vector3(0,-g.y,g.z)
			var u:=Vector3(cos(OBLIQUE)*side,0,sin(OBLIQUE))
			return _axes(u,wrist-c,c)
		"side":
			var c:Array=touch.chain(arm,Transform3D.IDENTITY,0,g.bends[0])
			var bone:Vector3=(c[0][2]-c[0][1]).normalized()
			var e:=bone.cross(c[1][1]).normalized()
			if e.x*side>0.:e=-e
			return _axes(-e,wrist,c[0][1].lerp(c[0][2],.70)+e*(.0088+g.size*.5))
		"pen":
			var here:=PEN_AT*Vector3(side,1,1)
			return _axes(PEN_LEANS*Vector3(side,1,1),wrist-here,here)
		"press":
			return _axes(Vector3(0,cos(g.y),-sin(g.y)),Vector3(-side,0,0),(pad(touch,arm,g.bends,0)[0]+pad(touch,arm,g.bends,1)[0]+pad(touch,arm,g.bends,2)[0])/3.)
		"edge":
			var on:=[]
			for f in 3:on.append(pad(touch,arm,g.bends,f))
			var t:=pad(touch,arm,g.bends,4)
			return _axes(Vector3(0,cos(g.y),-sin(g.y)),-t[1],(on[0][0]+on[1][0]+on[2][0])/3.)
	var a:=pad(touch,arm,g.bends,0)
	var b:=pad(touch,arm,g.bends,1)
	var th:=pad(touch,arm,g.bends,4)
	var tips:Vector3=(a[0]+b[0])*.5
	var mid:Vector3=(tips+th[0])*.5
	return _axes(tips-th[0],wrist-mid,mid)

const Motion:=preload("res://scripts/cinema/arm_motion.gd")
const WAYS:=16
## For a thing one may take from all round, like a cord, a knob or a bulb: the i-th way round it, of WAYS.
static func about(axis:Vector3,i:int)->Vector3:
	axis=axis.normalized()
	return Basis(axis,TAU*i/WAYS)*axis.cross(Vector3(.31,.17,.94)).normalized()

## What it costs his wrist and forearm to take a thing this way. want: where the hand should rather come from.
## flat: the wrist is at the end of this axis. Returns [cost, x].
static func way(touch,arm,side:int,g:Dictionary,at:Vector3,x:Vector3,from:Vector3,pole:Vector3,want:=Vector3.ZERO,axis:=Vector3.ZERO)->Array:
	x=x.normalized()
	var bow_:Vector3=touch.bow(arm,at+(from-at).normalized()*.09,from,pole)-at
	var y:=axis*signf(axis.dot(from-at)) if axis!=Vector3.ZERO else want if want!=Vector3.ZERO else bow_
	if y.slide(x).length()<.12:y=(from-at)
	var palm:=place(touch,arm,side,g,at,x,y)
	palm=Motion.ease_(palm,at,from,pole,side,Vector2(arm.fore,arm.upper),.9,x)
	var wrist:=palm*Vector3(0,0,.059)
	var e:Vector3=touch.bow(arm,wrist,from,pole)
	var cost:=Motion.strain(palm.basis,e-wrist,side).length()+2.*maxf(0.,Motion.roll(palm.basis,wrist,e,from,side)-1.3)
	cost+=8.*maxf(0.,(wrist-from).length()-arm.fore-arm.upper+.03)
	if want!=Vector3.ZERO:cost+=.30*palm.basis.z.angle_to(want)
	return [cost,x]

static func _axes(x:Vector3,y:Vector3,at:Vector3)->Transform3D:
	x=x.normalized()
	y=y.slide(x).normalized()
	return Transform3D(Basis(x,y,x.cross(y)),at)

## The palm, when that middle is at `at` and those two directions are x and y in the room.
static func place(touch,arm,side:int,g:Dictionary,at:Vector3,x:Vector3,y:Vector3)->Transform3D:
	return _axes(x,y,at)*frame(touch,arm,side,g).affine_inverse()
