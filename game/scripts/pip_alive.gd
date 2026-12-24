extends Node
## main.alive: the face and body of every Pip, the drawn one too. Eyes, lids, brows, mouth and jaw move by themselves and not together:
## the eyes get there first, then the brows, then the mouth. The game's own pictures stay underneath (pip_tex); this only moves them.
## One set of numbers, several faces: the drawn Pip (pip_drawn.gdshader), the painted portraits (pip_alive.gdshader), the three last
## faces (pip_head.gdshader, once he has pulled the others off: pip_morph._shed) and the one from tape 032 (events/pip_face.gdshader). Any other picture only breathes (pip_still).
## The body is moved inside those shaders (pip_pose.gdshaderinc), never on the node, so main, anim and pip_touch keep theirs.
## The same muscles move whichever Pip is on screen: the one at the table, on the start screen and in the opening questions (rect()).
## "wrong" is Pip with one of uncanny_art.gd's faces.
## What comes after the last of them (the things that stop agreeing with each other) starts with it.
const DRAWN := true                # false: the drawn Pip is a still picture again
const PARTS := 6                  # how many pieces of Pip there are (pip_morph.gd)
const RealArt := preload("res://scripts/real_art.gd")
const A := preload("res://scripts/art.gd")
const REST := {"smile": .12, "smile_side": 0., "squint": 0., "squint_side": 0., "brow": 0., "brow_side": 0., "lift_l": 0., "lift_r": 0., "lids": 1., "stretch": 0., "jaw": 0., "cat": .25, "tear": 0.}
## Every feeling the drawn Pip has (main's six and pip_faces.gd's sixteen), for a face with muscles. What isn't named is at rest.
const FEEL := {
	"normal": {}, "blank": {"smile": 0., "cat": 0., "lids": .96}, "blink": {},
	"happy": {"smile": 1., "squint": .62, "lift_l": .25, "lift_r": .25, "stretch": .45, "cat": .1},
	"worried": {"smile": -.55, "brow": 1., "lift_l": .2, "lift_r": .2, "lids": 1.06, "cat": 0.},
	"sad": {"smile": -.75, "brow": .85, "lids": .74, "tear": .34, "cat": 0., "stretch": -.15},
	"giggle": {"smile": 1.15, "squint": .95, "jaw": .34, "stretch": .5, "lift_l": .5, "lift_r": .5, "cat": 0.},
	"wink": {"smile": .85, "smile_side": .35, "squint": .2, "squint_side": -.2, "wink": 1., "lift_l": .6, "stretch": .3},
	"surprised": {"smile": 0., "lids": 1.22, "lift_l": 1., "lift_r": 1., "jaw": .55, "stretch": -.75, "cat": 0.},
	"pout": {"smile": -.6, "stretch": -.8, "brow": -.7, "lids": .84, "cat": 0.},
	"smirk": {"smile": .45, "smile_side": .7, "squint": .35, "lift_r": .7, "lids": .86, "stretch": .2},
	"shy": {"smile": .4, "stretch": -.45, "brow": .45, "lids": .80, "look": Vector2(.6, -.7)},
	"sleepy": {"smile": .05, "lids": .42, "lid_side": .16, "lift_l": .35, "cat": .1},
	"content": {"smile": .7, "lids": .10, "squint": .3, "lift_l": .2, "lift_r": .2},
	"sideways": {"smile": -.05, "look": Vector2(-1., 0.), "lift_l": .3, "cat": 0.}, "away": {"smile": -.1, "look": Vector2(1., .1), "cat": 0.},
	"down": {"smile": -.3, "look": Vector2(0., -1.), "brow": .6, "lids": .68, "cat": 0.},
	"wince": {"smile": -.2, "stretch": .75, "jaw": .18, "brow": -1., "lids": .16, "squint": .8, "cat": 0.},
	"doubt": {"smile": -.1, "smile_side": .5, "lift_l": .95, "lift_r": -.35, "squint_side": .3, "squint": .25, "cat": 0.},
	"swallow": {"smile": -.25, "stretch": -.35, "brow": .7, "lids": 1.16, "cat": 0., "swallow": 1.},
	"hello": {"smile": .85, "squint": .22, "lift_l": .3, "lift_r": .3, "stretch": .35, "cat": 0.},     # the start screen: glad, and looking at you
	"held": {"smile": .65, "lids": 1.12, "lift_l": .6, "lift_r": .6}, "watch": {"smile": 0., "cat": 0., "lids": 1.02, "look": Vector2.ZERO},
}
## Who Pip is by now: [effort in a smile, how little gets out, tired, how often it looks at you, seconds between blinks].
## Stages 5-6 still want to please you. 7-8 watch what you do. 9 is worn out. 10 has stopped asking.
const GROWN := {1: [.0, .0, .0, .40, 3.2], 2: [.05, .0, .0, .38, 3.2], 3: [.12, .0, .0, .32, 3.4], 4: [.35, .04, .0, .30, 3.2], 5: [.55, .0, .05, .25, 3.0], 6: [.60, .10, .12, .30, 3.0], 7: [.35, .30, .15, .45, 3.8], 8: [.25, .42, .25, .55, 4.4], 9: [.10, .50, .55, .50, 4.8], 10: [.0, .62, .30, .80, 7.5]}
const PACE := {"eyes": 13., "brow": 8., "mouth": 5.2}       # how fast each part of a feeling arrives
const OF := {"smile": "mouth", "smile_side": "mouth", "stretch": "mouth", "cat": "mouth", "squint": "eyes", "squint_side": "eyes", "lids": "eyes", "brow": "brow", "brow_side": "brow", "lift_l": "brow", "lift_r": "brow"}
const ODD := ["one_stays", "under", "split", "past", "stutter", "mute", "halves", "slip", "turned", "rewind",
	"kept", "innocent", "skip", "reads", "menu", "counts", "ahead", "edges"]
