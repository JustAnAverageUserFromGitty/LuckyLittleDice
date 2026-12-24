extends "res://scripts/rooms/people.gd"
## June on her father's boat, six years old: pyjamas, her big jumper, rubber boots, wet through, and one mitten.
## She is one of the people (rooms/people.gd): her walk, her feet, her gaze and her fingers come from there. This says what she
## does, line by line. u counts from the wake; d is the dialogue's own time once she is back on deck (boat_take.gd).
## Places are in her own space: x to her left, y up, z in front of her. Whatever she holds goes along with her chest.
const Seq:=preload("res://scripts/cinema/sequence.gd")
const LOOK:={"top":"#c8962c","knit":{"wet":.85},"mitten":"#c8476e","mitten_how":{"wet":.4},"bottom":"#7d8fb0","bottom_weave":1,"bottom_how":{"pattern":3,"second":Color("#cdd2da"),"grid":.042},"hair":"#58371f","hair_wet":.7,"bone":1.5,"skin":"#c39073","boots":"#8f2a22","arms":.75,"toes":-.15}
const YAW:=-.985                              # towards his pillow
const NEAR:=Vector3(.86,0,.17)
const WAIT:=Vector3(1.0,0,.09)
const SPOT:=Vector3(.74,0,-7.40)              # beside him at the stern
const CLOSE:=Vector3(.42,0,-7.43)             # where his hand reaches her
const RAIL:=Vector3(.0,0,-8.02)
var mask:Node3D                               # his diving mask while she carries it
var given:=0.                                 # 1 once it is in his hand
var holding:=false
var path:=[]
var shiver:=1.
var _chest_rest:Transform3D
var _next:=0
var _near:=0
var look_dry:=false                            # hours later: dry, and both hands bare
var _shuffle:=[]
var _shown:=true
var _shake:=0.
var _crown:=Vector3.ZERO                      # the top of her hair, seen from the head bone
## What each hand is made to do: place, along the fingers, out of the back of the hand, the curl from index to thumb.
const HUG:=[[Vector3(-.118,.775,.125),Vector3(-.93,.20,-.30),Vector3(-.28,.12,.95),[.30,.32,.36,.40,.35]],[Vector3(.108,.725,.118),Vector3(.95,.12,-.25),Vector3(.22,.05,.97),[.34,.36,.38,.40,.40]]]
const HEM:=[[Vector3(.052,.600,.150),Vector3(-.25,-.90,-.10),Vector3(.10,-.10,.98),[.70,.72,.74,.76,.7]],[Vector3(-.050,.604,.152),Vector3(.25,-.90,-.10),Vector3(-.10,-.10,.98),[.78,.82,.86,.9,.8]]]
const WARM:=[[Vector3(.040,.965,.175),Vector3(-.42,.88,-.10),Vector3(.55,.25,.75),[.36,.36,.36,.36,.3]],[Vector3(-.036,.955,.170),Vector3(.45,.86,-.12),Vector3(-.55,.25,.72),[.42,.46,.50,.54,.4]]]
const SHOW:=[[Vector3(.030,.865,.270),Vector3(-.10,.98,.05),Vector3(.0,-.05,1.),[.10,.10,.10,.10,.15]],[Vector3(.000,.790,.250),Vector3(.75,.45,.35),Vector3(-.35,-.25,.88),[.45,.5,.55,.6,.45]]]
const EMPTY:=[[Vector3(.150,.640,.090),Vector3(.05,-.95,.25),Vector3(.95,.0,.1),[.3,.3,.3,.3,.3]],[Vector3(-.110,.750,.270),Vector3(.18,.02,.98),Vector3(.10,-.98,.05),[.10,.14,.20,.26,.10]]]
const KEEP:=[[Vector3(.020,.860,.165),Vector3(-.30,.93,.0),Vector3(.20,.10,.97),[.35,.35,.35,.35,.35]],[Vector3(-.030,.870,.205),Vector3(.62,.72,.05),Vector3(-.15,.10,.98),[.24,.28,.32,.36,.30]]]
const CARRY:=[[Vector3(.098,.700,.170),Vector3(-.60,-.10,.78),Vector3(.78,.05,.60),[.50,.50,.50,.50,.35]],[Vector3(-.098,.700,.170),Vector3(.60,-.10,.78),Vector3(-.78,.05,.60),[.52,.56,.60,.64,.40]]]
const HOLD:=Vector3(0,.712,.232)

