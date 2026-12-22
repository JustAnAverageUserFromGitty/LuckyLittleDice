extends RefCounted
## Every door in a 3D room that turns on a hinge. It opens AWAY from him, whichever side he stands on; it stops at him instead of
## going through him; and he can't walk through the open leaf either. tests/doors_test.gd holds all three.
## d: {leaf (z along the leaf, its parent is the hinge), rect, way, open 0..1, to, v}
const THIN:=.05
const BODY:=.27                     # his shoulders, seen from above

static func wide(d:Dictionary)->float:return maxf(d.rect.size.x,d.rect.size.y)

## From the hinge to the free edge, on the floor, when it stands `open` far.
static func edge(d:Dictionary,open:float,turn:float)->Array:
	var h:Transform3D=(d.leaf as Node3D).get_parent().global_transform
	var a:float=d.way*open*turn
	var e:Vector3=h*(Vector3(sin(a),0,cos(a))*wide(d))
	return [Vector2(h.origin.x,h.origin.z),Vector2(e.x,e.z)]

## Which way it has to go so that it leaves `at` alone. Only a shut door can still choose.
static func away(d:Dictionary,at:Vector3):
	if d.open>.02:return
	var x:float=((d.leaf as Node3D).get_parent() as Node3D).to_local(at).x
	d.way=-1. if x>0. else 1.

static func gap(d:Dictionary,open:float,turn:float,at:Vector3)->float:
	var s:=edge(d,open,turn)
	var p:=Vector2(at.x,at.z)
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p,s[0],s[1]))-THIN*.5

## May it move from one opening to the next while he stands at `at`?
static func may(d:Dictionary,from:float,to:float,turn:float,at:Vector3)->bool:
	var g:=gap(d,to,turn,at)
	return g>=BODY or g>=gap(d,from,turn,at)

## Where he may be, next to a door that stands open.
static func beside(d:Dictionary,turn:float,p:Vector2)->Vector2:
	if d.open<.42:return p
	var s:=edge(d,d.open,turn)
	var c:=Geometry2D.get_closest_point_to_segment(p,s[0],s[1])
	var off:=p-c
	var need:=.16+THIN*.5             # an open leaf in a doorway: he squeezes by, but never through
	return c+off.normalized()*need if off.length()<need and off.length()>.001 else p
