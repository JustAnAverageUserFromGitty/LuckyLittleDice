extends RefCounted
## His own arm as a map, for what walks on it (house_spider.gd): a place is (round it, along it), in metres.
##   along  0 is his wrist, up the sleeve is +, over the back of the hand to the knuckles is -
##   round  0 is where he sees it from when aim() was called. It goes on round to the side he can't see. back: which sign the back of his hand has
## Radii in millimetres, twenty all round: tests/arm_map.gd measured them on the model.
const HAND:=[                                  # from the knuckles (z -.080 of the palm) to the wrist, every 15.4 mm
	[24,20,12,0,0,0,0,12,20,24,57,56,24,18,0,0,16,22,26,52],
	[52,20,15,3,3,4,8,16,20,45,55,55,23,16,13,12,13,20,48,60],
	[50,21,17,12,10,11,17,20,24,45,50,49,33,20,16,16,18,28,49,55],
	[43,28,19,16,14,15,18,21,33,44,47,47,34,21,16,16,20,32,45,47],
	[40,29,22,17,15,16,18,21,33,42,50,51,49,24,16,16,20,34,45,46],
	[41,32,23,19,17,16,18,20,30,38,60,73,73,46,26,20,25,37,45,45],
	[41,33,26,21,19,18,19,22,26,34,65,75,72,51,37,30,29,39,43,44],
	[39,33,29,24,21,20,21,23,26,32,54,67,65,51,38,31,32,38,41,40],
	[35,33,32,28,25,23,24,26,28,31,36,45,47,42,35,30,32,37,38,38],
]
const SLEEVE:=[                                # from the wrist to the elbow, every 20 mm
	[42,41,39,38,37,37,38,39,41,42,42,41,39,38,37,37,38,39,41,42],
	[42,41,39,38,37,37,38,39,41,42,42,41,39,38,37,37,38,39,41,42],
	[42,41,39,38,37,37,38,39,41,42,42,41,39,38,37,37,38,39,41,42],
	[51,44,46,46,46,46,44,46,48,48,48,45,48,48,45,44,45,43,49,51],
	[56,52,52,52,49,50,53,55,55,59,59,57,51,52,52,52,53,53,53,55],
	[60,53,53,50,48,51,55,54,54,58,59,58,53,51,52,51,53,55,56,59],
	[57,54,53,48,47,52,53,52,54,58,58,57,55,52,47,49,52,52,55,58],
	[56,54,54,52,50,51,51,51,52,54,54,54,53,52,51,51,52,54,56,56],
	[55,55,54,53,52,52,52,54,54,56,56,55,55,52,51,51,51,52,55,56],
	[57,56,56,54,52,52,52,54,56,58,58,57,54,52,53,53,54,55,56,56],
	[59,58,56,54,51,50,51,53,56,58,59,58,54,51,52,54,55,55,56,57],
	[59,57,54,54,50,48,52,54,58,61,62,60,57,54,51,53,55,56,55,57],
	[63,63,57,55,53,54,52,54,60,62,64,62,57,54,53,53,58,58,56,58],
]
var hand                                       # hands.gd
var back:=1.
var turned:=0.                                 # the angle that is `round` 0
var _far:=Transform3D()                        # the forearm in the palm's space
var _axis:=Vector3.BACK

func _init(node):hand=node

func aim(eye:Vector3):
	var c:Vector3=hand.global_transform.affine_inverse()*eye
	turned=atan2(c.y,c.x)
	back=signf(angle_difference(turned,PI*.5))

## Once a picture: the wrist has bent since.
func fresh():
	_far=hand.model.transform*hand._above(hand.bones)*hand.bones.get_bone_global_pose(hand.bones.find_bone("forearm"))
	_axis=_far.basis.y.normalized()

## A hand is flat and a sleeve is round. So the way round is measured along the skin and not by the angle: how far it is to each of the twenty.
var _ways:=[]
func _measured():
	for rows in [HAND,SLEEVE]:
		var all_:=[]
		for line in rows:
			var way:=[0.]
			for k in 20:way.append(way[k]+_edge(line,k).distance_to(_edge(line,k+1)))
			all_.append(way)
		_ways.append(all_)
static func _edge(line:Array,k:int)->Vector2:
	var a:=TAU*((k%20)+.5)/20.
	return Vector2(cos(a),sin(a))*line[k%20]*.001
func _to_way(way:Array,a:float)->float:
	var q:=fposmod(a/TAU-.025,1.)*20.
	return lerpf(way[int(q)],way[int(q)+1],q-int(q))
## Where the skin is, this far round, on one ring. [place, which way is out]
func _ring(which:int,row:int,from:float,far:float)->Array:
	var way:Array=_ways[which][row]
	var line:Array=[HAND,SLEEVE][which][row]
	var want:=fposmod(_to_way(way,from)+far,way[20])
	var k:=0
	while k<19 and way[k+1]<want:k+=1
	var a:=_edge(line,k)
	var b:=_edge(line,k+1)
	return [a.lerp(b,clampf((want-way[k])/maxf(way[k+1]-way[k],.0001),0.,1.)),Vector2(b.y-a.y,a.x-b.x).normalized()]
func _skin(which:int,row:float,from:float,far:float)->Array:
	var n:int=[HAND,SLEEVE][which].size()
	row=clampf(row,0.,n-1.001)
	var i:=int(row)
	var p:=_ring(which,i,from,far)
	var q:=_ring(which,i+1,from,far)
	return [(p[0] as Vector2).lerp(q[0],row-i),((p[1] as Vector2).lerp(q[1],row-i)).normalized()]

func on(p:Vector2)->Array:
	if _ways.is_empty():_measured()
	var there:=Vector3.ZERO
	var up:=Vector3.UP
	var k:=smoothstep(-.014,.004,p.y)
	if k<1.:
		var h:=_skin(0,(p.y+.1306)/.0154,turned,p.x)
		there=Vector3(h[0].x,h[0].y-.002,.0587+p.y)
		up=Vector3(h[1].x,h[1].y,0)
	if k>0.:
		# the same side of the arm, seen from the forearm
		var into:=_far.basis.orthonormalized()
		var swing:=Quaternion(Vector3.BACK,_axis)
		var l:Vector3=into.inverse()*(swing*Vector3(cos(turned),sin(turned),0))
		var sense:=signf((into.inverse()*(swing*Vector3(-sin(turned),cos(turned),0))).dot(Vector3(-l.z,0,l.x)))
		var g:=_skin(1,p.y/.02-.5,atan2(l.z,l.x),p.x*sense)
		var out:=into*Vector3(g[1].x,0,g[1].y)
		var s:=Vector3(0,.0022,.0587)+_axis*p.y+into*Vector3(g[0].x,0,g[0].y)+out*.002
		there=there.lerp(s,k)
		up=up.slerp(out,k).normalized() if up.dot(out)>-.9 else out
	return [there,up]