## How each feeling stands: [side, down, wide, tall, lean], then breaths a second and how deep. Not named: at ease.
const EASE := [0., 0., 1., 1., 0., .26, 1.]
const POSE := {"happy": [0., -1.4, .985, 1.03, .0, .34, 1.2], "giggle": [0., -1., 1.02, .99, .03, .8, 2.], "worried": [-.8, 1., .985, .985, -.03, .52, 1.1], "sad": [0., 3.2, 1.035, .945, -.045, .2, 1.5],
	"surprised": [0., -2.6, .95, 1.06, 0., .1, .3], "pout": [-1., 1.2, 1.03, .97, -.05, .3, 1.3], "smirk": [.8, -.4, 1., 1.01, .06, .26, 1.], "shy": [-1.6, 1.4, .98, .97, -.075, .36, .8],
	"sleepy": [.6, 3.6, 1.04, .94, .07, .15, 2.2], "content": [0., 1., 1.02, .985, .02, .18, 1.8], "sideways": [.6, 0., 1., 1., .03, .26, .7], "away": [1.6, .4, .99, 1., .06, .24, .9],
	"down": [0., 2.8, 1.03, .955, .02, .2, 1.4], "wince": [-1.8, 1.8, 1.05, .93, -.09, .6, .6], "doubt": [.5, -.4, .99, 1.01, .085, .26, .9], "swallow": [0., .4, .98, 1.01, 0., .1, .3],
	"held": [0., -.6, 1., 1.01, 0., .22, 1.], "watch": [0., 0., 1., 1., 0., .16, .6], "blank": [0., .4, 1., 1., 0., .2, .7], "wink": [.8, -.8, 1., 1.02, .08, .3, 1.]}

var m
var form := ""                    # "", "portrait" or "final"
var preview := {}                 # F9: {"wounds", "sewn"} or {"final": true, "after": bool}. Never saved.
var after := false                # the final form has been seen: things stop agreeing with each other
var touch := ""                   # pip_touch.gd: the face a reaction asks for
var touch_side := 0.
var held := ""                    # tests and F9: hold one feeling
var live := 0.
var t := 0.
var p := {}                       # the numbers as they are now
var worn_level := 0
var at_rect: TextureRect           # the picture that is being moved now
var title_feel := {}               # which feeling a picture on the start screen shows
var painted := ShaderMaterial.new()
var flesh := ShaderMaterial.new()
var inked := ShaderMaterial.new()
var plain := ShaderMaterial.new()
var heads := []                    # the three proposals
var base: Texture2D
var base_of: Texture2D             # the story's own picture it was made for
var worn := ""                    # the preview it is dressed for
var has := [true, true, true]
var gaze := [Vector2.ZERO, Vector2.ZERO]
var want := Vector2.ZERO
var want_at := 0.
var roll_at := -9.
var was_busy := false
var mouse := Vector2(320, 240)
var blink_at := 2.
var blink := -9.
var late := 0.
var lid := [1., 1.]
var jaw := 0.
var jaw_v := 0.
var said := 0
var vis := 0.
var round_ := 0.
var flash_at := -9.                # a brow jumping with a word
var flash_side := 0
var turn := Vector2.ZERO
var odd := ""
var odd_t := 0.
var odd_next := 30.
var odd_left := []
var bent := {}                     # what the oddity going on changes
var kept := {}
var _made := {}
var rng := RandomNumberGenerator.new()
var body := [0., 0., 1., 1., 0.]   # where the body is, and how fast each part of it is going
var body_v := [0., 0., 0., 0., 0.]
var breath := 0.                  # the phase
var air := 0.
var act := ""                     # a gesture: "bow", "hops", "thump", "count", "write", "cheer", "nod"
var act_t := 0.
var act_try := 0                  # 0 done properly. 1 to 3: Pip copying somebody who isn't here
var act_go := []                  # what it adds right now, same five
var against := {}                 # one line said with the wrong half of a face: {"part", "feel"}
var against_next := 60.
var still := 0.                   # seconds left of not moving at all
var still_next := 80.
var lid_kind := ""                # "", "double", "slow", "half", "apart", "under"
var under := 0.
var plain_now := {}               # the pictures already looked at: is this the drawn Pip?
var mouse_v := Vector2.ZERO
var mouse_was := Vector2(320, 240)
var painted_at := 0.              # the portrait is repainted five times a second, and only then does it change
var last_all := {}

func _ready() -> void:
	rng.randomize()
	process_priority = 60                           # after pip_touch
	painted.shader = preload("res://scripts/pip_alive.gdshader")
	flesh.shader = preload("res://scripts/events/pip_face.gdshader")
	inked.shader = preload("res://scripts/pip_drawn.gdshader")
	inked.set_shader_parameter("bare", ImageTexture.create_from_image(preload("res://scripts/pip_faces.gd").bare()))
	plain.shader = preload("res://scripts/pip_still.gdshader")
	var fixed := {"canvas": Vector2(68, 68), "at": Vector2(34, 34.4), "r": 32.6, "cell": 1., "over_sprite": true, "real": 1., "eyes": 1., "big": 1.22, "kin": 1., "flush": .55, "tired": .12, "pupil": .62}
	for k in fixed: flesh.set_shader_parameter(k, fixed[k])
	p = REST.duplicate()

func _input(e: InputEvent) -> void:
	if e is InputEventMouse: mouse = e.position

## Which Pip is on screen.
func rect() -> TextureRect:
	if preview.is_empty() and m.menus:
		var o = m.menus.opening
		if is_instance_valid(o) and o.is_inside_tree() and o.face.is_visible_in_tree() and o.face.texture: return o.face
		var e = m.endings
		if is_instance_valid(e) and e.active and e.pip.texture and e.pip.modulate.a > .05 and e.pip.is_visible_in_tree(): return e.pip
		var q = m.menus.title_pip
		if is_instance_valid(q) and q.is_visible_in_tree(): return q
	return m.pip_rect

func away() -> bool: return at_rect != null and at_rect != m.pip_rect
func _middle() -> Vector2: return at_rect.global_position+at_rect.size*Vector2(.5, .47) if away() else m.pip_rect.position+Vector2(34, 32)

## What the start screen's picture is of. "" if it isn't one of the drawn ones.
func _title_feel(tx: Texture2D) -> String:
	if title_feel.get("tx") != tx:
		title_feel = {"tx": tx, "is": ""}
		for k in ["happy", "normal", "worried", "blank", "sad"]:
			if tx.get_width() == 34 and tx.get_image().get_data() == A.pip(k).get_image().get_data(): title_feel.is = k
	return title_feel.is

func on() -> bool: return form != ""

## Which of the three last faces: 0 The Kept Smile, 1 The Hollow, 2 The Portrait. -1: none of them (or, in F9, the one from tape 032).
func design() -> int:
	if away(): return int(at_rect.texture.get_meta("shed", 0))-1
	if not preview.is_empty(): return int(preview.get("design", -1))
	return m.morph.shed()-1

func dressed() -> String: return str(preview)+str(design())

func stage() -> int:
	if away(): return 1
	if preview.has("final"): return 10
	if preview.has("wounds"): return clampi(4+int(preview.wounds), 5, 10)
	if m.arc and m.arc.false_normal > 0.: return 1
	return clampi(m.arc_stage(), 1 if form in ["drawn", "plain", "wrong"] else 5, 10)

