extends Node2D
## Pip wipes the board the way a person does: _plan() makes up a different set of strokes every time, and the blood comes off only where
## the cloth has pressed (mask). Use canvas coordinates so window scale doesn't matter.
var m
var owner_fx
var elapsed := 0.0
var muted := []
var foley := AudioStreamPlayer.new()
var route := "plain"
var lcd
var spot: Vector2
var rhythm := randf_range(-1.7,1.7)
var pressure := 0.0
var reach := -60.0
var bottle := -1.0
var sprayed := false
var striking := false
var active := false
var greeting: Array
var cloth := Vector2.ZERO
var pass_index := -1
var shader_mat: ShaderMaterial
var hand: TextureRect
var lines := []
const SWEEP := 2.65
const SMASH := .12                 # how often he hits the glass, once enough cleanings have gone by
const STILL := 3.3                 # route "stop": how long it doesn't move
var bed := AudioStreamPlayer.new() # a quiet room with somebody breathing in it. Never complete silence
var held := 0.0
var other: TextureRect             # route "other": a hand that isn't Pip's
var other_at := Vector2(400,440)   # it comes up from below, like his
var mate                           # what it wipes with: a tissue of its own
var other_press := 0.0
const Smudge := preload("res://scripts/wipe_smudge.gd")
var smudge                         # the tissue, and the blood it drags along
var dirt := PackedByteArray()      # where there is blood
var fog := 0.0
var beat := -1

