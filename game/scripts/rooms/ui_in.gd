extends Control
## The way from the dice table into a 3D room. It always starts from the table's own buttons, dice and panels, and every fear has its own.
## (Fear of depths: score_line.gd. Workshop: the table is on a monitor. Marco: it is on his laptop.)
##   func _way_in()->String: return "needles"        in the room. room.gd does the rest
## Everything is cut out of the room's own picture of the table, so the first frame is exactly what he was looking at.
##   needles  they fly into the dice, and split them        seats    the panels fold up and slam, one after another
##   flights  the table is inside the table             shadows  five dice, six shadows
##   knocks   something knocks from behind the board    squeeze  the sides come in on the dice
##   flood    the table fills with water, and what is loose on it floats (the boat puts this one up itself)
##   mirror   the other half is a reflection, and late  eyes     real eyes in the dots find you, and yours close
## Nothing flashes. With reduced motion the shaking is left out and the sounds are soft.
const LONG:={"needles":4.0,"seats":4.7,"flights":4.6,"shadows":5.2,"knocks":4.8,"squeeze":4.4,"mirror":4.8,"eyes":6.5,"flood":60.}
const OUT:=.9
var h
var kind:=""
var pic:Texture2D
var img:Image                                 # the table at its own small size
var s:=0.
var fit:=Vector2.ONE
var dice:=[]                                  # Rect2
var pips:=[]                                  # [where, which die]
var side:=Rect2(442,4,194,352)
var talk:=Rect2(4,4,430,66)
var roll:=Rect2(70,264,120,28)
var score_:=Rect2(210,264,100,28)
var board:=Rect2(4,84,430,240)
var done:={}
var rng:=RandomNumberGenerator.new()
var over:=false
var gone:=0.
var charms:=Rect2(442,228,190,124)
const FULL:=Rect2(0,0,640,360)

func build(room,what:String):
	h=room
	kind=what
	rng.seed=7
	size=FULL.size
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	pic=h.picture
	img=pic.get_image()
	if img.is_compressed():img.decompress()
	img.resize(640,360,Image.INTERPOLATE_LANCZOS)
	fit=Vector2(pic.get_size())/FULL.size
	var g=h.game
	for d in g.die_rects:
		if d.is_visible_in_tree():dice.append(d.get_global_rect())
	if what=="flood" and dice.is_empty():       # in the shop: whatever can be picked up there
		for b in g.find_children("*","Button",true,false):
			var r:Rect2=b.get_global_rect()
			if b.is_visible_in_tree() and r.size.x>20. and r.size.x<150. and r.size.y<90. and FULL.encloses(r) and dice.size()<7:dice.append(r)
	if dice.is_empty():for i in 5:dice.append(Rect2(38+i*78,150,36,36))
	roll=_rect(g.roll_btn,roll)
	score_=_rect(g.score_btn,score_)
	talk=_rect(_panel(g.bubble_lbl),talk)
	side=_rect(_panel(g.round_lbl),side)
	board=_rect(_panel(g.roll_btn),board)
	charms=_rect(g.charms_panel,charms)
	_find_pips()
	return self

func _rect(n,other:Rect2)->Rect2:
	return (n.get_global_rect() as Rect2).intersection(FULL) if n is Control and n.is_visible_in_tree() and n.get_global_rect().size.x>12. else other

## The frame something sits in.
func _panel(n:Node):
	while n!=null and not n is PanelContainer and not n is Panel:n=n.get_parent()
	return n

## The dark dots on the dice, looked up in the picture itself.
func _find_pips():
	for i in dice.size():
		var r:Rect2i=Rect2i(dice[i])
		var seen_:={}
		for y in range(r.position.y+3,r.end.y-3):
			for x in range(r.position.x+3,r.end.x-3):
				var c:=Vector2i(x,y)
				if seen_.has(c) or not _dark(c):continue
				var todo:=[c]
				var sum:=Vector2.ZERO
				var n:=0
				while not todo.is_empty():
					var q:Vector2i=todo.pop_back()
					if seen_.has(q) or not r.has_point(q) or not _dark(q):continue
					seen_[q]=true
					sum+=Vector2(q)+Vector2(.5,.5)
					n+=1
					for o in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:todo.append(q+o)
				if n>=3 and n<=60 and Rect2(r).grow(-7.).has_point(sum/n):pips.append([sum/n,i])
	if pips.is_empty():
		for i in dice.size():pips.append([dice[i].get_center(),i])

func _dark(p:Vector2i)->bool:return FULL.has_point(p) and img.get_pixelv(p).get_luminance()<.36

func tint(p:Vector2)->Color:return img.get_pixelv(Vector2i(p.clamp(Vector2.ZERO,Vector2(639,359))))

func frame(now:float):
	if over:return
	s=now
	if s>LONG[kind]+OUT:
		finish()
		return
	queue_redraw()

func finish():
	if over:return
	over=true
	queue_free()

# ---------------------------------------------------------------- small tools

func piece(from:Rect2,to:Rect2,c:=Color.WHITE):draw_texture_rect_region(pic,to,Rect2(from.position*fit,from.size*fit),c)
func ramp(a:float,b:float)->float:return smoothstep(a,b,s)
func once(id:String,at:float)->bool:
	if done.has(id) or s<at:return false
	done[id]=true
	return true
func snd(path:String,db:float,speed:=1.):
	if h.game.sfx.sfx_vol<=0.:return
	var p:=AudioStreamPlayer.new()
	h.add_child(p)
	p.bus="Fx"
	p.stream=load("res://audio/"+path+".wav")
	p.volume_db=db-(9. if h.mild else 0.)+linear_to_db(h.game.sfx.sfx_vol)
	p.pitch_scale=speed
	p.finished.connect(p.queue_free)
	p.play()
func shake(since:float,much:float)->Vector2:
	if h.mild or since<0. or since>.5:return Vector2.ZERO
	return Vector2(sin(since*95.),cos(since*77.))*much*exp(-since*11.)