## Which face could be moved right now. Nothing while Pip is being torn, sewn, wrapped, hit or stared through.
func could_be() -> String:
	if away():
		if at_rect.texture.has_meta("shed"): return "final"
		if _title_feel(at_rect.texture) != "": return "drawn"
		return "eyes" if at_rect.texture.has_meta("sewn_eyes") else "plain"
	if m.morph.busy or m.staring or m.smack.active or m.pip_rect.flip_v or m.events.live.on: return ""
	if not preview.is_empty():
		if odd == "innocent" and odd_t > .12: return "drawn"
		return "final" if preview.has("final") else "portrait"
	if not m.pip_rect.texture in m.pip_tex.values(): return ""
	if m.morph.wrapped(): return "plain"                  # there is somebody breathing in there
	if not m.pip_changed():
		if m.pip_level > 0: return "wrong"
		return ("drawn" if DRAWN else "") if is_drawn(m.pip_tex["normal"]) else "plain"
	if m.morph.shed() > 0: return "final"
	return "portrait"

## The Pip everybody knows, pixel for pixel. Anything else keeps its own picture.
func is_drawn(tx: Texture2D) -> bool:
	if plain_now.get("tx") != tx: plain_now = {"tx": tx, "yes": tx.get_width() == 34 and tx.get_image().get_data() == A.pip("normal").get_image().get_data()}
	return plain_now.yes

func mats() -> Array: return [painted, flesh, inked, plain]+heads

func _process(dt: float) -> void:
	if m == null or m.pip_rect == null: return
	dt = minf(dt, .1)
	var which := rect()
	if which != at_rect:                                  # another Pip: the one before is a picture again
		if is_instance_valid(at_rect) and at_rect.material in mats(): at_rect.material = null
		at_rect = which
		form = ""
		jaw = 0.
		still = 0.
		act = ""
		against = {}
		size_()
	var now := could_be()
	if now == "" and form != "":
		act = ""
		act_go = [0.,0.,0.,0.,0.]
		gaze = [Vector2.ZERO, Vector2.ZERO]
		want = Vector2.ZERO
		want_at = t
	if now != "" and (form != now or dressed() != worn):
		if form != now: live = 1. if "drawn" in [form, now] and form != "" or now in ["drawn", "plain", "wrong", "eyes"] else 0.
		form = now
		worn = dressed()
		_dress()
	live = move_toward(live, 1. if now != "" else 0., dt*(5. if form in ["portrait", "final"] else 99.))      # drawn faces are never see-through
	if live <= 0.:
		if form != "":
			form = ""
			if at_rect.material in mats(): at_rect.material = null
		return
	t += dt
	if form == "portrait" and preview.is_empty() and now != "" and m.pip_tex["blank"] != base_of: _dress()
	if form == "wrong" and m.pip_level != worn_level or form == "eyes" and at_rect.texture != base: _dress()
	after = preview.get("after", form == "final" and not away() and m.morph.shed() >= m.morph.SHEDS)
	mouse_v = mouse_v.lerp((mouse-mouse_was)/maxf(dt, .001), 1.-exp(-dt*9.))
	mouse_was = mouse
	if not away(): _quiet(dt)
	_feel(dt)
	_look(dt)
	_lids()
	_speech(dt)
	_body(dt)
	if after: _odd(dt)
	elif odd != "": odd = ""
	_show()

# ---------- which portrait ----------

func _dress() -> void:
	at_rect.material = {"portrait": painted, "wrong": painted, "eyes": painted, "drawn": inked, "plain": plain}.get(form, flesh)
	if form == "final" and design() >= 0: at_rect.material = head(design())
	if form in ["wrong", "eyes"]:
		_dress_wrong()
		return
	if form != "portrait": return
	for k in USUAL: painted.set_shader_parameter(k, USUAL[k])
	var n: int = preview.wounds if preview.has("wounds") else m.morph.wounds()
	var s: int = preview.sewn if preview.has("sewn") else m.morph.sewn()
	base_of = m.pip_tex["blank"]
	base = portrait(n, s) if not preview.is_empty() or s >= PARTS else base_of      # (healed, the story's picture already has its eyes)
	painted.set_shader_parameter("base", base)
	painted.set_shader_parameter("res", [48., 52., 56., 60., 64., 68.][clampi(n, 1, 6)-1] if base.get_width() == 136 else float(base.get_width()))
	var whole := s >= PARTS
	has = [whole or not (n > 0 and s <= 0), whole or not (n > 2 and s <= 2), whole or not (n > 5 and s <= 5)]
	for k in 3: painted.set_shader_parameter(["has_l", "has_r", "has_mouth"][k], 1. if has[k] else 0.)
	# How big each eye is: what was sewn in is bigger than what was there.
	for k in 2:
		var part := 0 if k == 0 else 2
		painted.set_shader_parameter(["half_l", "half_r"][k], Vector2(.150, .098) if s > part and not whole else Vector2(.072, .064))
	var im := base.get_image()
	im.convert(Image.FORMAT_RGBA8)
	painted.set_shader_parameter("skin", _skin(im))

const USUAL := {"eye_l": Vector2(.34, .42), "eye_r": Vector2(.66, .42), "mouth_at": Vector2(.5, .685), "grin": 0.}
## Pip with one of uncanny_art.gd's faces, or the one on the start screen with somebody else's eyes. The picture keeps its eyes, and
## this shader moves them. The mouth is taken out of it and drawn again, with the same teeth, so it can speak.
func _dress_wrong() -> void:
	worn_level = m.pip_level
	var v := {"has_l": 1., "has_r": 1., "has_mouth": 1.}
	v.merge(USUAL)
	var im: Image
	if form == "eyes":
		base = at_rect.texture
		im = base.get_image()
		v.merge({"res": 136., "has_mouth": 0., "half_l": Vector2(.150, .098), "half_r": Vector2(.150, .098)}, true)
	else:
		const U := preload("res://scripts/uncanny_art.gd")
		var l := clampi(m.pip_level, 1, 4)
		im = U.face(m.PIP_PINK, l, "normal", true, true, 1., 1).get_image()
		var bare: Image = U.face(m.PIP_PINK, l, "normal", false, true, 1., 1).get_image()
		var n := im.get_width()
		var from := int(n*.622)
		im.blit_rect(bare, Rect2i(int(n*.2), from, int(n*.6), int(n*.24)), Vector2i(int(n*.2), from))
		base = ImageTexture.create_from_image(im)
		var a := l >= 3
		v.merge({"res": float(n), "eye_l": Vector2(.26 if a else .325, .45), "eye_r": Vector2(.705 if a else .625, .485 if a else .45), "mouth_at": Vector2(.475, .69), "grin": 0. if l == 1 else 1.,
			"half_l": Vector2(.056, .070) if l == 1 else Vector2(.098, .082), "half_r": Vector2(.056, .070) if l == 1 else Vector2(.098, .082)}, true)
	im.convert(Image.FORMAT_RGBA8)
	v.merge({"base": base, "skin": _skin(im)})
	for k in v: painted.set_shader_parameter(k, v[k])