func start(morph) -> void:
	owner_fx = morph
	m = morph.m
	active = true
	greeting = [m.bubble_lbl.text, m.pip_expr, m.friend_lbl.text]
	for bus in range(1,AudioServer.bus_count):
		if not AudioServer.is_bus_mute(bus):
			muted.append(AudioServer.get_bus_name(bus))
			AudioServer.set_bus_mute(bus,true)
	add_child(foley)
	_sound("tissue")
	_say("Oh God. Looks like someone drank CRANBERRY JUICE.",true)
	spot = Vector2(randf_range(150,316),randf_range(172,231))
	var roll := randf()
	# The blow is rare, or it is only a habit (the user, 24 December: too frequent). Not in the first four cleanings, then at least ten apart.
	var washed := int(m.hz.answers.get("cleanups",0))
	if roll < SMASH and washed-int(m.hz.answers.get("lcd_wash",-6)) >= 10:
		route = "smash"
	else:
		var ways := ["spray","palm","fog","other","stop","plain"]
		ways.erase(m.hz.answers.get("wipe_was",""))
		route = ways[randi()%ways.size()]
	m.hz.answers["wipe_was"] = route
	bed.stream = preload("res://audio/wipe/bed.wav").duplicate()
	bed.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	bed.stream.loop_end = int(bed.stream.get_length()*bed.stream.mix_rate)
	bed.volume_db = -60.0
	add_child(bed)
	bed.play(randf()*6.0)
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
varying vec2 point;
uniform sampler2D rubbed:filter_linear;
uniform float all=0.0;
void vertex(){point = VERTEX;}
void fragment(){
	float clean = texture(rubbed,point/vec2(640.0,360.0)).r;
	COLOR.a *= (1.0-smoothstep(.25,.85,clean))*(1.0-all);
}"""
	shader_mat = ShaderMaterial.new()
	shader_mat.shader = sh
	mask.resize(MW*MH)
	mask_tex = ImageTexture.create_from_image(Image.create_from_data(MW,MH,false,Image.FORMAT_L8,mask))
	shader_mat.set_shader_parameter("rubbed",mask_tex)
	_soil()
	_plan()
	morph.fx.material = shader_mat
	smudge = Smudge.new()
	add_child(smudge)
	hand = TextureRect.new()
	_fit(hand, 1.0)
	hand.rotation = -0.36
	add_child(hand)
	other = TextureRect.new()
	_fit(other, -1.0)
	other.modulate = Color(.90,.93,.95)
	other.hide()
	mate = Smudge.new()
	add_child(mate)
	mate.film.modulate.a = 0.0         # what it takes off goes from the same picture as his (smudge.also)
	add_child(other)
	add_child(mate.over)
	add_child(smudge.over)
	mate.visible = false
	mate.over.modulate.a = 0.0
	lines = [
		["How's the weather out there?", "And how are the kids?", "My kids...", "My parents..."],
		["Did it rain where you live?", "June used to draw on the foggy windows.", "She drew us holding hands.", "I left that part alone."],
		["How's everyone at home?", "Do they still ask about me?", "Sorry. Wrong family.", "There. Almost clean."],
		["You keep coming back to this part.", "I clean, you play. That's fair.", "Whose turn was it last time?", "It doesn't smell like juice."],
		["Breathe on it. That helps.", "Not you. You're on the wrong side.", "Is it cold, where you are?", "Your screen is warm."]
	][int(m.hz.answers.get("cleanups", 0)) % 5]
	if route == "other": lines = ["Many hands, light work.", "Someone taught me that.", "...", "Both of mine are over here."]
	if route == "palm": lines[2] = "The tissue's gone all soft."
	_process(0.0)


func _say(line: String, happy := false) -> void:
	m.bubble_lbl.text = line
	m.bubble_lbl.visible_characters = -1
	m.friend_lbl.text = ""
	m.pip_expr = "happy" if happy else "blank"
	m.pip_rect.texture = m.pip_tex[m.pip_expr]

## One recorded or made sound, over the muted game.
func _hear(id: String, db := -8.0, pitch := 1.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://audio/wipe/%s.wav" % id)
	p.volume_db = linear_to_db(maxf(.001,m.sfx.sfx_vol))+db
	p.pitch_scale = pitch
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

func _sound(kind: String) -> void:
	var wav := AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var data := PackedByteArray()
	data.resize(44100)
	var low := 0.0
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in 22050:
		var t := i / 22050.0
		var n := rng.randf_range(-1,1)
		low += .17*(n-low)
		var v := n*.48
		if kind == "tissue":
			v = low * (1.0+.66*sin(117*t)+.25*sin(453*t)) * (exp(-absf(t-.09)*26)+exp(-absf(t-.31)*16))
		elif kind == "spray":
			v = (n-low)*.46*exp(-5*t)*smoothstep(0,.03,t)
		else:
			v += (low + sin(480*t-120*t*t)) * 4 * exp(-19*t)
		data.encode_s16(i*2,int(clampf(v,-1,1)*32000))
	if kind == "static":
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 9200
		wav.loop_end = 22050
	wav.data = data
	foley.stream = wav
	foley.volume_db = linear_to_db(m.sfx.sfx_vol)-10
	foley.play()

func _process(dt: float) -> void:
	if not active:
		return
	# In the middle of the third strip it stops. Everything stops, the breathing too. Then it goes on as if nothing had happened.
	if route == "stop" and pass_index == 2 and held < STILL and elapsed-1.9 > 2.52*SWEEP:
		if held == 0.0:
			_say("")
		held += dt
		bed.volume_db = lerpf(bed.volume_db,-60.0,1.0-exp(-dt*30.0))
		if held > 1.9:
			_say("...Did you hear that?")
		_arms(dt)
		if held >= STILL:
			_say("No? Okay.",true)
		queue_redraw()
		return
	elapsed += dt
	var t := elapsed - 1.9
	var after := t - 4*SWEEP
	var level := -15.0 if route != "smash" else -15.0+5.0*smoothstep(0.0,5.0,after)
	if striking or is_instance_valid(lcd):
		level = -60.0                                              # the breath is held before the blow
	bed.volume_db = lerpf(bed.volume_db,linear_to_db(maxf(.001,m.sfx.sfx_vol))+level,1.0-exp(-dt*(1.4 if level > -50.0 else 9.0)))
	if t < 0:
		var first: Vector2 = _stroke(0.0)[0]
		var up := smoothstep(-1.75,-.42,t)
		cloth = Vector2(first.x+150.0,440.0).lerp(first,up)+Vector2(-34.0*sin(PI*up),0)
		pressure = .55*smoothstep(-.42,-.1,t)
	elif after < 0:
		var row := int(t/SWEEP)
		if row != pass_index:
			pass_index = row
			_say(lines[row],row<2)
		var q := _stroke(t)
		cloth = q[0]
		pressure = q[1]
		if q[2] != stroke_was:
			stroke_was = q[2]
			if pressure > .1 or strokes[stroke_was][0] != "move":
				if route == "palm" and row >= 2: _hear("palm",-10.0+randf_range(-3.0,1.0),randf_range(.88,1.08))
				else: _hear("squeak%d" % (randi()%3),-19.0+randf_range(-3.0,2.0),randf_range(.84,1.02) if strokes[stroke_was][0] in ["arc","back"] else randf_range(1.05,1.25))
			if strokes[stroke_was][0] == "move": smudge.fold_again()
		if route == "palm" and row >= 2: hand.set_meta("flat",true)
		if route == "other" and row >= 1:
			# It does what he did, half a second later, from the other side, one strip further down. In the last one it goes over his work again.
			var his := _stroke(maxf(0.0,t-.5))
			_other(dt,Vector2(440-his[0].x,his[0].y+(60.0 if row < 3 else -66.0)),his[1])
	else:
		if ended == Vector2.INF: ended = cloth
		shader_mat.set_shader_parameter("all",smoothstep(.0,1.3,after))
		pressure = .6+.25*sin(after*5.3)
		var dab := Vector2(114,273)
		cloth = ended.lerp(dab,smoothstep(0,.58,after))
		cloth += Vector2(15*sin(after*17+1.4*sin(after*3.0)),6*cos(after*13))*smoothstep(.40,.62,after)*(.65+.35*sin(after*4.1))
		cloth = cloth.lerp(spot,smoothstep(.96,1.65,after))
		var s := after-1.65
		if route == "other":
			# Pip has let go. The other one is still at it.
			_other(dt,Vector2(270+120*sin(after*3.6),190+24*sin(after*2.3)) if after < 1.55 else Vector2(330,480),.8 if after < 1.55 else 0.0)
			if after > .3 and after < .4: _say("Both of mine are over here.")
		if s >= 0 and route == "fog":
			_fog(s)
		elif s >= 0:
			cloth = spot+Vector2(20*sin(15*s+1.2*sin(4*s)),8*sin(9*s))*(.7+.3*sin(5*s+1))
			if route in ["plain","palm","other","stop"]:
				cloth = cloth.lerp(Vector2(230,430),smoothstep(.5,1.18,s))
				if s >= 1.18:
					_finish()
					return
			elif s > .68:
				_stubborn(s-.68)
	# A hand has weight: it runs on a little past the end of a stroke and comes back.
	if finger != Vector2.INF or striking or bottle >= 0.0:
		run_at = cloth
		run_v = Vector2.ZERO
	else:
		if run_at == Vector2.INF: run_at = cloth
		for n in 4:
			var h := minf(dt,.05)*.25
			run_v += ((cloth-run_at)*620.0-run_v*37.0)*h
			run_at += run_v*h
		cloth = run_at
		_rub(dt)
	smudge.thin = lerpf(.80,.34,clampf(t/(4*SWEEP),0.0,1.0))
	smudge.seen(lerpf(1.0,.45,clampf(t/(4*SWEEP),0.0,1.0))*(1.0-smoothstep(.7,1.6,after)))
	_arms(dt)
	var paper: bool = not hand.get_meta("flat",false) and not (route == "fog" and after > 2.2)
	smudge.tissue.visible = paper
	if striking: smudge.place(spot+Vector2(55,40+410*smoothstep(3.1,3.65,after-2.33)),.23,0.0,dt)
	else: smudge.place(cloth,hand.rotation*.6+.18-drag.x*.0004,pressure,dt,arms[0][1].tips,Vector2.UP.rotated(hand.rotation))
	queue_redraw()

func _stubborn(s: float) -> void:
	_say("Hmm. Why won't you come off?")
	var effort := smoothstep(.87,1.3,s)*(1-smoothstep(2.7,3.56,s))
	cloth = spot+Vector2(56,36)*(1-effort)*smoothstep(0,.32,s)+Vector2(-20,3)*(1-smoothstep(0,.32,s))+Vector2(24*sin(24*s-2*s*s),10*cos(13*s))*effort
	if s < 3.1:
		return
	if route == "spray":
		_say("Cranberry is hard to remove.")
		bottle = s-3.1
		cloth += Vector2(-82,43)*smoothstep(0,.48,bottle)
		if bottle >= .63 and not sprayed:
			sprayed = true
			_sound("spray")
		cloth = cloth.lerp(spot+Vector2(19*sin(s*15),6*cos(s*10)),smoothstep(1.2,1.72,bottle))
		cloth.y += 260*smoothstep(2.45,3.15,bottle)
		if bottle > 3.15:
			_finish()
		return
	_say("I’m... so tired.")
	# Two heartbeats, nearer each time, and nothing else.
	if int((s-3.1)/.62) != beat and s < 4.4:
		beat = int((s-3.1)/.62)
		_hear("heart",-9.0+3.0*beat)
	if not striking:
		striking = true
		hand.set_meta("fist",true)
	cloth = spot+Vector2(62+2*sin(35*s),42+32*smoothstep(3.1,4.42,s))*(1-smoothstep(4.48,4.68,s))
	if s < 4.68:
		return
	var age := s-4.68
	if lcd == null:
		hand.hide()
		lcd = preload("res://scripts/lcd_break.gd").new()
		add_child(lcd)
		lcd.start(spot)
		m.hz.answers["lcd_wash"] = int(m.hz.answers.get("cleanups",0))
		m.meta.G["lcd_count"] = m.endings.real_count()
		m.meta.save_mem()
		_sound("static")
	lcd.advance(age)
	foley.volume_db = linear_to_db(m.sfx.sfx_vol)-16+10*smoothstep(1,4,age)-60*smoothstep(4,4.15,age)
	if age > 7.3:
		_finish()

## The tissue has come apart. The rest is done with the hand, and a hand only moves it about.
# ---------- how a person wipes ----------
const MW := 160
const MH := 90
var mask := PackedByteArray()      # how clean every spot is
var mask_tex: ImageTexture
var strokes := []                  # [kind, from, to, how far it bows, how hard, how long, turns, starts at]
var stroke_was := -1
var ended := Vector2.INF
var run_at := Vector2.INF
var run_v := Vector2.ZERO
var rubbed_at := Vector2.INF

## Works its way down the board, but never in lines: long arcs from the shoulder, there and back again, small circles, a hard scrub where
## it won't come off, a lift and a look in between. It adds up to the same time as before.
func _plan() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var at := Vector2(rng.randf_range(40,90),rng.randf_range(132,146))
	var way := 1.0
	if rng.randf() < .35:
		at.x = rng.randf_range(330,385)
		way = -1.0
	# Where it ran down from his chin it is thickest. That comes first, as it would for anybody: down the whole run, and half way up again.
	var ran := 0
	for y in range(30,MH):
		for x in 17: ran += int(dirt[y*MW+x] > 200)
	if ran > 90:
		at = Vector2(rng.randf_range(24,32),106)
		way = 1.0
		_add("arc",at,Vector2(rng.randf_range(30,38),rng.randf_range(318,328)),0.0,1.0,rng.randf_range(.85,1.05),0)
		_add("back",strokes[-1][2],Vector2(rng.randf_range(46,56),rng.randf_range(176,200)),0.0,.85,rng.randf_range(.5,.65),0)
		_add("move",strokes[-1][2],Vector2(rng.randf_range(40,60),134),-8.0,0.0,.26,0)
		at = strokes[-1][2]
	var ys := [138.0,198.0,258.0,318.0]
	for b in 4:
		var y: float = ys[b]
		var far := rng.randf_range(388,426) if way > 0 else rng.randf_range(14,46)
		var mid := lerpf(at.x,far,rng.randf_range(.34,.66))
		match [0,1,2,3][(b+rng.randi()%4)%4]:
			0:      # one long arc, a second thought, back over half of it
				_add("arc",at,Vector2(far,y+rng.randf_range(-6,12)),rng.randf_range(-30,-14),rng.randf_range(.75,.95),rng.randf_range(.70,.92),0)
				at = Vector2(far,y+8)
				_add("back",at,Vector2(mid,y+rng.randf_range(12,24)),rng.randf_range(-16,-4),.8,rng.randf_range(.38,.55),0)
				at = Vector2(mid,y+18)
				_add("back",at,Vector2(far,y+rng.randf_range(16,28)),rng.randf_range(4,14),.7,rng.randf_range(.42,.6),0)
				at = Vector2(far,y+22)
			1:      # half way, a hard scrub, and on
				_add("arc",at,Vector2(mid,y),rng.randf_range(-18,-6),.8,rng.randf_range(.42,.60),0)
				_add("scrub",Vector2(mid,y),Vector2(mid+way*rng.randf_range(16,34),y+rng.randf_range(12,24)),rng.randf_range(20,30),1.0,rng.randf_range(.95,1.35),rng.randi_range(3,5))
				at = Vector2(mid+way*24,y+18)
				_add("arc",at,Vector2(far,y+rng.randf_range(4,20)),rng.randf_range(-22,-8),.7,rng.randf_range(.45,.62),0)
				at = Vector2(far,y+12)
			2:      # round and round across it
				_add("loops",at,Vector2(far,y+rng.randf_range(4,14)),rng.randf_range(17,25),.85,rng.randf_range(1.7,2.2),rng.randi_range(4,6))
				at = Vector2(far,y+10)
			3:      # zigzag, each one shorter than the last
				var x := at.x
				for k in 4:
					var to := Vector2(lerpf(at.x,far,[.55,.30,.88,1.0][k])+rng.randf_range(-12,12),y+[2,14,8,20][k]+rng.randf_range(-4,4))
					_add("arc" if k == 0 else "back",Vector2(x,y+[0,2,14,8][k]),to,rng.randf_range(-14,-2),[.85,.7,.95,.75][k],rng.randf_range(.34,.56),0)
					x = to.x
				at = Vector2(far,y+20)
		if b < 3:
			# Off the glass. Sometimes just the turn of the hand, sometimes it goes back to look for what it missed.
			way = -way
			var next := Vector2(at.x+way*rng.randf_range(0,26),float(ys[b+1])+rng.randf_range(-8,6))
			if rng.randf() < .3:
				next.x = lerpf(at.x,36.0 if at.x > 220 else 392.0,rng.randf_range(.75,1.0))
				way = 1.0 if next.x < 220 else -1.0
			_add("move",at,next,rng.randf_range(-20,-8),0.0,rng.randf_range(.24,.34)+absf(next.x-at.x)*.0010,0)
			if rng.randf() < .55: _add("look",next,next+Vector2(rng.randf_range(-4,4),3),0,.12,rng.randf_range(.22,.5),0)
			at = next
	var sum := 0.0
	for q in strokes: sum += q[5]
	var from := 0.0
	for q in strokes:
		q[5] *= 4.0*SWEEP/sum
		q.append(from)
		from += q[5]

func _add(kind: String, from: Vector2, to: Vector2, bow: float, hard: float, long: float, turns: int) -> void:
	if not strokes.is_empty(): from = strokes[-1][2]
	strokes.append([kind,from,to,bow,hard,long,turns])

## Where the cloth is wanted after t seconds, how hard it is pressed, and which stroke that is.
func _stroke(t: float) -> Array:
	var n := 0
	while n < strokes.size()-1 and t >= strokes[n+1][7]: n += 1
	var q: Array = strokes[n]
	var u := clampf((t-q[7])/q[5],0.0,1.0)
	# Off quickly, slower towards the end, and not twice the same
	var k := pow(u,.86+.06*(n%4))
	var e := k*k*(3.0-2.0*k)
	var p: Vector2 = (q[1] as Vector2).lerp(q[2],e if q[0] not in ["loops","scrub"] else lerpf(u,e,.5))
	var press: float = q[4]
	match q[0]:
		"scrub":
			# A wrist, not a motor: every stroke has another length, and they get shorter as it gives way
			var a: float = TAU*q[6]*(u+.035*sin(u*9.0+n))
			var size: float = q[3]*(.72+.28*sin(u*7.0+n*1.7))*(1.0-.38*u)*smoothstep(0.0,.12,u)*(1.0-smoothstep(.90,1.0,u))
			p += Vector2(sin(a),.38*sin(a-.5)+.16*sin(a*2.0))*size
			press *= .86+.14*cos(a*2.0)
		"loops":
			var a: float = TAU*q[6]*(u+.03*sin(u*8.0+n))
			var size: float = q[3]*(.78+.22*sin(u*5.0+n))*smoothstep(0.0,.10,u)*(1.0-smoothstep(.92,1.0,u))
			p += Vector2(cos(a)*1.15,sin(a)*.85)*size
			press *= .80+.20*sin(a)
		"look": pass
		_:
			p.y += q[3]*sin(PI*e)
			press *= .55+.45*sin(PI*clampf(.12+.80*u,0.0,1.0))
	# A new stroke takes over the weight of the last one
	if n > 0: press = lerpf(strokes[n-1][4]*.6,press,smoothstep(0.0,.10,t-q[7]))
	return [p,press,n]

## Where blood is now, 0 to 1.
func _wet(p: Vector2) -> float:
	var x := int(p.x*MW/640.0)
	var y := int(p.y*MH/360.0)
	if x < 0 or y < 0 or x >= MW or y >= MH: return 0.0
	return dirt[y*MW+x]/255.0*(1.0-mask[y*MW+x]/255.0)

func _soil() -> void:
	dirt.resize(MW*MH)
	for q in owner_fx.runs:
		var trail: PackedVector2Array = q[0]
		for i in trail.size(): _spill(trail[i],maxf(3.0,q[1]*1.6))
	for q in owner_fx.pool:
		_spill(Vector2(q[0],owner_fx._floor()),q[1]*1.4)
		if owner_fx.blood() > .25:
			for k in 12: _spill(Vector2(q[0],owner_fx.BOARD.position.y+k*8.0*owner_fx.blood()*2.0),4.0)
	for q in owner_fx.splats: _spill(q[0],q[2]*1.3)
	for i in owner_fx.dice_marks:
		var rc: Rect2 = m.die_rects[i].get_global_rect()
		for k in owner_fx.dice_marks[i]: _spill(rc.position+k[0]*rc.size,3.0)
	for p in [Vector2(114,273),spot]: _spill(p,7.0)
	var tide: float = owner_fx.flood()*owner_fx.FLOOD_MAX    # it ran off and left the board wet
	if tide > .5:
		for y in range(int((owner_fx.BOARD.end.y-tide)*MH/360.0),int(owner_fx.BOARD.end.y*MH/360.0)):
			for x in range(int(owner_fx.BOARD.position.x*MW/640.0),int(owner_fx.BOARD.end.x*MW/640.0)):
				dirt[y*MW+x] = maxi(dirt[y*MW+x],70)

func _spill(p: Vector2, size: float) -> void:
	var c := p*Vector2(MW/640.0,MH/360.0)
	var n := maxi(1,ceili(size*.25))
	for y in range(maxi(0,int(c.y)-n),mini(MH,int(c.y)+n+1)):
		for x in range(maxi(0,int(c.x)-n),mini(MW,int(c.x)+n+1)): dirt[y*MW+x] = 255

## What the cloth has been over is cleaner than it was. A quick light pass leaves streaks.
func _rub(dt: float) -> void:
	smudge.wipe(cloth,pressure,dt,_wet,hand.get_meta("flat",false))
	if rubbed_at == Vector2.INF: rubbed_at = cloth
	var steps := clampi(int(rubbed_at.distance_to(cloth)/9.0)+1,1,6)
	if pressure > .18:
		for s in steps: _clean(rubbed_at.lerp(cloth,float(s+1)/steps),pressure,8.8 if not hand.get_meta("flat",false) else 7.0)
		mask_tex.update(Image.create_from_data(MW,MH,false,Image.FORMAT_L8,mask))
	rubbed_at = cloth

## One place the paper has pressed on: as round as the paper is, and less towards its edge.
func _clean(p: Vector2, hard: float, wide: float) -> void:
	var c := p*Vector2(MW/640.0,MH/360.0)
	for y in range(maxi(0,int(c.y)-9),mini(MH,int(c.y)+10)):
		var line := .86+.16*sin(y*1.31+stroke_was*1.9)
		for x in range(maxi(0,int(c.x)-9),mini(MW,int(c.x)+10)):
			var a := absf(x+.5-c.x)/wide
			var b := absf(y+.5-c.y)/wide
			var out := a*a*a+b*b*b
			if out >= 1.0: continue
			var i := y*MW+x
			var to := minf(255.0,255.0*hard*line*1.15*(1.0-smoothstep(.45,1.0,out)))
			if mask[i] < to: mask[i] = int(lerpf(mask[i],to,.55))
			elif mask[i] < 250 and out < .5: mask[i] += 5

## As big as a hand is beside a tissue. It is held by the middle of the palm.
func _fit(h: TextureRect, side: float) -> void:
	owner_fx._fit_paw(h,side)
	h.size = Vector2.ONE*96.0
	h.pivot_offset = h.size*Vector2(.45 if side > 0 else .55,.52)

## Both of them reach up from under the edge of the glass. The palm is on the cloth, the wrist gives with every stroke, and the arm
## comes after it from the elbow.
var arms := []
var last := Vector2.INF
var drag := Vector2.ZERO
var finger := Vector2.INF          # where the first fingertip is, when it writes
var lifted := 0.0                  # off the glass
func _arms(dt: float) -> void:
	if arms.is_empty():
		for h in [hand,other]:
			var arm := Node2D.new()
			arm.set_script(preload("res://scripts/paw_arm.gd"))
			add_child(arm)
			add_child(arm.upper)
			move_child(arm.upper,h.get_index())
			move_child(arm,h.get_index())
			if h == other: arm.paint.set_shader_parameter("cold",.92)   # pale and grey, whatever his own look like by now
			arms.append([h,arm,preload("res://scripts/paw_pose.gd").new(),null,Vector2(300,420)])
	if last == Vector2.INF: last = cloth
	drag = drag.lerp(((cloth-last)/maxf(dt,.004)).limit_length(460.0),1.0-exp(-dt*11.0))
	last = cloth
	for q in arms:
		var h: TextureRect = q[0]
		q[1].visible = h.visible
		q[1].upper.visible = h.visible
		q[1].modulate = h.modulate
		q[1].upper.modulate = h.modulate
		if not h.visible: continue
		if q[3] != h.texture:
			q[3] = h.texture
			q[2].dress(h,false)
		var mine := h == hand
		var at := cloth+Vector2(3,3) if mine else other_at
		if mine and finger != Vector2.INF: at = finger+Vector2(16,46)
		# The shoulder is his side of the glass, below the picture, and comes along slower than the hand
		var from := Vector2(at.x*.62+(178.0 if mine else -40.0),clampf(at.y+236.0,404.0,480.0))
		if mine and finger != Vector2.INF: from = Vector2(spot.x*.62+190.0,clampf(spot.y+250.0,404.0,480.0))
		q[4] = q[4].lerp(from,1.0-exp(-dt*7.0)) if elapsed > .1 else from
		var line: float = (at-q[4]).angle()+PI*.5
		var pose := "grab"
		if mine:
			h.rotation = lerp_angle(h.rotation,line*.62-.06-drag.x*.0011,1.0-exp(-dt*14.0))
			h.set_meta("shade",Vector2(2.5,4.5)+Vector2(5,9)*(1.0-pressure))
			h.scale = Vector2.ONE*(1.04-.05*pressure)
			if h.get_meta("flat",false) or (route == "fog" and beat >= 3): pose = "flat"
			elif finger != Vector2.INF: pose = "hush"
			elif stroke_was >= 0 and strokes[stroke_was][0] == "scrub" and pass_index < 4 and ended == Vector2.INF: pose = "dig"   # harder, from the fingertips

			h.set_meta("tilt",Vector2(.30-.10*(1.0-pressure)+drag.y*.0004,drag.x*.0009) if pose != "flat" else Vector2(-.04,drag.x*.0009))
		else:
			h.rotation = lerp_angle(h.rotation,line*.62+.05+.10*sin(elapsed*3.1+1.0),1.0-exp(-dt*9.0))
			h.set_meta("shade",Vector2(2.5,4.5)+Vector2(5,9)*(1.0-other_press))
			h.scale = Vector2.ONE*(1.04-.05*other_press)
			h.set_meta("tilt",Vector2(.30-.10*(1.0-other_press),0.0))
		h.position = at-h.pivot_offset
		if mine and finger != Vector2.INF:
			h.set_meta("tip",finger+Vector2(1,-7)*lifted)
			h.rotation = lerp_angle(h.rotation,-.30-(finger.x-spot.x)*.0035,1.0-exp(-dt*12.0)) if beat < 3 else h.rotation
			h.set_meta("tilt",Vector2(.34-.16*lifted,-.10) if beat < 3 else Vector2(-.02,drag.x*.0008))
			h.set_meta("shade",Vector2(2,3.5)+Vector2(6,10)*lifted)
		elif h.has_meta("tip"): h.remove_meta("tip")
		if mine and h.get_meta("fist",false):
			# Drawn back first, small and turned away, and then the knuckles come at the glass
			var s := elapsed-1.9-4*SWEEP-2.33
			var blow := smoothstep(4.48,4.68,s)
			pose = "fist"
			h.scale = Vector2.ONE*(lerpf(1.0,.80,smoothstep(3.1,4.42,s))+2.3*blow)
			h.set_meta("tilt",Vector2(lerpf(.0,-.95,smoothstep(3.1,4.6,s)),.0))
			h.set_meta("deep",.10+.45*blow)
			h.set_meta("shade",Vector2(6,14)*(1.0-blow))
		q[2].frame(dt,pose)
		q[1].follow(h,q[4],1.0 if mine else -1.0,false,false)

## Behind the cloth, a little late, comes another hand and does the same.
func _other(dt: float, to: Vector2, hard: float) -> void:
	other.show()
	mate.show()
	mate.over.modulate.a = 1.0
	var from := other_at
	other_at = other_at.lerp(to,1.0-exp(-dt*8.0))
	var near := 1.0-smoothstep(30.0,90.0,other_at.distance_to(to))     # still on its way: not on the glass
	other_press = lerpf(other_press,hard*near,1.0-exp(-dt*12.0))
	if other_press > .18:
		smudge.also = [from,other_at,30.0]
		_clean(from.lerp(other_at,.5),other_press,8.8)
		_clean(other_at,other_press,8.8)
	mate.pull = mate.pull.lerp(((other_at-from)/maxf(dt,.004)).limit_length(460.0),1.0-exp(-dt*10.0))
	if arms.size() > 1: mate.place(other_at,other.rotation*.6-.18,other_press,dt,arms[1][1].tips,Vector2.UP.rotated(other.rotation))

## Breath on the glass, and a finger in it.
func _fog(s: float) -> void:
	if beat < 0:
		beat = 0
		_hear("fog",-7.0)
		_say("Hold still.")
	fog = smoothstep(.0,1.1,s)*(1.0-smoothstep(4.7,5.4,s))
	if s < .8:
		cloth = spot.lerp(Vector2(210,460),smoothstep(0.0,.55,s))
	elif s < 4.0:
		if beat == 0:
			beat = 1
		if s > 1.35 and s < 3.75 and int(s*20.0) == 27: _hear("finger",-14.0)
		if s > 2.75 and beat == 1:
			beat = 2
			_hear("finger",-14.0,.84)
			_say("That's you.",true)
		var ink := _ink(s)
		var begin := spot+_drawing(0.0)
		finger = begin.lerp(begin+Vector2(96,235),1.0-smoothstep(.8,1.33,s)) if s < 1.35 else spot+_drawing(ink[0])
		lifted = ink[1]
		if s > 3.75:                                             # looks at it, a hand's breadth away
			finger += Vector2(16,20)*smoothstep(3.75,4.0,s)
		cloth = finger
	else:
		if beat == 2:
			beat = 3
			_hear("squeak1",-15.0)
			_say("...There. Gone.")
		lifted = 1.0-smoothstep(4.0,4.2,s)
		var rub := spot+Vector2(44*sin(8.0*(s-4.0)),22*sin(4.0*(s-4.0)+.6))*(1.0-smoothstep(5.0,5.4,s))+Vector2(-10,-36)
		finger = (spot+_drawing(1.0)+Vector2(16,20)).lerp(rub,smoothstep(4.0,4.3,s))
		finger = finger.lerp(finger+Vector2(110,270),smoothstep(5.35,6.0,s))
		cloth = finger
	if s > 6.0:
		_finish()

## How much of the drawing is there, and how far the finger is off the glass: it slows down at both ends of a line, and it is lifted between.
func _ink(s: float) -> Array:
	for q in [[1.35,1.72,.0,.16],[1.72,2.0,.16,.24],[2.0,2.36,.24,.40],[2.36,2.68,.40,.50],[2.68,3.75,.50,1.0]]:
		if s < q[1]:
			var k := clampf((s-q[0])/(q[1]-q[0]),0.0,1.0)
			return [lerpf(q[2],q[3],k*k*(3.0-2.0*k)),sin(PI*k) if q[2] in [.16,.40] else (1.0-smoothstep(.8,1.35,s) if s < 1.35 else 0.0)]
	return [1.0,smoothstep(3.75,3.95,s)]

## Where the finger is: two eyes, then a mouth that goes the wrong way at the end.
func _drawing(u: float) -> Vector2:
	if u < .16: return Vector2(-20,-16)+Vector2(0,10*u/.16)
	if u < .24: return Vector2(-20,-6).lerp(Vector2(18,-18),(u-.16)/.08)
	if u < .40: return Vector2(18,-18)+Vector2(0,10*(u-.24)/.16)
	if u < .50: return Vector2(18,-8).lerp(Vector2(-27,14),(u-.40)/.10)
	var k := (u-.50)/.50
	return Vector2(-27+54*k,14+15*sin(PI*k)*(1.0-k*.25)+(9*smoothstep(.72,1.0,k)))

func _finish() -> void:
	stop()
	owner_fx.finish_wipe()
	m.say(greeting[0], greeting[1], greeting[2])
	m.refresh()
	queue_free()

func stop() -> void:
	if active:
		active = false
		foley.stop()
		bed.stop()
		for bus in muted:
			var idx := AudioServer.get_bus_index(bus)
			if idx > 0:
				AudioServer.set_bus_mute(idx,false)
		if is_instance_valid(owner_fx.fx):
			owner_fx.fx.material = null
		hide()


func _exit_tree() -> void:
	stop()


func _draw() -> void:
	if not active or is_instance_valid(lcd):
		return
	var t := elapsed-1.9-4*SWEEP
	# Missed spots are present before the first pass and only fade under the cloth.
	_dot(Vector2(114,273),1-smoothstep(.43,.58,t))
	_dot(spot,1-smoothstep(1.6,2.3,bottle) if route in ["spray","smash"] else 1-(smoothstep(5.7,6.1,t) if route=="fog" else smoothstep(1.51,1.83,t)))
	if fog > 0:
		var seen: float = _ink(t-1.65)[0] if t-1.65 > 1.35 else -1.0
		for k in 7: draw_circle(spot,82.0-k*9.0,Color(.90,.93,.95,.17*fog),true,-1,true)
		var last := Vector2.ZERO
		for i in 96:
			var u := i/95.0
			if u > seen: break
			var at := spot+_drawing(u)
			if i > 0 and not (u > .16 and u < .25) and not (u > .40 and u < .51): draw_line(last,at,Color(.22,.13,.15,.62*fog),4.2,true)
			last = at
		if seen >= 1.0:                                              # and then it runs
			for k in 3:
				var from: Vector2 = spot+[Vector2(-20,-4),Vector2(18,-6),Vector2(27,23)][k]
				draw_line(from,from+Vector2(0,(9+7*k)*smoothstep(3.3,4.6,t-1.65)),Color(.22,.13,.15,.5*fog),2.0,true)
	if not striking and bottle >= 0 and bottle < 1.52: _draw_bottle()

func _dot(p: Vector2, a: float) -> void:
	draw_circle(p,5,Color(.44,.08,.03,.18*a),true,-1,true)
	for i in 8:
		draw_circle(p+Vector2.from_angle(i*2.4)*i*.85,2.6-i*.29,Color(.34,.023,.01,.86*a),true,-1,true)

func _draw_bottle() -> void:
	var pos := spot+Vector2(88, -18+250*(1-smoothstep(0,.47,bottle)+smoothstep(1,1.52,bottle)))
	draw_set_transform(pos,-.12)
	draw_colored_polygon(PackedVector2Array([Vector2(-7,0),Vector2(7,0),Vector2(9,16),Vector2(21,28),Vector2(23,65),Vector2(-23,65),Vector2(-21,28),Vector2(-8,15)]),Color("a3e7ee"))
	draw_rect(Rect2(-20,29,40,33),Color("0098cb"))
	draw_rect(Rect2(-22,33,44,15),Color.WHITE)
	draw_string(ThemeDB.fallback_font,Vector2(-21,44),"Whimpdex",HORIZONTAL_ALIGNMENT_CENTER,42,8,Color("132f76"))
	draw_line(Vector2(-10,-3),Vector2(-15,13),Color("dd3348"),4)
	draw_rect(Rect2(-24,-10,37,11),Color("e82842"))
	draw_rect(Rect2(-28,-9,6,8),Color("273654"))
	draw_set_transform(Vector2.ZERO)
	for i in 54:
		var u := (bottle-.63-i*.004)*4
		if u > 0 and u < 1:
			draw_circle((pos+Vector2(-28,-3)).lerp(spot+Vector2.from_angle(i*2.4)*(i%16),u),.93,Color(1,1,1,1-u*.75),true,-1,true)