func table(c:=Color.WHITE,at:=Vector2.ZERO):draw_texture_rect(pic,Rect2(at,FULL.size),false,c)
func dim(k:float):draw_rect(FULL,Color(0,0,0,clampf(k,0.,1.)))

func _draw():
	if over or h==null:return
	gone=smoothstep(LONG[kind],LONG[kind]+OUT,s)
	# By now it is black (or a bare wall, or open): only that is taken away, or one would see the table again through it.
	if gone>0. and kind=="eyes":
		for q in lids:q.node.hide()
		night.hide()
	if gone>0. and not kind in ["squeeze","shadows"]:draw_rect(FULL,Color(0,0,0,1.-gone))
	else:call("_"+kind)

# ---------------------------------------------------------------- one for each

## Every needle flies in and hits: the first alone, and a pause to understand it. Then another. Then all of them, and the last one is his.
const LAST:=3.42
var stabs:=[]                                 # {at, die, pip (from the middle of the die), way, long, deep}
func _plan_stabs():
	var order:=range(pips.size())
	rng.seed=11
	for i in range(order.size()-1,0,-1):
		var j:=rng.randi()%(i+1)
		var c=order[i]
		order[i]=order[j]
		order[j]=c
	var at:=.75
	for i in order.size():
		var q:Array=pips[order[i]]
		var r:Rect2=dice[q[1]]
		var side_:=(r.get_center().x-320.)/320.
		var a:=-PI*.5+side_*.55+rng.randf_range(-.85,.85)
		stabs.append({"at":at,"die":q[1],"pip":q[0]-r.get_center(),"way":Vector2.from_angle(a),"long":rng.randf_range(44.,74.),"turn":rng.randf_range(.5,1.)*signf((q[0]-r.get_center()).cross(Vector2.from_angle(a))+.01),"id":i})
		at+=[.72,.50,.34,.24][i] if i<4 else maxf(.055,(2.98-2.55)/maxf(1.,order.size()-4.))
	if h.mild:for q in stabs:q.at=.9+(q.at-.75)*.9

func _spike(tip:Vector2,way:Vector2,long:float,wide:float,c:=1.):
	var n:=way.orthogonal()
	var neck:=tip+way*minf(long*.16,wide*5.)
	var end:=tip+way*long
	draw_colored_polygon(PackedVector2Array([tip,neck-n*wide,end-n*wide*1.15,end+n*wide*1.15,neck+n*wide*.55]),Color(.52*c,.59*c,.61*c))
	draw_line(neck+n*wide*.15,end+n*wide*.35,Color(.93*c,.98*c,.98*c),maxf(.6,wide*.5),true)
	draw_line(neck-n*wide*.75,end-n*wide*.9,Color(.15*c,.19*c,.21*c),maxf(.6,wide*.45),true)

func _needles():
	if stabs.is_empty():_plan_stabs()
	const FLY:=.075
	# What the hits do to the whole table: it jumps, and comes a little closer.
	var jolt_:=Vector2.ZERO
	var punch:=0.
	var n_in:=0
	for q in stabs:
		var u:float=s-q.at
		if u<0.:continue
		n_in+=1
		var hard:=1. if q.id<4 else .55
		if u<.6 and not h.mild:
			jolt_+=-(q.way as Vector2)*9.*hard*exp(-u*20.)+shake(u,6.*hard)
			punch+=.030*hard*exp(-u*13.)
		if once("p%d"%q.id,q.at):snd("shock/pin%d"%(q.id%4),(3. if q.id<4 else -3.) if not h.mild else -13.,1. if q.id<4 else rng.randf_range(.9,1.12))
	punch=minf(punch,.06)
	jolt_=jolt_.limit_length(15.)
	var dark:=.16*minf(n_in,3)+.44*ramp(2.4,3.2)
	var base:=Transform2D(0.,Vector2.ONE*(1.+punch),0.,Vector2(320,196)*-punch+jolt_)
	draw_rect(FULL,Color("0a0a0c"))
	draw_set_transform_matrix(base)
	table()
	for i in dice.size():
		var r:Rect2=dice[i]
		if stabs.any(func(q):return q.die==i and s>=q.at):draw_rect(r.grow(1.),tint(r.position+Vector2(-5,r.size.y*.5)))
	draw_rect(FULL.grow(30.),Color(0,0,0,dark))
	for i in dice.size():
		var r:Rect2=dice[i]
		var mine:=stabs.filter(func(q):return q.die==i)
		var off:=Vector2.ZERO
		var rot:=0.
		var flat:=0.
		for q in mine:
			var u:float=s-q.at
			if u<0.:continue
			var hard:=1. if q.id<4 else .6
			# Knocked away from the needle at once; most of it stays.
			var gone_:=1.-exp(-u*34.)
			off-=q.way*hard*(4.5*gone_+(0. if h.mild else 7.*exp(-u*15.)*gone_))
			rot+=q.turn*hard*(.075*gone_+(0. if h.mild else .15*exp(-u*11.)*cos(u*46.)*gone_))
			flat+=.24*hard*exp(-u*17.)
		off=off.limit_length(17.)
		if mine.is_empty():continue
		var m:=base*Transform2D(rot,Vector2(1.+flat*.45,1.-minf(flat,.35)),0.,r.get_center()+off)
		# the shadows of the needles lie on the board
		draw_set_transform_matrix(base*Transform2D(rot,Vector2.ONE,0.,r.get_center()+off+Vector2(5,8)))
		for q in mine:if s>=q.at:draw_line(q.pip,q.pip+q.way*q.long,Color(0,0,0,.34),3.2,true)
		draw_rect(Rect2(-r.size*.5,r.size),Color(0,0,0,.30))
		draw_set_transform_matrix(m)
		piece(r,Rect2(-r.size*.5,r.size),Color.WHITE.lerp(Color(.62,.66,.68),dark*.6))
		for q in mine:
			if s<q.at:continue
			_split(q,r)
	# flying, or standing in it and still shivering
	for q in stabs:
		var u:float=s-q.at
		if u<-FLY:continue
		var r:Rect2=dice[q.die]
		if u<0.:
			var k:=-u/FLY
			draw_set_transform_matrix(base)
			var tip:Vector2=r.get_center()+q.pip+q.way*k*430.
			draw_line(tip,tip+q.way*(150.+q.long),Color(.70,.78,.80,.28),4.5,true)          # so fast that it is a streak
			_spike(tip,q.way,q.long*1.3,2.0)
			continue
		var off:=Vector2.ZERO
		var rot:=0.
		for e in stabs:
			var w:float=s-e.at
			if e.die!=q.die or w<0.:continue
			var hard:=1. if e.id<4 else .6
			var gone_:=1.-exp(-w*34.)
			off-=e.way*hard*(4.5*gone_+(0. if h.mild else 7.*exp(-w*15.)*gone_))
			rot+=e.turn*hard*(.075*gone_+(0. if h.mild else .15*exp(-w*11.)*cos(w*46.)*gone_))
		draw_set_transform_matrix(base*Transform2D(rot,Vector2.ONE,0.,r.get_center()+off.limit_length(17.)))
		var shiver:=0. if h.mild else .17*exp(-u*7.5)*sin(u*118.)
		var way:Vector2=(q.way as Vector2).rotated(shiver)
		draw_circle(q.pip,3.3,Color("050607"))
		_spike(q.pip-q.way*1.5,way,q.long,1.9)
	draw_set_transform_matrix(base)
	for q in stabs:_chips(q)
	draw_set_transform(Vector2.ZERO)
	_last_one()