func size_() -> void:
	for q in mats(): q.set_shader_parameter("size", at_rect.size.x)

## One of the three last faces, made when it is first needed.
func head(n: int) -> ShaderMaterial:
	if heads.is_empty():
		for k in 3:
			var h := ShaderMaterial.new()
			h.shader = preload("res://scripts/pip_head.gdshader")
			h.set_shader_parameter("design", k)
			h.set_shader_parameter("res", [102., 102., 136.][k])
			heads.append(h)
	return heads[n]

## The same portraits the story makes, for F9, without touching the save.
func portrait(n: int, s: int) -> Texture2D:
	var key := "%d %d" % [n, s]
	if not _made.has(key):
		var im: Image = RealArt.toward_photo(A.pip("blank"), "blank", n, "alive").get_image().duplicate()
		im.convert(Image.FORMAT_RGBA8)
		m.morph.paint(im, n, s)
		_made[key] = ImageTexture.create_from_image(im)
	return _made[key]

## The colour of Pip's skin near the eyes: the middle one of a few places, so a wound or a patch can't decide it.
static func _skin(im: Image) -> Vector3:
	var got := []
	for at in [Vector2(.5, .34), Vector2(.22, .30), Vector2(.78, .30), Vector2(.5, .52), Vector2(.16, .50), Vector2(.84, .50), Vector2(.40, .56), Vector2(.60, .56), Vector2(.34, .29)]:
		got.append(im.get_pixelv(Vector2i(at*im.get_width())))
	got.sort_custom(func(a, b): return a.g < b.g)
	var c: Color = got[int(got.size()*.6)]
	return Vector3(c.r, c.g, c.b)

# ---------- feeling ----------

## The final form has every feeling back, and means none of them the way it used to.
func grown() -> Array: return [0., .12, .18, .85, 7.5] if form == "final" else GROWN[stage()]

func feeling() -> String:
	if held != "": return held
	if away():
		var k := _title_feel(at_rect.texture)
		return k if k not in ["happy", ""] else "happy" if fmod(t, 11.) < 2.2 else "hello"          # it smiles with its eyes now and then, and looks at you in between
	if touch != "": return touch
	return m.pip_expr

func _feel(dt: float) -> void:
	var g: Array = grown()
	var f: Dictionary = FEEL.get(feeling(), {})
	kept = f
	var go := {}
	for k in REST: go[k] = float(f.get(k, REST[k]))
	if form == "drawn": go.cat = float(f.get("cat", 0. if f.has("smile") else 1.))
	if not against.is_empty():                             # half the face is feeling something else
		var other: Dictionary = FEEL[against.feel]
		for k in OF:
			if (OF[k] == "mouth") == (against.part == "mouth"): go[k] = float(other.get(k, REST[k]))
	# What the story has done to the same feeling.
	if go.smile > .2:
		go.brow += .75*g[0]*(go.smile-.2)               # the mouth is glad and the forehead isn't sure
		go.smile_side += .22*g[0]
		go.squint *= 1.-.55*g[1]                          # the eyes stop joining in
	go.smile *= 1.-.45*g[1]
	go.lift_l *= 1.-.5*g[1]
	go.lift_r *= 1.-.5*g[1]
	go.lids *= 1.-.24*g[2]
	go.cat *= 1.-.6*g[1]
	if stage() == 10 and f.is_empty(): go.smile = .28    # by the end the smile is just where the mouth is
	if form == "final":
		go.cat = maxf(go.cat, .9*(1.-clampf(absf(go.stretch)+float(f.get("jaw", 0.))*2., 0., 1.)))
		if feeling() in ["normal", "blank", "watch"]: go.smile = .22
		if design() == 0:                      # The Kept Smile: the eyes feel everything, the mouth only this
			go.smile = maxf(go.smile, .75) if go.smile > -.5 else go.smile*.7
			go.cat = 0.
			go.stretch = maxf(go.stretch, .15)
		elif design() == 2: go.smile *= .8
	# Breath, and a brow that jumps with a word.
	go.lift_l += .05*sin(t*1.3)
	go.lift_r += .05*sin(t*1.3+.4)
	var b: float = exp(-maxf(0., t-flash_at)*7.)*.45*(1.-.6*g[1])
	if flash_side <= 0: go.lift_l += b
	if flash_side >= 0: go.lift_r += b
	var slow: float = 1.-.45*g[2]
	for k in REST:
		if k == "jaw": continue
		if k == "tear": p[k] = move_toward(p[k], go[k], dt*(.16 if go[k] > p[k] else .5))
		else: p[k] = lerpf(p[k], go[k], 1.-exp(-dt*PACE[OF[k]]*slow))

# ---------- eyes ----------

func _look(dt: float) -> void:
	var g: Array = GROWN[stage()]
	if still > 0.: return
	var c: Vector2 = _middle()
	if m.busy and not was_busy: roll_at = t
	was_busy = m.busy
	if kept.has("look"): want = kept.look
	elif t-roll_at < 1.7:                                   # the dice, all the way along, then you
		want = Vector2(lerpf(.15, 1., clampf((t-roll_at)/1., 0., 1.)), -.8) if t-roll_at < 1.25 else Vector2.ZERO
	elif mouse.distance_to(c) < 70.: want = _to(mouse, 70.)
	elif t > want_at:
		want_at = t+rng.randf_range(.9, 3.4)*(1.+g[2])
		var roll := rng.randf()
		var seat := _empty_seat()
		if m.friend_lbl.text != "" and roll < .5: want = Vector2(.7, -.6)                                    # whoever is speaking
		elif roll < g[3]: want = Vector2.ZERO
		elif roll < g[3]+.14 and seat >= 0: want = _to(m.die_rects[seat].global_position+Vector2(24, 60), 260.)      # where somebody was
		elif roll < .8: want = _to(mouse, 260.)
		else: want = Vector2(rng.randf_range(-.8, .8), rng.randf_range(-.7, .5))
		if want.distance_to(gaze[0]) > .7 and rng.randf() < .45: _blink()                                      # people blink when they look somewhere else
	# Both eyes use the same fixation. Scripted asymmetries are applied later.
	var target := want.limit_length(1. if kept.has("look") else .78)
	var off: float = gaze[0].distance_to(target)
	gaze[0] = gaze[0].move_toward(target, dt*(11. if off > .14 else .8)*(1.-.35*g[2]))
	gaze[1] = gaze[0]

