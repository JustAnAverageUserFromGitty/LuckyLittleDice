extends Node2D
## One pass per strip of the board. Use canvas coordinates so window scale doesn't matter.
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
const STILL := 3.3                 # route "stop": how long it doesn't move
var bed := AudioStreamPlayer.new() # a quiet room with somebody breathing in it. Never complete silence
var held := 0.0
var other: TextureRect             # route "other": a hand that isn't Pip's
var other_at := Vector2(700,190)
var smears := []                   # route "palm": what the fingers left behind [from, to, width]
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
	# The blow used to come one time in twenty-five, and once per ending. Now about one in four, never twice running.
	var washed := int(m.hz.answers.get("cleanups",0))
	if roll < .26 and washed-int(m.hz.answers.get("lcd_wash",-9)) > 1:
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
uniform float row;
uniform float edge;
void vertex(){point = VERTEX;}
void fragment(){
	float band = clamp(floor((point.y - 82.0)/70.0),0.0,3.0);
	float direction = mod(row,2.0)<0.5 ? 1.0 : -1.0;
	float feather = 1.8*sin(point.y*0.9)+0.9*sin(point.y*3.2);
	float clear = smoothstep(-6.0,6.0,(edge-point.x)*direction+feather);
	if(band<row) clear = 1.0;
	if(band>row) clear = 0.0;
	COLOR.a *= 1.0 - clear;
}"""
	shader_mat = ShaderMaterial.new()
	shader_mat.shader = sh
	morph.fx.material = shader_mat
	hand = TextureRect.new()
	morph._fit_paw(hand, 1.0)
	hand.size *= 1.7
	hand.rotation = -0.36
	add_child(hand)
	other = TextureRect.new()
	morph._fit_paw(other, -1.0)
	other.size *= 1.7
	other.modulate = Color(.62,.56,.60)
	other.hide()
	add_child(other)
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
		hand.position = cloth+Vector2(-17,-39)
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
		cloth = Vector2(-58,365).lerp(Vector2(63,146),smoothstep(-1.9,-1.2,t))
		cloth += Vector2(0,5*sin(t*10))
		cloth = cloth.lerp(Vector2(-46,117),smoothstep(-.5,0,t))
	elif after < 0:
		var row := int(t/SWEEP)
		if row != pass_index:
			pass_index = row
			_say(lines[row],row<2)
			reach = -60
			if route == "palm" and row >= 2:
				_hear("palm",-9.0,randf_range(.9,1.05))
			else:
				_hear("squeak%d" % (row%3),-17.0,randf_range(.88,1.06))
		var f := t/SWEEP-row
		var u := .48*smoothstep(0,.39,f)+.07*smoothstep(.32,.68,f)+.45*smoothstep(.57,.96,f)
		u += .019*sin(34*f+row+rhythm)*sin(PI*f)
		var x := lerpf(-46,479,u)
		reach = maxf(reach,x)
		var turn := smoothstep(.92,1,f) if row<3 else 0.0
		cloth = Vector2(433-x if row%2 else x,117+70*(row+turn)+4*sin(t*6)+1.2*sin(t*17+rhythm))
		shader_mat.set_shader_parameter("edge",433-reach if row%2 else reach)
		shader_mat.set_shader_parameter("row",float(row))
		pressure = sin(PI*f)
		if route == "palm" and row >= 2:
			_palm(row,f)
		if route == "other" and row >= 1:
			_other(dt,Vector2(433-cloth.x if row%2 else cloth.x,cloth.y)+Vector2(96,34+4*sin(t*5.1)))
	else:
		shader_mat.set_shader_parameter("row",4.0)
		pressure = .6
		var dab := Vector2(114,273)
		cloth = Vector2(-46,327).lerp(dab,smoothstep(0,.58,after))
		cloth += Vector2(14*sin(after*19),5*cos(after*17))
		cloth = cloth.lerp(spot,smoothstep(.96,1.65,after))
		var s := after-1.65
		if route == "other":
			# Pip has let go. The other one is still at it.
			_other(dt,Vector2(300+120*sin(after*3.1),190+24*sin(after*2.3)) if after < 1.55 else Vector2(330,470))
			if after > .3 and after < .4: _say("Both of mine are over here.")
		if s >= 0 and route == "fog":
			_fog(s)
		elif s >= 0:
			cloth = spot+Vector2(20*sin(16*s),7*sin(10*s))
			if route in ["plain","palm","other","stop"]:
				cloth = cloth.lerp(Vector2(230,430),smoothstep(.5,1.18,s))
				if s >= 1.18:
					_finish()
					return
			elif s > .68:
				_stubborn(s-.68)
	_arms(dt)
	hand.position = cloth + Vector2(-17,-39)
	hand.rotation = -.36+.15*sin(elapsed*4)
	hand.scale = Vector2.ONE*(1.0-.09*pressure)
	if striking:
		hand.scale *= .84+2.9*smoothstep(4.48,4.68,after-2.33)
		hand.position = cloth-hand.size*hand.scale*.5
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
		owner_fx._fit_paw(hand,1.0,true)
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
func _palm(row: int, f: float) -> void:
	if hand.get_meta("flat",false) == false:
		hand.set_meta("flat",true)
		owner_fx._fit_paw(hand,1.0,false,-1,true)
		hand.size *= 1.9
	if smears.is_empty() or smears[-1][0] != row:
		smears.append([row,PackedVector2Array()])
	if f > .04 and f < .94: smears[-1][1].append(Vector2(minf(cloth.x+6.0,428.0),cloth.y-10.0))

## Both of them reach up from under the edge of the glass.
var arms := []
func _arms(dt: float) -> void:
	if arms.is_empty():
		for h in [hand,other]:
			var arm := Node2D.new()
			arm.set_script(preload("res://scripts/paw_arm.gd"))
			add_child(arm)
			add_child(arm.upper)
			move_child(arm.upper,h.get_index())
			move_child(arm,h.get_index())
			arms.append([h,arm,preload("res://scripts/paw_pose.gd").new(),null])
	for q in arms:
		var h: TextureRect = q[0]
		var palm: bool = h.get_meta("flat",false)
		var grip: bool = striking and h == hand
		if q[3] != h.texture:
			q[3] = h.texture
			q[2].dress(h,palm,grip)
		if not grip: q[2].frame(dt,"flat" if palm else ("hush" if route == "fog" and beat in [1,2] else "cover"))
		q[1].visible = h.visible and not striking
		q[1].upper.visible = q[1].visible
		q[1].modulate = h.modulate
		q[1].upper.modulate = h.modulate
		if q[1].visible:
			var side := 1.0 if h == hand else -1.0
			q[1].follow(h,Vector2(h.position.x*.55+(190.0 if h == hand else 320.0),455),side,false,palm)

## Behind the cloth, a little late, comes another hand and does the same.
func _other(dt: float, to: Vector2) -> void:
	other.show()
	other_at = other_at.lerp(to,1.0-exp(-dt*3.2))
	other.position = other_at+Vector2(-17,-39)
	other.rotation = .30+.12*sin(elapsed*3.1+1.0)

## Breath on the glass, and a finger in it.
func _fog(s: float) -> void:
	if beat < 0:
		beat = 0
		_hear("fog",-7.0)
		_say("Hold still.")
	fog = smoothstep(.0,1.1,s)*(1.0-smoothstep(4.6,5.3,s))
	if s < 1.2:
		cloth = Vector2(-90,420)
	elif s < 4.0:
		if beat == 0:
			beat = 1
			owner_fx._fit_paw(hand,1.0)
			hand.size *= 1.7
			_hear("finger",-14.0)
		if s > 3.3 and beat == 1:
			beat = 2
			_hear("finger",-14.0,.84)
			_say("That's you.",true)
		cloth = spot+_drawing(clampf((s-1.35)/2.1,0.0,1.0))+Vector2(20,48)
	else:
		if beat == 2:
			beat = 3
			_hear("squeak1",-15.0)
			_say("...There. Gone.")
		cloth = spot+Vector2(46*sin(9*(s-4.0)),26*cos(7*(s-4.0)))*(1.0-smoothstep(4.9,5.3,s))
	if s > 5.4:
		cloth = cloth.lerp(Vector2(230,470),smoothstep(5.4,6.0,s))
	if s > 6.0:
		_finish()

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
	for q in smears:
		var line: PackedVector2Array = q[1]
		if line.size() < 3: continue
		var gone := smoothstep(.2,1.5,t)
		for k in 4:
			var streak := PackedVector2Array()
			var tone := PackedColorArray()
			for i in range(0,line.size(),2):
				streak.append(line[i]+Vector2(0,-19+k*11+2.0*sin(i*.31+k*2.0)))
				tone.append(Color(.40,.02,.04,(.50-.09*k)*(1.0-gone)*(.55+.45*sin(i*.23+k*1.7))*(1.0-.75*float(i)/300.0)))
			if streak.size() > 1: draw_polyline_colors(streak,tone,7.5-k*1.1,true)
	if fog > 0:
		var seen := clampf((t-1.65-1.35)/2.1,0.0,1.0)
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
	if striking:
		draw_set_transform(spot+Vector2(55,40+410*smoothstep(3.1,3.65,t-2.33)),.23)
	elif bottle >= 0 and bottle < 1.52:
		_draw_bottle()
	if not striking:
		draw_set_transform(cloth,.11*sin(elapsed*4),Vector2(1+.07*pressure,1-.06*pressure))
	if (route == "palm" and pass_index >= 2) or (route == "fog" and t > 1.5 and t < 5.6):
		return                                                   # a bare hand
	var shape := PackedVector2Array([Vector2(-37,-37),Vector2(-6,-41),Vector2(32,-36),Vector2(38,-7),Vector2(32,39),Vector2(-17,38),Vector2(-37,32),Vector2(-33,5)])
	draw_colored_polygon(shape, Color("d3ddd7"))
	draw_polyline(shape, Color("778c88"), 1.2, true)
	draw_colored_polygon(PackedVector2Array([Vector2(-35,-35),Vector2(-4,-39),Vector2(31,-34),Vector2(34,27),Vector2(-22,33),Vector2(-31,23)]), Color("fffdf5"))
	for i in 13:
		var x := -29.0 + i * 4.5
		draw_line(Vector2(x, -26), Vector2(x + 2 * sin(i), 27), Color("bed4d453"), 0.65, true)
	draw_line(Vector2(-29,25), Vector2(32,19), Color("b5ccc5"), 1.2, true)
	for i in 6:
		draw_circle(Vector2(-24 + i * 8, 27 + sin(i) * 2), 2 + i % 3, Color(0.4,0.12,0.08, minf(0.32,elapsed * 0.04)), true, -1, true)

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