## The die splits where it was hit: cracks that run at once, and go on a little.
func _split(q:Dictionary,r:Rect2):
	var u:float=s-q.at
	rng.seed=100+q.id
	var half:=r.size*.5-Vector2.ONE*1.5
	draw_circle(q.pip,5.2,Color(0,0,0,.30))
	for ray in (6 if q.id<4 else 4):
		var a:=TAU*ray/6.+rng.randf_range(-.4,.4)
		var p:Vector2=q.pip
		var steps:=int(lerpf(2.,5.,smoothstep(0.,.5,u))) if q.id<4 else 2
		for k in 5:
			var to:=(p+Vector2.from_angle(a+rng.randf_range(-.6,.6))*rng.randf_range(3.5,7.5)).clamp(-half,half)
			if k<steps:
				draw_line(p+Vector2(.7,.7),to+Vector2(.7,.7),Color(1,1,1,.28),.7,true)
				draw_line(p,to,Color(.04,.04,.05,.92),maxf(.7,1.9-k*.32),true)
			p=to

func _chips(q:Dictionary):
	var u:float=s-q.at
	if u<0. or u>.9 or h.mild:return
	rng.seed=300+q.id
	var r:Rect2=dice[q.die]
	var from:Vector2=r.get_center()+q.pip
	var c:=tint(r.position+r.size*Vector2(.5,.14))
	for k in (15 if q.id<4 else 6):
		var v:=(q.way as Vector2).rotated(rng.randf_range(-1.35,1.35))*rng.randf_range(70.,300.)
		var at:=from+v*u*exp(-u*1.2)+Vector2(0,330.*u*u)
		var big:=rng.randf_range(1.,3.6)
		var a:=rng.randf()*TAU+u*rng.randf_range(-16.,16.)
		var e:=Vector2.from_angle(a)*big
		var f:=Vector2.from_angle(a+1.9)*big*.7
		draw_colored_polygon(PackedVector2Array([at+e,at+f,at-e*.7]),Color(c.r,c.g,c.b,1.-smoothstep(.5,.9,u)).lerp(Color(.05,.05,.06),.25*(k%3)))
	if u<.34:                                    # the dust it knocks out
		for k in 5:draw_circle(from+(q.way as Vector2).rotated((k-2)*.5)*(8.+90.*u),3.+34.*u,Color(c.r,c.g,c.b,.17*(1.-u/.34)))

## And the one that was meant for him. It comes straight on, and what it hits is the picture.
func _last_one():
	var u:=s-LAST
	if h.mild:
		dim(ramp(3.3,3.8))
		return
	if once("last",LAST):snd("shock/pin_last",6.)
	var c:=Vector2(334,188)
	if u<0. and u>-.16:
		var k:=1.+u/.16
		var big:=2.+26.*k*k*k
		draw_circle(c,big*1.15,Color(.05,.06,.07,.9))
		draw_circle(c,big,Color(.55,.62,.64))
		draw_circle(c-Vector2(big,big)*.25,big*.5,Color(.92,.97,.97))
		draw_circle(c,big*.42,Color(.02,.02,.03))
	elif u>=0.:
		dim(.72+.28*smoothstep(.10,.22,u))
		rng.seed=77
		var jump:=shake(u,14.)
		var a_:=1.-smoothstep(.16,.30,u)
		for ray in 17:
			var a:=TAU*ray/17.+rng.randf_range(-.16,.16)
			var p:=c+jump
			for k in 7:
				var to:=p+Vector2.from_angle(a+rng.randf_range(-.28,.28))*rng.randf_range(30.,78.)
				draw_line(p,to,Color(.85,.93,.95,a_*(.95-.09*k)),maxf(.8,3.4-k*.45),true)
				if k in [1,3] and ray%2==0:draw_line(to,to+Vector2.from_angle(a+1.5)*rng.randf_range(24.,60.),Color(.75,.85,.88,a_*.6),1.,true)
				p=to
		draw_circle(c+jump,20.,Color(0,0,0,a_))