func _to(at: Vector2, far: float) -> Vector2:
	var d: Vector2 = (at-_middle())/far
	return Vector2(clampf(d.x, -1., 1.), clampf(-d.y, -1., 1.))

func _empty_seat() -> int:
	for i in 5:
		if m.hz.gone(i) and int(t*.2+i)%2 == 0: return i
	return -1

func _blink() -> void:
	if t-blink < .4: return
	if still > 0.: return
	blink = t
	lid_kind = ""
	late = rng.randf_range(.0, .035) if rng.randf() < .6 else .0

func _lids() -> void:
	var g: Array = GROWN[stage()]
	if t > blink_at:
		_blink()
		blink_at = t+g[4]*rng.randf_range(.55, 1.5)
		var r := rng.randf()
		if r < .14: lid_kind = "double"                        # everybody does this one
		elif stage() >= 4 and r < .14+.018*stage(): lid_kind = ["slow", "half", "apart", "under"][rng.randi()%(4 if stage() > 6 else 3)]
	if at_rect.texture == m.pip_tex["blink"] and preview.is_empty(): _blink()       # the game asked for one
	var slow: float = 1.+.9*g[2]
	under = 0.
	for k in 2:
		var b: float = (t-blink-(late if k == 1 else 0.))/slow
		var shut := smoothstep(0., .07, b)*(1.-smoothstep(.10, .26, b))          # down fast, up slowly
		match lid_kind:
			"double": shut = maxf(shut, smoothstep(.30, .37, b)*(1.-smoothstep(.40, .56, b)))
			"slow": shut = smoothstep(0., .5, b)*(1.-smoothstep(.75, 1.5, b))
			"half": shut = .55*smoothstep(0., .07, b)*(1.-smoothstep(1.0, 1.12, b))             # it stops halfway, and thinks
			"apart":
				var bb := b-(.30 if k == 1 else 0.)
				shut = smoothstep(0., .08, bb)*(1.-smoothstep(.12, .28, bb))
			"under":
				under = smoothstep(0., .10, b)*(1.-smoothstep(.20, .38, b))
				shut = 0.
		var open: float = p.lids+(-.5 if k == 0 else .5)*float(kept.get("lid_side", 0.))
		if k == 1: open *= 1.-float(kept.get("wink", 0.))*smoothstep(.4, .75, p.smile)
		lid[k] = open*(1.-shut)

# ---------- mouth ----------

## The mouth follows the letters as they appear, closes in the silences, and has weight.
func _speech(dt: float) -> void:
	var lbl: Label = m.bubble_lbl
	var n := lbl.visible_characters if not away() else -1
	var to := 0.
	var rnd := 0.
	if n > 0 and n < lbl.text.length():
		if m.type_wait <= 0.:
			if n != said:
				var c := lbl.text[n].to_lower()
				var open := {"a": 1., "o": .85, "e": .6, "i": .45, "u": .5, "y": .45}
				if open.has(c):
					vis = open[c]
					round_ = {"o": -.7, "u": -.9, "e": .35, "i": .5}.get(c, 0.)
				elif c in "mbp": vis = 0.
				elif c == " ": vis *= .5
				else: vis = maxf(vis*.6, .16)
				if c in "!?" or (c == " " and rng.randf() < .10):
					flash_at = t
					flash_side = rng.randi_range(-1, 1)
				if c == "!": body_v[1] -= 34.                           # said with all of it
				else: body_v[1] += 13.
			to = vis
			rnd = round_
	elif m.voice and m.voice.talking and not away():
		to = .25+.5*absf(sin(t*13.)*sin(t*4.3))
	said = n
	if kept.get("swallow", 0.) > 0. and fmod(t, 2.6) < .25: rnd = -.6
	to = maxf(to*.62*(1.-.4*GROWN[stage()][1]), float(kept.get("jaw", 0.)))
	jaw_v += ((to-jaw)*420.-jaw_v*31.)*minf(dt, .033)
	jaw = clampf(jaw+jaw_v*minf(dt, .033), 0., 1.3)
	p.jaw = jaw
	p["round"] = lerpf(p.get("round", 0.), rnd, 1.-exp(-dt*16.))
	if still > 0.: return
	turn = turn.lerp(Vector2(touch_side/5., 0.)+gaze[0]*(.30 if form == "drawn" else .22 if form == "final" and design() >= 0 else .10), 1.-exp(-dt*3.6))       # the head follows the eyes, late

# ---------- body ----------

## Two rare things that are not a feeling. One line where half the face disagrees, and a few seconds in which nothing moves at all.
func _quiet(dt: float) -> void:
	var talking: bool = m.bubble_lbl.visible_characters != -1
	var free: bool = not m.scene() and not m.busy and touch == "" and held == "" and act == ""
	if not against.is_empty():
		against.left -= 0. if talking else dt
		if against.left <= 0. or not free and not talking: against = {}
	against_next -= dt
	if stage() >= 4 and against_next <= 0. and free and talking and said < 3 and not m.flashes.calm:
		disagree()
	if still > 0.:
		still = maxf(0., still-dt)
		if not free or talking or m.touch.press > 0.: still = 0.
		if still <= 0.:
			still_next = rng.randf_range(70., 160.)-4.*stage()
			blink_at = t+.05
		return
	still_next -= dt
	if stage() >= 5 and still_next <= 0. and free and not talking and not m.flashes.calm and odd == "" and t-blink > 1.7: still = rng.randf_range(3., 6.)

func disagree() -> void:
	against_next = rng.randf_range(80., 170.)
	var e := feeling()
	var o: Array = {"happy": ["eyes", "worried"], "worried": ["mouth", "happy"], "sad": ["mouth", "content"], "blank": ["mouth", "happy"]}.get(e, [["eyes", "sad"], ["eyes", "watch"], ["mouth", "worried"]][rng.randi()%3])
	against = {"part": o[0], "feel": o[1], "left": 1.6}

## A gesture. try 1 to 3: a copy of what a friend used to do, and how it goes wrong.
func gesture(id: String, try := 0) -> void:
	act = id
	act_t = 0.
	act_try = try

