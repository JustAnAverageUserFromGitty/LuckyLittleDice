extends Control
## The way from the dice table into a 3D room. It always starts from the table's own buttons, dice and panels, and every fear has its own.
## (Fear of depths: score_line.gd. Workshop: the table is on a monitor. Marco: it is on his laptop.)
##   func _way_in()->String: return "needles"        in the room. room.gd does the rest
## Everything is cut out of the room's own picture of the table, so the first frame is exactly what he was looking at.
##   needles  the pips of the dice grow points          seats    the panels fold up and slam, one after another
##   flights  the table is inside the table             shadows  five dice, six shadows
##   knocks   something knocks from behind the board    squeeze  the sides come in on the dice
##   flood    the table fills with water, and what is loose on it floats (the boat puts this one up itself)
##   mirror   the other half is a reflection, and late  eyes     the pips look for you
## Nothing flashes. With reduced motion the shaking is left out and the sounds are soft.
const LONG:={"needles":4.0,"seats":4.7,"flights":4.6,"shadows":5.2,"knocks":4.8,"squeeze":4.4,"mirror":4.8,"eyes":4.6,"flood":60.}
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
	if gone>0. and not kind in ["squeeze","shadows"]:draw_rect(FULL,Color(0,0,0,1.-gone))
	else:call("_"+kind)

# ---------------------------------------------------------------- one for each

func _needles():
	table()
	dim(.94*ramp(.7,2.4))
	for i in dice.size():
		var up:=ramp(.7,2.0)
		piece(dice[i],dice[i],Color(1,1,1,1.-ramp(2.9,3.3)).lerp(Color(.62,.70,.72,1.-ramp(2.9,3.3)),up))
	if once("a",.95):snd("trypano/grow",-9.)
	if once("b",3.0):snd("shock/needle",-5. if not h.mild else -14.)
	# They come out of the dots and towards him, so they grow away from the middle and get thicker as they come.
	for k in pips.size():
		var p:Vector2=pips[k][0]
		var a:=.85+.045*(k*7%maxi(pips.size(),1))
		var u:=clampf((s-a)/1.9,0.,1.)
		if u<=0.:continue
		var way:=(p-Vector2(320,196)+Vector2(sin(k*9.1),cos(k*5.3))*26.).normalized()
		var long:=lerpf(2.,46.+26.*fposmod(k*.618,1.),pow(u,1.8))+pow(clampf((s-3.)/.42,0.,1.),2.6)*620.
		var n:=way.orthogonal()
		var wide:=1.1+long*.021
		var tip:=p+way*long
		var neck:=p+way*long*.86
		draw_circle(p,2.4,Color("06080a"))
		draw_colored_polygon(PackedVector2Array([p-n*.8,neck-n*wide,tip+n*wide*.7,neck+n*wide,p+n*.8]),Color("8fa0a4"))
		draw_line(p+n*.2,neck+n*wide*.35,Color("e8f2f2"),maxf(.7,wide*.38),true)
		draw_line(p-n*.5,neck-n*wide*.75,Color("37444a"),maxf(.6,wide*.34),true)
	dim(ramp(3.32,3.7))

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
	for q in [[l-660.,l,1.],[r,r+660.,-1.]]:
		var edge:float=q[1] if q[2]>0. else q[0]
		draw_rect(Rect2(q[0],0,660.,360),Color("3b4640"))
		for i in 9:                               # the ends of the shelves
			draw_rect(Rect2(edge-q[2]*(24.+i*64.)-1.5,0,3,360),Color("2b332f"))
			draw_rect(Rect2(edge-q[2]*(27.+i*64.)-.5,0,1,360),Color("55625a"))
		for i in 6:draw_rect(Rect2(q[0],22+i*62.,660.,4),Color("29312d"))
		for i in 4:draw_rect(Rect2(edge-(3.+i*3. if q[2]>0. else -i*3.),0,3,360),Color(0,0,0,.5-.11*i))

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

func _eyes():
	table()
	dim(.80*ramp(2.4,3.6))
	var open_:=ramp(.8,1.4)
	if once("turn",2.3):snd("foley/cloth1",-10.)
	# Everywhere else first. Then him, all at once.
	var him:=ramp(2.3,2.5)
	var blink:=1.-.96*(ramp(1.75,1.80)-ramp(1.86,1.95))
	var shut:=1.-ramp(3.7,4.1)
	for i in dice.size():
		var r:Rect2=dice[i]
		piece(r,r)
	for k in pips.size():
		var p:Vector2=pips[k][0]
		var wide:=6.4*open_
		var high:=4.6*open_*blink*shut
		if wide<.3:continue
		draw_rect(Rect2(p-Vector2(2.6,2.6),Vector2(5.2,5.2)),tint(dice[pips[k][1]].position+dice[pips[k][1]].size*Vector2(.5,.14)))
		var oval:=PackedVector2Array()
		for i in 18:oval.append(p+Vector2(cos(TAU*i/18.)*wide,sin(TAU*i/18.)*maxf(high,.35)))
		draw_colored_polygon(oval,Color("f4efe4"))
		var where:=Vector2.from_angle(k*2.4+floorf(s*1.6)*1.7)*Vector2(3.2,1.9)
		where=where.lerp((Vector2(320,250)-p).limit_length(1.)*1.4,him)
		if high>1.1:draw_circle(p+where,lerpf(2.0,2.7,him)*minf(1.,high/2.4),Color("140e12"))
		draw_polyline(oval+PackedVector2Array([oval[0]]),Color("3a2a30"),.8)
	# And then his own.
	var lid:=smoothstep(3.75,4.35,s)*182.
	draw_rect(Rect2(0,0,640,lid),Color.BLACK)
	draw_rect(Rect2(0,360-lid,640,lid),Color.BLACK)