func _seats():
	var parts:=[[side,.9],[charms,1.3],[talk,1.7]]
	for i in dice.size():parts.append([dice[i].grow(3.),2.0+i*.15])
	parts.append([score_,3.0])
	parts.append([roll,3.5])
	var last_:=-9.
	for q in parts:if s>=q[1]:last_=q[1]
	var at:=shake(s-last_,5.)
	table(Color.WHITE,at)
	var night:=0.
	for i in parts.size():
		var r:Rect2=parts[i][0]
		var u:=clampf((s-float(parts[i][1]))/.085,0.,1.)
		if u<=0.:continue
		night+=1./parts.size()
		if once("w%d"%i,parts[i][1]):snd("theatre/slam%d"%(i%3),[-7.,-7.,-6.,-15.,-15.,-15.,-14.,-13.,-6.,-2.][mini(i,9)],lerpf(1.25,.92,minf(1.,r.size.x/200.)))
		# What was under it: the back of a seat. The panel itself goes up against its top edge.
		var b:=Rect2(r.position+at,r.size)
		draw_rect(b,Color("1b0709"))
		draw_rect(b.grow(-2.),Color("4a1218"))
		draw_rect(Rect2(b.position+Vector2(4,b.size.y*.12),Vector2(b.size.x-8,b.size.y*.5)),Color("641a21"))
		var high:=r.size.y*lerpf(1.,.05,u*u)
		piece(r,Rect2(b.position,Vector2(r.size.x,high)),Color.WHITE.lerp(Color(.35,.33,.33),u))
	# One light stays on, as it does in a theatre: on the button.
	var c:=roll.get_center()+at
	var k:=clampf(night,0.,1.)*ramp(1.,1.2)
	var big:=lerpf(520.,58.,smoothstep(0.,1.,k))*(1.-.35*ramp(3.9,4.7))
	_round_light(c,big,.93*k)
	dim(ramp(4.1,4.7))

## Dark, but for a round of light.
func _round_light(c:Vector2,r:float,dark:float):
	const STEPS:=48
	for ring in 14:
		var a:=r*(1.+ring*.016)
		var pts:=PackedVector2Array()
		for i in STEPS+1:pts.append(c+Vector2.from_angle(TAU*i/STEPS)*a)
		for i in range(STEPS,-1,-1):pts.append(c+Vector2.from_angle(TAU*i/STEPS)*900.)
		for i in STEPS:
			draw_colored_polygon(PackedVector2Array([pts[i],pts[i+1],c+Vector2.from_angle(TAU*(i+1)/STEPS)*900.,c+Vector2.from_angle(TAU*i/STEPS)*900.]),Color(0,0,0,1.-pow(1.-dark,1./14.)))

func _flights():
	# A smaller table on the table, where the dice are. And on that one.
	const Q:=.34
	var c:=board.get_center()+Vector2(0,6)
	var hole:=Rect2(c-FULL.size*Q*.5,FULL.size*Q)
	var fixed:=hole.position/(1.-Q)
	var p:=7.*pow(clampf((s-1.3)/3.3,0.,1.),2.3)
	var shown:=ramp(.5,1.2)
	for i in range(0,14):
		var e:=i-p
		var z:=pow(Q,e)
		if z>9. or z<.008:continue
		var r:=Rect2(fixed+(FULL.position-fixed)*z,FULL.size*z)
		var lit:=pow(.74,maxf(e,0.))*lerpf(1.,.30,ramp(2.2,4.3))
		var a:=1. if i==0 else shown
		if i>0:draw_rect(r.grow(1.6*z),Color(.05,.04,.06,a))
		draw_texture_rect(pic,r,false,Color(lit,lit*lerpf(1.,1.02,shown),lit,a))
	for i in range(1,8):
		if once("f%d"%i,1.3+3.3*pow(i/7.,1./2.3)):snd("boots/concrete%d"%(i%3),-13.+i*.8,.92)
	dim(ramp(3.8,4.6)*.96)

## Somebody, from one foot up over the head to the other, and the outline of a die with as many corners.
static func _man()->PackedVector2Array:
	var half:=[[.20,1.],[.21,.78],[.25,.55],[.23,.46],[.36,.62],[.43,.60],[.45,.44],[.42,.27],[.33,.205],[.15,.18],[.085,.155]]
	var out:=PackedVector2Array()
	for q in half:out.append(Vector2(-q[0],q[1]))
	for i in 9:out.append(Vector2(-.150*cos(PI*(i+.5)/9.-.35+.70*(i/8.)*.0),.088-.088*sin(PI*(i+.5)/9.)))
	half.reverse()
	for q in half:out.append(Vector2(q[0],q[1]))
	return out
static func _box(n:int)->PackedVector2Array:
	var out:=PackedVector2Array()
	for i in n:
		var u:=3.*i/float(n-1)
		out.append(Vector2(-.5,1.-u) if u<1. else (Vector2(-.5+u-1.,0) if u<2. else Vector2(.5,u-2.)))
	return out