const ACT_LONG := {"bow": 1.9, "hops": 1.3, "thump": 1.2, "count": 2.2, "write": 2.4, "cheer": 1.1, "nod": .9}
## Whose gesture is whose: Bo bows, Tilly hops twice, Mags counts, Biscuit thumps, Nib writes something down.
const OF_FRIEND := ["bow", "hops", "count", "thump", "write"]
func imitate(seat: int, attempt: int) -> void: gesture(OF_FRIEND[seat], clampi(attempt, 1, 3))

func _gesture(dt: float) -> Array:
	if act == "": return [0., 0., 0., 0., 0.]
	act_t += dt
	var long: float = ACT_LONG[act]
	var a := act_t
	var stop := 1.
	if act_try == 1: a = act_t*.72                                        # careful, so too slow
	elif act_try == 2: a = act_t*1.25-.12*sin(act_t*9.)                     # too eager
	elif act_try == 3:                                                    # it starts, and then there's no point
		a = minf(act_t*.6, long*.34)
		stop = 1.-smoothstep(1.7, 2.6, act_t)
	var o := [0., 0., 0., 0., 0.]
	match act:
		"bow":
			var w := smoothstep(0., .45, a)*(1.-smoothstep(1.1, 1.7, a))
			o = [2.*w, 4.*w, .03*w, -.07*w, .20*w*(1. if act_try != 2 else 1.7)]
			if act_try == 2: o[0] += 5.*w                                  # nearly over
		"hops":
			for at in [.08, .55]:
				var h := clampf((a-at)/.36, 0., 1.)
				if act_try == 1 and at > .3: h = clampf((a-.80)/.22, 0., 1.)*.5
				o[1] -= 26.*h*(1.-h)
				o[3] += .09*sin(h*TAU)
				o[2] -= .05*sin(h*TAU)
			if act_try == 2: o[4] = .10*sin(a*13.)*(1.-smoothstep(.9, 1.4, a))
		"thump":
			for at in [.10, .46]:
				var h := clampf((a-at)/.28, 0., 1.)
				if act_try == 1 and at > .2: h = 0.                        # only one of them came
				var d := sin(h*PI)*sin(h*PI)
				o[1] += 3.*d-4.*sin(clampf((a-at+.16)/.16, 0., 1.)*PI)
				o[3] -= .13*d
				o[2] += .10*d
		"count":
			for k in 4: o[4] += .07*(1. if k%2 == 0 else -1.)*sin(clampf((a-.1-k*.45)/.4, 0., 1.)*PI)
			o[1] = 1.2*absf(sin(a*7.))*(1.-smoothstep(1.7, 2.1, a))
		"write":
			var w := smoothstep(0., .3, a)*(1.-smoothstep(1.9, 2.3, a))
			o = [2.*sin(a*8.)*w, 2.5*w, .02*w, -.04*w, .10*w+.02*sin(a*16.)*w]
		"cheer":
			var h := clampf(a/.42, 0., 1.)
			o[1] = -24.*h*(1.-h)+1.6*exp(-maxf(0., a-.42)*9.)*step(.42, a)
			o[3] = .08*sin(h*TAU)
			o[2] = -.05*sin(h*TAU)
		"nod": o[1] = 3.4*maxf(0., sin(a*7.))*(1.-smoothstep(.6, .9, a))
	for k in 5: o[k] *= stop
	if act_t > (2.7 if act_try == 3 else long/(.72 if act_try == 1 else 1.)):
		act = ""
		if act_try > 0:
			want = _to(m.die_rects[maxi(0, _empty_seat())].global_position+Vector2(24, 60), 260.)          # did I do it right?
			want_at = t+1.6
	return o

static func step(a: float, b: float) -> float: return 1. if b >= a else 0.

func _body(dt: float) -> void:
	var g: Array = GROWN[stage()]
	var q: Array = POSE.get(feeling(), EASE)
	if still > 0.:
		air = lerpf(air, 0., 1.-exp(-dt*6.))
		act_go = [0., -roundf(sin(m.t_time*2.6)*2.) if not m.scene() else 0., 0., 0., 0.]                       # even the bob
		return
	breath += dt*TAU*q[5]*(1.-.25*g[2])
	# In quicker than out, with a rest at the bottom, the way lungs do it.
	var ph := fposmod(breath, TAU)/TAU
	air = (smoothstep(0., .36, ph)*(1.-smoothstep(.42, .86, ph)))*q[6]*(.35 if m.bubble_lbl.visible_characters > 0 else 1.)
	act_go = _gesture(dt)
	for k in 5:
		var to: float = q[k]
		if k == 0: to += gaze[0].x*1.1
		if k == 1: to += 1.6*g[2]
		if k == 4: to += gaze[0].x*.018+.012*sin(t*.41)+.010*sin(t*.93+1.)                                       # nobody stands straight for long
		var amount := 120. if k < 2 else 150.
		body_v[k] += ((to-body[k])*amount-body_v[k]*15.)*minf(dt, .033)
		body[k] += body_v[k]*minf(dt, .033)

# ---------- after the final form ----------

## Nothing here is loud, and nothing stops you playing. One part of the face breaks a rule for a few seconds, and then it never happened.
func play_odd(id: String) -> void:
	odd = id
	odd_t = 0.

