extends CanvasLayer
## The kit every 3D fear room is built on. A new room is scripts/rooms/f015.gd:
##
##   extends "res://scripts/rooms/room.gd"
##   func _title(): return ["Thalassophobia", "Fear of deep water"]
##   func _build(): ...   put models and lights in `view`, set `bounds`
##   func _frame(dt):     walk(dt), offer("Open the door"), say("..."), leave(true)
##   func _press(key):    E or a click
##
## The kit does the rest: the way in and out (crossing.gd), the title, dialogue boxes, prompts, mouse and cursor,
## walking, footsteps, the camera look, sound, and giving everything back to the dice game.
## Finish with leave(true / false / "skipped" / {"outcome": ..., "data": {...}}).

signal done(result)

const Card := preload("res://scripts/core/card.gd")
const Crossing := preload("res://scripts/rooms/crossing.gd")
const UiIn := preload("res://scripts/rooms/ui_in.gd")
const LEAD := 1.5          # the room is there but not in focus yet: t runs from -LEAD to 0
const LEAD_OUT := 1.5      # and back to the table
const SOLES := [
	preload("res://audio/night/01-footstep_0.ogg"), preload("res://audio/night/02-footstep.ogg"),
	preload("res://audio/night/03-footstep.ogg"), preload("res://audio/night/04-footstep.ogg"),
	preload("res://audio/night/05-footstep.ogg"), preload("res://audio/night/06-footstep.ogg")
]

# What a room may change in _build()
var bounds := Rect2(-3,-8,6,8)      # where the player can walk: x and z
var lurk_area := Rect2()            # where unseen footsteps can be. Empty: same as bounds
var controls_at := 0.0              # when the player can look and walk
var title_in := .8
var preview := false                # opened from F9, not by the story
var crossing_in := true             # false: the room has its own way in. Set it in _init()
var title_out := 4.9
var eye := 1.38
var speed := 2.05
var ground := "concrete"             # what he walks on: a surface in steps.gd
var barefoot := false
var own_body := false                # legs, boots and a shadow of his own: own_body.gd. The floor must be at 0
var own_shadow := true
var figure_below: Node3D
var guided := true                   # guide.gd shows the way to goal(). false: the room has its own
var finder: Control
var flat_floor := true               # things that fall land at y 0
var loose: Node3D                    # loose.gd: what can be kicked, picked up and thrown
var walls: Array = []                # Rect2 (x, z): what stands between him and a sound muffles it
var lean := 0.0                     # extra tilt of the head, for looking at something low

# Set before start(), from the player's answers
var mild := false                   # leave out chases, sudden scares and flicker
var deep := false                   # hit harder

# The room
var game
var picture: Texture2D              # the dice game as it looked when the room opened
const Graphics := preload("res://scripts/core/graphics.gd")
var view := SubViewport.new()
var cam := Camera3D.new()
var lens := ColorRect.new()
var picture_: TextureRect             # what the camera sees, under the lens. F095 turns it round
var tape := true
var exposure := 1.0
var veil := ColorRect.new()         # black, for fades
var torch := SpotLight3D.new()
var shade := OmniLight3D.new()
var glimpse := OmniLight3D.new()    # the only light that touches a shadow_only() thing
var lurker := preload("res://scripts/rooms/lurker.gd").new()
var ear := RandomNumberGenerator.new()
var sound_bus := ""
var step_bus := ""                  # his own feet and clothes: under everything else
const OWN := -6.5                   # dB: how far under
var _mine := false
var _living_at := {}

# Time and state
var t := 0.0
var scare := -1.0                   # 0 or more while a scare plays: no looking, no prompts
var exiting := -1.0                 # 0 or more while leaving
var closed := false
var result_given = false
var crossing_out := false           # on the way back to the table (a room may have its own way out)

# The player
var yaw := 0.0
var pitch := 0.0
var travel := 0.0
var step := 0.0
var stride := 0
var tread := 0.0                    # half a turn for each step; he sinks lowest, and the foot lands, at 3/4 of the way
var tread_from := 0.0               # how much of `travel` it has used
var tread_set := false              # the arms have brushed his sides since the last step
var going := 0.0                    # metres a second
var steps := preload("res://scripts/rooms/steps.gd").new()
var gait := 0.0
var bearing := preload("res://scripts/rooms/gait.gd").new()   # his weight: starting, stopping, sway, breath
var sway := Vector2.ZERO
var old_camera = null                # what this camera sounds like: old_camera.gd
var seen := preload("res://scripts/rooms/seen.gd").new()     # shutter, cloth, ears, fear: what it is like to carry this camera
var nape := Vector2.ZERO           # how far his head is behind his eyes, and how fast it is catching up
var nape_v := Vector2.ZERO
var walked_at := -9.0
var boot := 0.0                     # the step going up through him: how far he has sunk, and how fast
var boot_v := 0.0
var boot_hum := 0.0
var boot_given := Transform3D.IDENTITY   # what of it is in the camera now
var last_view := Vector2.ZERO
var steadied := false
var last_sole := -1

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE: preload("res://scripts/core/tidy.gd").pieces(self)

# Words on screen
var caption := Label.new()          # a line the room sets every frame; it wins over say()
var spoken := Label.new()
var speech := Panel.new()
var speech_style := StyleBoxFlat.new()
var last_words := ""
var words_since := 0.0
var line := ""
var line_until := -99.0
var prompt := Panel.new()
var prompt_text := Label.new()
var offered := ""
var fear_card: Control
var title_letters: Array = []
var title_yield := 1.0
var title_rule: ColorRect
var title_meaning: Label

# The way in and out, and what to give back
var way_over := Crossing.new()
var from_table                      # what the table's own buttons and dice do on the way in (ui_in.gd)
var table_from := 0.0
var crossed := false
var way_copy := BackBufferCopy.new()
var crossing_sound := AudioStreamPlayer.new()
var previous_mode: int
var audio_mode: int
var old_pause := false
var original_duck := 1.0
static var leave_mouse := false    # automated tests only: never take the real mouse
var mouse_before := Input.MOUSE_MODE_VISIBLE


# ---------- For a room to fill in ----------

func _title() -> Array:
	return []  # ["Nyctophobia", "Fear of the dark"]

func _build() -> void:
	pass

## Sound is ready: start loops here.
func _begin() -> void:
	pass

func _frame(dt: float) -> void:
	if t>=controls_at and scare<0:
		walk(dt)

func _press(_key: int) -> void:
	pass

## Where the player should be going now: {"at": Vector3, "say": "..."}, or {} when there is nothing to find.
func goal() -> Dictionary:
	return {}

## Loose things: make loose here with preload("loose.gd").new().build(self), its solids, and put() what lies about.
func _loose_things() -> void:
	pass

## E before the player has control: jump past the opening scene, if the room has one.
func _skip() -> void:
	pass