func _shadows():
	var warm:=ramp(.5,1.8)
	var man_:=_man()
	var box_:=_box(man_.size())
	if gone<=0.:table(Color.WHITE.lerp(Color(.66,.54,.38),warm))
	draw_rect(FULL,Color(.46,.38,.27,ramp(2.4,3.7)*(1.-gone)))
	if once("lamp",.5):snd("night/switch_on",-11.,.8)
	if once("more",3.1):snd("shock/at_ear",-17.)
	var lamp:=Vector2(lerpf(320,150,ramp(.6,3.0)),-60.)
	var gap:float=dice[-1].get_center().x-dice[-2].get_center().x if dice.size()>1 else 70.
	for i in dice.size()+1:
		var extra:=i==dice.size()
		var r:Rect2=dice[i] if not extra else Rect2(dice[-1].position+Vector2(gap,0),dice[-1].size)
		var foot:=Vector2(r.get_center().x,r.end.y-2.)
		var man:=ramp(2.3+.10*i,3.5+.10*i)
		var tall:=lerpf(r.size.y*.6,150. if not extra else 214.,ramp(.7,3.6))
		var wide:=lerpf(r.size.x,62. if not extra else 54.,man)
		var lean_:=(foot.x-lamp.x)*lerpf(.10,.42,ramp(.7,2.4))*(1.-.75*man)
		var a:=ramp(.6,1.4)*.80 if not extra else ramp(2.9,3.8)*.9
		a*=1.-gone
		# It falls away from the lamp, over the board. Then it gets up.
		var down:=lerpf(1.,-1.,ramp(2.0,3.3))
		var base:=foot+Vector2(0,lerpf(0.,86.,ramp(2.0,3.4)))
		var pts:=PackedVector2Array()
		for k in man_.size():
			var q:Vector2=box_[k].lerp(man_[k],man)
			var up:=1.-q.y
			pts.append(base+Vector2(q.x*wide+lean_*up,tall*up*down))
		if absf(tall*down)>3.:draw_colored_polygon(pts,Color(.07,.05,.04,a))
	# The dice go. What they threw stays.
	if gone<=0.:for r in dice:piece(r,r,Color(lerpf(1.,.66,warm),lerpf(1.,.54,warm),lerpf(1.,.38,warm),1.-ramp(2.3,3.2)))

func _knocks():
	const AT:=[1.0,1.55,2.1]
	var last_:=-9.
	var n:=0
	for i in 3:
		if once("k%d"%i,AT[i]):snd("shock/answer%d"%i,-1.+i*1.5)
		if s>=AT[i]:
			last_=AT[i]
			n+=1
	var hit:=shake(s-last_,3.+n*1.6)
	draw_rect(FULL,Color("15110f"))
	table(Color.WHITE.lerp(Color(.5,.47,.45),ramp(2.2,3.2)),hit*.4)
	# the board is the wall it knocks on
	var b:=board
	var out_:=0. if h.mild else 5.*exp(-maxf(0.,s-last_)*13.)*float(s>=last_ and n>0)
	piece(b,b.grow(out_),Color.WHITE.lerp(Color(.5,.47,.45),ramp(2.2,3.2)))
	var c:=b.get_center()+Vector2(24,10)
	rng.seed=5
	for ray in 9:
		var a:=TAU*ray/9.+rng.randf_range(-.25,.25)
		var p:=c
		for step in 7:
			var q:=p+Vector2.from_angle(a+rng.randf_range(-.55,.55))*rng.randf_range(9.,19.)
			if step<n*2+int(n==3) and b.has_point(q):
				draw_line(p+hit,q+hit,Color("2a2326"),maxf(.8,2.3-step*.28))
			p=q
	for k in 34:                                # what comes off the wall
		var from:=c+Vector2(rng.randf_range(-90,90),rng.randf_range(-40,40))
		var u:float=s-AT[k%3]
		if u<0. or u>1.4:continue
		draw_rect(Rect2(from+Vector2(rng.randf_range(-14,14)*u,150.*u*u),Vector2.ONE*(1.+k%3)),Color(.80,.76,.70,.7*(1.-u/1.4)))
	# The round's panel was only hanging there, like a picture.
	draw_rect(side.grow(1),Color("3a3230"))
	var swing:=0.
	var fall:=0.
	if s>AT[2]:swing=.13*(1.-exp(-(s-AT[2])*5.))+.05*sin((s-AT[2])*8.)*exp(-(s-AT[2])*1.6)
	if s>3.2:fall=520.*pow(s-3.2,2.)
	if once("drop",3.2):snd("shock/knuckle1",-12.,.7)
	if once("thump",3.95):snd("table/box_shut",-5.,.62)
	draw_set_transform(side.position+Vector2(8,8)+hit*.7+Vector2(0,fall),swing+fall*.0007,Vector2.ONE)
	piece(side,Rect2(Vector2(-8,-8),side.size),Color.WHITE.lerp(Color(.62,.58,.55),ramp(2.2,3.2)))
	draw_set_transform(Vector2.ZERO)
	dim(ramp(3.9,4.7))

func _squeeze():
	for i in 3:                                 # the ratchet, slower and heavier the less there is
		if once("tick%d"%i,1.1+i*.62):snd("archive/ratchet%d"%i,-9.+i*2.,.8-i*.09)
	if once("go",.6):snd("archive/rails",-7.,.8) if ResourceLoader.exists("res://audio/archive/rails.wav") else null
	if once("stop",3.0):snd("shock/lamp_out",-7.,.8)
	var k:=pow(clampf((s-.6)/2.4,0.,1.),1.5)
	var away:=smoothstep(3.7,4.4+OUT*.7,s)
	var mid:=board.get_center().x
	var hit:=shake(s-3.0,4.)
	var l:=lerpf(lerpf(0.,mid-9.,k),-260.,away)+hit.x
	var r:=lerpf(lerpf(640.,mid+9.,k),900.,away)+hit.x
	# Everything on the table is still there. There is only less and less room for it.
	var a:=1.-ramp(3.1,3.7)
	if a>0.:draw_texture_rect(pic,Rect2(l,0,r-l,360),false,Color(1,1,1,a).lerp(Color(.55,.55,.55,a),k))
	# What comes is the archive itself: paper to the ceiling, tons of it, and no light between. It scrapes, and it leans over him.
	for q in [[l,1.],[r,-1.]]:_stack(q[0],q[1],k,hit)
	# Little is left between them, and what there is goes dark from both sides.
	if away<=0.:
		var room_:=r-l
		for i in 7:
			var w:=room_*(.5-i*.065)*k
			draw_rect(Rect2(l,0,w,360),Color(0,0,0,.13*k))
			draw_rect(Rect2(r-w,0,w,360),Color(0,0,0,.13*k))
	# Dust out of every shelf when it stops.
	if s>3.0 and s<4.4:
		var u:=s-3.0
		for i in 46:
			var side_:=-1. if i%2==0 else 1.
			var from:=Vector2(l if side_<0. else r,fposmod(i*53.7,350.))
			var at:=from+Vector2(side_*(3.+26.*absf(sin(i*3.1)))*(1.-exp(-u*3.)),14.*u*u+6.*u*sin(i*1.7))
			draw_rect(Rect2(at.round(),Vector2.ONE*(1.+float(i%3==0))),Color(.72,.68,.58,.55*(1.-smoothstep(.3,1.3,u))))