func begin():
	make("june",LOOK if not look_dry else LOOK.merged({"knit":{"wet":.12},"hair":"#4f3220","hair_wet":0.},true))
	if look_dry:wear(false)
	odds.seed=6031
	rate=1.12
	_lag=.12
	_chest_rest=bones.get_bone_global_rest(_id.spine_03)
	var skull:=bones.get_bone_global_rest(_id.Head)
	_crown=skull.affine_inverse()*Vector3(0,1.175,skull.origin.z-.005)
	position=NEAR
	rotation.y=YAW
	turning=false
	calm=1.3

## A step or two without turning round: the place glides, the feet follow it one after the other.
func shuffle(to:Vector3,secs:float,yaw:=INF):
	_shuffle=[position,to,0.,secs]
	var y:float=rotation.y if yaw==INF else yaw
	_hurry=1.5
	for s in [1,-1,1]:steps_.append([s,y])

func go(points:Array,speed:float):
	path=points.duplicate()
	turning=true
	walk_to(path.pop_front(),speed)

## Her hands, in her own space, carried along by what her chest does.
func _with_chest()->Transform3D:
	var into:=global_transform.affine_inverse()*bones.global_transform
	return into*bones.get_bone_global_pose(_id.spine_03)*_chest_rest.affine_inverse()*into.affine_inverse()

static func _frame(p:Array,left:bool)->Transform3D:
	var z:Vector3=-(p[1] as Vector3).normalized()
	var y:Vector3=(p[2] as Vector3).slide(z).normalized()
	return Transform3D(Basis(y.cross(z),y,z),p[0])

func point(what:String)->Vector3:
	return bones.global_transform*bones.get_bone_global_pose(_id[what]).origin

## On top of her head, for his hand.
func top()->Vector3:
	return bones.global_transform*bones.get_bone_global_pose(_id.Head)*_crown

func wear(on:bool):
	for m in find_children("*","MeshInstance3D",true,false):
		if str(m.name).begins_with("mitten"):m.visible=on

