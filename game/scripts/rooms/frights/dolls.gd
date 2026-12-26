extends "res://scripts/rooms/frights/own.gd"
## Fear of figures that look alive. They are what they are: plastic, on a stand, put together out of parts. Each of these takes one of the three away.
##   breath  he stands before one of them, and it breathes in, and out. Once
##   part    behind him a hand drops off one of them. When he looks again it has turned round, and points at him. Then it is back on its arm
##   topple  one that he has just gone past falls over behind him, stiff as it is, as far as his heels. When he has looked away it stands there again
const Hands:=preload("res://scripts/rooms/hands.gd")
const Forms:=preload("res://scripts/rooms/forms.gd")
const ROOM:={0:Vector3.RIGHT,3:Vector3.BACK}    # which dummy of the stock may fall, and along the passage to where
var d:={}                                      # which of them
var side:=1
var way:=Vector3.RIGHT                         # which way it falls
var fallen:={}                                 # {d, was, poses, seen, away, rect}
var loose:={}                                  # {d, side, seen, away, turns}: a hand that is not on its arm
var part:Node3D
var from:=Vector3.ZERO

func names()->Array:return ["breath","part","topple"]
func loud()->Array:return ["topple"]
func shown()->Array:return ["topple"]
func _init(room):
	super(room)
	read(["shop/topple","shop/hand_drops","theatre/exhale","shop/joint0","shop/joint1","shop/joint2"])
	part=Node3D.new()
	r.view.add_child(part)
	for s in [-1,1]:
		var h=Hands.new()
		part.add_child(h)
		h.make(s)
		h.name="left" if s<0 else "right"
		r._plastic(h)
		for q in h.model.find_children("*","MeshInstance3D",true,false):if str(q.name).begins_with("Sleeve"):q.hide()
		# It ends at the wrist, with the pin it was held by.
		Forms.put(h,Forms.pipe([Vector3(0,.001,.050),Vector3(0,.001,.064)],.0265,20),Forms.stuff("cdb196",.4))
		Forms.put(h,Forms.pipe([Vector3(0,.001,.064),Vector3(0,.001,.090)],.0055,10),Forms.stuff("8e8c86",.35,.8))
	part.position=Vector3(-9.2,.6,-5.6)          # in the first picture, for the card

func begin():part.hide()

func _all()->Array:return r.stock+r.dolls
## The middle of it, where one looks.
func _chest(q:Dictionary)->Vector3:return q.p.position+Vector3(0,1.35,0)
func _far(q:Dictionary)->float:return Vector2(q.p.position.x-r.cam.position.x,q.p.position.z-r.cam.position.z).length()

func may(kind:String)->bool:
	if not fallen.is_empty() or not loose.is_empty():return false
	d={}
	var near:=9.
	for q in _all():
		if q.has("saw") or q.live>r.t:continue
		var far:=_far(q)
		var o:=off(_chest(q))
		match kind:
			"breath":
				if far>1.75 or o>34. or r.going>1.1 or far>=near:continue
			"part":
				# with sleeves on, and an arm that hangs
				if not q in [r.stock[1],r.stock[2],r.dolls[0],r.dolls[2]] or far<1.3 or far>5. or far>=near or o<82. or r.behind_wall(_chest(q))>0.:continue
				side=1
			"topple":
				# only these two have room to fall: the others would hit the one beside them
				var i:int=r.stock.find(q)
				if not ROOM.has(i) or o<95.:continue
				var to:Vector3=(r.cam.position-q.p.position)*Vector3(1,0,1)
				var goes:Vector3=ROOM[i]
				var along:=to.dot(goes)
				if along<2.02 or along>3.3 or far>=near or absf(to.dot(goes.cross(Vector3.UP)))>1.3:continue
				way=goes                     # only now: one that is not taken must not turn the fall of the one that is
		near=far
		d=q
	return not d.is_empty()

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

# ---------------------------------------------------------------- one breath

func _breath(u:float,_dt:float,first:bool):
	if first:
		d.p.t=0.
		d.to=d.nod
		at(.75,func():sound("theatre/exhale",d.p.head()+d.p.global_basis.z*.08,-15.,.92))
	d.live=r.t+.1
	d.p.calm=2.6*smoothstep(0.,.5,u)*(1.-smoothstep(3.6,4.15,u))
	if u>4.2:
		d.p.calm=0.
		d.live=r.t-.01
		f._over(0.)