## One end of the moving shelves, its edge at x, reaching away from the table. way 1: it stands left of the gap.
## Six shelves of box files, squeezed in so hard that they stand out over the edge.
func _stack(x:float,way:float,k:float,hit:Vector2):
	const ROW:=61.
	var paper:=[Color("8a7a5e"),Color("7a6b52"),Color("93856a"),Color("6c6150"),Color("80705a")]
	draw_rect(Rect2(x-660. if way>0. else x,0,660,360),Color("15130f"))
	var step_:=0.
	for row in 7:
		var y:=-14.+row*ROW
		var from:=0.
		var i:=0
		while from<350.:
			var id:=row*37+i*11+(0 if way>0. else 500)
			var wide:=24.+fposmod(sin(id*12.9)*43758.5,1.)*22.
			# the nearer to the edge, the further they have been pushed out of line
			var out_:=0. if i>0 else (3.+5.*fposmod(sin(id*7.7)*9571.3,1.))*(.3+.7*k)
			var high:=ROW-11.-fposmod(sin(id*3.3)*7919.1,1.)*9.
			var left_:=x-way*from+way*out_
			if way>0.:left_-=wide+out_
			var c:Color=paper[id%5]
			# Light only comes from the table: whatever is deeper in is black.
			var lit_:=lerpf(1.,.10,smoothstep(0.,210.,from))*lerpf(.92,.50,k)
			var tilt:=(fposmod(sin(id*5.1)*1377.7,1.)-.5)*.07+hit.x*.004*sin(id)
			var box_:=Rect2(left_,y+ROW-7.-high,wide+out_,high)
			draw_set_transform(box_.get_center(),tilt,Vector2.ONE)
			var b:=Rect2(-box_.size*.5,box_.size)
			draw_rect(b,Color(c.r*lit_,c.g*lit_,c.b*lit_))
			draw_rect(Rect2(b.position,Vector2(b.size.x,1)),Color(c.r*lit_*1.3,c.g*lit_*1.3,c.b*lit_*1.25))
			draw_rect(Rect2(b.end.x-1.5 if way>0. else b.position.x,b.position.y,1.5,b.size.y),Color(0,0,0,.45))
			# its label, and the ring one pulls it out by
			var lab:=Rect2(b.position+Vector2(b.size.x*.22,b.size.y*.18),Vector2(b.size.x*.56,b.size.y*.26))
			draw_rect(lab,Color(.78*lit_,.74*lit_,.62*lit_))
			for n in 2:draw_rect(Rect2(lab.position+Vector2(2,3+n*4),Vector2(lab.size.x*(.7-.25*n)-2.,1)),Color(.16*lit_,.14*lit_,.13*lit_))
			draw_circle(Vector2(0,b.size.y*.24),3.2,Color(0,0,0,.75))
			draw_arc(Vector2(0,b.size.y*.24),3.2,0.,TAU,14,Color(.55*lit_,.52*lit_,.45*lit_),1.)
			draw_set_transform(Vector2.ZERO)
			# sheets that could not get back in
			if i==0 and id%3!=1:
				for n in 3:
					var py:=box_.position.y+high*(.25+.2*n)
					var pw:=6.+5.*fposmod(sin((id+n)*9.1)*811.7,1.)
					draw_line(Vector2(x+way*out_*.6,py),Vector2(x+way*(out_*.6+pw*k),py+2.+3.*sin(id+n)),Color(.80*lit_,.77*lit_,.68*lit_),1.5)
			from+=wide+1.
			i+=1
		# the steel it all stands on, bent under the weight
		var pts:=PackedVector2Array()
		for n in 12:pts.append(Vector2(x-way*n*32.,y+ROW-5.+2.6*sin(n*1.3+row)))
		draw_polyline(pts,Color("3a3f3c").lerp(Color.BLACK,.25+.4*k),4.)
		draw_polyline(pts,Color("68706a").lerp(Color.BLACK,.3+.45*k),1.)
	# The upright at the front, worn bare where shoulders went by. It has a wheel nobody is standing at.
	var post:=Rect2(x-7. if way>0. else x,0,7,360)
	draw_rect(post,Color("3f4643").lerp(Color.BLACK,.30*k))
	draw_rect(Rect2(x-2. if way>0. else x+1.,0,1,360),Color("8b938d").lerp(Color.BLACK,.35*k))
	for n in 18:draw_rect(Rect2(post.position.x+3.,8.+n*20.,1.5,6),Color(0,0,0,.7))
	if way<0.:
		var c_:=Vector2(x+74.,190.)
		draw_circle(c_,34.,Color(0,0,0,.35))
		var turn_:=-x*.055
		draw_arc(c_,30.,0.,TAU,40,Color("7d2f28").lerp(Color.BLACK,.25*k),5.)
		draw_arc(c_,31.5,PI,TAU,26,Color("b05a4c").lerp(Color.BLACK,.3*k),1.)
		for n in 3:
			var e_:=c_+Vector2.from_angle(turn_+n*TAU/3.)*29.
			draw_line(c_,e_,Color("7d2f28").lerp(Color.BLACK,.35*k),4.)
		draw_circle(c_,6.,Color("2a2d2b"))
		draw_circle(c_+Vector2.from_angle(turn_)*30.,5.,Color("1c1e1d"))