func act(t_:float,u:float,d:float,dt:float,dad:Vector3,roll:float,pitch:float):
	var W:=func(x:float,a:float,b:float,f:=.5)->float:return Seq.weight(x,a,b,f)
	var cabin:=u<56.4
	# Where she is
	if _next==0 and u>3.1:
		_next=1
		shuffle(WAIT,1.0)
	if _next==1 and u>52.35:
		_next=2
		go([Vector3(1.08,0,-1.45),Vector3(1.10,0,-2.6),Vector3(1.22,0,-4.1)],2.9)
	if _next==2 and u>63.7:
		_next=3
		position=Vector3(1.02,0,-5.1)
		rotation.y=PI
		velocity=1.
		_head=Vector2.ZERO
		_late=Vector2.ZERO
		planted.clear()
		go([SPOT],1.15)
	if _next==3 and there and u>65.:
		_next=4
		face(atan2(dad.x-position.x,dad.z-position.z),1.3)
		turning=false
	if _next==4:
		# A step up to him for his hand, one back to hold the mask out, and one more when she thinks of sharks.
		if _near==0 and d>62.0:
			_near=1
			shuffle(CLOSE,.95)
		elif _near==1 and d>66.05:
			_near=2
			shuffle(Vector3(.56,0,-7.41),.7)
		elif _near==2 and d>70.0:
			_near=3
			shuffle(Vector3(.80,0,-7.34),.95)
	if _next==4 and u>93.55:
		_next=5
		go([Vector3(1.0,0,-5.6),Vector3(1.10,0,-3.05)],2.6)
	if _next==5 and there:
		_next=6
		_shown=true
		face(PI,1.5)                          # one hand on the frame, and a look back at him
	if _next==6 and u>98.9:
		_next=7
		go([Vector3(1.09,0,-1.5),Vector3(1.0,0,-.3)],1.3)
	if _next==7 and u>114.0:
		# He went in, so she came out again.
		_next=8
		position=Vector3(1.09,0,-2.35)
		rotation.y=PI
		velocity=1.5
		planted.clear()
		go([Vector3(.75,0,-5.4),RAIL],2.9)
	if _next==8 and there:
		_next=9
		face(PI,1.5)
		turning=false
	if _next==9 and u>123.6:
		_next=10
		turning=true
		go([Vector3(.8,0,-6.),Vector3(1.09,0,-1.7)],2.4)
	if not there and not path.is_empty() and Vector2(global_position.x-_goal.x,global_position.z-_goal.z).length()<.55:
		walk_to(path.pop_front(),_speed)
	if not _shuffle.is_empty():
		_shuffle[2]+=dt/_shuffle[3]
		position=(_shuffle[0] as Vector3).lerp(_shuffle[1],smoothstep(0.,1.,_shuffle[2]))
		if _shuffle[2]>=1.:_shuffle.clear()
	# ------ what her hands do
	var waking:float=W.call(u,-1.2,3.05,.55)
	var warm:float=maxf(W.call(u,14.7,16.9,.45),W.call(d,70.4,73.4,.40))
	var show:float=W.call(u,16.5,20.4,.6)
	var empty:float=W.call(u,20.35,23.4,.55)
	var there_:float=maxf(W.call(u,13.5,14.95,.40),W.call(u,24.6,27.3,.5))
	var keep:float=maxf(W.call(u,37.1,46.4,.8),.0)
	var wipe:float=maxf(W.call(u,31.2,33.7,.45),W.call(u,46.5,48.4,.4))
	var hem:float=maxf(W.call(u,7.6,13.6,.7),W.call(u,48.3,52.3,.6))
	var hug:=clampf(1.-waking-warm-show-empty-there_-keep-hem,0.,1.)*smoothstep(2.9,4.6,u)
	var carry:=1. if holding else 0.
	if u>52.3 and u<63.7:hug*=1.-smoothstep(52.3,52.7,u)
	if not cabin:
		hug=clampf(1.-warm,0.,1.)*smoothstep(68.4,69.6,d)*(1.-smoothstep(80.2,80.7,d))
		hug+=W.call(u,99.9,120.,.5)*0.
	var chest:=_with_chest()
	var bits:=[[hem,HEM],[hug,HUG],[warm,WARM],[show,SHOW],[empty,EMPTY],[keep,KEEP],[carry,CARRY]]
	for i in 2:
		var side:=1-2*i
		var total:=0.
		var at:=Transform3D.IDENTITY
		var curl:=[0.,0.,0.,0.,0.]
		for b in bits:
			if b[0]<=.001:continue
			var p:Transform3D=_frame(b[1][i],i==0)
			var part:float=b[0]/(total+b[0])
			at=p if total==0. else at.interpolate_with(p,part)
			for n in 5:curl[n]=lerpf(curl[n],b[1][i][3][n],part)
			total+=b[0]
		var w:=clampf(total,0.,1.)
		if w>.001:
			# Hands that worry at something are never still.
			if hem>.01:at=at*Transform3D(Basis(Vector3.BACK,hem*(.30*sin(t_*3.1+i*2.)+.14*sin(t_*7.3))*(1. if i==1 else .35)),Vector3(0,hem*.008*sin(t_*4.4+i),0))
			if keep>.01 and i==1:at.origin+=Vector3(.012*sin(t_*1.9),.022*sin(t_*1.9+.6),.0)*keep       # she strokes it with her thumb side
			if warm>.01:at.origin.z+=.010*warm*sin(t_*5.)
			if show>.01 and i==0:at=at*Transform3D(Basis(Vector3.BACK,show*.20*sin((u-16.5)*2.1)),Vector3.ZERO)
			if carry>0.:at.origin+=Vector3(0,.20,.13)*_give(d)
			hands[side]={"local":chest*at,"w":w,"grip":.5,"curl":curl,"pole":Vector3(.75*side,-1.,-.25)}
		else:hands.erase(side)
	# The bare hand by itself: shaking him, pointing, wiping her nose on the back of it.
	if waking>.01:
		var rub:=sin(t_*16.5)*maxf(W.call(u,.15,1.35,.2),W.call(u,1.75,2.75,.2))
		_shake=rub*waking
		var g:=Transform3D(Basis.IDENTITY,Vector3.ZERO).looking_at(Vector3(-.85,-.42,.30),Vector3(-.40,.90,.1))
		g.origin=Vector3(.455+.020*rub,.700+.004*rub,.215)
		hands[-1]={"at":g,"w":waking,"grip":.4,"curl":[.30,.34,.38,.42,.30],"pole":Vector3(-.7,-.8,-.4)}
		hands[1]={"local":chest*_frame(HUG[0],true),"w":waking,"grip":.4,"curl":HUG[0][3],"pole":Vector3(.75,-1.,-.25)}
	else:_shake=0.
	if there_>.01:
		var to:=(Vector3(1.09,1.0,-2.4) if u<17. else Vector3(1.2,.5,-7.))-point("upperarm_r")
		var aim:=Transform3D(Basis.looking_at(to.normalized(),Vector3.UP),point("upperarm_r")+to.normalized()*.335)
		hands[-1]={"at":aim,"w":there_,"grip":.6,"curl":[.03,.80,.92,.96,.75],"pole":Vector3(-.5,-1.,-.4)}
	if wipe>.01:
		var k:=smoothstep(31.5,33.1,u) if u<40. else smoothstep(46.8,47.9,u)
		var f:=_frame([Vector3(lerpf(.115,-.02,k),1.000+.012*sin(k*PI),.150-.012*k),Vector3(.95,.24,-.16),Vector3(-.10,.99,.06)],false)
		var was:Dictionary=hands.get(-1,{"local":chest*f,"curl":[.5,.55,.6,.65,.5]})
		var from:Transform3D=was.get("local",chest*f)
		hands[-1]={"local":from.interpolate_with(chest*f,wipe),"w":maxf(wipe,was.get("w",0.)),"grip":.5,"curl":[.88,.92,.96,1.,.8],"pole":Vector3(-1.,-.35,.1)}
	# At the door she holds on to the frame while she looks back.
	if _next==6 or (_next==7 and u<99.6):
		var w:=smoothstep(0.,.5,u-97.1)*(1.-smoothstep(99.,99.5,u))
		var g:=Transform3D(Basis.looking_at(Vector3(-.2,.75,.6),Vector3(1,0,0)),Vector3(1.50,.93,-2.07))
		hands[1]={"at":g,"w":w,"grip":.5,"curl":[.5,.5,.5,.5,.5],"pole":Vector3(1.,-.6,-.4)}
	# At the stern: both hands on the cap of the bulwark, and as far over it as she dares.
	var over:=0.
	if _next>=9:
		over=smoothstep(115.9,116.6,u)*(1.-smoothstep(122.9,123.6,u))
		for side in [1,-1]:
			if over<=.001:hands.erase(side)
			else:
				var g:=Transform3D(Basis.looking_at(Vector3(-.10*side,-.28,-1.),Vector3(0,1.,-.28)),Vector3(-.155*side+RAIL.x,.505,-8.345))
				hands[side]={"at":g,"w":over,"grip":.5,"curl":[.42,.44,.46,.48,.35],"pole":Vector3(.5*side,-.4,1.)}
	# ------ her back and her head
	var cold:=shiver*(.5+.5*sin(t_*.9))*(.35+.65*smoothstep(.2,.8,.5+.5*sin(t_*.37+1.)))
	var quake:=cold*sin(t_*61.)*.012
	lean=Vector3(.46*waking+.10*hug+.14*keep+.10*warm+quake,.0,clampf(roll*1.5*cos(rotation.y)-pitch*sin(rotation.y),-.16,.16))
	lean.x+=clampf(-pitch*1.2*cos(rotation.y)-roll*sin(rotation.y),-.12,.12)
	var shake_head:float=W.call(u,34.,36.6,.4)*sin(t_*7.5)*.22
	var yes:float=(W.call(u,28.1,29.6,.4)+W.call(u,50.9,52.2,.4)+W.call(d,72.2,73.4,.4)+W.call(d,79.0,80.3,.4))*sin(t_*8.)*.14
	lean.x+=.62*over
	nod=Vector3(.30*W.call(u,10.2,13.3)+.22*show+.34*empty+.42*keep+.28*W.call(u,30.,37.)+.16*W.call(d,56.2,60.)+yes+quake,shake_head,.16*W.call(d,56.4,60.5)-.14*W.call(d,73.2,78.4)+.10*W.call(u,23.,24.8))
	reach={1:.55*maxf(warm,show),-1:.55*maxf(maxf(warm,there_),wipe)}
	# Where she looks: at him, except when it is hard to.
	var face_:=dad
	for g in [[W.call(u,7.5,9.4),Vector3(-.89,.73,.45)],[W.call(u,10.3,13.0),Vector3(.35,.0,.45)],[W.call(u,13.5,14.8,.3),Vector3(1.09,1.,-2.2)],[W.call(u,16.8,19.8),point("middle_01_l")],[W.call(u,20.5,22.9),point("middle_01_r")],[W.call(u,24.7,26.6,.3),Vector3(1.2,.6,-6.)],[W.call(u,38.5,45.6),point("middle_01_l")],[W.call(d,60.6,63.1),point("middle_01_l")],[W.call(d,70.7,72.7),Vector3(-2.,-.4,-12.)]]:
		face_=face_.lerp(g[1],g[0])
	watch=face_ if (velocity<.2 or _next==6) else null
	if _next in [7,8,10]:watch=null
	heed=1.
	step(dt)
	if mask:
		mask.visible=holding
		if holding:mask.global_transform=global_transform*_with_chest()*Transform3D(Basis.from_euler(Vector3(-.12-.25*_give(d),0,.05*sin(t_*1.3))),HOLD+Vector3(0,.20,.13)*_give(d))