func _looked(_turn: Vector2) -> void:
	pass

func _stepped() -> void:
	pass

## Words this room listens for, such as ["marco"]. The microphone is only on while the room is
## open and only if the player allowed it. The M key always says the first word.
func _words() -> Array:
	return []

func _heard(_word: String, _source: String) -> void:
	pass

## The way in from the table. One of the names in ui_in.gd, or "" for a plain one.
func _way_in() -> String:
	return ""

## Walls inside the bounds. Return where the player ends up.
func _collide(_prev: Vector3, to: Vector2) -> Vector2:
	return to

func _title_blocked() -> bool:
	return false

## True while the room must be silent: unseen footsteps and creaks wait.
func hushed() -> bool:
	return false

## The colour of a line, so it's clear who is talking.
func _voice(_words: String) -> Color:
	return Color("e4e6e1")

func _acoustics(_bus: int) -> void:
	pass

## What else goes on in and around this place, now and then, each from where it happens. A wall in between muffles it.
##   [{"s": ["res://audio/place/door0.wav", ...], "at": [Vector3, ...], "every": [8.,20.], "db": -20., "pace": .06, "if": Callable}]
## Silent while the room is hushed, and never two of a kind at once.
func _life() -> Array:
	return []

## What may come at any moment, or not at all: scripts/rooms/fright.gd. {} for a room where nothing outside the script happens.
var fright = null
func _frights() -> Dictionary:
	return {}

var _living_next := 0.0
func _living() -> void:
	if t<1.0 or exiting>=0 or scare>=0 or t<_living_next or hushed():
		return
	_living_next = t+.1                        # ten times a second is plenty, and the list is not free
	var all := _life()
	for i in all.size():
		var q: Dictionary = all[i]
		if not _living_at.has(i):
			_living_at[i] = t+randf_range(.2,.8)*q.every[1]
		if t<_living_at[i]:
			continue
		_living_at[i] = t+randf_range(q.every[0],q.every[1])
		if q.has("if") and not q["if"].call():
			continue
		var p: float = q.get("pace",.05)
		_at(load(q.s.pick_random()),q.at.pick_random(),q.db,randf_range(1.0-p,1.0+p))

## Stop your own loops. Called once, however the room ends.
func _silence() -> void:
	pass

## The dice game's music fades on the way in and returns at the end.
func _music(_dt: float) -> void:
	if exiting>=0:
		_music_level(smoothstep(.6,LEAD_OUT,exiting))
	elif t<.5:
		_music_level(1.0-smoothstep(-LEAD,0,t))


# ---------- For a room to use ----------

func say(words: String, seconds := 0.0) -> void:
	line = words
	line_until = t+(seconds if seconds>0 else 2.2+words.length()*.05)

## What to do this very moment, for guide.gd: {"words": "Hold your breath", "key": "SHIFT", "bar": 0..1, "hot": 0..1} or {}.
func task() -> Dictionary: return {}

func said() -> String:
	return line if t<line_until and not hushed() else ""

## Call every frame while something can be used: offer("Open the door"). It shows "E  Open the door".
func offer(words: String) -> void:
	offered = words

## Something in front of his eyes has the keys for now (worker.gd: a sheet he reads).
func _paper_has(_key: int) -> bool:
	return false
func _reads() -> bool:
	return false

## Make something only a dark shape. No lamp in the room lights it, only `glimpse`.
func shadow_only(thing: Node3D) -> void:
	for part in thing.find_children("*","MeshInstance3D",true,false)+([thing] if thing is MeshInstance3D else []):
		part.layers = 2
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func leave(result) -> void:
	if exiting>=0 or closed:
		return
	exiting = 0
	crossing_out = true
	if is_instance_valid(from_table):
		from_table.finish()
	result_given = result
	prompt.hide()
	way_over.go_back(0.0)
	way_over.show()
	way_copy.show()
	_cross_sound("out")

var chest := preload("res://scripts/rooms/chest.gd").new()   # where the camera is strapped
## His neck. Upright he turns as a whole, as far as he likes. With his head hanging down, or right back, only the head turns, and a chin
## goes no further than about over the shoulder. For more he has to look up again, or take a step. Nobody's face goes round to his back.
const NECK := .87                          # to either side, 50 degrees
var trunk := 0.0                           # where his chest points
var feet_way := INF                        # while a scare has his eyes his feet keep their way (shock.gd): or whoever holds W walks right into it
var looked_to := INF                       # yaw, as the neck left it: whatever else turns him, turns all of him
var pushed := 0.0                          # how far he wanted to turn in this picture
var pushed_in := -1
func _neck() -> float:
	return NECK
## 0 upright, 1 with his head as far down (or back) as it goes.
func head_down() -> float:
	return smoothstep(.62,1.0,absf(pitch+lean))
## Where his chest and his feet point.
func chest_at() -> float:
	if looked_to==INF or head_down()<=0.0:return yaw
	var by := yaw-looked_to
	# A room that only holds him back (he sits, he lies, he is behind something) takes away what he had just turned. That moves no chest.
	return trunk if by*pushed<0.0 and absf(by)<=absf(pushed)+.0001 else trunk+by
func _turn_head(by: float) -> void:
	trunk = chest_at()
	if Engine.get_process_frames()!=pushed_in or yaw!=looked_to:pushed = 0.0
	pushed_in = Engine.get_process_frames()
	var from := yaw
	var k := head_down()
	if k<=0.0 or _neck()>=PI:
		yaw += by
		trunk = yaw
	else:
		var far := lerpf(PI,_neck(),k)
		var off := yaw-trunk
		by *= lerpf(1.0,.6,k)
		if off*by>0.0:by *= 1.0-smoothstep(far*.6,far,absf(off))      # the last bit goes hard
		var most := maxf(far,absf(off))
		off = clampf(off+by,-most,most)
		yaw = trunk+off
		pushed += yaw-from
		if absf(off)>far:trunk = yaw-signf(off)*far       # he bends down with his head already turned: the chest comes after it
	looked_to = yaw

const Look := preload("res://scripts/core/look.gd")
var controls := true                       # false: a room with keys of its own
var tempo := preload("res://scripts/rooms/tempo.gd").new(self)   # running, crouching, and the breath for it
const NECK_STIFF := 21.0                   # how stiff his nape is, radians a second
var turning_was := Vector2.ZERO            # how fast his head was going round, radians a second
## Moves and turns the player, as weight moves: gait.gd. Returns how far they went.
## Nobody may ever be held where he can go nowhere: something that fell or shut where he stands, a corner in which he is
## suddenly a little too wide. If not one of eight ways is open, he is moved to the nearest place from which there are some.
var wedged := 0.0
var way_out_of := Vector2.INF
var wedges := []                           # where it happened: tests/stranger.gd asks
func _open_ways(p: Vector2, first: Vector2, enough: int) -> int:
	var n := 0
	for k in 8:
		var by := first.rotated(TAU*k/8.0)*.05
		if bounds.has_point(p+by) and _collide(Vector3(p.x,cam.position.y,p.y),p+by).distance_to(p)>.02:
			n += 1
			if n>=enough: return n
	return n