func _mirror():
	# From the middle on it is glass. What he sees there is this side. At first.
	var on:=ramp(.7,1.3)
	table()
	var jump:=func(u:float)->float:return -16.*sin(PI*clampf(u/.34,0.,1.))-6.*sin(PI*clampf((u-.36)/.2,0.,1.))
	if once("d1",1.9):snd("shaft/click1",-10.,.7)
	if once("d2",2.55):snd("shaft/click1",-17.,.6)
	if once("off",3.1):snd("night/switch_off",-9.)
	if once("off2",4.1):snd("night/switch_off",-14.,.85)
	var half:=Rect2(0,0,320,360)
	var left:=Color.WHITE.lerp(Color(.02,.02,.03),ramp(3.1,3.2))
	piece(half,half,left)
	var mine:=dice.filter(func(q):return q.end.x<=322.)
	for q:Rect2 in mine:
		var up:float=jump.call(s-1.9)
		if up<0.:
			draw_rect(q,tint(q.position+Vector2(-4,q.size.y*.5))*left)
			piece(q,Rect2(q.position+Vector2(0,up),q.size),left)
	if on<=0.:return
	var glass:=Color(.80,.90,.92,on).lerp(Color(.02,.02,.03,on),ramp(4.1,4.25))
	draw_set_transform(Vector2(640,0),0.,Vector2(-1,1))
	piece(half,half,glass)
	for q:Rect2 in mine:
		# It does the same, but it has to see it first.
		var up:float=jump.call(s-2.55)
		if up<0.:
			draw_rect(q,tint(q.position+Vector2(-4,q.size.y*.5))*Color(.80,.90,.92))
			piece(q,Rect2(q.position+Vector2(0,up),q.size),glass)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(318.5,0,3,360),Color(.10,.13,.14,on))
	draw_rect(Rect2(321.5,0,1,360),Color(.92,1.,1.,.6*on*(1.-ramp(4.1,4.25))))

func _flood():
	# It comes in under the board, and nothing on it was ever fastened.
	table()
	var y:=lerpf(372.,-30.,pow(clampf((s-1.1)/5.0,0.,1.),1.25))
	if once("in",1.0):snd("dive/stroke_2",-10.,.7)
	if once("in2",3.0):snd("dive/stroke_1",-12.,.55)
	if once("in3",4.9):snd("dive/stroke_3",-9.,.6)
	if y>360.:return
	var line:=func(x:float)->float:return y+3.2*sin(x*.021+s*2.1)+1.6*sin(x*.057-s*3.3)
	for q:Rect2 in dice:
		if q.end.y>y+q.size.y*.35:draw_rect(q,tint(q.position+Vector2(-4,q.size.y*.5)))
	var top_:=maxi(int(y),0)
	while top_<360:                                 # what lies under water moves, though it lies still
		var deep:=clampf((top_-y)/210.,0.,1.)
		var off:=sin(top_*.075+s*2.3)*lerpf(.6,4.2,deep)
		var c:=Color(.55,.80,.90).lerp(Color(.07,.19,.27),deep)
		piece(Rect2(0,top_,640,5),Rect2(off-5.,top_,650,5),c)
		for q:Rect2 in dice:                         # they aren't down there any more
			if q.end.y>y+q.size.y*.35 and top_+5>q.position.y-2. and top_<q.end.y+2.:
				draw_rect(Rect2(q.position.x-6.+off,top_,q.size.x+12.,5),tint(q.position+Vector2(-8,q.size.y*.5))*c)
		top_+=5
	for i in dice.size():
		var q:Rect2=dice[i]
		if q.end.y<=y+q.size.y*.35:continue
		var at:=Vector2(q.get_center().x+9.*sin(s*.7+i*2.),line.call(q.get_center().x)-q.size.y*.10)
		var under:=clampf((at.y+400.)/400.,0.,1.)
		at.y=minf(at.y,q.get_center().y)
		draw_set_transform(at,.16*sin(s*1.7+i*1.9)*smoothstep(0.,26.,q.get_center().y-at.y),Vector2.ONE)
		piece(q,Rect2(-q.size*.5,q.size),Color(1,1,1,under))
	draw_set_transform(Vector2.ZERO)
	var skin:=PackedVector2Array()
	for i in 41:skin.append(Vector2(i*16.,line.call(i*16.)))
	var body:=skin.duplicate()
	for i in range(40,-1,-1):body.append(Vector2(i*16.,skin[i].y+26.))
	for i in 40:draw_colored_polygon(PackedVector2Array([skin[i],skin[i+1],skin[i+1]+Vector2(0,26),skin[i]+Vector2(0,26)]),Color(.12,.34,.44,.45))
	draw_polyline(skin,Color(.86,.96,1.,.75),1.6,true)