## She holds the mask up to him, and keeps it there until he has it.
func _give(d:float)->float:return smoothstep(66.3,67.15,d)*(1.-smoothstep(68.1,68.8,d))

# ---------------------------------------------------------------- the morning (cinema/morning.gd)
const WEEP:=[[Vector3(.046,1.030,.150),Vector3(-.16,.98,.05),Vector3(.10,.05,1.),[.22,.22,.24,.26,.2]],[Vector3(-.046,1.022,.152),Vector3(.18,.98,.04),Vector3(-.10,.05,1.),[.24,.25,.26,.28,.2]]]
const FLUNG:=[[Vector3(.300,.880,.190),Vector3(.55,.30,.62),Vector3(.25,-.90,.30),[.18,.22,.28,.34,.15]],[Vector3(-.300,.870,.195),Vector3(-.55,.30,.62),Vector3(-.25,-.90,.30),[.16,.20,.27,.34,.15]]]
const TAKE:=[[Vector3(.060,.800,.285),Vector3(-.32,-.05,.95),Vector3(.72,-.68,.12),[.22,.24,.28,.32,.25]],[Vector3(-.060,.798,.285),Vector3(.32,-.05,.95),Vector3(-.72,-.68,.12),[.22,.24,.28,.32,.25]]]
const LAP:=[[Vector3(.050,.832,.215),Vector3(-.92,.05,.38),Vector3(.05,.98,.15),[.20,.22,.25,.28,.3]],[Vector3(-.045,.780,.215),Vector3(.90,.08,.42),Vector3(-.08,-.97,.18),[.30,.33,.36,.4,.35]]]
const BARE:=[[Vector3(.150,.915,.255),Vector3(-.10,.42,.90),Vector3(.10,-.90,.42),[.10,.13,.18,.24,.10]],[Vector3(-.075,.785,.215),Vector3(.80,.15,.55),Vector3(-.10,-.96,.22),[.42,.46,.50,.55,.45]]]