func _odd(dt: float) -> void:
	if odd == "":
		if m.flashes.calm or m.scene() or m.busy: return
		odd_next -= dt
		if odd_next > 0.: return
		if odd_left.is_empty():
			odd_left = ODD.duplicate()
			odd_left.shuffle()
		play_odd(odd_left.pop_back())
	odd_t += dt
	var u := odd_t
	var end := 4.2
	var w := smoothstep(0., .5, u)
	bent = {}
	match odd:
		"one_stays":                                  # two slow blinks, and one eye isn't in on it
			var b := fmod(u, 1.7)
			bent = {"lid_l": p.lids*(1.-smoothstep(0., .12, b)*(1.-smoothstep(.30, .60, b))), "lid_r": 1.06, "gaze_r": Vector2.ZERO}
			end = 3.4
		"under":                                      # the lid that closes is the other one
			bent = {"under": smoothstep(.4, .9, u)*(1.-smoothstep(2.3, 2.9, u)), "lid_l": 1., "lid_r": 1.}
			end = 3.1
		"split":                                      # delighted, and begging
			w *= 1.-smoothstep(4.6, 5.2, u)
			bent = {"smile": lerpf(p.smile, 1.3, w), "stretch": lerpf(p.stretch, .7, w), "jaw": lerpf(jaw, .30, w), "cat": p.cat*(1.-w), "brow": lerpf(p.brow, 1.25, w), "lid_l": lerpf(lid[0], 1.20, w), "lid_r": lerpf(lid[1], 1.20, w), "squint": 0., "tear": .5*smoothstep(1.2, 4., u)*w, "gaze_l": Vector2.ZERO, "gaze_r": Vector2.ZERO}
			end = 5.3
		"past":                                       # the smile goes on after it has finished
			var k := smoothstep(.3, 3.6, u)
			bent = {"smile": lerpf(p.smile, 2.1, k), "stretch": lerpf(p.stretch, 1.25, k), "cat": p.cat*(1.-k), "squint": 0., "brow": 0., "lift": Vector2.ZERO, "gaze_l": Vector2.ZERO, "gaze_r": Vector2.ZERO}
			end = 4.6
			if u > 4.45: _blink()
		"stutter":                                    # the face has four pictures a second. The eyes have all of them
			if int(u*4.) != int((u-dt)*4.) or not p.has("still"): p["still"] = [p.smile, p.jaw, p.brow, p.lift_l, p.stretch, turn]
			var q: Array = p.still
			var n := floorf(u*4.)
			bent = {"smile": q[0]+.5*sin(n*1.7)*w, "jaw": q[1], "brow": q[2], "lift": Vector2(q[3], q[3]+.6*absf(sin(n))), "stretch": q[4], "turn": q[5]+Vector2(sin(n*2.4)*.5, 0.)*w}
		"mute":                                       # it is still saying something. It just isn't to you
			w *= 1.-smoothstep(3.8, 4.2, u)
			bent = {"jaw": maxf(0., sin(u*11.)*sin(u*3.1+.6))*.6*w, "stretch": .4*sin(u*5.3)*w, "cat": p.cat*(1.-w), "gaze_l": Vector2(.9, .1)*w, "gaze_r": Vector2(.9, .1)*w}
		"halves":                                     # one half was told the good news
			w *= 1.-smoothstep(3.8, 4.3, u)
			bent = {"smile": lerpf(p.smile, .05, w), "smile_side": lerpf(p.smile_side, 1.15, w), "brow": lerpf(p.brow, .35, w), "brow_side": -.75*w, "squint": .35*w, "squint_side": .45*w, "lift": Vector2(.1, .7)*w, "cat": p.cat*(1.-w), "lid_l": lid[0]*lerpf(1., .72, w)}
			end = 4.4
		"slip":                                       # one eye has slowly gone somewhere else. Come closer and it was always there
			if not p.has("seen") and (u > 8. or (u > 1.5 and mouse.distance_to(m.pip_rect.position+Vector2(34, 34)) < 80.)):
				p["seen"] = u
				blink = t
			bent = {"slip_r": Vector2(.016, .060)*smoothstep(0., 6., u)*(0. if p.has("seen") and u > p.seen+.10 else 1.)}
			end = 99. if not p.has("seen") else p.seen+.5
		"turned":                                     # the head turns away. The eyes don't
			w *= 1.-smoothstep(4., 4.6, u)
			bent = {"turn": Vector2(.95, .05)*w, "gaze_l": Vector2(-1., 0.)*w, "gaze_r": Vector2(-1., 0.)*w, "lid_l": lerpf(lid[0], 1.06, w), "lid_r": lerpf(lid[1], 1.06, w)}
			end = 4.7
		"rewind":                                     # it was crying, and then before that it wasn't
			var k := 1.-smoothstep(1., 3.6, u)
			bent = {"tear": .6*k*smoothstep(0., .15, u), "smile": lerpf(p.smile, -.8, k*w), "brow": lerpf(p.brow, 1., k*w)}
		"kept":                                       # it was told to smile. Nobody told it to stop
			if not p.has("lines"): p["lines"] = [m.bubble_lbl.text, 0]
			if m.bubble_lbl.text != p.lines[0]: p.lines = [m.bubble_lbl.text, p.lines[1]+1]
			var going: bool = p.lines[1] < 3 and u < 24.
			if going: p["let"] = u
			w *= 1.-smoothstep(0., .25, u-p.get("let", 0.))
			bent = {"smile": lerpf(p.smile, 1.25, w), "stretch": lerpf(p.stretch, .55, w), "jaw": lerpf(jaw, .10, w), "cat": p.cat*(1.-w), "smile_side": 0.}
			end = p.get("let", 0.)+.35
		"innocent":                                   # one line as the Pip you started with
			end = 4.6
			if u > 4.4: _blink()
			if u < dt*1.5: _blink()
		"skip":                                       # a few moments of Pip are missing
			var n := int(u*1.6)
			var j: Vector2 = [Vector2.ZERO, Vector2(5, 0), Vector2(5, 0), Vector2(-3, 1), Vector2(-3, 1), Vector2.ZERO, Vector2(2, 4), Vector2.ZERO][mini(n, 7)]
			bent = {"nudge": j, "smile": [p.smile, 1.2, 1.2, -.6, -.6, p.smile, .9, p.smile][mini(n, 7)], "turn": Vector2([0., .8, .8, -.7, -.7, 0., 0., 0.][mini(n, 7)], 0.), "lid_l": [1., 1., 1., .1, .1, 1., 1., 1.][mini(n, 7)]*lid[0], "lid_r": [1., 1., 1., .1, .1, 1., 1., 1.][mini(n, 7)]*lid[1]}
			end = 4.6
		"reads":                                      # it reads what it is saying. Afterwards it checks the last word
			var at: Vector2 = m.bubble_lbl.global_position
			var wide: float = m.bubble_lbl.size.x
			var line := fmod(u*.55, 1.)
			var row := floorf(u*.55)
			var see := _to(at+Vector2(wide*line, 8.+10.*minf(row, 2.)), 200.)
			if u > 3.7: see = _to(at+Vector2(wide*.5+4.*sin(u*7.), 28.), 200.) if u < 5. else Vector2.ZERO
			bent = {"gaze_l": see, "gaze_r": see, "jaw": maxf(jaw, .10*absf(sin(u*8.))*w*(1.-smoothstep(3.4, 3.7, u))), "brow": .3*w}
			end = 6.2
		"menu":                                       # it knows which button lets you leave
			var b := _menu()
			var see := _to(b.get_center(), 240.)
			var there := b.grow(14.).has_point(mouse)
			if there and not p.has("caught"): p["caught"] = u
			if p.has("caught"):
				var c: float = u-p.caught
				var h := smoothstep(0., .25, c)
				bent = {"gaze_l": see.lerp(Vector2.ZERO, h), "gaze_r": see.lerp(Vector2.ZERO, h), "smile": lerpf(p.smile, -.35, smoothstep(.5, 1.8, c)), "cat": 0., "lid_l": lerpf(lid[0], 1.18, h), "lid_r": lerpf(lid[1], 1.18, h), "brow": .9*h}
				end = p.caught+3.2
			else:
				var k := smoothstep(.0, .3, u)*(1.-smoothstep(2.2, 2.4, u))+smoothstep(3.4, 3.6, u)*(1.-smoothstep(6.6, 6.9, u))
				bent = {"gaze_l": see*k, "gaze_r": see*k, "turn": see*.35*k}
				end = 7.4
		"counts":                                     # the goal, your hands, your rolls, you. It works out how long you'll be
			var list := [m.goal_lbl.global_position+m.goal_lbl.size*.5, m.hand_icons[0].global_position, m.hand_icons[-1].global_position, m.roll_btn.get_global_rect().get_center()]
			var n := int(u/.95)
			var see: Vector2 = _to(list[n], 240.) if n < 4 else Vector2.ZERO
			if p.get("n", -1) != n:
				p["n"] = n
				if n == 4: _blink()
			bent = {"gaze_l": see, "gaze_r": see, "brow": .25, "smile": p.smile if n < 4 else lerpf(p.smile, .9, smoothstep(4.4, 5.4, u)), "cat": 0. if n >= 4 else p.cat}
			end = 6.4
		"ahead":                                      # it looks at the place your hand is going to be
			var see := _to(mouse+mouse_v.limit_length(900.)*.32, 170.)
			bent = {"gaze_l": see, "gaze_r": see, "turn": see*.4*w, "lid_l": maxf(lid[0], 1.), "lid_r": maxf(lid[1], 1.)}
			end = 7.
		"edges":                                      # it finds the corners of the window, one after the other, and then the glass
			var list := [Vector2(0, 0), Vector2(640, 0), Vector2(640, 360), Vector2(0, 360)]
			var k := clampf(u/1.5, 0., 3.99)
			var c0: Vector2 = list[int(k)]
			var see := Vector2(clampf((c0.x-46.)/320., -.5, 1.), clampf((190.-c0.y)/170., -1., 1.))
			if u > 6.: see = Vector2.ZERO
			bent = {"gaze_l": see, "gaze_r": see, "turn": see*.45, "lift": Vector2(.3, .3)*w}
			if u > 6.4: bent["lid_l"] = 1.16
			if u > 6.4: bent["lid_r"] = 1.16
			end = 8.
	if u >= end:
		odd = ""
		bent = {}
		for k in ["still", "seen", "lines", "let", "caught", "n"]: p.erase(k)
		odd_next = rng.randf_range(10., 16.) if preview.has("quick") else rng.randf_range(90., 180.)