func _work_free(p: Vector2, push: Vector2) -> void:
	if _open_ways(p,-push.normalized(),1)>0: return
	for ring in range(1,21):
		for k in 16:
			var q := p+Vector2.from_angle(TAU*k/16.0)*ring*.05
			if bounds.has_point(q) and _open_ways(q,Vector2.RIGHT,6)>=6:
				way_out_of = q
				wedges.append([snappedf(t,.1),p,q])
				return

func walk(dt: float) -> float:
	var keys := float(Input.is_key_pressed(KEY_LEFT))-float(Input.is_key_pressed(KEY_RIGHT))
	bearing.turning = lerpf(bearing.turning,keys*2.32,1-exp(-dt*(11.0 if keys!=0.0 else 16.0)))
	_turn_head(bearing.turning*dt)
	var forward := float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))-float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var side := float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A))
	steadied = tempo.careful()
	var delta: Vector2 = bearing.push(t,dt,Vector2(side,forward),tempo.speed(dt,forward>0.0,steadied),yaw if feet_way==INF else feet_way,tread)
	var prev := cam.position
	var from := Vector2(prev.x,prev.z)
	var to := _collide(prev,(from+delta).clamp(bounds.position,bounds.end))
	if way_out_of.is_finite():
		# out of where nothing can stand: nothing is in the way of that
		to = from.move_toward(way_out_of,dt*.9)
		if to.distance_to(way_out_of)<.004: way_out_of = Vector2.INF
	# Nothing in his way makes him faster than his legs. Whatever pushes him aside does it at a walk.
	if not way_out_of.is_finite():
		to = from.move_toward(to,maxf(delta.length()*1.03,dt*1.3))
	var moved := to.distance_to(from)
	wedged = wedged+dt if delta.length()>.004 and moved<delta.length()*.04 else maxf(0.0,wedged-dt*3.0)
	if wedged>.4:
		wedged = 0.0
		_work_free(from,delta)
	bearing.went(delta,to-from,dt)
	cam.position = Vector3(to.x,prev.y,to.y)
	travel += moved
	trunk = move_toward(trunk,yaw,moved*1.6)          # his feet take him round
	going = lerpf(going,moved/maxf(dt,.001),1-exp(-dt*9))
	gait = lerpf(gait,clampf(moved/maxf(dt,.001)*.44,0,1),1-exp(-dt*8))
	_tread(dt,bearing.step_length(going))
	var turn := Vector2(pitch,yaw)-last_view
	last_view = Vector2(pitch,yaw)
	sway = (sway-turn*.41).limit_length(.205)*exp(-dt*9.4)
	var motion:=_walk_motion()
	cam.position.y = eye+bearing.head(dt,going,tread,yaw,motion,steadied)-tempo.bend(dt)
	# The picture goes where the mouse goes, in the same moment and exactly as far: whatever lags behind it feels like ice underfoot.
	# His head still has weight, but only in what comes after: when it stops, it swings on by a quarter of a degree and settles.
	# The lamp, his hands and his body are what follows late.
	if t-walked_at>.12:
		nape = Vector2.ZERO
		nape_v = Vector2.ZERO
		turning_was = Vector2.ZERO
	walked_at = t
	var turns := turning_was.lerp((turn/maxf(dt,.001)).limit_length(9.0),1.0-exp(-dt*22.0))
	nape_v += (turning_was-turns)*.030
	turning_was = turns
	var left := minf(dt,.1)
	while left>.0001:
		var h := minf(left,.008)
		nape_v += (-nape*(NECK_STIFF*NECK_STIFF)-nape_v*2.0*.62*NECK_STIFF)*h
		nape = (nape+nape_v*h).limit_length(.009)
		left -= h
	var ribs: Vector3 = chest.turn(dt,t,tread,gait,going,bearing.yaw_rate,steadied,motion)
	cam.position.y += chest.drop*motion
	cam.rotation = ribs+Vector3(pitch+lean+bearing.nod+nape.x*motion,yaw+bearing.drift.x/bearing.WATCHED+nape.y*motion,bearing.roll+sway.y*.067*motion)
	var follow := (.38 if steadied else 1.0)*motion
	# The lamp is in a hand: it lags his head and swings with the arm, not with the eyes.
	torch.rotation.x = -.128+follow*(.030*sin(2*tread-.7)*gait+.009*bearing.breath+sway.x)
	torch.rotation.y = .041+follow*(.046*sin(tread-.5)*gait+.012*sin(1.23*t)+sway.y)
	return moved

## His steps, from the way he has gone. Everything that moves with them hangs on `tread`: the head sinks as the foot takes
## the weight, and that is when it is heard. If he stops with a foot in the air, it is put down, quietly.
func _tread(dt: float, length: float) -> void:
	var before := floorf(tread/PI-.75)
	if travel > tread_from:
		tread += (travel-tread_from)/length*PI
	elif going < .25:
		var left := 1.0-fposmod(tread/PI-.75,1.0)
		if left < .72 and left > .001:
			tread += minf(left*PI+.0005,dt*PI*2.6)
	tread_from = travel
	var along := fposmod(tread/PI-.75,1.0)
	if along > .45 and not tread_set:
		tread_set = true
		if going > .3 and not hushed():
			steps.cloth(self,going)
	if floorf(tread/PI-.75) > before:
		tread_set = false
		step = travel
		stride += 1
		bearing.landed()
		_stepped()
		_footfall()

## What is under this spot. A room with more than one floor answers for itself.
func ground_at(_point: Vector3) -> String:
	return ground

## How much wall there is between his ears and a sound, 0 to 1.
func behind_wall(point: Vector3) -> float:
	var a := Vector2(cam.position.x,cam.position.z)
	var b := Vector2(point.x,point.z)
	var much := 0.0
	for r: Rect2 in walls:
		if r.has_point(b) or r.has_point(a):
			continue
		for e in [[r.position,Vector2(r.end.x,r.position.y)],[Vector2(r.end.x,r.position.y),r.end],[r.end,Vector2(r.position.x,r.end.y)],[Vector2(r.position.x,r.end.y),r.position]]:
			if Geometry2D.segment_intersects_segment(a,b,e[0],e[1]) != null:
				much += .8
				break
	return minf(much,1.0)

func _give_torch() -> void:
	cam.add_child(torch)
	torch.position = Vector3(.15,-.13,-.12)
	torch.light_color = Color("fffaec")
	torch.light_volumetric_fog_energy = .13
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		torch.light_projector = preload("res://scripts/workshop.gd").reflector()
	torch.spot_range = 7.95
	torch.spot_attenuation = .96
	torch.spot_angle = 29
	torch.spot_angle_attenuation = .6
	torch.shadow_enabled = true
	torch.shadow_bias = .13
	torch.shadow_normal_bias = 1.6
	cam.add_child(shade)
	shade.omni_range = .68
	shade.light_energy = .033
	shade.position = Vector3(.06,.04,-.27)