## Where the mitten lies while she has it: on her right palm, the heart up.
func mitten_at()->Transform3D:
	var hand:Transform3D=global_transform*_with_chest()*_mix([[1.-_shown_bare,LAP],[_shown_bare,BARE]],1)[0]
	return hand*Transform3D(Basis(Vector3(-1,0,0),Vector3(0,0,-1),Vector3(0,-1,0)),Vector3(0,-.028,-.030))
var _shown_bare:=0.

## Several poses of one hand by weight: [place, curl, how much of it].
func _mix(bits:Array,i:int)->Array:
	var total:=0.
	var at:=Transform3D.IDENTITY
	var curl:=[0.,0.,0.,0.,0.]
	for b in bits:
		if b[0]<=.001:continue
		var p:Transform3D=_frame(b[1][i],i==0)
		var part:float=b[0]/(total+b[0])
		at=p if total==0. else at.interpolate_with(p,part)
		for n in 5:curl[n]=lerpf(curl[n],b[1][i][3][n],part)
		total+=b[0]
	return [at,curl,clampf(total,0.,1.)]

func home(u:float,dt:float,dad:Vector3):
	var W:=func(x:float,a:float,b:float,f:=.5)->float:return Seq.weight(x,a,b,f)
	var front:=Vector3(dad.x,0,dad.z)
	if _next==0:
		_next=1
		calm=1.
		sit("edge",Vector3(.50,.74,.02),PI*.5,.30)
	if _next==1 and u>3.95:
		_next=2
		rise()
		position=Vector3(.80,0,-.04)
		rotation.y=PI*.86
		velocity=1.3
		planted.clear()
		feet.clear()
		hands.clear()
		turning=true
		go([Vector3(1.02,0,-1.40)],2.7)
	if _next==2 and there:
		_next=3
		turning=false
		face(PI,1.4)
	if _next==3 and u>8.15:
		_next=4
		shuffle(Vector3(1.03,0,-1.20),.95,PI)
	if _next==4 and u>13.6:
		_next=5
		shuffle(Vector3(1.03,0,-1.09),.6,PI)
	if _next==5 and u>21.6:
		_next=6
		shuffle(Vector3(1.03,0,-1.16),.6,PI)
	if not _shuffle.is_empty():
		_shuffle[2]+=dt/_shuffle[3]
		position=(_shuffle[0] as Vector3).lerp(_shuffle[1],smoothstep(0.,1.,_shuffle[2]))
		if _shuffle[2]>=1.:_shuffle.clear()
	var weep:=1.-smoothstep(3.9,4.35,u)
	var hold:=smoothstep(4.95,5.45,u)*(1.-smoothstep(8.0,8.7,u))
	var flung:float=W.call(u,14.3,16.9,.35)
	var wipe:float=W.call(u,16.9,18.7,.45)
	var take:=smoothstep(22.0,22.7,u)*(1.-smoothstep(23.0,23.8,u))
	var lap:=smoothstep(23.0,23.8,u)*(1.-smoothstep(29.4,30.4,u))
	_shown_bare=smoothstep(29.4,30.4,u)
	var hem:float=clampf(W.call(u,8.7,14.4,.6)+W.call(u,18.6,22.1,.6),0.,1.)
	var chest:=_with_chest()
	for i in 2:
		var side:=1-2*i
		var m:=_mix([[hem,HEM],[weep,WEEP],[flung,FLUNG],[take,TAKE],[lap,LAP],[_shown_bare,BARE]],i)
		var at:Transform3D=m[0]
		if m[2]>.001:
			if flung>.01:at.origin.y+=flung*.035*sin(u*9.+i*.5)
			if lap>.01 and i==0:at.origin+=Vector3(-.022*sin(u*1.7),0,.012*sin(u*1.7+1.))*lap*(1.-smoothstep(25.4,26.,u))      # she strokes the heart, and stops
			hands[side]={"local":chest*at,"w":m[2],"grip":.5,"curl":m[1],"pole":Vector3(.75*side,-1.,-.25)}
		else:hands.erase(side)
		if hold>.01:
			# Round his waist, as far as her arms go.
			var g:=Transform3D(Basis.looking_at(Vector3(-.75*side*-1.,.05,-.66),Vector3(.60*side*-1.,.1,-.75)*-1.),Vector3(front.x+.175*side*-1.,.86,front.z+.04))
			hands[side]={"at":g,"w":hold,"grip":.6,"curl":[.5,.5,.5,.5,.4],"pole":Vector3(.9*side,-.5,-.2)}
	if wipe>.01:
		var f:=_frame([Vector3(lerpf(.115,-.02,smoothstep(17.2,18.2,u)),1.0,.145),Vector3(.95,.24,-.16),Vector3(-.10,.99,.06)],false)
		hands[-1]={"local":chest*f,"w":wipe,"grip":.5,"curl":[.88,.92,.96,1.,.8],"pole":Vector3(-1.,-.35,.1)}
	var sob:=weep*(maxf(0.,sin(u*8.4))*.045+.02*sin(u*2.2))+hold*maxf(0.,sin(u*7.1))*.022*(1.-smoothstep(6.8,8.,u))
	lean=Vector3(.52*weep+.30*hold+sob-.10*flung+.10*lap+.05*_shown_bare,0,0)
	var still:=smoothstep(30.2,31.,u)           # after her question nothing about her moves
	calm=1.-.92*still
	var talk:float=(W.call(u,14.4,16.6,.25))*sin(u*10.)*.05
	nod=Vector3(.45*weep+.10*hold+sob+.32*lap*(1.-smoothstep(26.2,26.8,u))+talk,.12*hold,.14*smoothstep(26.4,27.2,u)*(1.-still*.0))
	reach={1:.5*maxf(_shown_bare,take),-1:.5*maxf(take,wipe)}
	var see:=dad
	see=see.lerp(point("middle_01_r"),lap*(1.-smoothstep(26.2,26.8,u)))
	see=see.lerp(Vector3(dad.x,.8,-1.44),W.call(u,21.0,23.2,.4))
	watch=see if _next>=3 and hold<.5 else null
	heed=1.
	step(dt)