# ---------------------------------------------------------------- a hand

func _wrist(q:Dictionary,s:int)->Vector3:return q.p.bones.global_transform*q.p.bones.get_bone_global_pose(q.p._id["hand_l" if s>0 else "hand_r"]).origin
func _bare(q:Dictionary,s:int,off_:bool):
	q.p.bones.set_bone_pose_scale(q.p._id["hand_l" if s>0 else "hand_r"],Vector3.ONE*(.001 if off_ else 1.))

func _part(u:float,_dt:float,first:bool):
	if first:
		from=_wrist(d,side)
		_bare(d,side,true)
		loose={"d":d,"side":side,"seen":false,"away":0.,"turns":0,"floor":d.p.position.y,"yaw":randf()*TAU}
		part.show()
		var mine:Node3D=part.get_node("left")                  # its left hand (the side 1 of people.gd)
		mine.show()
		part.get_node("right").hide()
		mine.articulate(Vector4(.30,.36,.42,.50),.35,.4)
		sound("shop/joint1",from,-9.,1.1)
		at(.36,func():sound("shop/hand_drops",Vector3(from.x,loose.floor+.05,from.z),3.))
	# Down, and up a little, and over.
	var out:Vector3=(d.p.global_basis.z*Vector3(1,0,1)).normalized()
	var y:float=maxf(0.,1.-pow(u/.38,2.)) if u<.38 else (.075*sin(PI*(u-.38)/.20) if u<.58 else (.02*sin(PI*(u-.58)/.12) if u<.70 else 0.))
	var tall:float=from.y-loose.floor-.03
	var k:=smoothstep(.30,.95,u)
	part.position=Vector3(from.x,loose.floor+.030+(tall*y if u<.38 else y),from.z)+out*(.05+.24*k)
	part.basis=Basis(Vector3.UP,loose.yaw)*Basis(Vector3.BACK,PI*smoothstep(.30,.62,u))*Basis(Vector3.RIGHT,-1.4*(1.-smoothstep(.20,.42,u)))
	if u>1.:f._over(0.)

# ---------------------------------------------------------------- it falls over

func _lie(q:Dictionary,a:float):
	var was:Transform3D=fallen.was
	var foot:Vector3=was.origin+way*fallen.edge
	var b:=Basis(Vector3.UP.cross(way),a)
	q.p.global_transform=Transform3D(b*was.basis,foot+b*(was.origin-foot))

## Over what it tips: the outer edge of the foot on that side. Some stand wider than others.
func _edge()->float:
	var b=d.p.bones
	var far:=.08
	for i in b.get_bone_count():
		var q:Vector3=b.global_transform*b.get_bone_global_pose(i).origin-fallen.was.origin
		if q.y<.16:far=maxf(far,q.dot(way)+.03)
	return far

## How far it can tip: until the first part of it lies on the floor. It is an elbow, or a shoulder.
func _rests()->float:
	var b=d.p.bones
	var end:=1.56
	for i in b.get_bone_count():
		var q:Vector3=b.global_transform*b.get_bone_global_pose(i).origin-(fallen.was.origin+way*fallen.edge)
		if q.y<.5:continue
		var thick:=.075 if str(b.get_bone_name(i)).begins_with("upperarm") else (.045 if str(b.get_bone_name(i)).begins_with("lowerarm") else (.09 if b.get_bone_name(i)=="Head" else .022))
		while end>1.2 and q.y*cos(end)-q.dot(way)*sin(end)<thick:end-=.006
	return end