func _lamp(p: Vector3, tone: String, reach: float, energy: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	view.add_child(light)
	light.position = p
	light.light_color = Color(tone)
	light.omni_range = reach
	light.light_energy = energy
	light.omni_attenuation = .78
	return light

func _model(asset: String, parent: Node, point := Vector3.ZERO) -> Node3D:
	var scene: PackedScene = load(asset if asset.begins_with("res://") else "res://assets/night/"+asset+".glb")
	var item := scene.instantiate() as Node3D
	parent.add_child(item)
	item.position = point
	return item

func _foley(name: String, point: Vector3, db: float) -> void:
	_at(load("res://audio/night/"+name+".wav"),point,db,randf_range(.96,1.03))

func _at(sound: AudioStream, point: Vector3, db: float, speed := 1.0) -> void:
	if sound == null or game.sfx.sfx_vol <= 0:
		return
	var player := AudioStreamPlayer3D.new()
	view.add_child(player)
	player.position = point
	player.bus = step_bus if _mine else sound_bus
	player.unit_size = 2.4
	var wall := behind_wall(point)
	player.volume_db = db+linear_to_db(game.sfx.sfx_vol)-9.0*wall
	# Air takes the top off with distance, and a wall takes nearly all of it.
	player.attenuation_filter_cutoff_hz = lerpf(lerpf(16000.0,5000.0,clampf(cam.position.distance_to(point)/14.0,0,1)),520.0,wall)
	player.attenuation_filter_db = lerpf(-12.0,-40.0,wall)
	player.stream = sound
	player.pitch_scale = speed
	player.finished.connect(player.queue_free)
	player.play()

func _close_sound(name: String, db: float) -> void:
	var p := AudioStreamPlayer.new()
	add_child(p)
	p.bus = "Fx"
	p.volume_db = linear_to_db(game.sfx.sfx_vol)+db
	p.stream = load("res://audio/night/"+name+".wav")
	p.finished.connect(p.queue_free)
	p.play()

func _footfall() -> void:
	var foot := cam.position+cam.basis.x*(.15 if stride%2==0 else -.15)
	foot.y = cam.position.y-eye+tempo.squat+.06
	_mine = true
	last_sole = steps.land(self,ground_at(foot),foot,going,barefoot)
	_mine = false
	if not barefoot:
		_boot()


## Every 3D fear: he is a heavy man in heavy boots, and he feels each step. The sound is steps.gd.
func _boot() -> void:
	var hard := (.4 if steadied else 1.0)*(.3 if mild or not game.menus.flashes_ok else 1.0)
	boot_v += .42*hard
	boot_hum = maxf(boot_hum,hard)

func _boots_off() -> void:
	if boot_given != Transform3D.IDENTITY:
		cam.transform = cam.transform*boot_given.affine_inverse()
		boot_given = Transform3D.IDENTITY

## His knees give, the weight comes down, and it shivers on in the bones for a fifth of a second.
func _boots_on(dt: float) -> void:
	var h := minf(dt,.033)
	for i in 2:
		boot_v += (-boot*310.0-boot_v*21.0)*h*.5
		boot += boot_v*h*.5
	boot_hum *= exp(-dt*11.0)
	if t-bearing.last_at > .05:
		bearing.drift *= exp(-dt*7.0)     # something else has his head now
	if scare >= 0 or exiting >= 0:
		return
	if absf(boot) < .00005 and boot_hum < .004:
		boot_given = Transform3D(Basis.IDENTITY,bearing.drift)
		cam.transform = cam.transform*boot_given
		return
	var side := 1.0 if stride%2==0 else -1.0
	var shiver := boot_hum*sin(t*170.0)
	boot_given = Transform3D(Basis.from_euler(Vector3(-boot*.30+shiver*.0016,shiver*.0005,side*boot*.16+boot_hum*sin(t*143.0)*.0012)),Vector3(side*boot*.10,-boot+shiver*.0011,0)+bearing.drift)
	cam.transform = cam.transform*boot_given

# ---------- Opening and closing ----------

## For a _build() that takes long: `await breathe()` between its parts. The window keeps answering, instead of standing still
## until Windows offers to close it. Costs one frame every 30 ms of work at most.
var _breath := 0
func breathe() -> void:
	if ahead:                          # he is still playing: one step, then the table gets a while to itself
		var took := Time.get_ticks_usec()-_step_from
		if made_in is Array: made_in.append([took/1000.,get_stack()])
		if took < 3000: return
		# The card makes its programs for whatever is new at the next picture, all at once and before it goes on. So there is a small
		# picture after every step, that nobody sees, or the first one would stand still for two seconds.
		await Card.settle()
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		for i in clampi(took/2500,2,40):
			if make_fast: break
			await get_tree().process_frame
		_step_from = Time.get_ticks_usec()
		if not make_fast: return
	if Time.get_ticks_msec()-_breath < 30:
		return
	Card.start()
	await get_tree().process_frame
	_breath = Time.get_ticks_msec()

## start(m, true): the whole room is made while he goes on playing, unseen and silent, and then waits for go_on(). (demo.gd)
var ahead := false                 # being made, or made and waiting
var make_fast := false                 # he is about to go in: finish it as fast as it will go
var made_ready := false                # made, and only waiting
var _step_from := 0
static var made_in = null            # an Array while a test wants to know how long each step takes (tests/steps_look.gd)
var whole := Vector2i.ZERO         # the view's own size, while it only draws small ones

func go_on() -> void:
	make_fast = true
	ahead = false

func _prepare_view() -> void:
	pass

## A room that was made ahead learns only now what the table looks like (picture).
func _table_known() -> void:
	pass

func _lay_way(place: int) -> void:
	way_over.setup(picture)
	way_over.arrive(0.0)
	# It must see the room through his camera filter, which reads the screen too: take a fresh copy in between.
	way_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	way_copy.visible = crossing_in
	add_child(way_copy)
	add_child(way_over)
	way_over.visible = crossing_in
	if crossing_in and _way_in()!="":
		t = -UiIn.secs(_way_in())
		table_from = t
		from_table = UiIn.new().build(self,_way_in())
		add_child(from_table)
		way_over.hide()
		way_copy.hide()
		crossed = true
	for n in [way_copy,way_over,from_table]:
		if n != null and n.get_parent() == self:
			move_child(n,place)
			place += 1

## The table stops, and what it looks like now is what the way in is made of.
func _take_over() -> void:
	previous_mode = game.process_mode
	audio_mode = game.sfx.process_mode
	old_pause = game.sfx.music.stream_paused
	mouse_before = Input.mouse_mode
	await RenderingServer.frame_post_draw
	if is_queued_for_deletion():
		return
	picture = ImageTexture.create_from_image(game.get_viewport().get_texture().get_image())
	if game.stage.visible:
		game.stage.hide()  # closes any tooltip still open over the table
		game.stage.show()
	game.sfx.process_mode = Node.PROCESS_MODE_ALWAYS
	game.process_mode = Node.PROCESS_MODE_DISABLED
	if not game.skip_menu:
		if not leave_mouse:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_cursor(false)
	t = -LEAD if crossing_in else 0.0
	original_duck = game.sfx.duck
	game.sfx.stop_whispers()

var sounds_held: Array[AudioStream] = []     # read beforehand by core/room_prep.gd, so that nothing is fetched from the disk when it is heard
var _prep: Node                     # the loading screen: only here so that it is freed with a room that never got finished
func start(m, early := false) -> void:
	game = m
	ahead = early
	_step_from = Time.get_ticks_usec()
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	ear.randomize()
	hide()
	var prep:=preload("res://scripts/core/room_prep.gd").new()
	_prep=prep
	if not early:
		await _take_over()
		if closed or is_queued_for_deletion():return
		await prep.prepare(self,picture)
		if closed or is_queued_for_deletion():return
	var surface := TextureRect.new()
	surface.size = Vector2(640,360)
	surface.mouse_filter = Control.MOUSE_FILTER_STOP  # the table underneath can't be hovered
	surface.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	surface.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(surface)
	view.own_world_3d = true
	view.audio_listener_enable_3d = true
	var width := clampi(get_viewport().get_texture().get_width(),1280,3840)
	view.size = Vector2i(width,roundi(width*9.0/16.0))
	Graphics.take(view)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	surface.texture = view.get_texture()
	picture_ = surface
	get_tree().node_added.connect(seen.hears)
	view.add_child(cam)
	cam.current = true
	cam.fov = 63
	cam.position.y = eye
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("090710")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	cam.environment = env
	lens.size = Vector2(640,360)
	lens.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var filter := ShaderMaterial.new()
	filter.shader = preload("res://scripts/hall_camera.gdshader")
	tape = game.menus.flashes_ok and game.menus.camera_filter>0
	filter.set_shader_parameter("wear",1.0 if game.menus.camera_filter==2 else 0.0)
	filter.set_shader_parameter("tape",tape)
	filter.set_shader_parameter("moving_noise",game.menus.flashes_ok)
	filter.set_shader_parameter("amount",1.0)
	lens.material = filter
	add_child(lens)
	lurker.eager = .5 if deep else 1.0
	# Nothing in there may move, and nobody sees it, until all of it stands.
	view.process_mode = Node.PROCESS_MODE_DISABLED
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if early:
		whole = view.size
		view.size = Vector2i(320,180)
		tree_exiting.connect(prep.queue_free,CONNECT_ONE_SHOT)
		await prep.fetch(self)
		if closed or is_queued_for_deletion(): return
		_step_from = Time.get_ticks_usec()
	await _build()
	if closed or is_queued_for_deletion():
		return
	if not early: view.process_mode = Node.PROCESS_MODE_INHERIT
	_sound_space()
	old_camera = preload("res://scripts/rooms/old_camera.gd").new(self)
	tempo.breath()
	if early: await breathe()
	if own_body:
		figure_below = preload("res://scripts/rooms/own_body.gd").new()
		view.add_child(figure_below)
		figure_below.build(self,own_shadow)
		if early: await breathe()
	if guided:
		finder = preload("res://scripts/rooms/guide.gd").new().build(self)
	if early: await breathe()
	_loose_things()
	if early: await breathe()
	# Whoever may turn up is made with the room, or it would stand still for a moment when he does.
	var may_come := _frights()
	if not may_come.is_empty():
		fright = preload("res://scripts/rooms/fright.gd").new(self,may_come)
		if early: await breathe()
	_part_layers()
	_build_words()
	if early:
		await breathe()
		if closed or is_queued_for_deletion(): return
	var place := get_child_count()     # the way in lies here, under the title and the veil
	if not early: _lay_way(place)
	for light in view.find_children("*","Light3D",true,false):
		light.light_cull_mask &= ~2
	glimpse.light_cull_mask = 2
	glimpse.light_energy = 0
	glimpse.omni_range = 2.4
	glimpse.light_color = Color("9fb0bd")
	glimpse.position = Vector3(.5,.35,-.2)
	cam.add_child(glimpse)
	if _title().size() == 2:
		_fear_title(_title()[0],_title()[1])
	veil.color = Color.BLACK
	veil.modulate.a = 0
	veil.size = Vector2(640,360)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	await Card.settle(20.)             # nothing is drawn before the card knows all of it
	if closed or is_queued_for_deletion(): return
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await _prepare_view()
	if early:
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		await prep.warm_slowly(self)
		made_ready = true
		while ahead and not closed: await get_tree().process_frame
		if closed or is_queued_for_deletion(): return
		ahead = false
		await _take_over()
		if closed or is_queued_for_deletion(): return
		_table_known()
		_lay_way(place)
		view.process_mode = Node.PROCESS_MODE_INHERIT
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	else:
		await prep.warm(self)
	if closed or is_queued_for_deletion():return
	show()
	if not _words().is_empty():
		game.mic.word.connect(_word_in)
		game.mic.open(_words())
	_begin()
	if fright != null: fright.begin()
	_process(0)
	if is_instance_valid(prep) and prep.pause_requested:
		var key:=InputEventKey.new()
		key.keycode=KEY_ESCAPE
		key.pressed=true
		_input(key)

## Workshop and Marco use this loop. Out of Reach owns its own input and pause path.
var room_paused:=false
var pause_sheet:ColorRect
var muted_players:Array=[]
var prior_music:=false
var previous_view_mode:int
var capture_before_pause:=false

func pause_room(value:bool):
	if room_paused==value or closed or exiting>=0:return
	room_paused=value
	if key_row != null and is_instance_valid(key_row): key_row.visible = not room_paused
	if value:
		if pause_sheet==null:
			pause_sheet=ColorRect.new()
			pause_sheet.size=Vector2(640,360)
			pause_sheet.color=Color(.012,.017,.033,.86)
			add_child(pause_sheet)
			var box:=VBoxContainer.new()
			box.position=Vector2(194,84)
			box.size=Vector2(252,140)
			box.add_theme_constant_override("separation",9)
			pause_sheet.add_child(box)
			var heading:=Label.new()
			heading.text="P A U S E D"
			heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			box.add_child(heading)
			for p in [["Resume     Esc",pause_room.bind(false)],["Leave encounter     L",_cancel_room]]:
				var b:=Button.new()
				b.focus_mode=Control.FOCUS_NONE
				b.text=p[0]
				b.pressed.connect(p[1])
				box.add_child(b)
			for b in Graphics.buttons():box.add_child(b)
			var mice := HBoxContainer.new()
			box.add_child(mice)
			for b in Look.buttons(game.menus.save_settings):
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				mice.add_child(b)
			var keys := preload("res://scripts/core/key_row.gd").new()
			pause_sheet.add_child(keys)
			keys.lay(322)
		move_child(pause_sheet,-1)
		pause_sheet.show()
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		_cursor(true)
		previous_view_mode=view.process_mode
		view.process_mode=Node.PROCESS_MODE_DISABLED
		prior_music=game.sfx.music.stream_paused
		game.sfx.music.stream_paused=true
		capture_before_pause=not _words().is_empty() and game.mic.live
		if capture_before_pause:game.mic.close()
		for child in find_children("*","",true,false):
			if (child is AudioStreamPlayer or child is AudioStreamPlayer3D) and child.playing and not child.stream_paused:
				muted_players.append(child)
				child.stream_paused=true
	else:
		pause_sheet.hide()
		view.process_mode=previous_view_mode
		game.sfx.music.stream_paused=prior_music
		for child in muted_players:
			if is_instance_valid(child):child.stream_paused=false
		muted_players.clear()
		if capture_before_pause and game.mic.allowed:game.mic.open(_words())
		_cursor(false)
		_hold_mouse()

func _cancel_room():
	capture_before_pause=false
	pause_room(false)
	leave(false)

var _frames_slow := 0.0
var _frames_since := 0.0
## Every two seconds: has the card been too slow for most of it? Then a little less resolution (core/graphics.gd).
func _watch_speed(dt: float) -> void:
	if view.size.x == 0: return
	_frames_since += dt
	if RenderingServer.viewport_get_measured_render_time_gpu(view.get_viewport_rid()) > Graphics.SLOW: _frames_slow += dt
	if _frames_since < 2.0: return
	if _frames_slow > _frames_since*.7: Graphics.watch(RenderingServer.viewport_get_measured_render_time_gpu(view.get_viewport_rid()))
	_frames_since = 0.0
	_frames_slow = 0.0

func _process(dt: float) -> void:
	if closed or not visible or game == null or room_paused:
		return
	_watch_speed(dt)
	t += dt
	_hold_mouse()
	_crossing_frame(dt)
	_subtitles(dt)
	_music(dt)
	_title_frame()
	offered = ""
	_boots_off()
	if fright != null:
		fright.before()
	_frame(dt)
	if not closed:
		_air(dt)
		if fright != null:
			fright.frame(dt)
		seen.frame(self,dt)
		old_camera.frame(dt)
		_living()
	if loose != null and not closed:
		loose.frame()
	if finder != null and not closed:
		finder.frame(dt)
	if figure_below != null and not closed:
		figure_below.frame(self,dt)
	_boots_on(dt)
	if not closed:
		tempo.frame(dt,_walk_motion())
		if not Look.told: _tell_keys(dt)
		_prompt_frame(dt)

## The first time he may walk in a 3D room of the full game: which keys there are. Once, and never again. (The demo does it itself.)
var key_row: Control
var keys_for := 0.0
func _tell_keys(dt: float) -> void:
	if not controls or preload("res://scripts/demo.gd").on():
		return
	if keys_for==0.0 and (t<controls_at+.6 or t-walked_at>.2 or scare>=0 or exiting>=0 or hushed()):
		return
	if key_row==null:
		key_row = preload("res://scripts/core/key_row.gd").new()
		add_child(key_row)
		key_row.lay()
	keys_for += dt
	key_row.modulate.a = smoothstep(0.0,.5,keys_for)*(1.0-smoothstep(7.2,8.0,keys_for))*(0.0 if _reads() else 1.0)
	if keys_for>8.0 or exiting>=0 or scare>=0:
		key_row.queue_free()
		Look.told = true
		game.menus.save_settings()

func _input(e: InputEvent) -> void:
	if closed or not visible:
		return
	if room_paused:
		if e is InputEventKey:
			get_viewport().set_input_as_handled()
			if e.pressed and not e.echo:
				if e.keycode in [KEY_ESCAPE,KEY_P]:pause_room(false)
				elif e.keycode==KEY_L:_cancel_room()
		return
	if e is InputEventMouseMotion and t>controls_at and exiting < 0 and scare<0:
		var by: Vector2 = Look.by(e)
		pitch = clampf(pitch-by.y,-1.1,1.1)
		_turn_head(-by.x)
		_looked(e.screen_relative)
	var click: bool = e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT
	if not click and not e is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if not e.pressed or e.is_echo() or exiting>=0:
		return
	var key: int = KEY_E if click else e.keycode
	if key in [KEY_ESCAPE,KEY_P]:
		pause_room(true)
	elif scare>=0:
		return
	elif key == KEY_V:
		tape = not tape
		lens.material.set_shader_parameter("tape",tape)
	elif key == KEY_M and not _words().is_empty():
		game.mic.press(_words()[0])
	elif t>=controls_at:
		if key==KEY_H and finder != null:
			finder.ask()
		if key==KEY_E and loose != null and loose.press():
			return
		if _paper_has(key):
			return
		_press(key)
	elif key == KEY_E and not click:
		_skip()

func _exit_tree() -> void:
	if game == null:
		return
	_silence()
	var all := AudioServer.get_bus_index("Fx")
	if all>=0 and AudioServer.get_bus_effect_count(all)>0: AudioServer.set_bus_effect_enabled(all,0,true)
	if not sound_bus.is_empty():
		var idx := AudioServer.get_bus_index(sound_bus)
		if idx > 0:
			AudioServer.remove_bus(idx)
		idx = AudioServer.get_bus_index(step_bus)
		if idx > 0:
			AudioServer.remove_bus(idx)
	if is_instance_valid(game) and not closed and picture != null:
		_give_back()

func _word_in(word: String, _sure: float, source: String) -> void:
	if not closed and not room_paused and exiting<0:
		_heard(word,source)

func _give_back() -> void:
	if not _words().is_empty():
		game.mic.close()
		if game.mic.word.is_connected(_word_in):
			game.mic.word.disconnect(_word_in)
	game.sfx.process_mode = audio_mode
	game.process_mode = previous_mode
	game.sfx.music.stream_paused = old_pause
	game.sfx.duck = original_duck
	game.sfx.apply_volume()
	Input.mouse_mode = mouse_before
	_cursor(true)

func _finish(result) -> void:
	if closed:
		return
	closed = true
	hide()
	_give_back()
	done.emit(result)
	queue_free()

## Two pieces that lie in one plane flicker against each other. Every material gets a size of its own, less than a millimetre apart.
func _part_layers() -> void:
	var rank := {}
	for q in view.find_children("*","MeshInstance3D",true,false):
		if q.mesh == null or q.skin != null or q.get_child_count()>0 or q.has_meta("baked"):
			continue
		var m: Material = q.get_active_material(0) if q.mesh.get_surface_count()==1 else null
		if m == null:
			continue
		var b: AABB = q.mesh.get_aabb()
		if b.size[b.size.max_axis_index()]<.35 or b.size[b.size.min_axis_index()]<.0005:
			continue
		var id := str(m.albedo_color)+str(m.albedo_texture) if m is BaseMaterial3D else str(m.get_instance_id())
		if not rank.has(id):
			rank[id] = rank.size()%8+1
		var f := Vector3.ONE
		for k in 3:
			f[k] = 1.0+.0004*rank[id]/b.size[k]
		q.transform = q.transform*Transform3D(Basis.from_scale(f),b.get_center()*(Vector3.ONE-f))

func _sound_space() -> void:
	sound_bus = "NightRoom"+str(get_instance_id())
	AudioServer.add_bus()
	var idx := AudioServer.bus_count-1
	AudioServer.set_bus_name(idx,sound_bus)
	AudioServer.set_bus_send(idx,"Fx")
	_acoustics(idx)
	# He hears his own boots from below, dull, and then the room carries them off. The tail is short, wide and dark, so it is gone
	# before the next one lands and never lies over anything that matters.
	step_bus = "OwnFeet"+str(get_instance_id())
	AudioServer.add_bus()
	idx = AudioServer.bus_count-1
	AudioServer.set_bus_name(idx,step_bus)
	AudioServer.set_bus_send(idx,"Fx")
	AudioServer.set_bus_volume_db(idx,OWN)
	var dull := AudioEffectLowPassFilter.new()
	dull.cutoff_hz = 2300.0
	dull.resonance = .35
	AudioServer.add_bus_effect(idx,dull)
	var off := AudioEffectReverb.new()
	off.room_size = .46
	off.damping = .86
	off.spread = 1.0
	off.predelay_msec = 34.0
	off.predelay_feedback = 0.0
	off.hipass = .12
	off.dry = .74
	off.wet = .20
	AudioServer.add_bus_effect(idx,off)
	own_echo = off
	var listener := AudioListener3D.new()
	cam.add_child(listener)
	listener.make_current()

## Out of doors nothing comes back: there are no walls. A step is dry and close and gone. 1 under the sky, 0 between walls.
## A room that has both says where he is.
var own_echo: AudioEffectReverb
var open_ := -1.0
var room_echo := []                        # [reverb of the room, how wet it is indoors]
func open_air() -> float:
	return 1.0 if ground_at(cam.position) in ["grass","gravel","snow"] else 0.0

func _air(dt: float) -> void:
	if own_echo==null: return
	# The dice game's own empty hall (audio.gd, it grows as Pip gets darker) stays in the dice game. A place sounds like the place.
	var all := AudioServer.get_bus_index("Fx")
	if all>=0 and AudioServer.get_bus_effect_count(all)>0 and AudioServer.is_bus_effect_enabled(all,0): AudioServer.set_bus_effect_enabled(all,0,false)
	var to := open_air()
	if open_<0.0:
		open_ = to
		var bus := AudioServer.get_bus_index(sound_bus)
		for i in AudioServer.get_bus_effect_count(bus) if bus>=0 else 0:
			var e := AudioServer.get_bus_effect(bus,i)
			if e is AudioEffectReverb: room_echo.append([e,e.wet])
	var was := open_
	open_ = move_toward(open_,to,dt*2.5)
	own_echo.wet = .20*(1.0-open_)
	own_echo.dry = lerpf(.74,.92,open_)
	if open_>0.0 or was>0.0:
		for q in room_echo:q[0].wet = q[1]*(1.0-open_)

func _music_level(u: float) -> void:
	var music = game.sfx.music
	if u>0.0 and not old_pause and music.stream_paused:
		music.stream_paused = false
	game.sfx.duck = original_duck*u*u
	game.sfx.apply_volume()
	if u<=0.0 and not music.stream_paused:
		music.stream_paused = true

func _walk_motion() -> float:
	if mild or not game.menus.flashes_ok:return 0.
	return clampf(game.menus.bodycam.get("shake",1.),0.,1.)

func _expose(gain: float, dt: float) -> void:
	exposure = lerpf(exposure,gain,1.0-exp(-dt*(2.2 if gain>exposure else 5.0)))
	lens.material.set_shader_parameter("gain",exposure)
	lens.material.set_shader_parameter("lag",sway*.018*_walk_motion())

## The mouse is how you look around, and no cursor is ever shown in here. If another window of the
## game has the keyboard, or Alt+Tab let the mouse go, take both back.
func _hold_mouse() -> void:
	if game.skip_menu:
		return
	if not Array(DisplayServer.get_window_list()).any(func(id): return DisplayServer.window_is_focused(id)):
		return  # the player is in another program: leave their mouse alone
	if not get_window().has_focus():
		get_window().grab_focus()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not leave_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _cursor(shown: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if shown:
		game.cursor_key = ""
		game.update_cursor()
	else:
		var none := ImageTexture.create_from_image(Image.create(8,8,false,Image.FORMAT_RGBA8))
		for shape in [Input.CURSOR_ARROW,Input.CURSOR_POINTING_HAND]:
			Input.set_custom_mouse_cursor(none,shape)


# ---------- Words ----------

func _build_words() -> void:
	caption.hide()
	add_child(caption)
	speech_style.bg_color = Color(.025,.027,.035,.82)
	speech_style.set_border_width_all(1)
	speech_style.set_corner_radius_all(3)
	speech.add_theme_stylebox_override("panel",speech_style)
	var quiet: StyleBoxFlat = speech_style.duplicate()
	quiet.border_color = Color("e4e6e1",.22)
	prompt.add_theme_stylebox_override("panel",quiet)
	var font := FontVariation.new()
	font.base_font = preload("res://assets/fonts/DroidSerif-Regular.ttf")
	font.spacing_glyph = 1
	for pair in [[speech,spoken,17],[prompt,prompt_text,13]]:
		pair[0].mouse_filter = Control.MOUSE_FILTER_IGNORE
		pair[0].modulate.a = 0
		add_child(pair[0])
		pair[0].add_child(pair[1])
		pair[1].add_theme_font_override("font",font)
		pair[1].add_theme_font_size_override("font_size",pair[2])
		pair[1].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pair[1].vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_text.add_theme_color_override("font_color",Color("cfcdc4"))
	spoken.scale.x = .74

## One boxed line at the bottom. Each line fades before the next one starts.
func _subtitles(dt: float) -> void:
	var words := ""
	if exiting<0:
		words = caption.text if caption.text != "" else said()
	if last_words != words:
		last_words = words
		words_since = t
	var stay := maxf(3.5,1.6+last_words.length()*.075)
	var fresh := last_words != "" and t-words_since<stay
	if spoken.text != last_words and last_words != "" and speech.modulate.a<=0.0:
		spoken.text = last_words
		var tone := _voice(last_words)
		spoken.add_theme_color_override("font_color",tone)
		speech_style.border_color = Color(tone,.5)
		var wide: float = spoken.get_theme_font("font").get_string_size(last_words,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
		spoken.size = Vector2(wide+12,28)
		speech.size = Vector2(spoken.size.x*spoken.scale.x+28,32)
		speech.position = Vector2(320-speech.size.x*.5,316)
		spoken.position = Vector2(14,2)
	var showing := fresh and spoken.text == last_words
	speech.modulate.a = move_toward(speech.modulate.a,1.0 if showing else 0.0,dt/(.35 if showing else .28))

func _prompt_frame(dt: float) -> void:
	var on := offered != "" and scare<0 and exiting<0
	if on and prompt_text.text != "E    "+offered:
		prompt_text.text = "E    "+offered
		var wide: float = prompt_text.get_theme_font("font").get_string_size(prompt_text.text,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		prompt.size = Vector2(wide+24,23)
		prompt_text.size = prompt.size
		prompt.position = Vector2(320-prompt.size.x*.5,287)
	prompt.modulate.a = move_toward(prompt.modulate.a,1.0 if on else 0.0,dt/.2)

func _fear_title(term: String, meaning: String) -> void:
	# Story variants can omit the title. Only allocate nodes the room will own.
	fear_card = Control.new()
	title_rule = ColorRect.new()
	title_meaning = Label.new()
	fear_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fear_card)
	# The room sinks into the dark behind the name.
	var dusk := TextureRect.new()
	var fall := GradientTexture2D.new()
	fall.gradient = Gradient.new()
	fall.gradient.colors = PackedColorArray([Color(0,0,0,.8),Color(0,0,0,0)])
	fall.fill = GradientTexture2D.FILL_RADIAL
	fall.fill_from = Vector2(.5,.5)
	fall.fill_to = Vector2(1,.5)
	dusk.texture = fall
	dusk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dusk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dusk.position = Vector2(-30,20)
	dusk.size = Vector2(700,240)
	fear_card.add_child(dusk)
	var font := FontVariation.new()
	font.base_font = preload("res://assets/fonts/DroidSerif-Bold.ttf")
	var narrow := .46
	var gap := 6.0
	var hand := RandomNumberGenerator.new()
	hand.seed = hash(term)  # the same small faults every time
	var widths := []
	var total := -gap
	for letter in term.to_upper():
		var w := font.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,84).x*narrow
		widths.append(w)
		total += w+gap
	var fit := minf(1.0,540.0/total)
	var x := 320.0-total*fit*.5
	for i in term.length():
		var line := Label.new()
		line.text = term.to_upper()[i]
		line.add_theme_font_override("font",font)
		line.add_theme_font_size_override("font_size",84)
		line.add_theme_color_override("font_color",Color("b8261b"))
		var worn := ShaderMaterial.new()
		worn.shader = preload("res://scripts/hall_title.gdshader")
		worn.set_shader_parameter("seed",float(i)+hand.randf())
		line.material = worn
		# Not quite level, not quite the same height. You notice it before you can say why.
		line.scale = Vector2(narrow*fit,hand.randf_range(.97,1.05))
		line.rotation = hand.randf_range(-.012,.012)
		line.position = Vector2(x,76+hand.randf_range(-1.5,2.0))
		fear_card.add_child(line)
		title_letters.append([line,x])
		x += (widths[i]+gap)*fit
	title_rule.color = Color("b8261b",.5)
	title_rule.position.y = 188
	title_rule.size.y = 1
	fear_card.add_child(title_rule)
	var small := FontVariation.new()
	small.base_font = preload("res://assets/fonts/DroidSerif-Regular.ttf")
	small.spacing_glyph = 5
	title_meaning.text = meaning.to_lower()
	title_meaning.add_theme_font_override("font",small)
	title_meaning.add_theme_font_size_override("font_size",18)
	title_meaning.add_theme_color_override("font_color",Color("cfcdc4"))
	title_meaning.add_theme_color_override("font_shadow_color",Color(0,0,0,.7))
	title_meaning.add_theme_constant_override("shadow_outline_size",5)
	title_meaning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_meaning.scale.x = .62
	title_meaning.size.x = 640/.62
	title_meaning.position.y = 195
	fear_card.add_child(title_meaning)

func _title_frame() -> void:
	if fear_card == null:return
	var now := t-title_in
	fear_card.modulate.a = smoothstep(0.0,.2,now)*(1.0-smoothstep(title_out-title_in,title_out-title_in+1.1,now)) if exiting < 0 and scare < 0 else 0.0
	if _title_blocked():
		title_yield = move_toward(title_yield,0.0,get_process_delta_time()/.35)
	fear_card.modulate.a *= title_yield
	if fear_card.modulate.a <= 0.0:
		return
	var drift := 1.0+.011*now
	for i in title_letters.size():
		# The middle letters surface first, the outer ones last.
		var late := absf(i-(title_letters.size()-1)*.5)*.085
		title_letters[i][0].modulate.a = smoothstep(late,late+.8,now)
		title_letters[i][0].position.x = 320.0+(title_letters[i][1]-320.0)*drift
	title_rule.size.x = 150.0*smoothstep(.7,1.8,now)
	title_rule.position.x = 320.0-title_rule.size.x*.5
	title_meaning.modulate.a = smoothstep(1.1,1.9,now)


# ---------- The way in and out ----------

var _unseen := 0
func _crossing_frame(dt: float) -> void:
	if is_instance_valid(from_table) and not from_table.over:
		from_table.frame(t-table_from)
		# Until it opens nobody sees the room: a picture now and then is enough, and the table moves smoothly on a slow card too.
		if from_table.kind in ["eyes","needles"]:
			var near: bool = t-table_from > UiIn.secs(from_table.kind)-.4
			_unseen = 0 if near else (_unseen+1)%12
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if near else (SubViewport.UPDATE_ONCE if _unseen == 1 else SubViewport.UPDATE_DISABLED)
	if not way_over.visible:
		return
	if not crossing_out and not crossed and t >= -LEAD:
		crossed = true
		_cross_sound("in")
	if crossing_out:
		exiting += dt
		if way_over.go_back(exiting):
			_finish(result_given)
	elif way_over.arrive(t+LEAD):
		way_over.hide()
		way_copy.hide()

func _cross_sound(way: String) -> void:
	var path := "res://audio/cross_"+way+".wav"
	if game.sfx.sfx_vol <= 0 or not ResourceLoader.exists(path):
		return
	if crossing_sound.get_parent() == null:
		crossing_sound.bus = "Fx"
		add_child(crossing_sound)
	crossing_sound.stream = load(path)
	crossing_sound.volume_db = linear_to_db(game.sfx.sfx_vol)-9.0
	crossing_sound.play()