## Real eyes in the dots of his own dice, on the table as it was, with the light still on. One opens by itself and looks about. The others wake.
## Then all of them find him, and stay on him. He looks away the only way there is: his own lids close. Scopophobia opens them again, in bed.
const FOUND:=3.75
const SHUT:=5.45                             # from here on his eyes are closing for good
var lids:=[]                                  # {node, mat, pip, wide, from, look, next, ...}
var last_eye:Dictionary={}                    # the first one
func _eyes():
	if lids.is_empty():_open_eyes()
	var seen_:=ramp(FOUND,FOUND+.10)
	if once("one",.85):snd("foley/cloth0",-24.,1.7)
	for i in 5:
		if once("wet%d"%i,2.05+i*.21):snd("foley/cloth%d"%(i%3),-25.,1.7)
	if once("turn",FOUND-.04):
		snd("foley/cloth1",-10.)
		snd("night/thud2",-16.,.6)
	if once("in",SHUT):snd("foley/cloth2",-16.,.7)
	# He leans in a little without wanting to. No more than that.
	var zoom:=1.+(.0 if h.mild else .20)*smoothstep(2.2,SHUT+.6,s)
	var middle:=Vector2(320,180)
	for q in lids:middle=middle+((pips[q.pip][0] as Vector2)-Vector2(320,180))/lids.size()
	draw_set_transform(middle-middle*zoom,0.,Vector2.ONE*zoom)
	table()
	dim(.30*ramp(2.,3.)+.22*ramp(FOUND,FOUND+.5))
	draw_set_transform(Vector2.ZERO)
	for q in lids:
		var p:Vector2=pips[q.pip][0]
		var on:Vector2=middle+(p-middle)*zoom
		var big:float=q.wide*2.*1.7*zoom
		var n:ColorRect=q.node
		n.visible=s>q.from
		if not n.visible:continue
		n.size=Vector2.ONE*big
		n.position=on-n.size*.5
		# Eyes jump and rest. They never slide.
		if s>q.next and seen_<=0.:
			q.next=s+rng.randf_range(.16,.55)
			q.look=Vector2(rng.randf_range(-1.,1.),rng.randf_range(-.7,.7))
		var want:Vector2=(q.look as Vector2).lerp(((Vector2(320,430)-p)/Vector2(900,900)).limit_length(.28),ramp(FOUND+q.late,FOUND+q.late+.05))
		q.at=(q.at as Vector2).lerp(want,.55)
		var open_:=smoothstep(q.from,q.from+.42,s)*(.80+.20*seen_)
		var bt:float=s-q.blink
		if bt>0. and bt<.24:open_*=1.-smoothstep(0.,.07,bt)*(1.-smoothstep(.10,.24,bt))
		q.mat.set_shader_parameter("gaze",(q.at as Vector2)+Vector2(sin(s*13.+q.late*90.),cos(s*11.))*.008)
		q.mat.set_shader_parameter("lid",open_)
		q.mat.set_shader_parameter("light",1.-.15*ramp(2.,3.))
		q.mat.set_shader_parameter("whole",smoothstep(q.from,q.from+.14,s))
		# They take him in: the pupils draw together, and then slowly open.
		q.mat.set_shader_parameter("pupil",lerpf(.42,.20,seen_)+.34*smoothstep(FOUND+.5,SHUT+.6,s))
		q.mat.set_shader_parameter("somebody",smoothstep(FOUND,FOUND+.4,s))
	# One slow blink that doesn't help, and then shut.
	var b:=s-4.62
	var mine:=1.-.72*smoothstep(0.,.20,b)*(1.-smoothstep(.26,.62,b))
	mine*=1.-smoothstep(SHUT,LONG.eyes-.12,s)
	night.visible=mine<.999
	(night.material as ShaderMaterial).set_shader_parameter("open",mine)

const NIGHT:="shader_type canvas_item;uniform float open=1.;void fragment(){float x=(UV.x-.5)*2.;float arch=1.-.42*x*x;float o=open*1.35;float top=.54-o*.74*arch;float low=.54+o*.62*arch;float soft=.05+.07*(1.-open);float lit=smoothstep(top-soft,top+soft,UV.y)*(1.-smoothstep(low-soft,low+soft,UV.y))*smoothstep(0.,.10,open);COLOR=vec4(vec3(.018,.006,.004)*(.5+open)*smoothstep(0.,.2,open),1.-lit);}"
var night:=ColorRect.new()
func _open_eyes():
	var paint:Shader=load("res://scripts/rooms/real_eye.gdshader")
	var middle:=Vector2(320,180)
	var tones:=[[Color("2f3f42"),Color("8b9a8c")],[Color("3a2416"),Color("8a5a30")],[Color("28384a"),Color("8fa6b8")],[Color("33391f"),Color("8d8a55")]]
	var turns:=range(pips.size())
	for k in pips.size():
		var j:=rng.randi_range(k,pips.size()-1)
		var swap=turns[k]
		turns[k]=turns[j]
		turns[j]=swap
	for k in pips.size():
		var die:Rect2=dice[pips[k][1]]
		var room_:=die.size.x*.5
		for o in pips.size():
			if o!=k and pips[o][1]==pips[k][1]:room_=minf(room_,(pips[o][0] as Vector2).distance_to(pips[k][0]))
		var mat:=ShaderMaterial.new()
		mat.shader=paint
		var n:=ColorRect.new()
		n.material=mat
		n.mouse_filter=Control.MOUSE_FILTER_IGNORE
		n.hide()
		add_child(n)
		var pair:Array=tones[(pips[k][1] as int)%tones.size()]
		var bone:=tint(die.position+die.size*Vector2(.5,.14))
		mat.set_shader_parameter("skin",Vector3(bone.r,bone.g,bone.b))
		mat.set_shader_parameter("iris_a",Vector3(pair[0].r,pair[0].g,pair[0].b))
		mat.set_shader_parameter("iris_b",Vector3(pair[1].r,pair[1].g,pair[1].b))
		mat.set_shader_parameter("side",1. if k%2==0 else -1.)
		mat.set_shader_parameter("seed",3.7*k+1.)
		var q:={"node":n,"mat":mat,"pip":k,"wide":clampf(room_*.52,4.,9.),"from":2.0+1.05*turns[k]/maxf(1.,pips.size()),"look":Vector2.ZERO,"at":Vector2.ZERO,"next":0.,
			"late":rng.randf_range(0.,.09),"blink":rng.randf_range(2.9,3.4)}
		lids.append(q)
		if last_eye.is_empty() or (pips[k][0] as Vector2).distance_to(middle)<(pips[last_eye.pip][0] as Vector2).distance_to(middle):last_eye=q
	last_eye.from=.85
	last_eye.blink=1.75
	last_eye.wide=minf(last_eye.wide*1.25,10.)
	move_child(last_eye.node,-1)
	var own:=Shader.new()                   # the same two curves as rooms/eyelids.gdshader, only without the blur
	own.code=NIGHT
	night.material=ShaderMaterial.new()
	night.material.shader=own
	night.size=FULL.size
	night.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(night)