func _topple(u:float,_dt:float,first:bool):
	if first:
		var id:=[d.p._id.neck_01,d.p._id.Head]
		fallen={"d":d,"was":d.p.global_transform,"poses":id.map(func(i):return [i,d.p.bones.get_bone_pose_rotation(i)]),"seen":0.,"away":0.,"a":.02,"v":0.,"down":-9.,"since":r.t}
		fallen.edge=_edge()
		fallen.end=_rests()
		sound("shop/joint0",d.p.position+Vector3(0,.2,0),-3.,.62)
		at(.30,func():sound("foley/creak2",d.p.position+Vector3(0,.3,0),-8.,1.2))
	if fallen.is_empty():
		f._over(0.)
		return
	if fallen.down<0.:
		# Nothing holds it, and nothing of it bends.
		var step:float=minf(_dt,.034)
		fallen.v+=8.4*sin(maxf(fallen.a,.05))*step
		fallen.a+=fallen.v*step
		if fallen.a>=fallen.end:
			fallen.a=fallen.end
			fallen.down=u
			var o:Vector3=d.p.position
			var mid:=o+way*1.1+Vector3(0,.1,0)
			sound("shop/topple",mid,9.)
			jolt(.9)
			var here:=Vector2(o.x,o.z)
			var end:=here+Vector2(way.x,way.z)*1.72
			fallen.rect=Rect2(here,Vector2.ZERO).expand(end).grow(.16)
			r.place.solid.append(fallen.rect)
			# Something as tall as a man has just hit the floor behind him. Nobody goes on walking: he looks round.
			if not calm() and r.job.is_empty():at(u+.16,func():if r.job.is_empty():r.shock.look(func():return d.p.head(),1.75))
	else:
		var v:float=u-fallen.down
		fallen.a=fallen.end-.035*absf(sin(v*17.))*exp(-v*7.)
		# And then it turns its head, as far as that goes.
		if v>1.1:
			var q:Vector3=d.p.global_basis.orthonormalized().inverse()*(r.cam.global_position-d.p.head())
			if not fallen.has("face"):
				fallen.face=clampf(atan2(q.x,q.z),-1.35,1.35)
				sound("shop/joint2",d.p.head(),-2.,.9)
			for e in fallen.poses:d.p.bones.set_bone_pose_rotation(e[0],e[1])
			var k:=smoothstep(1.1,1.22,v)
			d.p._turn("neck_01",Vector3(0,fallen.face*.4*k,0))
			d.p._turn("Head",Vector3(0,fallen.face*.6*k,0))
		if v>1.4:f._over(0.)
	_lie(d,fallen.a)

# ---------------------------------------------------------------- what he does not see

func _looks(p:Vector3,wide:=46.)->bool:return off(p)<wide and r.behind_wall(p)<=0.

func always(dt:float):
	if not fallen.is_empty() and fallen.down>0.:
		var q:Dictionary=fallen.d
		var mid:Vector3=fallen.was.origin+way*.9+Vector3(0,.2,0)
		if _looks(mid,34.):fallen.seen+=dt
		fallen.away=fallen.away+dt if off(mid)>72. and off(fallen.was.origin+Vector3(0,1.2,0))>72. else 0.
		if r.hushed() or f.at<0. and fallen.away>.7 and (fallen.seen>.25 or r.t-fallen.since>38.):
			q.p.global_transform=fallen.was
			for e in fallen.poses:q.p.bones.set_bone_pose_rotation(e[0],e[1])
			r.place.solid.erase(fallen.get("rect"))
			f.log_[-1].append("stands")
			fallen={}
	if not loose.is_empty() and f.at<0.:
		var q:Dictionary=loose.d
		if _looks(part.position,30.):loose.seen=true
		loose.away=loose.away+dt if off(part.position)>66. and off(_chest(q))>60. else 0.
		if r.hushed() or loose.away>.9 and loose.seen or loose.away>30.:
			loose.away=0.
			loose.seen=false
			loose.turns+=1
			if loose.turns==1 and not r.hushed():
				# It lies the other way now, and it is no longer open.
				var to:Vector3=((r.cam.position-part.position)*Vector3(1,0,1)).normalized()
				part.get_node("left").articulate(Vector4(.02,1.,1.,1.),.75,0.)
				part.position=Vector3(part.position.x,loose.floor+.036,part.position.z)+to*.16
				part.basis=Basis(Vector3.UP,atan2(-to.x,-to.z))
				sound("shop/joint0",part.position,-17.,1.3)
				f.log_[-1].append("points")
			else:
				part.hide()
				_bare(q,loose.side,false)
				f.log_[-1].append("back")
				loose={}
