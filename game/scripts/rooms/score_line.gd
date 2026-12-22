extends RefCounted
## The way from the dice table into f014.gd. The room's own picture of the table is the first frame. The score goes on counting
## after the hand is over, somebody is on the radio, the points turn out to be metres, and the number in the score bar is the
## number in the window of the winch. It ends on 60.0 m: what the last report says. Nothing in main is touched.
##   make it in _build (so it lies under the captions), frame(dt) until END. skip() goes to the end.
const DEPTH:=60.
const SWAP:=3.3              # the pixel digits become painted ones
const CUT:=4.9               # the gauge is underneath, in the same place
const BACK:=5.9              # he lifts his head from it
const END:=10.4
const CLOSE:=.17
var h
var slow:=1.
var from:=0
var goal:=0
var table:=Control.new()
var shown:=TextureRect.new()
var black:=ColorRect.new()
var words:Label              # in a copy of the goal bar, exactly over the real one
var digits:=Label.new()
var bar_at:=Rect2(250,160,140,22)
var done:={}
var clank:=0

func build(room):
	h=room
	slow=1.2 if h.soft else 1.
	from=h.game.score
	goal=h.game.target
	table.size=Vector2(640,360)
	table.mouse_filter=Control.MOUSE_FILTER_IGNORE
	black.color=Color.BLACK
	black.size=table.size
	shown.texture=h.picture
	shown.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	shown.size=table.size
	for c in [black,shown]:
		c.mouse_filter=Control.MOUSE_FILTER_IGNORE
		table.add_child(c)
	var real:Control=h.game.goal_lbl.get_parent()
	if real.is_visible_in_tree():
		var bar:Control=real.duplicate()
		bar.theme=_theme(real)
		bar_at=real.get_global_rect()
		shown.add_child(bar)
		bar.position=bar_at.position
		bar.size=bar_at.size
		words=bar.get_child(h.game.goal_lbl.get_index())
	digits.add_theme_font_override("font",h.counter.font)
	digits.add_theme_font_size_override("font_size",roundi(h.counter.font_size*h.counter.pixel_size/(2.*CLOSE*tan(deg_to_rad(31.5)))*360.))
	digits.add_theme_color_override("font_color",Color("efe6cf"))
	digits.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	digits.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	digits.size=table.size
	digits.pivot_offset=table.size*.5
	digits.hide()
	table.add_child(digits)
	h.add_child(table)
	h.paid=DEPTH

static func _theme(c:Node)->Theme:
	while c!=null:
		if c is Control and c.theme!=null:return c.theme
		c=c.get_parent()
	return null

func once(id:String,at:float)->bool:
	if done.has(id) or h.t<at*slow:return false
	done[id]=true
	return true

func skip():h.t=maxf(h.t,END*slow)

func frame(dt:float):
	var u:float=h.t/slow
	var late:=u>=END
	if not late:_talk()
	# The score runs on. At first it could be a late point or two.
	var run:=pow(clampf((u-.55)/(SWAP-.55),0.,1.),2.2)
	var points:=from+int(run*380.)
	if words:words.text="%d / %d points"%[points,goal] if u<2. else ("%d / %d metres"%[points,goal] if u<2.5 else "%d metres"%points)
	if int(points/7.)!=clank and u<SWAP:
		clank=int(points/7.)
		h.ring("click%d"%(clank%3),h.cam.position,lerpf(-30.,-17.,run),1.25)
	# Two slips of the picture when the carrier comes in.
	var slip:=0. if h.soft else sin(u*91.)*(smoothstep(.22,.26,u)*(1.-smoothstep(.34,.40,u))+smoothstep(1.94,1.98,u)*(1.-smoothstep(2.06,2.12,u)))
	shown.position.x=roundf(slip*5.)
	var lit:=1.-smoothstep(1.9,3.5,u)
	shown.modulate=Color(lit,lit,lit)
	# The number stays lit while the table goes, leaves its bar and comes up to the glass.
	var rise:=smoothstep(2.5,4.1,u)
	digits.visible=u>2.5
	digits.text="%d"%points if u<SWAP else "%05.1f"%lerpf(points/10.,DEPTH,smoothstep(SWAP,4.5,u))
	digits.scale=Vector2.ONE*lerpf(.17,1.,rise)
	digits.position=(bar_at.get_center()-Vector2(320,180)).lerp(Vector2.ZERO,rise)
	digits.modulate.a=smoothstep(2.5,2.8,u)*(1.-smoothstep(CUT+.25,CUT+.5,u))
	if words and u>2.5:words.modulate.a=1.-smoothstep(2.5,2.8,u)
	black.modulate.a=1.-smoothstep(CUT-.1,CUT+.45,u)
	shown.visible=u<SWAP+.9
	table.visible=u<CUT+.6
	# The same number, painted, behind glass. He has been reading it.
	var gauge:Transform3D=h.counter.global_transform
	var face:=gauge.basis.orthonormalized()
	var near:=Transform3D(face,gauge.origin+face.z*CLOSE)
	var away:=smoothstep(BACK,8.3,u)
	var stand:Vector3=h.AT_WINCH+Vector3(0,h.eye,0)
	var over:=Transform3D(Basis.looking_at((gauge.origin+Vector3(0,.15,0)-stand).normalized()),stand)
	h.cam.transform=near.interpolate_with(over,away)
	h.lens.material.set_shader_parameter("amount",smoothstep(CUT,CUT+.8,u))
	# And the weight he let down comes back up to him.
	var was:float=h.paid
	h.paid=lerpf(DEPTH,.35,smoothstep(6.1,END-.1,u))
	h.pace=(h.paid-was)/maxf(dt,.001)
	if late:
		h.pace=0.
		h.ring("brake",h.WINCH+Vector3(0,.8,0),-17.,.9)
		h.stand=stand
		h.cam.position=stand
		var e:Vector3=h.cam.basis.get_euler()
		h.yaw=e.y
		h.pitch=e.x
		h.last_view=Vector2(h.pitch,h.yaw)
		table.queue_free()
		h.begin_work()
	elif int(h.paid)!=int(was):h.ring("click%d"%(int(h.paid)%3),h.WINCH+Vector3(0,.85,0),-16.,h.ear.randf_range(.94,1.05))

func _talk():
	if once("open",.25):h.ring("radio_open",h.cam.position,-13.)
	if once("a",.75):
		h.say("You at the lower platform?",2.)
		h.ring("radio0",h.cam.position,-9.)
	if once("b",3.0):h.say("Yeah. I'm here.",1.4)
	if once("c",4.75):
		h.say("Previous report says sixty metres.",2.2)
		h.ring("radio1",h.cam.position,-9.)
	if once("e",9.3):h.say("Sixty. All right.",1.7)
	if once("d",7.15):
		h.say("Check it again before we pack up.",2.)
		h.ring("radio2",h.WINCH+Vector3(0,1.,0),-11.)