func _menu() -> Rect2:
	for b in m.stage.find_children("*", "Button", true, false):
		if b.text == "Menu": return b.get_global_rect()
	return Rect2(600, 6, 30, 16)

# ---------- onto the face ----------

func _show() -> void:
	var talk := minf(1., jaw*3.)
	var all := {"live": live, "gaze_l": gaze[0], "gaze_r": gaze[1], "lid_l": lid[0], "lid_r": lid[1], "squint": p.squint, "squint_side": p.squint_side, "under": under, "brow": p.brow, "brow_side": p.brow_side,
		"lift": Vector2(p.lift_l, p.lift_r), "smile": p.smile, "smile_side": p.smile_side, "stretch": p.stretch+p.get("round", 0.)*.5*talk, "jaw": p.jaw, "cat": p.cat*(1.-talk), "tear": p.tear, "turn": turn, "slip_l": Vector2.ZERO, "slip_r": Vector2.ZERO, "nudge": Vector2.ZERO}
	if odd != "" and form != "drawn":
		for k in bent: all[k] = bent[k]
	var go: Array = act_go if not act_go.is_empty() else [0., 0., 0., 0., 0.]
	all.shift = Vector2(body[0]+go[0], body[1]+go[1])+all.nudge
	all.squash = Vector2(body[2]+go[2]+.004*air, body[3]+go[3]+.017*air)
	all.lean = body[4]+go[4]
	all.erase("nudge")
	var mat: ShaderMaterial = at_rect.material if at_rect.material in mats() else painted
	match form:
		"plain":
			for k in ["shift", "squash", "lean"]: mat.set_shader_parameter(k, all[k])
			return
		"wrong":
			# What these faces are wrong about: the mouth is glad when nothing is, and then the eyes are not.
			var glad: bool = feeling() in ["normal", "blank", "blink", "happy", "watch"]
			if m.pip_level >= 2 and glad:
				all.smile = maxf(all.smile, .95)
				all.cat = 0.
				all.jaw = maxf(all.jaw, .56)
				if feeling() == "happy":
					all.squint = 0.
					all.lid_l *= 1.24
					all.lid_r *= 1.24
			if m.pip_level >= 3: all.stretch += 1.3
			elif m.pip_level == 2: all.stretch += .3
		"drawn":
			all["blush"] = {"content": 2., "shy": 2., "giggle": 2.}.get(feeling(), 0. if feeling() in ["blank", "sad"] else 1.)
			if feeling() == "happy": all.jaw = maxf(all.jaw, .42*smoothstep(.5, .9, p.smile))
		"final":
			# Flesh needs more of everything to read at this size, and its y goes up.
			all.smile = clampf(all.smile*1.45, -1.7, 2.)
			all.brow = all.brow*1.6
			all.brow_side = all.brow_side*1.5
			all.lift = all.lift*1.5
			all.stretch = clampf(all.stretch, -.45, 1.2)
			all.slip_r = Vector2(all.slip_r.x, -all.slip_r.y)*2.
			all.tear = all.tear*1.2
			if design() >= 0:
				all["time"] = t
				all["breath"] = air
				all.brow *= .7
				all.smile = clampf(all.smile, -1.2, 1.9)
				if design() == 2:                      # paint doesn't move. It is painted again
					painted_at -= get_process_delta_time()
					if painted_at > 0. and not last_all.is_empty():
						for k in ["smile", "smile_side", "stretch", "jaw", "cat", "brow", "brow_side", "lift", "squint", "tear", "turn"]: all[k] = last_all[k]
					else: painted_at = .2
					last_all = all
			else:                                          # the one from tape 032 has no body of its own
				for k in ["shift", "squash", "lean"]: all.erase(k)
	for k in all: mat.set_shader_parameter(k, all[k])
