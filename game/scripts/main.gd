extends Control
## Lucky Little Dice, version 1: the core dice game with Pip as a guide.

const R := preload("res://scripts/rules.gd")
const Pantry=preload("res://scripts/core/pantry.gd")
const A := preload("res://scripts/art.gd")
const SfxScript := preload("res://scripts/audio.gd")
const L := preload("res://scripts/lore.gd")
const MenusScript := preload("res://scripts/menus.gd")
const TourScript := preload("res://scripts/tour.gd")
const MemoryScript := preload("res://scripts/memory.gd")
const EndingsScript := preload("res://scripts/endings.gd")
const SmackScript := preload("res://scripts/smack.gd")
const PowersScript := preload("res://scripts/powers.gd")
const Cur := preload("res://scripts/cursor.gd")
const RealArt := preload("res://scripts/real_art.gd")
const Horror := preload("res://scripts/horror.gd")
const MetaScript := preload("res://scripts/meta.gd")
const U := preload("res://scripts/uncanny_art.gd")
const PIP_PINK := Color("f7a8c4")
const SaveFile := preload("res://scripts/save_file.gd")
var save_path := ""  # nothing is saved until a file has been opened (start_file)
var skip_menu := false  # tests start straight in the game
var text_speed := 45.0  # letters per second (Settings)
var menus
var tour: CanvasLayer  # Story Tour (developer only)
var events
var memory: Control  # the Maker's memories (play as June's father)
var endings  # endings.gd
var smack  # smack.gd: Pip fixes your dice
var powers  # powers.gd: friend powers
var hiccup  # hiccup.gd: Pip's little slips
var flashes  # flashes.gd: split-second pictures, and the music draining when you go still
var follower  # follower.gd: something at the edge of the screen
var props  # props.gd: the pencil, the cup and the photo
var anim  # anim.gd: the cute animation, gone wrong (Part 2l)
var arc  # arc.gd: the eleven stages (Part 2m)
var tapes  # tapes.gd: June's memos and the Maker's voice notes (Part 2n)
var june_version  # june_version.gd: the game she made
var voice  # voice.gd: real recordings, degraded by the arc stage
var friends  # friends.gd: the Five's little stories, and how Pip ends each one
var friendship:=preload("res://scripts/core/friendship.gd").new()
var collapse:=preload("res://scripts/core/collapse.gd").new()
var puppet  # puppet.gd: Pip takes your hand
var product  # product.gd: you are the product
var pip_photo_cache := {}
var ambience  # ambience.gd: real sounds, out of nowhere
var pokes: Array = []  # when Pip was poked (too many, too fast: she snaps)
var unwind_heard := false
var knocker  # knock.gd: someone knocks, in your room
var morph  # pip_morph.gd: Pip tears its old face off when it changes
var spiral  # spiral.gd: the loss spiral, the grime on the wall, the glitch before a new stage
var sidebar  # sidebar.gd: the side panel is alive (and later, real)
var staring := false  # flashes.gd: everyone has stopped and is looking at you
var treat := {"hands": 0, "rolls": 0, "goal": 1.0}  # treats bought for the next round
var round_rolls := 3
var rolled := 0  # rolls made this hand. Powers can add rolls, so what is left doesn't tell you.
var sel_charm := ""  # the charm you clicked (to sell it)
var last_rolled: Array = []

var INK := Color("3d2a40")
var PINK := Color("e05a87")
var MINT := Color("5fb79b")
var PANEL := Color("fff9f2")
var LINE := Color("ead7c5")
var SOFT := Color("7a6478")

var FRIENDS := [
	{"n": "Bo", "c": Color("9fe1cb"), "say": "Slow and steady."},
	{"n": "Tilly", "c": Color("fac775"), "say": "Leave it to me!"},
	{"n": "Mags", "c": Color("b5d4f4"), "say": "In order, everyone!"},
	{"n": "Biscuit", "c": Color("f5c4b3"), "say": "Woof?!"},
	{"n": "Nib", "c": Color("cecbf6"), "say": "...h-hi."},
]

var LINES := {
	"start": ["Yay, you're here! Let's roll!", "Hi hi! The gang missed you!", "Ready? Ready! Roll!"],
	"good": ["WOW! Look at that!", "You're so good at this!", "Again! Again!", "The gang is so proud!"],
	"meh": ["That's okay! Next one!", "Hehe, the dice are sleepy.", "Ooh, close-ish!"],
	"win": ["We did it!! Shop time!", "Pick something nice for YOU!"],
	"lose": ["Aww... one more? Please?", "That's okay! One more run! Just one!", "Don't go yet! One more?"],
	# So close (asked for by the user on 2026-12-23): as loud as somebody who has been watching the whole time
	"nearly": ["AHHH! Almost! ALMOST!", "Ahhh! Almost, almost!", "NO NO NO! It was RIGHT THERE! Almost!"],
	"reroll": ["Again? It's %d now! Hehe. I can do this all day!", "%d coins. ...What are you looking for?"],
	"ate": ["It ate %s! Nom! It was still in the wrapper!", "Bye bye, %s! ...It chewed for a long time.", "%s is gone! The box says thank you!"],
	"ate_still": ["It ate that one too. ...It didn't do anything. You were just supposed to keep it."],
	"nearly_five": ["AHHH! Almost FIVE! Almost!", "Ahhh! Almost, almost! ONE die!", "FOUR! So close! Ahhh, ALMOST!"],
	"round": ["Round %d! Bigger number, bigger fun!", "Ooh, round %d! You've got this!"],
}

# Saved between sessions
var runs := 0
var clock := preload("res://scripts/core/story_clock.gd").new()
var campaign := preload("res://scripts/core/campaign.gd").new()
var builds:=preload("res://scripts/core/builds.gd").new()
var reroll_button:Button
var best := 0
var tut := 0
var seen_shop := false

# The current run
var round_n := 1
var coins := 4
var played_hands := 0
var marble := false                 # Marble: the first hand of this round scores more
var charms: Array = []
var momentum := 0
const Lucky := preload("res://scripts/core/lucky.gd")
var grown := {}  # what charms gather during a run: sock, hungry, window (mult) and raffle (this round's number)
var luck := RandomNumberGenerator.new()  # every "1 in N" of the table (core/lucky.gd)
var wishing := false  # Dandelion: every chance twice as likely this round
var freed := 0  # rolls that cost nothing in this hand (Do-Over)
var dice: Array = []
var target := 0
var score := 0
var hands := 4
var rolls := 3
var held: Array = [false, false, false, false, false]
var cur: Array = [-1, -1, -1, -1, -1]
var phase := "play"
var shop: Array = []
var pending := ""
var busy := false
var last_text := ""
var levels := {}  # combo -> times scored this run (combos grow with practice)
var help_vals := {}
var uncanny: Array = []  # this run's quiet wrongness (see lore.gd)
var dev_force := ""  # developer panel: force one effect every run
var left_midrun := false  # saved: the player quit to the menu in the middle of a run
var cursor_key := ""  # what the cursor looks like right now (only redraw when it changes)
# Horror state (see horror.gd)
var hz = Horror.new()
var meta  # meta.gd
var glow := 100.0
var glow_back: ColorRect
const GLOW_W := 100.0
var glow_fill: ColorRect
var halo: TextureRect
var sleepy: Array = [false, false, false, false, false]
var z_lbls: Array = []
var name_lbls: Array = []
var sleep_t := 25.0
var flash_t := 8.0
var rr: Array = [0, 0, 0, 0, 0]  # re-rolls of each friend this hand
var sixth_die: TextureRect
var scared_this_run := false
var away_text := ""
var quit_ctx: Dictionary = {}
var killed := false

# Nodes
var px_font: Font
var sfx
var stage: Control
var round_lbl: Label
var run_lbl: Label
var meter_fill: ColorRect
const METER_W := 172.0
var goal_lbl: Label
var hand_icons: Array = []
var roll_icons: Array = []
var coin_lbl: Label
var icon_tex := {}
var pip_rect: TextureRect
var pip_tex := {}
var pip_expr := "happy"
var near_miss := false  # this run ended a few points short
var bubble_lbl: Label
var friend_lbl: Label
var die_rects: Array = []
var die_tags: Array = []
var kept_lbls: Array = []
var faces_lbls: Array = []
var friend_icons: Array = []
var sticker_cursor: TextureRect
var cursor_grab
var charms_panel: PanelContainer
var anim_lock := false
var friend_hop: Array = [0.0, 0.0, 0.0, 0.0, 0.0]
var die_cache := {}
var preview_lbl: Label
var album := preload("res://scripts/album.gd").new()
var notebook := preload("res://scripts/notebook.gd").new()
var throw_id := 0
var die_motion := {}
var die_shadows := []
var die_interest := [0.0, 0.0, 0.0, 0.0, 0.0]
var posing := [false, false, false, false, false]
# Bo sways, Tilly skips, Mags pauses, Biscuit springs twice, Nib rocks on a corner.
const DIE_BEATS := [3.8, 2.7, 4.6, 3.25, 3.55]
const DIE_LIFT := [2.1, 4.6, 1.8, 5.4, 2.8]
var seat := preload("res://scripts/seat.gd").new()
var fears  # fears/director.gd: what the 3D rooms do to the dice
var mic  # voice_input/microphone.gd
var hush := 1.0  # below 1: the music goes away (dares.gd, sealed_box.gd, cups.gd)
var box  # sealed_box.gd: the box you shouldn't open
var dares  # dares.gd: Pip dares you
var cups  # cups.gd: three cups and a coin, in the shop
var offer  # marco_offer.gd: Pip proposes Marco Polo
var roll_btn: Button
var score_btn: Button
var keys_lbl: Label
var combos_btn: Button
var charms_title: Label
var charms_box: VBoxContainer
var shop_panel: PanelContainer
var shop_row: GridContainer
var over_panel: PanelContainer
var over_lbl: Label
var help_panel: PanelContainer
var hint_btn: Button = null
var t_time := 0.0
var blink_t := 3.0
var type_chars := 0.0
var type_wait := 0.0    # Pip is silent in the middle of a line (beats.gd)
var pauses := {}
var touch
var alive
var friend_acts
const Beats := preload("res://scripts/beats.gd")
var pip_base_y := 14.0


func _ready() -> void:
	preload("res://scripts/core/ready_programs.gd").lay_out()
	randomize()
	_build_theme()
	sfx = SfxScript.new()
	add_child(sfx)
	for k in ["normal", "blink", "happy", "worried", "blank", "sad"]:
		pip_tex[k] = A.pip(k)
	_build_ui()
	meta = MetaScript.new()
	meta.m = self
	add_child(meta)
	menus = MenusScript.new()
	menus.m = self
	add_child(menus)
	memory = MemoryScript.new()
	memory.m = self
	add_child(memory)
	hiccup = preload("res://scripts/hiccup.gd").new()
	hiccup.m = self
	add_child(hiccup)
	flashes = preload("res://scripts/flashes.gd").new()
	flashes.m = self
	add_child(flashes)
	flashes.build()
	follower = preload("res://scripts/follower.gd").new()
	follower.m = self
	add_child(follower)
	follower.build()
	props = preload("res://scripts/props.gd").new()
	props.m = self
	add_child(props)
	props.build()
	anim = preload("res://scripts/anim.gd").new()
	add_child(anim)
	anim.build(self)
	tapes = preload("res://scripts/tapes.gd").new()
	tapes.m = self
	add_child(tapes)
	june_version = preload("res://scripts/june_version.gd").new()
	add_child(june_version)
	june_version.build(self)
	voice = preload("res://scripts/voice.gd").new()
	voice.m = self
	add_child(voice)
	arc = preload("res://scripts/arc.gd").new()
	add_child(arc)
	friends = preload("res://scripts/friends.gd").new()
	friends.m = self
	add_child(friends)
	puppet = preload("res://scripts/puppet.gd").new()
	puppet.m = self
	add_child(puppet)
	product = preload("res://scripts/product.gd").new()
	product.m = self
	add_child(product)
	sidebar = preload("res://scripts/sidebar.gd").new()
	sidebar.m = self
	add_child(sidebar)
	morph = preload("res://scripts/pip_morph.gd").new()
	morph.m = self
	add_child(morph)
	spiral = preload("res://scripts/spiral.gd").new()
	spiral.m = self
	add_child(spiral)
	knocker = preload("res://scripts/knock.gd").new()
	knocker.m = self
	add_child(knocker)
	ambience = preload("res://scripts/ambience.gd").new()
	ambience.m = self
	add_child(ambience)
	arc.build(self)
	powers = PowersScript.new()
	powers.m = self
	add_child(powers)
	powers.build()
	smack = SmackScript.new()
	smack.m = self
	add_child(smack)
	fears = preload("res://scripts/fears/director.gd").new()
	fears.m = self
	add_child(fears)
	fears.build()
	mic = preload("res://scripts/voice_input/microphone.gd").new()
	add_child(mic)
	if Demo.on():
		demo = Demo.new()
		add_child(demo)
		demo.start(self)
	offer = preload("res://scripts/marco_offer.gd").new()
	offer.m = self
	stage.add_child(offer)
	box = preload("res://scripts/sealed_box.gd").new()
	box.m = self
	stage.add_child(box)
	dares = preload("res://scripts/dares.gd").new()
	dares.m = self
	stage.add_child(dares)
	cups = preload("res://scripts/cups.gd").new()
	cups.m = self
	stage.add_child(cups)
	endings = EndingsScript.new()
	endings.m = self
	add_child(endings)
	tour = TourScript.new()
	tour.m = self
	add_child(tour)
	events = preload("res://scripts/events/events.gd").new()  # the big sequences
	events.m = self
	add_child(events)
	touch = preload("res://scripts/pip_touch.gd").new()  # what Pip does when you click on Pip
	touch.m = self
	cursor_grab = preload("res://scripts/cursor_grab.gd").new()  # Pip takes your cursor
	cursor_grab.m = self
	add_child(cursor_grab)
	add_child(touch)
	alive = preload("res://scripts/pip_alive.gd").new()  # the moving face of every Pip after the drawn one
	alive.m = self
	add_child(alive)
	friend_acts = preload("res://scripts/friend_acts.gd").new()  # how the friends move when somebody is missing
	friend_acts.m = self
	add_child(friend_acts)
	add_child(campaign)
	campaign.setup(self)
	campaign.begin()
	meta.set_game_icon()  # Pip instead of the Godot logo
	get_tree().auto_accept_quit = false  # so Pip can ask once (see meta.gd); the second click always closes
	menus.load_settings(not skip_menu)
	if not skip_menu: preload("res://scripts/core/first_light.gd").strike(self)
	menus.use_mic_settings()
	get_tree().root.size_changed.connect(update_cursor)
	if get_viewport() == get_tree().root:
		get_tree().root.size_changed.connect(_fit_window)
		_fit_window()
	update_cursor()
	if skip_menu:
		_load()
		new_run()
	else:
		menus.show_warning()  # content warning first; it then opens the title screen


func _fit_window() -> void:
	var win := get_tree().root
	if win.size.y <= 0 or win.size.x <= 0:
		return
	# Fill the client area around 16:9, including the space lost to the taskbar.
	# Keep the board proportional on ultrawide, portrait and narrow windows.
	var ratio := float(win.size.x) / win.size.y / (640.0 / 360.0)
	var fit := Window.CONTENT_SCALE_ASPECT_IGNORE if absf(ratio - 1.0) <= 0.12 else Window.CONTENT_SCALE_ASPECT_KEEP
	if win.content_scale_aspect != fit:
		win.content_scale_aspect = fit


## Open a save file from the title screen and start a run.
func start_file(path: String) -> void:
	meta.reset_ui()
	dive_armed=false
	dive_seen=false
	dive_wait=0.
	clock.session_run=-1
	save_path = path
	pokes.clear()
	touch.stop()
	alive.preview = {}
	unwind_heard = false
	friends.queue.clear()
	arc.false_normal = 0.0
	meta.rep_count = 0
	meta.rep_next = 0.0
	hz = Horror.new()
	runs = 0
	best = 0
	tut = 0
	seen_shop = false
	left_midrun = false
	killed = false
	quit_ctx = {}
	_load()
	sfx.set_morph(1.0 - pow(0.96, int(hz.answers.get("morph", 0))))
	# Pip remembers other files. A brand-new file after erasing others starts a little further in.
	if runs == 0 and not hz.answers.has("story"):
		hz.answers["story"] = minf(5.0, float(meta.G.get("total_runs", 0)) / 4.0)
	elif not hz.answers.has("story"):
		hz.answers["story"] = maxf(0.0, (best - 4) / 4.0)  # a file from before the story clock: credit its best run
	if demo and demo.finished():
		left_midrun = false  # demo.gd comes_back() does the talking
		killed = false
	# Away: Pip notices real breaks between sessions, and breaks calm the distortion.
	away_text = ""
	var away_moves := 0
	if hz.last_unix > 0:
		var gap: int = int(Time.get_unix_time_from_system()) - int(hz.last_unix)
		if gap > 6 * 3600:
			hz.add(-1.5)
			away_text = "a whole week" if gap > 6 * 86400 else ("%d days" % (gap / 86400) if gap > 2 * 86400 else ("a whole day" if gap > 86400 else "a long time"))
		if gap > 3600:
			hz.answers["breaks"] = int(hz.answers.get("breaks", 0)) + 1  # a real break (counts toward the true ending)
		# While the game was closed, things on the table moved. Leaving doesn't stop it.
		if gap > 600:
			away_moves = 3 if gap > 86400 else (2 if gap > 3 * 3600 else 1)
	# Put the Dice Down: Pip is asleep on this file. Visit, or wake Pip up.
	if hz.answers.get("ended", "") == "away":
		if not await endings.visit():
			return
	# RUNS YOU DIDN'T PLAY (phase 4): while you were away, a run happened anyway. A big moment.
	if (campaign.story or not campaign.enabled) and not left_midrun and away_moves > 0 and L.phase_of(srun()) >= 4 and randf() < 0.4 \
			and Time.get_unix_time_from_system() - float(hz.answers.get("big_at", 0.0)) >= 2700.0:
		flashes.ghost_run()
	var returning := left_midrun and runs > 0
	new_run(not returning, returning)
	arc.on_open_file()
	if not returning and not meta.speaking and tut < 0 and played_runs() > 1:
		var scars: int = int(hz.answers.get("losses", 0)) + 2 * morph.wounds()
		if scars > 0 and not scene():
			say("You picked this one again. Even after everything?" if scars >= 6 else "Oh. You kept my place.", "normal")
	for k in away_moves:
		props.nudge("dev")
	# While you were away, one of them was swapped. Nothing says so.
	if not returning and away_moves > 0 and L.phase_of(srun()) >= 3:
		var can := []
		for i in 5:
			if not hz.gone(i) and not hz.replaced[i]:
				can.append(i)
		if not can.is_empty():
			hz.replaced[can.pick_random()] = true
			_rebuild_faces()
			_save()


## Returning mid-run restarts the table without advancing erosion or the attempt counter.
func quit_to_menu() -> void:
	offer.stop()
	mic.close()
	menus.mic_panel.hide()
	menus.mic_test.hide()
	menus.opening.hide()
	menus.topics.hide()
	if demo: demo.shut_door()
	if friends: friends.leave()
	morph.cancel_wipe()
	album.close()
	cancel_die_motion()
	fears.abort()
	left_midrun = phase != "over"
	if sticker_cursor:
		sticker_cursor.queue_free()
		sticker_cursor = null
	meta.reset_ui()
	pending = ""
	help_panel.visible = false
	_save()
	menus.show_title()


# ---------- Look ----------

func _box(bg: Color, border: Color, w: int, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(w)
	s.set_corner_radius_all(r)
	s.set_content_margin_all(6)
	s.anti_aliasing = false
	return s


func _build_theme() -> void:
	var th := Theme.new()
	# DotGothic16 is drawn on a 16px grid: keep every text size at 16 or 32 so pixels stay even.
	var f = load("res://assets/fonts/DotGothic16-Regular.ttf")
	if f is FontFile:
		f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		th.default_font = f
		px_font = f
	th.default_font_size = 16
	th.set_color("font_color", "Label", INK)
	th.set_constant("line_spacing", "Label", -6)
	th.set_stylebox("normal", "Button", _box(PANEL, INK, 2, 4))
	th.set_stylebox("hover", "Button", _box(Color("ffe7ef"), INK, 2, 4))
	th.set_stylebox("pressed", "Button", _box(Color("f7c6d6"), INK, 2, 4))
	th.set_stylebox("disabled", "Button", _box(LINE, SOFT, 2, 4))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		th.set_color(c, "Button", INK)
	var panel := _box(PANEL, INK, 2, 6)
	panel.set_content_margin_all(8)
	th.set_stylebox("panel", "PanelContainer", panel)
	th.set_stylebox("panel", "TooltipPanel", _box(PANEL, INK, 2, 4))
	th.set_color("font_color", "TooltipLabel", INK)
	# Godot's own switch is white when it is on, and so is the knob of a slider, and white on this paper is nothing at all.
	for q in [["checked", "CheckButton"], ["checked_mirrored", "CheckButton"], ["grabber", "HSlider"], ["grabber_highlight", "HSlider"]]:
		var icon: Image = ThemeDB.get_default_theme().get_icon(q[0], q[1]).get_image()
		if icon.is_compressed(): icon.decompress()
		icon.convert(Image.FORMAT_RGBA8)
		for y in icon.get_height():
			for x in icon.get_width():
				var c := icon.get_pixel(x, y)
				var t := Color.WHITE.lerp(Color("e0527c"), c.get_luminance()) if q[1] == "CheckButton" else INK
				icon.set_pixel(x, y, Color(t.r, t.g, t.b, c.a if q[1] == "CheckButton" else minf(1.0, c.a*1.6)))
		th.set_icon(q[0], q[1], ImageTexture.create_from_image(icon))
	theme = th


## The room changes, and never changes back (horror-notes Part 2f: "the room remembers").
##  - The wallpaper loses its colour as the story goes on, and loses one stripe per thing lost.
##  - A damp stain grows in the top-left corner, a little every run.
##  - Someone scratches a tally mark into the table for every run you play. Nobody mentions it.
func _draw() -> void:
	var sr := srun()
	if arc and arc.false_normal > 0.0:
		sr = 0  # the false normal: for a little while, the room looks like the first day
	var grey := clampf((sr - 14) / 70.0, 0.0, 0.55)
	var wall := Color("fbeede").lerp(Color("c9c3c6"), grey)
	var stripe := Color("f8e6d2").lerp(Color("bdb6ba"), grey)
	draw_rect(Rect2(0, 0, 640, 360), wall)
	var gone_stripes: int = hz.steps * 2 if hz and sr > 0 else 0
	if flashes and flashes.good_day:
		gone_stripes = 0  # a good day: the wallpaper is whole again. Just today.
	for x in range(0, 640, 16):
		var k := x / 16
		if gone_stripes > 0 and (k * 7) % 40 < gone_stripes:
			continue
		draw_rect(Rect2(x, 0, 8, 360), stripe)
	var o := -1.0 if uncanny.has("shift") else 0.0
	draw_rect(Rect2(8 + o, 100, 426, 256), Color("c99a73").lerp(Color("8f7a6c"), grey * 0.6))
	draw_rect(Rect2(14 + o, 106, 414, 244), Color("a8dcc8").lerp(Color("9db3ad"), grey * 0.7))
	draw_rect(Rect2(14 + o, 106, 414, 4), Color("8fcab5").lerp(Color("8aa39c"), grey * 0.7))
	_draw_stain(sr, o)
	_draw_tally(o)
	_draw_word(o)


## One scratch per run on the table's wooden edge, in fives. From the second run.
func _draw_tally(o: float) -> void:
	if runs < 2:
		return
	var n := mini(runs - 1, 150)
	var ink := Color("7d5a3f")
	var x := 14.0 + o
	for k in n:
		var in_group := k % 7  # sevens, not fives. Nobody counts like that. (Part 2k)
		if in_group == 6:
			draw_line(Vector2(x - 13, 105), Vector2(x - 1, 101), ink, 1.0)  # the slash across the six
			x += 3.0
		else:
			draw_rect(Rect2(x, 101, 1, 4), ink if k < n - 1 or L.phase_of(srun()) < 3 else Color("a83a3a"))
			x += 2.0
		if x > 424.0:
			break


## A dark stain soaking into the table from its bottom-left corner. Starts small in phase 2, keeps spreading.
## Phase 4: one word scratched into the table's edge, faint, different each run. Latin. Never explained.
func _draw_word(o: float) -> void:
	if not hz or (L.phase_of(srun()) < 4 and not flashes.dev_sins) or (arc and arc.false_normal > 0.0):
		return
	var font := get_theme_default_font()
	var w: String = L.SIN_WORDS[runs % 7]
	if hz.steps >= 10 and runs % 3 == 0:
		w = "avaritia"  # late, it's mostly this one
	draw_string(font, Vector2(424 + o - font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, 123), w, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("3d2a30", 0.32))


var corner_stain: ImageTexture

func _draw_stain(sr: int, o: float) -> void:
	if sr < 16:
		return
	var r := minf(4.0 + (sr - 16) * 1.1, 90.0)
	if hz and hz.answers.get("cleanups", 0) > 0:
		r *= 0.24
	if not corner_stain:
		var im := Image.create_empty(300, 216, false, Image.FORMAT_RGBA8)
		var noise := FastNoiseLite.new()
		noise.seed = 4812
		noise.frequency = 0.036
		for y in 216:
			for x in 300:
				var d := Vector2(x / 260.0, (215 - y) / 180.0).length() + noise.get_noise_2d(x,y) * 0.24
				var c := Color("381611").lerp(Color("762317"), smoothstep(0.1, 0.86, d))
				c.a = (0.39 - 0.24 * smoothstep(0.0, 0.86, d) + 0.16 * smoothstep(0.85, 0.98, d)) * (1.0 - smoothstep(0.97, 1.03, d))
				im.set_pixel(x, y, c)
		corner_stain = ImageTexture.create_from_image(im)
	draw_texture_rect(corner_stain, Rect2(14 + o, 350 - r * 1.2, r * 1.67, r * 1.2), false)


func _label(pos: Vector2, size_px: int, col: Color, parent: Node = null) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", col)
	(parent if parent else stage).add_child(l)
	return l


func _px(c: Control) -> void:
	if px_font:
		c.add_theme_font_override("font", px_font)


## Every button, checkbox and slider feels the same: hover lifts it a touch with a soft tick,
## pressing squashes it, letting go springs it back.
func ui_feel(c: Control) -> void:
	c.resized.connect(func(): c.pivot_offset = c.size * 0.5)
	c.mouse_entered.connect(func():
		if c is BaseButton and c.disabled:
			return
		sfx.play("ui_hover", -14.0)
		c.create_tween().tween_property(c, "scale", Vector2(1.04, 1.04), 0.08).set_trans(Tween.TRANS_QUAD))
	c.mouse_exited.connect(func(): c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.1))
	if c is BaseButton:
		c.button_down.connect(func(): c.create_tween().tween_property(c, "scale", Vector2(0.95, 0.93), 0.05))
		c.button_up.connect(func():
			var tw := c.create_tween()
			tw.tween_property(c, "scale", Vector2(1.04, 1.04), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))


func _mk_btn(text: String, cb: Callable, main := false) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(cb)
	b.pressed.connect(func(): sfx.kit("button_click_01" if main else "back_click", -12.0))
	ui_feel(b)
	if main:
		b.add_theme_stylebox_override("normal", _box(PINK, INK, 2, 4))
		b.add_theme_stylebox_override("hover", _box(PINK.lightened(0.15), INK, 2, 4))
		b.add_theme_stylebox_override("pressed", _box(PINK.darkened(0.15), INK, 2, 4))
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, Color.WHITE)
	return b


func _build_ui() -> void:
	stage = Control.new()
	stage.size = Vector2(640, 360)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)

	# Status card (right side): round, goal bar, hearts for hands, dice for rolls, coins.
	for k in [true, false]:
		icon_tex["heart%s" % k] = A.heart(k)
		icon_tex["roll%s" % k] = A.roll_die(k)
	icon_tex["coin"] = A.coin()
	var st := PanelContainer.new()
	st.position = Vector2(442, 6)
	st.custom_minimum_size = Vector2(190, 176)
	stage.add_child(st)
	var sv0 := VBoxContainer.new()
	sv0.add_theme_constant_override("separation", 2)
	st.add_child(sv0)
	round_lbl = Label.new()
	round_lbl.add_theme_font_size_override("font_size", 32)
	round_lbl.add_theme_color_override("font_color", PINK)
	round_lbl.add_theme_constant_override("line_spacing", -10)
	round_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rh := HBoxContainer.new()
	sv0.add_child(rh)
	rh.add_child(round_lbl)
	var mb := _mk_btn("Menu", func(): menus.toggle_pause())
	mb.custom_minimum_size = Vector2(48, 24)
	mb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rh.add_child(mb)
	run_lbl = Label.new()
	run_lbl.add_theme_color_override("font_color", SOFT)
	sv0.add_child(run_lbl)
	# Goal bar with the points written inside it.
	var back := ColorRect.new()
	back.color = LINE
	back.custom_minimum_size = Vector2(METER_W, 22)
	sv0.add_child(back)
	meter_fill = ColorRect.new()
	meter_fill.color = MINT
	meter_fill.size = Vector2(0, 22)
	back.add_child(meter_fill)
	goal_lbl = Label.new()
	goal_lbl.size = Vector2(METER_W, 22)
	goal_lbl.position = Vector2(0, -1)
	goal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	goal_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	back.add_child(goal_lbl)
	hand_icons = _icon_row(sv0, "Hands", 4)
	roll_icons = _icon_row(sv0, "Rolls", 3)
	var crow := _icon_row(sv0, "Coins", 1)
	crow[0].texture = icon_tex["coin"]
	coin_lbl = Label.new()
	coin_lbl.add_theme_color_override("font_color", Color("b97a12"))
	crow[0].get_parent().add_child(coin_lbl)
	# Pip's Glow, its own row in the panel (not under Pip: that's where the blood goes).
	var grow := HBoxContainer.new()
	grow.add_theme_constant_override("separation", 3)
	grow.custom_minimum_size = Vector2(0, 14)
	sv0.add_child(grow)
	var gl := Label.new()
	gl.text = "Glow"
	gl.custom_minimum_size = Vector2(56, 0)
	gl.add_theme_color_override("font_color", SOFT)
	grow.add_child(gl)
	glow_back = ColorRect.new()
	glow_back.color = LINE
	glow_back.custom_minimum_size = Vector2(GLOW_W, 9)
	glow_back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	glow_back.tooltip_text = "Pip's Glow: when it runs out, the run ends"
	grow.add_child(glow_back)
	glow_fill = ColorRect.new()
	glow_fill.color = Color("ffc94d")
	glow_fill.size = Vector2(GLOW_W, 9)
	glow_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow_back.add_child(glow_fill)

	# Pip's Glow: a warm halo behind Pip and a bar under them. When it runs out, the run ends.
	var hi := Image.create_empty(48, 48, false, Image.FORMAT_RGBA8)
	for y in 48:
		for x in 48:
			var d := Vector2(x - 23.5, y - 23.5).length() / 24.0
			if d < 1.0:
				hi.set_pixel(x, y, Color(1.0, 0.85, 0.45, pow(1.0 - d, 1.6)))
	halo = TextureRect.new()
	halo.texture = ImageTexture.create_from_image(hi)
	halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	halo.size = Vector2(96, 96)
	halo.position = Vector2(-2, 0)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(halo)


	pip_rect = TextureRect.new()
	pip_rect.texture = pip_tex["happy"]
	pip_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pip_rect.stretch_mode = TextureRect.STRETCH_SCALE
	pip_rect.position = Vector2(12, pip_base_y)
	pip_rect.size = Vector2(68, 68)
	stage.add_child(pip_rect)
	pip_rect.gui_input.connect(_poke_pip)

	var bub := PanelContainer.new()
	bub.position = Vector2(86, 6)
	bub.custom_minimum_size = Vector2(348, 88)
	stage.add_child(bub)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 0)
	bub.add_child(bv)
	bubble_lbl = Label.new()
	bubble_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_lbl.custom_minimum_size = Vector2(328, 0)
	bv.add_child(bubble_lbl)
	friend_lbl = Label.new()
	friend_lbl.add_theme_font_size_override("font_size", 16)
	friend_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	friend_lbl.custom_minimum_size = Vector2(328, 0)
	friend_lbl.add_theme_color_override("font_color", SOFT)
	bv.add_child(friend_lbl)

	var cp := PanelContainer.new()
	charms_panel = cp
	cp.position = Vector2(442, 216)
	cp.custom_minimum_size = Vector2(190, 138)
	stage.add_child(cp)
	var cv := VBoxContainer.new()
	cp.add_child(cv)
	charms_title = Label.new()
	charms_title.add_theme_color_override("font_color", PINK)
	cv.add_child(charms_title)
	charms_box = VBoxContainer.new()
	charms_box.add_theme_constant_override("separation", -6)
	charms_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cv.add_child(charms_box)

	for i in 5:
		var holder := Control.new()
		holder.position = Vector2(30 + i * 80, 120)
		holder.size = Vector2(72, 104)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(holder)
		var shadow := Control.new()
		shadow.position = Vector2(36, 57)
		shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(shadow)
		shadow.draw.connect(_draw_die_shadow.bind(shadow))
		die_shadows.append(shadow)
		var d := TextureRect.new()
		d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		d.stretch_mode = TextureRect.STRETCH_SCALE
		d.size = Vector2(48, 48)
		d.position = Vector2(12, 10)
		d.pivot_offset = Vector2(24, 24)
		d.mouse_filter = Control.MOUSE_FILTER_STOP
		d.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		d.gui_input.connect(_on_die_input.bind(i))
		holder.add_child(d)
		die_rects.append(d)
		var tag := Label.new()
		tag.size = Vector2(48, 48)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag.add_theme_font_size_override("font_size", 16)
		tag.add_theme_color_override("font_color", INK)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		d.add_child(tag)
		die_tags.append(tag)
		var kl := _label(Vector2(14, -15), 13, PINK, holder)
		kl.text = "KEPT"
		kept_lbls.append(kl)
		var icon := TextureRect.new()
		icon.texture = A.face_icon(FRIENDS[i]["c"], false, i)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_SCALE
		icon.size = Vector2(24, 24)
		icon.position = Vector2(2, 62)
		holder.add_child(icon)
		friend_icons.append(icon)
		var nm := _label(Vector2(28, 64), 14, INK, holder)
		nm.text = FRIENDS[i]["n"]
		name_lbls.append(nm)
		var zl := _label(Vector2(8, 46), 16, Color("7a8fd0"), holder)
		zl.text = "z z"
		zl.visible = false
		z_lbls.append(zl)
		var fr := HBoxContainer.new()
		fr.position = Vector2(0, 84)
		fr.add_theme_constant_override("separation", 1)
		holder.add_child(fr)
		for j in 6:
			var t := TextureRect.new()
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_SCALE
			t.custom_minimum_size = Vector2(11, 11)
			t.pivot_offset = Vector2(5.5, 5.5)
			t.mouse_filter = Control.MOUSE_FILTER_STOP
			t.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			t.gui_input.connect(_on_side_input.bind(i, j))
			fr.add_child(t)
		faces_lbls.append(fr)

	# A sixth die that nobody owns (a rare scare).
	sixth_die = TextureRect.new()
	sixth_die.texture = A.die(Color("d8d2d6"), 6, true)
	sixth_die.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sixth_die.stretch_mode = TextureRect.STRETCH_SCALE
	sixth_die.size = Vector2(32, 32)
	sixth_die.position = Vector2(205, 190)
	sixth_die.visible = false
	sixth_die.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(sixth_die)

	seat.build(self)
	preview_lbl = _label(Vector2(16, 230), 16, INK)
	preview_lbl.size = Vector2(410, 20)
	preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	roll_btn = _mk_btn("ROLL", do_roll, true)
	roll_btn.position = Vector2(80, 262)
	roll_btn.size = Vector2(134, 42)
	stage.add_child(roll_btn)
	score_btn = _mk_btn("SCORE", do_score)
	score_btn.position = Vector2(228, 262)
	score_btn.size = Vector2(134, 42)
	stage.add_child(score_btn)
	keys_lbl = _label(Vector2(20, 318), 16, SOFT)
	keys_lbl.size = Vector2(300, 16)
	keys_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	keys_lbl.text = "Space roll  1-5 keep  R rest  Esc menu"
	combos_btn = _mk_btn("Combos", func(): _refresh_help(); help_panel.visible = not help_panel.visible)
	combos_btn.position = Vector2(334, 314)
	combos_btn.size = Vector2(86, 28)
	stage.add_child(combos_btn)
	notebook.build(self)

	shop_panel = PanelContainer.new()
	shop_panel.position = Vector2(12, 218)
	shop_panel.custom_minimum_size = Vector2(418, 136)
	var sp := _box(PANEL, INK, 2, 6)
	sp.set_content_margin_all(4)
	shop_panel.add_theme_stylebox_override("panel", sp)
	stage.add_child(shop_panel)
	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", 6)
	shop_panel.add_child(sh)
	shop_row = GridContainer.new()
	shop_row.columns = 2
	shop_row.add_theme_constant_override("h_separation", 6)
	shop_row.add_theme_constant_override("v_separation", 6)
	shop_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sh.add_child(shop_row)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	sh.add_child(sv)
	var rb := _mk_btn("Reroll 2", reroll_shop)
	reroll_button=rb
	rb.add_theme_font_size_override("font_size", 14)
	rb.custom_minimum_size = Vector2(72, 62)
	sv.add_child(rb)
	var nb := _mk_btn("Next >", next_round, true)
	next_button=nb
	nb.custom_minimum_size = Vector2(72, 62)
	sv.add_child(nb)
	stage.add_child(album)
	album.build(self, sv)

	over_panel = PanelContainer.new()
	over_panel.position = Vector2(150, 110)
	over_panel.custom_minimum_size = Vector2(340, 140)
	stage.add_child(over_panel)
	var ov := VBoxContainer.new()
	ov.add_theme_constant_override("separation", 8)
	over_panel.add_child(ov)
	var ot := Label.new()
	ot.text = "Run over"
	ot.add_theme_font_size_override("font_size", 32)
	ot.add_theme_color_override("font_color", PINK)
	ot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_px(ot)
	ov.add_child(ot)
	over_lbl = Label.new()
	over_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ov.add_child(over_lbl)
	var again := _mk_btn("New run", retry_after_loss, true)
	again.custom_minimum_size = Vector2(0, 34)
	ov.add_child(again)

	help_panel = PanelContainer.new()
	help_panel.position = Vector2(110, 22)
	help_panel.custom_minimum_size = Vector2(420, 260)
	help_panel.visible = false
	stage.add_child(help_panel)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 2)
	help_panel.add_child(hv)
	var ht := Label.new()
	ht.text = "Combos"
	ht.add_theme_font_size_override("font_size", 32)
	ht.add_theme_color_override("font_color", PINK)
	_px(ht)
	hv.add_child(ht)
	var hx := Label.new()
	hx.text = "Score = (combo points + scoring dice) x mult\nEach combo gets stronger every time you score it!"
	hx.add_theme_font_size_override("font_size", 16)
	hv.add_child(hx)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", -8)
	hv.add_child(grid)
	for k in R.HANDS:
		var h: Array = R.HANDS[k]
		var a := Label.new()
		a.text = h[0]
		grid.add_child(a)
		var b := Label.new()
		grid.add_child(b)
		help_vals[k] = b
	hv.add_child(_mk_btn("Close", func(): help_panel.visible = false))


# ---------- Pip ----------

## Is a scripted scene playing right now? (A speech, a death, a tear, a memory, the photo...)
## Little things (petting, chatter, app comments, slips) never talk over one; scenes never start
## inside another: they wait (when_quiet).
func scene() -> bool:
	return album.visible or (cups != null and cups.open) or (dares != null and dares.testing) or (offer != null and offer.active) or (props != null and props.visiting) or (meta != null and meta.blocking()) or (morph != null and morph.busy) or (spiral != null and spiral.active) \
		or (friends != null and friends.busy) or (endings != null and endings.active) \
		or (memory != null and memory.active) or (puppet != null and puppet.active) \
		or (smack != null and smack.active) or (tour != null and tour.active) \
		or (arc != null and (arc.busy or arc.admitting)) or (events != null and events.active != "") \
		or (menus != null and menus.blocking())


## The cursor, hidden for a scene (the Follower, every credits roll). Counted, so two scenes at
## once can't leave it hidden; reset=true shows it whatever (an ending closing).
var cursor_hides := 0
func hide_cursor(on: bool, reset := false) -> void:
	cursor_hides = 0 if reset else maxi(0, cursor_hides + (1 if on else -1))
	if DisplayServer.get_name() == "headless" or (puppet and puppet.active):
		return  # (the signing has its own)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if cursor_hides > 0 else Input.MOUSE_MODE_VISIBLE


## Has Pip's face been changed (torn, wrapped, healed)? Then nothing may draw the old one: every
## look, blink and animation uses her face as it is now (pip_tex).
func pip_changed() -> bool:
	return morph != null and morph.wounds() > 0 and (arc == null or arc.false_normal <= 0.0)


## Pip is in her spot on the table (not out walking on the desktop). Anything done TO her face
## (tearing, fixing dice with her paw, the spiral) needs her here.
func pip_home() -> bool:
	return meta == null or meta.desk == null or not meta.desk.out


## Run f once nothing else is playing, it's play time, and a moment has passed.
func when_quiet(f: Callable, settle := 1.0) -> void:
	var calm := 0.0
	while calm < settle:
		await get_tree().process_frame
		if not is_inside_tree():
			return
		calm = 0.0 if scene() or busy or phase != "play" else calm + get_process_delta_time()
	f.call()


## A little line (a reaction, a comment): never over a scene. keep = it matters (a hint): say it
## once the scene is over (if within 30 s), else just drop it.
func chat(text: String, expr := "happy", friend := "", keep := false) -> void:
	if not scene():
		say(text, expr, friend)
		return
	if not keep:
		return
	var waited := 0.0
	while scene() and waited < 30.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
	if not scene():
		say(text, expr, friend)


## Words that mean the line isn't cute, whatever face it was given.
const DARK_WORDS := ["die", "dead", "dark", "blood", "alone", "leave", "left", "stop", "scared", "please",
	"help", "sorry", "hurt", "gone", "can't", "never", "nobody", "kill", "face", "skin", "pull", "tear",
	"cold", "quiet", "wait", "count", "door", "bad", "forget", "nothing", "itch", "wrong", "fault"]


## The face that fits: a "normal" line that's dark gets the blank face (the cute "w" smile on
## "they're gone" reads as a mistake, not as horror). Happy lines keep happy: that one's on purpose.
func face_for(text: String, expr: String) -> String:
	if expr != "normal" or not pip_tex.has("blank"):
		return expr
	var low := " " + text.to_lower() + " "
	if low.contains("..."):
		return "blank"
	for w in DARK_WORDS:
		if low.contains(" " + w):
			return "blank"
	return expr


func say(text: String, expr := "happy", friend := "") -> void:
	if collapse.enabled:collapse.cancel(self)
	if friendship.enabled:friendship.dismiss()
	expr = face_for(text, expr)
	if voice:
		voice.on_say(text, friend)  # a recorded line, if there is one (else the blips below)
	if meta and not meta.speaking:
		text = meta.slur(text)  # Pip slips more as the friends fade
	bubble_lbl.text = text
	bubble_lbl.visible_characters = 0
	type_chars = 0.0
	type_wait = 0.0
	pauses = Beats.of(text, expr, text_speed)
	friend_lbl.text = friend
	pip_expr = expr
	pip_rect.texture = pip_tex[expr]


## The rest of the same sentence, after a silence.
func say_more(more: String) -> void:
	if collapse.enabled:collapse.cancel(self)
	if friendship.enabled:friendship.dismiss()
	if voice:
		voice.on_say(more, "")
	if meta and not meta.speaking:
		more = meta.slur(more)
	var from := bubble_lbl.text.length()
	bubble_lbl.text += more
	bubble_lbl.visible_characters = from
	type_chars = float(from)
	type_wait = 0.0
	pauses = {}
	var later := Beats.of(more, pip_expr, text_speed)
	for at in later:
		pauses[at + from] = later[at]


var _mus_t := 0.0


## Picks the music for what's happening: title, a normal round (jazz), the shop (bossa),
## or the tense one (round 6+, or your last hand).
func _pick_music() -> void:
	if menus == null or sfx == null:
		return
	sfx.song_turn = round_n-1+maxi(0, played_runs()-1)
	if menus.title.visible or phase == "over":
		sfx.set_track("theme")
	elif phase == "shop":
		sfx.set_track("since_2_am" if round_n >= 4 else "shop")
	elif round_n in [8,9]:
		sfx.set_track("covert_action")
	elif round_n >= 6 or (hands <= 1 and score < target):
		sfx.set_track("intense")
	else:
		sfx.set_track("jazz")


var dive_room
var dive_armed := false
var dive_wait := 0.
var dive_seen := false

func dive_path() -> String:
	return "res://scripts/cinema/out_of_reach_intro.gd" if ProjectSettings.get_setting("story/m032_intro",true) else "res://scripts/rooms/dive/out_of_reach.gd"

## `ready`: the story has made it already while he was playing (core/campaign.gd).
func open_dive(entry: String, story_entry:=false, ready: Node=null) -> void:
	if is_instance_valid(dive_room) or mic.live or meta.blocking() or menus.blocking_menu():
		if ready: ready.queue_free()
		return
	var Dive = preload("res://scripts/rooms/dive/out_of_reach.gd")
	if ready==null and dive_path().contains("cinema"):
		var intro=load(dive_path())
		if intro and intro.can_instantiate():Dive=intro
	var mode: String = fears.taste().eligibility(Dive.TAGS)
	if mode=="avoid":
		if ready: ready.queue_free()
		say("We'll stay on dry land.", "normal")
		return
	var dive = ready if ready else Dive.new()
	dive_room = dive
	if ready==null:
		dive.entry = entry
		dive.mild = mode=="gentle"
	if story_entry:
		var slot=hz
		dive.done.connect(func(result):
			if slot==hz and (result==true or str(result)=="completed"):
				hz.answers["m008_complete"]=true
				_save()
			,CONNECT_ONE_SHOT)
	if ready==null: add_child(dive)
	if story_entry and campaign.live():
		campaign.started("M008",dive)
		dive.done.connect(func(result):
			campaign.finish("M008","completed" if result==true or str(result)=="completed" else "cancelled")
			,CONNECT_ONE_SHOT)
	if ready: dive.go_on()
	else: dive.start(self)

func _dive_shop(delta: float) -> void:
	if campaign.enabled and not dive_armed:return
	# A configured round can narrow the developer experiment, never arm it by itself.
	var trigger := int(ProjectSettings.get_setting("story/m008_shop_round",0))
	var scheduled:bool=not dive_seen and not flashes.calm and fears.campaign_entry("M008","shop") \
		and (trigger<=0 or trigger==round_n) and round_n not in [9,10,11] and fears.active==null \
		and clock.encounter(hz.answers,hz.meta.has("admitted"),"dive")
	if phase!="shop" or not (dive_armed or scheduled):
		dive_wait = 0.
		return
	if anim_lock or pending!="" or tut>=0 or scene() or menus.blocking_menu() or mic.live or is_instance_valid(dive_room):
		return
	dive_wait += delta
	if dive_wait>=2.4:
		var natural:bool=scheduled and not dive_armed
		dive_armed = false
		dive_wait=0.
		dive_seen=true
		open_dive("Shop",natural)

func _process(delta: float) -> void:
	_dive_shop(delta)
	clock.tick(self,delta)
	_mus_t += delta
	if _mus_t > 0.4:
		_mus_t = 0.0
		_pick_music()
	t_time += delta
	if not smack.active and not staring and not morph.busy:  # (Pip is out of the corner, on one of your dice)
		pip_rect.position.y = pip_base_y + round(sin(t_time * 2.6) * 2.0)
	blink_t -= delta
	if blink_t <= 0.0 and not uncanny.has("stare") and not smack.active and not staring and not morph.busy:
		pip_rect.texture = pip_tex["blink"]
		if blink_t < -0.12:
			blink_t = randf_range(2.5, 4.5)
			pip_rect.texture = pip_tex[pip_expr]
	if bubble_lbl.visible_characters != -1:
		if type_wait > 0.0 and not (voice and voice.talking):
			type_wait -= delta
		else:
			type_chars += delta * text_speed
		var n := int(type_chars)
		for at in pauses:
			if n > at and bubble_lbl.visible_characters <= at:
				n = at + 1
				type_chars = float(n)
				type_wait = pauses[at]
				break
		if n >= bubble_lbl.text.length():
			bubble_lbl.visible_characters = -1
		elif n > bubble_lbl.visible_characters:
			if n % 3 == 0 and not (voice and voice.talking):
				var bl: String = arc.blip_name() if arc else "blip"
				sfx.play(bl, -12.0 if bl == "blip" else -5.0)  # high distortion / stage 8: breath, right against the mic
			bubble_lbl.visible_characters = n
	_horror_tick(delta)
	var free_dice := phase == "play" and not busy and not anim_lock and not staring and not scene()
	for i in friend_icons.size():
		_die_gesture(i, delta, free_dice)
		friend_hop[i] = maxf(0.0, friend_hop[i] - delta * 3.0)
		var bob: float = 0.0 if quiet(i) or staring else roundf(sin(t_time * 3.0 + i * 1.3))
		if not morph.watching:
			friend_icons[i].position.y = 64.0 + bob - round(sin(friend_hop[i] * PI) * 6.0)
		# While a sticker is waiting, the dice wiggle to say "pick me!".
		if phase == "shop" and pending != "" and not anim_lock and not quiet(i):
			die_rects[i].rotation = sin(t_time * 10.0 + i) * 0.06
		elif phase == "shop" and not anim_lock:
			die_rects[i].rotation = 0.0
	if sticker_cursor and pending != "":
		# Pinched in the holding hand: the sticker sits just above the fingers.
		sticker_cursor.position = (stage.get_local_mouse_position() - Vector2(15, 26)).round()
		sticker_cursor.rotation = sin(t_time * 3.0) * 0.08
	roll_btn.modulate = Color.WHITE
	score_btn.modulate = Color.WHITE
	if hint_btn and hint_btn.visible:
		var k := 0.8 + 0.2 * sin(t_time * 6.0)
		hint_btn.modulate = Color(1.0, k, k)


# ---------- Game flow ----------

func retry_after_loss() -> void:
	if phase != "over":
		return
	new_run()
	if round_n == 1:
		morph.begin_wipe()


func new_run(count_attempt := true, returning := false) -> void:
	dive_seen=hz.answers.get("m008_complete",false)
	dive_wait=0.
	if not returning:
		runs += 1
	if count_attempt:
		hz.answers["played"] = int(hz.answers.get("played", runs - 1)) + 1

	fears.abort()  # an unfinished fear round waits for another run
	if clock.enabled:
		var ledger:=clock.data(hz.answers,legacy_story())
		clock.start(ledger,played_runs())
		if campaign.enabled and (campaign.slot!=hz or not hz.answers.has(campaign.KEY)):campaign.bind_slot()
		flashes.calm=bool(ledger.get("relief",false))
	else:
		flashes.calm = L.calm(srun()) and dev_force == ""
	offer.stop()
	if spiral:
		spiral.on_new_run()  # a new stage? the screen tears first
	smack.new_run()
	if morph:
		morph.on_new_run()
	powers.reset()
	treat = {"hands": 0, "rolls": 0, "goal": 1.0}
	round_rolls = 3
	sel_charm = ""
	if returning:
		flashes.good_day = hz.answers.get("good_day") is Dictionary
		flashes.motif_break_due = false
		flashes.copy_said = false
	else:
		flashes.prepare_run()
	if anim:
		anim.on_new_run()
	uncanny = L.pick(srun(), hz.answers.get("seen", {}))
	if dev_force != "" and not uncanny.has(dev_force):
		uncanny.append(dev_force)
	# Horror: erosion that is due, a fresh Glow, and distortion from playing many runs in a row.
	if not returning:
		hz.session_runs += 1
	if not returning and hz.session_runs > 3:
		hz.add(0.2)
	# A calm run takes nothing. (It isn't skipped: it's owed, and the next run collects it.)
	var lost: Array = [] if returning or flashes.calm else hz.erode(srun(), FRIENDS)
	if not lost.is_empty() and not spiral.glitch_rect.visible:spiral.signal_change("friend")
	if arc:
		arc.on_erode(lost)
	# Calm: the song plays the way it used to, whole. Otherwise it stays as bent as it has become.
	sfx.set_morph(0.0 if flashes.calm else 1.0 - pow(0.96, int(hz.answers.get("morph", 0))))
	for fx in uncanny:
		flashes.seen(fx)
	glow = hz.glow_max()
	sleepy = [false, false, false, false, false]
	sleep_t = randf_range(15.0, 30.0)
	scared_this_run = false
	if sixth_die:
		sixth_die.visible = false
	_rebuild_faces()
	var horror_line := _horror_start_line(lost)
	if lost.has("Nib") and not hz.meta.has("con_nib"):
		hz.meta.append("con_nib")
		meta._later(3.0, meta.show_shell.bind("inventory"))
	_apply_uncanny()
	var came_back := left_midrun
	update_cursor()
	left_midrun = false
	round_n = 1
	coins = 4
	builds.reset()
	charms = []
	momentum = 0
	grown = {}
	treat.erase("wishing")
	levels = {}
	shop = []
	box.reset()
	dares.clear()
	cups.wins = 0
	pending = ""
	last_text = ""
	dice = []
	for i in 5:
		var fs := []
		for v in range(1, 7):
			fs.append({"v": v, "mod": ""})
		dice.append(fs)
	_save()
	start_round()
	hint_btn = null
	var memory_line: String = meta.death_line()
	if came_back and not skip_menu and (morph.wounds() > 0 or hz.steps > 0 or arc_stage() >= 5):
		say("You came back. I kept everything just as you left it.", "normal")
		meta.quit_speech(quit_ctx, killed)
	elif tut >= 0:
		tut = 0
		var fam: String = meta.familiar_line()
		say(fam if fam != "" else "Hi! I'm Pip, and these are my friends! Press ROLL to throw the dice!", "happy" if fam == "" or not fam.contains("erased") else "normal")
		hint_btn = roll_btn
	elif came_back and played_runs() >= 2 and not skip_menu:
		# You quit in the middle last time. Pip has a lot to say about that.
		say("...", "normal")
		meta.quit_speech(quit_ctx, killed)
	elif hz.answers.get("after_cut", false):
		hz.answers.erase("after_cut")
		say("Oh! Hi! You're back! ...Did something happen? I don't remember. Hehe. Roll!", "happy")
	elif hz.answers.get("ghost_line", false):
		hz.answers.erase("ghost_line")
		say("You were here. Weren't you? ...The tally says you were.", "normal")
	elif flashes.good_day:
		var back := ""
		var gd = hz.answers.get("good_day", null)
		if gd is Dictionary:
			back = FRIENDS[int(gd["f"])]["n"]
		say(("Look! %s is here! Everyone's here! ...Isn't today nice?" % back) if back != "" else "Isn't today nice? Everything feels... whole. Hehe!", "happy")
	elif flashes.calm and L.phase_of(srun()) >= 2:
		say(["Let's just play today. Just us. Hehe!", "I feel good today! Do you feel good? Let's roll!",
			"Everyone's here! Look! Okay, roll!", "No tricks today. Promise! Hehe."].pick_random(), "happy")
	elif horror_line != "":
		say(horror_line, "worried" if hz.nib_gone() else "normal")
	elif came_back:
		say("You left in the middle last time... It's okay! You came back! You always come back.", "happy")
	elif memory_line != "":
		say(memory_line, "normal")
	elif L.start_line(uncanny, runs, FRIENDS) != "":
		say(L.start_line(uncanny, runs, FRIENDS), "normal")
	elif runs == 5:
		say("Bo's being quiet today! Hehe. Roll!", "happy")
	elif runs >= 3:
		say("Run %d! You came back!" % played_runs(), "happy")
	else:
		say(LINES["start"].pick_random(), "happy")
	meta.on_new_run()
	flashes.on_new_run()
	props.apply()
	if arc:
		arc.on_new_run()
	if friends:
		friends.on_new_run()
		product.on_new_run()
	if menus:
		menus._dev_refresh()
	refresh()


func _offer_face() -> void:
	if morph.can_offer():
		morph.tear_next("", true)


func start_round() -> void:
	album.reset()
	cancel_die_motion()
	if not clock.enabled and morph and morph.due() and morph.can_offer() and randf() < 0.35:
		get_tree().create_timer(1.6).timeout.connect(_offer_face)
	target = R.target(round_n, runs) if demo == null else demo.goal(round_n)
	builds.begin_round()
	if treat["goal"] < 1.0:
		target = int(round(target * treat["goal"] / 10.0)) * 10  # Lucky Penny
	score = 0
	hands = 4 + int(treat["hands"])
	round_rolls = 3 + int(treat["rolls"])
	marble = bool(treat.get("marble", false))
	wishing = bool(treat.get("wishing", false))
	played_hands = 0
	treat = {"hands": 0, "rolls": 0, "goal": 1.0, "sugar": treat.get("sugar", false)}
	phase = "play"
	_round_charms()
	seat.begin(self)
	notebook.begin()
	box.round_begins()
	new_hand()
	dares.begin()
	meter_fill.size.x = 0
	if demo: demo.round_begins()


func new_hand() -> void:
	notebook.previous = []
	smack.new_hand()
	if flashes:
		flashes.rested_hand = false
	rolls = round_rolls+builds.extra
	rolled = 0
	freed = 0
	builds.extra=0
	rr = [0, 0, 0, 0, 0]
	if sixth_die:
		sixth_die.visible = false
	held = [false, false, false, false, false]
	cur = [-1, -1, -1, -1, -1]
	if fears:
		fears.on_hand()
	if offer:
		offer.new_hand()
	if box:
		box.on_hand()


## Something weird just happened: the song bends a little more, for good (saved per file).
## 10 weird things ~ a third of the way, 30 ~ 70%. Never quite all the way.
var _weird_at := -100.0


func weird() -> void:
	if hz == null:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _weird_at < 20.0:
		return  # one bend per moment, so it creeps instead of jumping
	_weird_at = now
	var n := int(hz.answers.get("morph", 0)) + 1
	hz.answers["morph"] = n
	sfx.set_morph(1.0 - pow(0.96, n))


## The story clock: real runs + deep-run bonus + head start. All horror pacing uses this.
## (Difficulty and the "Run N" counter use the real runs.)
func srun() -> int:
	if clock.enabled and hz:
		return int(clock.data(hz.answers,legacy_story()).story)
	return legacy_story()

func legacy_story() -> int:
	# The story advances even on short attempts.
	return L.story_of(runs) + int(float(hz.answers.get("story", 0.0)))


## Which of the eleven stages the player is in (lore.STAGE_NAMES).
func arc_stage() -> int:
	if not hz:return 1
	if meta and meta.tour:return L.stage_of(srun(),hz.meta.has("admitted"))
	return clock.unlocked_stage(srun(),hz.answers,hz.meta.has("admitted"),hz.meta)


func quiet(i: int) -> bool:
	return hz.fade[i] >= 1 or (i == 0 and arc_stage() >= 3)


## A friend's catchphrase. One who was brought back says it twice, the same way both times.
func catch(i: int) -> String:
	var c: String = FRIENDS[i]["say"]
	return "%s %s" % [c, c] if hz.replaced[i] else c


## A friend's colour. A friend who is gone turns grey. One who was brought back is a shade off.
func _fcolor(i: int) -> Color:
	var c: Color = FRIENDS[i]["c"]
	if hz.replaced[i]:
		c = Color.from_hsv(fposmod(c.h + 0.035, 1.0), c.s * 1.08, c.v)  # almost the same. Almost.
	return c.lerp(Color("b8b0b6"), 0.8) if hz.gone(i) else c


## The face the player is allowed to see. A die in the dark looks blank.
func shown_face(i: int) -> Dictionary:
	return {"v": 0, "mod": ""} if fears and fears.hidden[i] else dice[i][cur[i]]


func _cur_faces() -> Array:
	var out := []
	for i in 5:
		out.append(dice[i][cur[i]])
	return out


func _mistake(line: String) -> void:
	if scene() or busy:
		return
	say("...", "blank")
	var token := throw_id
	await get_tree().create_timer(Beats.after_mistake(hands, round_n)).timeout
	if token == throw_id and not scene() and not busy and phase == "play" and bubble_lbl.text == "...":
		say(line, "worried")


func do_roll(by_pip := false) -> void:
	if busy or phase != "play" or (scene() and not by_pip):
		return  # (not while a scene plays: you'd roll right over it)
	if props:
		props.jiggle()
	if rolls <= 0:
		_mistake("I counted them too. That was the last roll. Press SCORE.")
		return
	var first: bool = cur[0] < 0
	meta.repeat("reroll" if not first and not held.has(true) else "roll")
	var targets := []
	var asleep := []
	for i in 5:
		if first or not held[i]:
			if sleepy[i] and not first: asleep.append(i)
			else: targets.append(i)
	if targets.is_empty():
		_mistake("You kept everyone. Let one go, or press SCORE." if asleep.is_empty() else "%s fell asleep! Click on them, or press SCORE." % FRIENDS[asleep[0]]["n"])
		return
	for i in asleep:
		# A sleepy friend you didn't wake skips the roll. Neglect speeds up their fading.
		_distort(0.1)
		hz.use[i] += 2
	if demo: hz.answers["demo_rolls"] = int(hz.answers.get("demo_rolls", 0)) + 1  # Pip says it at the end
	cancel_die_motion()
	fears.before_roll(targets)
	notebook.previous = [] if first else cur.duplicate()
	busy = true
	notebook.refresh()
	rolls -= 1
	rolled += 1
	if not by_pip: _do_over()
	preview_lbl.text = "Rolling..."
	roll_btn.text = "ROLL (%d)" % rolls
	if not first:
		glow -= 3.0  # re-rolls cost Pip's Glow
		for i in targets:
			hz.use[i] += 1
			rr[i] += 1
			if rr[i] >= 2:
				_distort(0.04)  # re-rolling the same friend over and over
	sixth_die.visible = uncanny.has("sixth") and not first and not scared_this_run and randf() < 0.4 and flashes.can_beat()
	if sixth_die.visible:
		scared_this_run = true
	if sixth_die.visible:
		flashes.beat(60.0, 30.0)
	if uncanny.has("frame") and not scared_this_run and randf() < 0.3 and flashes.can_beat():
		flashes.beat(60.0, 30.0)
		_wrong_frame()
	for i in targets:
		cur[i] = weighted_face(dice[i])
		if hz.replaced[i] and cur[i] < 2:
			cur[i] = randi() % 6  # the copy rolls a little better than the real one did. You'll notice. You'll prefer it.
	last_rolled = targets
	fears.rolled(targets)
	flashes.on_roll()
	anim.on_roll()
	sfx.play("rattle", -3.0)
	_roll_anim(targets)


# Each owned weight, and each copy of one, gives its face 5 percentage points on a standard die (core/lucky.gd weights).
# One exclusive draw keeps the bonuses additive.
func weighted_face(faces: Array) -> int:
	var base := randi() % 6
	var ticket := randf()
	var target_value := 0
	var share := Lucky.weights(charms)
	for v in share:
		if ticket < share[v]:
			target_value = v
			break
		ticket -= share[v]
	if target_value == 0:
		return base
	var matches := []
	for k in faces.size():
		if faces[k].v == target_value:
			matches.append(k)
	return base if matches.is_empty() else matches.pick_random()


func cancel_die_motion() -> void:
	throw_id += 1
	busy = false
	if anim:
		anim.cancel_tip()
	for tween in die_motion.values():
		if tween.is_valid():
			tween.kill()
	die_motion.clear()
	for i in die_rects.size():
		var d: TextureRect = die_rects[i]
		d.rotation = 0.0
		d.material = null
		d.scale = Vector2.ONE
		d.position = DIE_HOME + Vector2(0, -8 if held[i] else 0)


# Orthographic ray/box intersection. Local +Z is always the rolled face.
var roll_shader: Shader

func _roll_anim(targets: Array) -> void:
	if not roll_shader:
		roll_shader = Shader.new()
		roll_shader.code = """shader_type canvas_item;
uniform sampler2D back_face : source_color, filter_nearest;
uniform sampler2D left_face : source_color, filter_nearest;
uniform sampler2D right_face : source_color, filter_nearest;
uniform sampler2D top_face : source_color, filter_nearest;
uniform sampler2D bottom_face : source_color, filter_nearest;
uniform vec2 angles;
uniform float extent = 1.0;
vec3 local_point(vec3 v){
	vec2 c = cos(angles), s = sin(angles);
	v.yz = mat2(vec2(c.x,s.x),vec2(-s.x,c.x))*v.yz;
	v.xz = mat2(vec2(c.y,s.y),vec2(-s.y,c.y))*v.xz;
	return v;
}
void fragment(){
	vec3 start = local_point(vec3((UV*2.0-1.0)*extent, 3.0));
	vec3 dir = local_point(vec3(0.0,0.0,-1.0));
	vec3 inv = mix(vec3(-1.0),vec3(1.0),step(vec3(0.0),dir))/max(abs(dir),vec3(0.00001));
	vec3 a = (-1.0-start)*inv, b = (1.0-start)*inv;
	vec3 near_t = min(a,b), far_t = max(a,b);
	float t = max(near_t.x,max(near_t.y,near_t.z));
	if(t > min(far_t.x,min(far_t.y,far_t.z))) discard;
	vec3 p = start + dir*t;
	vec4 col;
	float light;
	if(t == near_t.x){
		vec2 uv = vec2(-sign(p.x)*p.z,p.y)*0.5+0.5;
		col = p.x>0.0 ? texture(right_face,uv) : texture(left_face,uv);
		light = 0.64 + 0.19*abs(dir.x);
	} else if(t == near_t.y){
		vec2 uv = vec2(p.x,-sign(p.y)*p.z)*0.5+0.5;
		col = p.y>0.0 ? texture(bottom_face,uv) : texture(top_face,uv);
		light = 0.76 + 0.21*abs(dir.y);
	} else {
		vec2 uv = vec2(sign(p.z)*p.x,p.y)*0.5+0.5;
		col = p.z>0.0 ? texture(TEXTURE,uv) : texture(back_face,uv);
		light = 0.68 + 0.32*abs(dir.z);
	}
	if(col.a < 0.1 && extent > 1.04) col = vec4(0.22,0.15,0.24,1.0);
	COLOR = vec4(col.rgb*light,col.a);
}"""
	var token := throw_id
	var motions := {}
	var fast:bool=builds.quick or Input.is_key_pressed(KEY_SHIFT)
	var speed:=1.85 if fast else 1.
	for i in targets:
		var d: TextureRect = die_rects[i]
		d.pivot_offset = d.size * 0.5
		var mat := ShaderMaterial.new()
		mat.shader = roll_shader
		mat.set_shader_parameter("extent", 1.74)
		var spin := Vector2(randf_range(4.9, 6.0), randf_range(3.25, 4.3) * (1.0 if i % 2 else -1.0))
		mat.set_shader_parameter("angles", spin)
		d.scale = Vector2.ONE * 1.74
		d.material = mat
		var final_face := _die_tex(i, shown_face(i))
		d.texture = final_face
		var front := int(cur[i])
		var side := (mini(front, 5 - front) + 1) % 3
		var top := (side + 1) % 3
		var indices := [5 - front, side, 5 - side, top, 5 - top]
		var labels := ["back_face", "left_face", "right_face", "top_face", "bottom_face"]
		for j in 5:
			var face: Dictionary = dice[i][indices[j]] if not fears.hidden[i] else shown_face(i)
			if j == 0 and uncanny.has("seven") and randf() < 0.18:
				face = {"v":7,"mod":""}
			mat.set_shader_parameter(labels[j], _die_tex(i, face))
		motions[i] = [0.46 + 0.028 * targets.find(i) + randf_range(0.0, 0.045), randf_range(-4.0, 4.0), spin]
		die_tags[i].text = ""
	var t := 0.0
	while not motions.is_empty():
		await get_tree().process_frame
		if not is_inside_tree() or token != throw_id:
			return
		t += get_process_delta_time()*speed
		for i in motions.keys():
			var data: Array = motions[i]
			var d: TextureRect = die_rects[i]
			var p := clampf(t / data[0], 0.0, 1.0)
			if p >= 1.0:
				motions.erase(i)
				d.material = null
				d.position = DIE_HOME
				d.rotation = 0.0
				d.texture = _die_tex(i, shown_face(i))
				d.scale = Vector2.ONE
				_land(i,speed)
				continue
			# The die hits once, then skips with less height and angular momentum.
			var air:=p/.74 if p<.74 else (p-.74)/.26
			var lift:=4.*air*(1.-air)*(1. if p<.74 else .23)
			var remain:=pow(1.-p,1.55)
			if not menus.flashes_ok:
				lift*=.2
				remain*=.18
			var extent := 1.0 + 0.74 * minf(1.0, remain * 14.0)
			var spin: Vector2 = data[2]
			d.material.set_shader_parameter("angles", spin * remain)
			d.material.set_shader_parameter("extent", extent)
			d.position = DIE_HOME + Vector2(data[1]*lift,-(11.+DIE_LIFT[i])*lift)
			d.rotation = signf(spin.y) * 0.055 * sin(PI * p)
			d.scale = Vector2.ONE * extent * (1.0 - 0.15 * lift)
	await get_tree().create_timer(0.23/speed).timeout
	if token == throw_id:
		_roll_done()


const DIE_HOME := Vector2(12, 10)


func _draw_die_shadow(shadow: Control) -> void:
	for ring in 5:
		shadow.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.18))
		shadow.draw_circle(Vector2.ZERO, 24.0 - ring * 2.4, Color(0.10, 0.16, 0.17, 0.065), true, -1, true)


func _die_gesture(i: int, dt: float, free: bool) -> void:
	var d: TextureRect = die_rects[i]
	var shadow: Control = die_shadows[i]
	shadow.visible = d.visible and phase == "play"
	var height := clampf((DIE_HOME.y - d.position.y) / 17.0, 0.0, 1.0)
	shadow.scale = Vector2.ONE * (1.0 - 0.33 * height)
	shadow.modulate.a = 1.0 - 0.68 * height
	var moving: bool = die_motion.has(i) and die_motion[i].is_valid()
	if not free or moving or sleepy[i] or hz == null or anim.tip_die == d or hz.gone(i):
		if posing[i] and not moving and not busy:
			d.scale = Vector2.ONE
			d.position.y = 2.0 if held[i] else DIE_HOME.y
			if anim.tip_die != d:
				d.rotation = 0.0
		posing[i] = false
		die_interest[i] = 0.0
		return
	posing[i] = true
	var mouse: Vector2 = d.get_parent().get_local_mouse_position()
	var over := Rect2(11, 1, 50, 58).has_point(mouse)
	die_interest[i] = lerpf(die_interest[i], float(over), 1.0 - exp(-15.0 * dt))
	var attention: float = die_interest[i]
	var beat := fposmod(t_time + i * 0.71, DIE_BEATS[i])
	var spring := maxf(0.0, 1.0 - pow((beat - 0.32) / 0.19, 2.0))
	if i == 3 or i == 1:
		spring += 0.5 * maxf(0.0, 1.0 - pow((beat - 0.68) / 0.14, 2.0))
	var pulse := sin(t_time * (2.4 + i * 0.24) + i * 2.1)
	var energy := 0.22 if held[i] else (0.58 if cur[i] >= 0 else 1.0)
	var press := maxf(0.0, 1.0 - absf(beat - 0.08) / 0.08)
	var stretch := energy * (0.016 * pulse + 0.044 * spring - 0.056 * press)
	d.scale = Vector2(1.0 - stretch * 0.64, 1.0 + stretch) * (1.0 + attention * 0.05)
	d.position.y = (2.0 if held[i] else DIE_HOME.y) - 24 * stretch - DIE_LIFT[i] * spring * energy - attention * 2.2
	d.rotation = energy * (pulse * (0.047 if i == 4 else 0.014) + spring * (0.085 if i % 2 else -0.075)) + attention * clampf((mouse.x - 36) * 0.003, -0.06, 0.06)


func _land(i: int,speed:=1.) -> void:
	var d: TextureRect = die_rects[i]
	sfx.play("die_hit%d" % (randi() % 6), -6.0)
	d.scale = Vector2.ONE
	if not menus.flashes_ok:return
	var tw := d.create_tween()
	tw.set_speed_scale(speed)
	die_motion[i] = tw
	var bounce: float = 2.0 + DIE_LIFT[i]
	tw.tween_property(d, "scale", Vector2(1.065, 0.91), 0.038)
	tw.parallel().tween_property(d, "position:y", DIE_HOME.y + 2.0, 0.038)
	tw.tween_property(d, "position:y", DIE_HOME.y - bounce, 0.083).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(d, "scale", Vector2(0.97, 1.035), 0.075)
	tw.parallel().tween_property(d, "rotation", 0.064 if i % 2 else -0.064, 0.075)
	tw.tween_property(d, "position:y", DIE_HOME.y, 0.093).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(d, "rotation", 0.0, 0.093)
	tw.parallel().tween_property(d, "scale", Vector2.ONE, 0.093)


func _roll_done() -> void:
	busy = false
	for d in die_rects:
		d.rotation = 0.0
	refresh()
	if tut == 0:
		tut = 1
		say("Yay! Click a die to KEEP it. Then ROLL again to re-roll the others!", "happy")
		hint_btn = roll_btn
	elif tut == 1 and rolls <= 1:
		tut = 2
		say("Nice! Happy with your dice? Press SCORE. I'll find the best combo!", "happy")
		hint_btn = score_btn
	elif rolls == 0:
		say("One last change? Try June's moves or SCORE." if round_n >= 2 and notebook.spent.has(false) else "Last roll used! Time to SCORE!", "happy")
		hint_btn = score_btn
	smack.check(last_rolled)
	anim.on_roll_done()


func hold(i: int, by_pip := false) -> void:
	if busy or (scene() and not by_pip):
		return
	if phase == "play" and sleepy[i]:
		# Tending: wake a sleepy friend. Costs a little Glow, calms the distortion.
		sleepy[i] = false
		glow -= 2.0
		_distort(-0.05)
		_hop(i)
		sfx.play("hop")
		refresh()
		return
	if phase == "shop" and pending != "":
		apply_sticker(i)
		return
	if phase != "play" or cur[0] < 0:
		return
	if not by_pip and fears.click(i):
		return
	if rolls <= 0 and round_n < 2:
		say("No rolls left to keep for! Press SCORE!", "worried")
		return
	anim.cancel_tip()
	held[i] = not held[i]
	anim.on_hold(i)
	if held[i]:
		arc.on_hold(i)
	meta.repeat("hold:%d" % i)
	sfx.play("hold")
	# A touch you can feel: kept, it pops up and settles; let go, it drops back with a little knock.
	var d: TextureRect = die_rects[i]
	d.pivot_offset = d.size * 0.5
	if die_motion.has(i) and die_motion[i].is_valid():
		die_motion[i].kill()
	d.rotation = 0.0
	var from_y := d.position.y
	refresh()
	var to_y := d.position.y
	d.position.y = from_y
	var tw := d.create_tween()
	die_motion[i] = tw
	tw.tween_property(d, "position:y", to_y, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel()
	if held[i]:
		tw.tween_property(d, "scale", Vector2(1.14, 1.14), 0.06).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(d, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		sfx.play("die_hit%d" % (randi() % 6), -16.0)
		tw.tween_property(d, "scale", Vector2(1.06, 0.9), 0.05)
		tw.tween_property(d, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_die_input(event: InputEvent, i: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		hold(i)


## real: the hand is being scored, so luck is rolled for. Otherwise he only looks at it.
func _evaluate(faces:Array,real:=false)->Dictionary:
	var ready:=[]
	for i in 5:
		if powers.ready(i) and not sleepy[i]:ready.append(i)
	var with:Dictionary=builds.context(coins,ready)
	with.merge({"played":played_hands,"left":hands,"glow":glow/maxf(1.,hz.glow_max()),"marble":marble and played_hands==0,"grown":grown,"wishing":wishing})
	if real:with["luck"]=luck
	return R.evaluate(faces,charms,rolls,momentum,levels,round_n-1,with)

func do_score() -> void:
	if busy or phase != "play" or scene():
		return
	if cur[0] < 0:
		_mistake("There's nothing to score yet. Roll first.")
		return
	cancel_die_motion()
	fears.on_score()
	var r := _evaluate(_cur_faces(),true)
	builds.commit(r.t,rolls,charms,levels,r.effects)
	meta.hand_scored()
	offer.scored(r["t"], rolls)
	meta.repeat("score:" + str(r["t"]))
	levels[r["t"]] = levels.get(r["t"], 0) + 1  # this combo grows for the rest of the run
	# Horror bookkeeping: scoring costs Glow; using every last roll is a hungry habit.
	glow -= 2.0
	_distort(0.03 if rolls == 0 else -0.02 * rolls)
	for i in 5:
		if held[i] and int(dice[i][cur[i]]["v"]) == 6:
			hz.sixes_kept += 1
	var total: int = r["total"]
	if powers.double:
		powers.double = false
		total *= 2  # Mags
	var seat_bonus: int = seat.claim(self, r["idx"])
	total += seat_bonus + fears.bonus(r)
	var knew_power_tip:bool=hz.answers.has("power_tip")
	powers.on_score(r["idx"])
	score += total
	if clock.enabled:
		clock.score(clock.data(hz.answers,legacy_story()),score>=target)
		campaign.scored()
	coins += r["gold"]
	hands -= 1
	played_hands += 1
	for i in r["idx"]:
		if dice[i][cur[i]]["mod"] == "heart":
			glow = minf(hz.glow_max(), glow + 8.0*int(dice[i][cur[i]].get("lv", 1)))
	if charms.has("momentum") and R.BIG.has(r["t"]):
		momentum += 1
	if charms.has("sock"): grown["sock"] = int(grown.get("sock", 0)) + int(r.misses)
	for i in r.cracked: _crack(i)
	_charms_fire(r.fired)
	last_text = "%s for %d" % [R.HANDS[r["t"]][0], total]
	if friendship.enabled:friendship.observe(self,r,score>=target)
	# Four alike, or a goal missed by a hair: Pip can't sit still.
	var near := ""
	near_miss = false
	if score < target and not fears.active:
		if score >= target * 0.88: near = "nearly"
		elif r["t"] == "four": near = "nearly_five"
	var can_talk := near == "" and seat_bonus == 0 and tut < 0 and (seen_shop or score < target)
	var dared: bool = dares.scored(r, total, rolled, _cur_faces().map(func(f): return int(f["v"])), score >= target)
	can_talk = can_talk and not dared
	arc.on_scored(r, total, can_talk)
	can_talk = can_talk and not arc.spoke_now
	if friends:
		product.spoke_now = false
		friends.on_scored(can_talk)
		if can_talk and not friends.spoke_now:
			product.on_scored()
		puppet.maybe(friends.hands_this_run)
	_pop("+%d" % total,r.t)
	for n in r["idx"].size():
		_hop(r["idx"][n], n * 0.06, true)
		_tally(r["idx"][n], n)
	sfx.play("hop", -6.0)
	sfx.play("pop")
	if r["t"] == "five" or total >= target:
		sfx.play("jackpot", -2.0-collapse.attenuation(self))
	elif R.BIG.has(r["t"]):
		sfx.play("combo", -3.0-collapse.attenuation(self))
	if hands == 1 and score < target:
		sfx.play("heart", -2.0)  # last hand
	if r["gold"] > 0:
		sfx.play("coin")
	if R.BIG.has(r["t"]):
		_shake()
	if meter_go: meter_go.kill()
	meter_go = create_tween()
	meter_go.tween_property(meter_fill, "size:x", meter_wide(), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	meter_fill.modulate = Color(1.6, 1.6, 1.6)  # it flashes as it fills, then settles
	create_tween().tween_property(meter_fill, "modulate", Color.WHITE, 0.45)
	var friend := ""
	if R.BIG.has(r["t"]):
		var who := []
		for i in r["idx"]:
			if not quiet(i):
				who.append(i)
		if not who.is_empty():
			var i: int = who.pick_random()
			# "swap": someone says another friend's catchphrase.
			var said: String = catch((i + 1) % 5) if uncanny.has("swap") else catch(i)
			# A copy, late on, sometimes remembers something that didn't happen. Check the Ledger.
			if hz.replaced[i] and L.phase_of(srun()) >= 4 and not flashes.copy_said and randf() < 0.1 and flashes.can_beat():
				var mem: String = flashes.copy_memory()
				if mem != "":
					said = mem
					flashes.copy_said = true
					flashes.beat(30.0, 10.0)
			friend = "%s: \"%s\"" % [FRIENDS[i]["n"], said]
	var msg: String = LINES["good"].pick_random() if total >= target * 0.4 else LINES["meh"].pick_random()
	if uncanny.has("again") and total >= target * 0.4 and randf() < 0.5:
		msg = "Again! Again! Again!"
	if near != "":
		msg = LINES[near].pick_random()
	elif uncanny.has("deflect") and randf() < 0.35:
		msg = "Hehe! Don't worry about it! Roll!"
	# Pip still talks to friends who are gone.
	for i in r["idx"]:
		if hz.gone(i) and randf() < 0.6:
			msg = "Nice roll, %s- ...nice roll!" % FRIENDS[i]["n"]
			friend = ""
			break
	if uncanny.has("silence") and not scared_this_run and R.BIG.has(r["t"]) and flashes.can_beat():
		flashes.beat(60.0, 30.0)
		_silence()
	var expr := "happy"
	hint_btn = null
	held = [false, false, false, false, false]
	if tut == 2:
		tut = -1
		msg = "That's one hand! Fill the green bar before your 4 hands run out!"
		_save()
	_save()  # so Pip knows where you were if you quit (or the game is closed)
	if score >= target:
		coins += 3 + hands
		phase = "shop"
		builds.shop_opens("sample" in Lucky.effective(charms) and demo == null)
		fears.round_over()
		_save()  # a finished fear round is kept
		flashes.play_safe()  # the safe room has its own sound
		glow = minf(hz.glow_max(), glow + 50.0)
		sleepy = [false, false, false, false, false]
		sfx.play("win",-collapse.attenuation(self))
		_gen_shop()
		if not seen_shop:
			seen_shop = true
			_save()
			msg = "Shop time! The tiny dice under each friend are their 6 sides. A sticker replaces their lowest plain side!"
		else:
			msg = LINES["win"].pick_random()
	elif hands <= 0:
		near_miss = near == "nearly"
		_end_run(LINES["nearly"].pick_random() + " " + str(target - score) + " more!" if near == "nearly" else LINES["lose"].pick_random(), "You reached round %d.\nBest ever: round %d.", "hands")
		return
	else:
		new_hand()
	if seat_bonus > 0 and not scene():
		seat.speak(self)
	elif not dared and not arc.spoke_now and not friends.spoke_now and not product.spoke_now and not scene() and (near != "" or not hiccup.after_score()):
		say(msg, expr, friend)
		var tip_due:bool=not knew_power_tip and hz.answers.has("power_tip")
		if friendship.enabled and can_talk and not tip_due and not uncanny.has("silence") and (friend=="" or (not uncanny.has("swap") and not hz.replaced.has(true))):
			if not collapse.offer(self):friendship.queue_chat(self)
	refresh()


## Each scoring die calls out its value in turn, a tick rising in pitch with each one.
func _tally(i: int, n: int) -> void:
	var value := int(dice[i][cur[i]]["v"])
	var token := throw_id
	await get_tree().create_timer(n * 0.065).timeout
	if not is_inside_tree() or token != throw_id:
		return
	var d: TextureRect = die_rects[i]
	var l := Label.new()
	l.text = "+%d" % value
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color("fff4d6"))
	l.add_theme_color_override("font_outline_color", Color("3a2030"))
	l.add_theme_constant_override("outline_size", 4)
	_px(l)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(48, 20)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var holder: Control = d.get_parent()
	l.position = d.position + Vector2(d.size.x * 0.5 - 24, -10)
	holder.add_child(l)
	if not collapse.absent(self,i):
		sfx.play_pitched("blip", -10.0, 1.0 + n * 0.12)
	var tw := l.create_tween().set_parallel()
	tw.tween_property(l, "position:y", l.position.y - 14.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.3).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)


func _pop(text: String,kind:="" ) -> void:
	var l := Label.new()
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.text = text
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_color_override("font_color", PINK)
	if kind in R.BIG:
		l.add_theme_color_override("font_color",Color("b96508") if kind in ["five","four"] else Color("6d4298"))
		var badge:=Label.new()
		badge.text=R.HANDS[kind][0]
		badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		badge.size=Vector2(200,22)
		badge.position=Vector2(0,-18)
		badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
		badge.add_theme_color_override("font_color",INK)
		badge.add_theme_font_size_override("font_size",15)
		_px(badge)
		l.add_child(badge)
	l.add_theme_color_override("font_outline_color", Color.WHITE)
	l.add_theme_constant_override("outline_size", 6)
	_px(l)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(200, 40)
	l.position = Vector2(120, 170)
	stage.add_child(l)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", 124.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.5)
	tw.chain().tween_callback(l.queue_free)


func _shake() -> void:
	var tw := create_tween()
	for k in 6:
		tw.tween_property(stage, "position", Vector2(randf_range(-3, 3), randf_range(-3, 3)), 0.03)
	tw.tween_property(stage, "position", Vector2(-1.0 if uncanny.has("shift") else 0.0, 0), 0.03)


# ---------- Shop ----------

func _item(it: Dictionary) -> Dictionary:
	if it["k"] == "r":
		var lost: String = hz.latest_lost()
		return {"n": "Return", "c": 4 + 2 * hz.returns, "d": "Bring back %s." % lost}
	if it["k"] == "b":
		return {"n": "A Box", "c": 2, "d": "Don't open it."}
	if it["k"] == "n":
		return {"n": "Old Note", "c": 1, "d": "Someone left this behind."}
	if it["k"] == "c":
		if builds.enabled and it.has("intro"):return it.intro
		for c in _all_charms():
			if c["id"] == it["id"]:
				return c
	if it["k"] == "i":
		if it.id in Lucky.FOOD:return Lucky.FOOD[it.id]
		return Pantry.FOOD[it.id] if it.id in Pantry.FOOD else R.ITEMS[it.id]
	return _stamp(it.id)

func _all_charms() -> Array:
	return R.CHARMS+builds.CARDS+Lucky.CARDS

func _stamp_color(id: String):
	return Lucky.COLORS.get(id, Pantry.COLORS.get(id))

func _stamp(id:String)->Dictionary:
	if id in Lucky.STAMPS:return Lucky.STAMPS[id]
	return Pantry.STAMPS[id] if id in Pantry.STAMPS else R.FACES[id]


func _gen_shop() -> void:
	var more:bool=builds.joined and not builds.enabled and demo==null
	var pool:Array=R.CHARMS+(builds.CARDS if builds.enabled or more else [])
	if demo:pool=demo.only(R.CHARMS,demo.CHARMS)
	var offers:=Pantry.deal(pool,charms,round_n,builds.refreshes,builds.enabled,builds.enabled)
	if more:offers=builds.join(offers,charms)
	if not builds.enabled and demo==null:offers=Lucky.deal(offers,charms,round_n)
	var fk:Array=R.FACES.keys()
	var food:Array=R.ITEMS.keys()
	if not builds.enabled:
		fk.append_array(Lucky.STAMPS.keys())
		food.append_array(Lucky.FOOD.keys())
	if builds.enabled or more:
		fk.append_array(Pantry.STAMPS.keys())
		food.append_array(Pantry.FOOD.keys())
		for id in builds.stock:food.erase(id)
	if demo:
		fk=demo.FACES.duplicate()
		food=demo.ITEMS.duplicate()
	fk.shuffle()
	shop=[]
	for c in offers:
		var entry:={"k":"c","id":c.id}
		if c.has("partner"):entry.intro=c
		shop.append(entry)
	shop.append({"k":"f","id":fk[0]})
	shop.append({"k":"i","id":food.pick_random()})
	if round_n>=2 and not box.have and demo==null and randf()<.28:shop[-1]={"k":"b","id":"box"}
	if builds.refreshes==0:cups.shop_opens()
	# Return: bring back something that was lost (phase 3+, or as soon as anything is lost).
	if hz.latest_lost() != "" and (L.phase_of(srun()) >= 3 or hz.nib_gone() or hz.steps >= 2):
		shop.append({"k": "r", "id": "return"})
	# A note from the Maker, hidden among the charms.
	elif hz.next_note(srun()) >= 0 and randf() < 0.35:
		shop.append({"k": "n", "id": "note"})
	if shop.size() > 4:
		shop.remove_at(3)  # the shop only fits 4 cards: Return or a note takes a sticker's place
	_build_shop()


func _build_shop() -> void:
	if demo: demo.shop_opens()
	for c in shop_row.get_children():
		c.queue_free()
	if shop.is_empty():
		var l := Label.new()
		l.text = "Sold out!"
		shop_row.add_child(l)
		return
	for j in shop.size():
		var d := _item(shop[j])
		# The whole card is one button: name, description, price.
		var card := _mk_btn("", buy.bind(j))
		card.tooltip_text=d.d
		if builds.enabled or builds.joined and demo==null:
			var id:String=shop[j].id
			var hint:String=Pantry.TIPS.get(id,"")
			if d.has("partner"):hint="Opening offer: save %d coin. Pairs with %s. "%[Pantry.INTRO_DISCOUNT,d.partner]+hint
			if id in Pantry.FOOD and id!="cocoa":hint+=" Next round only. Triggers once."
			if id=="receipt":hint+=" Up to %d coins."%builds.receipt_limit
			card.tooltip_text=(d.d+"\n"+hint.strip_edges()).strip_edges()
		card.custom_minimum_size = Vector2(160, 62)
		shop_row.add_child(card)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", -5)
		v.position = Vector2(5, 0)
		v.size = Vector2(150, 60)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(v)
		# Top line: name on the left, coin + price on the right.
		var top := HBoxContainer.new()
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(top)
		var n := Label.new()
		n.text = d["n"]
		n.add_theme_color_override("font_color", PINK)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(n)
		var ci := TextureRect.new()
		ci.texture = icon_tex["coin"]
		ci.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ci.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ci.custom_minimum_size = Vector2(12, 16)
		ci.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(ci)
		var pr := Label.new()
		pr.text = str(d["c"])
		pr.add_theme_color_override("font_color", Color("b97a12"))
		pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_child(pr)
		var ds := Label.new()
		ds.text = Pantry.SHORT.get(shop[j].id,d.d)
		ds.add_theme_font_size_override("font_size",14)
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.custom_minimum_size = Vector2(150, 0)
		ds.max_lines_visible = 2
		ds.add_theme_color_override("font_color", SOFT)
		ds.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(ds)
		for sz in [14,13,12,11]:
			ds.add_theme_font_size_override("font_size",sz)
			if ds.get_theme_font("font").get_multiline_string_size(ds.text,HORIZONTAL_ALIGNMENT_LEFT,148,sz,-1,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND).y<=2.05*ds.get_line_height():break


func buy(j: int) -> void:
	if pending != "":
		say("Stick your sticker on a friend first! Click a die.", "worried")
		return
	var it: Dictionary = shop[j]
	var d := _item(it)
	if coins < d["c"]:
		say("Not enough coins! Hehe.", "worried")
		return
	if (it["k"] == "c" or it["id"] == "grab") and charms.size() >= 5:
		say("Your pockets are full! (5 charms max)", "worried")
		return
	var from: Vector2 = shop_row.get_child(j).global_position if j < shop_row.get_child_count() else Vector2(200, 260)
	coins -= d["c"]
	builds.spent+=d["c"]
	sfx.play("buy")
	shop.remove_at(j)
	if it["k"] == "r":
		_do_return()
		_build_shop()
		refresh()
		return
	if it["k"] == "n":
		var k: int = hz.next_note(srun())
		if k >= 0:
			hz.notes.append(k)
			_save()
			say("\"%s\"   ...Who wrote that? Hehe. Don't worry about it!" % Horror.NOTES[k]["t"], "worried")
		_build_shop()
		refresh()
		return
	if it["k"] == "b":
		box.buy()
		_build_shop()
		refresh()
		return
	if it["k"] == "i":
		_use_treat(it["id"])
		_build_shop()
		refresh()
		return
	if it["k"] == "c":
		sel_charm = ""
		_got(it["id"])
		if Uneasy.LINES.has(it["id"]):
			say(Uneasy.LINES[it["id"]][0], "worried")
		else:
			say("Yay! Keep it close, okay?" if it["id"] == "still" else "Ooh, good pick!", "happy")
		_fly_charm(d["n"], from)
	else:
		pending = it["id"]
		say("Now click a friend to stick it on!", "happy")
		_show_sticker_cursor(it["id"], from + Vector2(70, 20))
		update_cursor()
	_build_shop()
	refresh()


## A new charm lies at the bottom of the row.
func _got(id: String) -> void:
	charms.append(id)
	grown.erase(id)
	if id == "raffle": grown["raffle"] = luck.randi_range(1, 6)


func _use_treat(id: String) -> void:
	if id in Lucky.FOOD:
		_use_lucky(id)
		return
	if id in Pantry.FOOD:
		if id=="cocoa":
			for i in 5:
				if not hz.gone(i) and not sleepy[i]:powers.charge[i]=mini(powers.need(i),powers.charge[i]+1)
		elif id not in builds.stock:builds.stock.append(id)
		say(Pantry.FOOD[id].d)
		sfx.play("treat")
		return
	match id:
		"snack":
			treat["hands"] += 1
			say("Snack time! +1 hand next round. Nom!", "happy")
		"juice":
			treat["rolls"] += 1
			say("Juice box! Every hand next round gets +1 roll!", "happy")
		"penny":
			treat["goal"] *= 0.85
			say("A lucky penny! Next round will be a little easier.", "happy")
		"tea":
			glow = minf(hz.glow_max(), glow + 40.0)
			say("Mmm. Warm. ...I can feel it go all the way down.", "happy")
		"marble":
			treat["marble"] = true
			say("Ooh, a marble! Your first hand next round scores x1.5!", "happy")
		"sugar":
			treat["sugar"] = true
			say("Sugar! Now I'm feeling brave. My next dare pays double!", "happy")
		"book":
			var best := "pair"
			for k in levels:
				if int(levels[k]) > int(levels.get(best, 0)):
					best = k
			levels[best] = int(levels.get(best, 0)) + 2
			say("Practice makes perfect! %s leveled up twice!" % R.HANDS[best][0], "happy")
	sfx.play("treat")


const Uneasy := preload("res://scripts/uneasy.gd")
var uneasy_said := {}
var uneasy_times := {}


func sell_price(id: String) -> int:
	for c in _all_charms():
		if c["id"] == id:
			return maxi(1, int(c["c"]) / 2)
	return 1


## Click a charm to select it, then press Sell.
func _charm_clicked(id: String) -> void:
	if busy or not (phase in ["play", "shop"]):
		return
	sel_charm = "" if sel_charm == id else id
	sfx.play("blip")
	# Some things Pip would rather not see picked up. Once each a round, or it is only a joke.
	if sel_charm != "" and Uneasy.LINES.has(id) and not uneasy_said.get(id, -1) == round_n:
		var said: int = uneasy_times.get(id, 0)
		uneasy_said[id] = round_n
		uneasy_times[id] = said + 1
		say(Uneasy.LINES[id][1 + said % 2], "worried")
	refresh()


func sell_charm(id: String) -> void:
	if busy or not charms.has(id):
		return
	var p := sell_price(id)
	charms.erase(id)
	grown.erase(id)
	coins += p
	sel_charm = ""
	if id == "momentum":
		momentum = 0
	sfx.play("sell")
	if id == "still":
		hz.answers["sold_still"] = int(hz.answers.get("sold_still", 0)) + 1
		say("...Oh. You sold it. That's okay. It didn't do anything anyway. ...Right?", "worried")
	elif Uneasy.LINES.has(id):
		say(Uneasy.LINES[id][3], "worried")
	else:
		say("Sold for %d coins! Bye bye, %s!" % [p, _item({"k": "c", "id": id})["n"]], "happy")
	_save()
	refresh()


# ---------- Shop animations ----------

## The bought charm's name pops up, flies into the Charms box, and lands with a sparkle.
func _fly_charm(text: String, from: Vector2) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_color_override("font_color", PINK)
	l.add_theme_color_override("font_outline_color", Color.WHITE)
	l.add_theme_constant_override("outline_size", 6)
	l.position = from
	l.z_index = 20
	stage.add_child(l)
	var to := charms_panel.position + Vector2(8, 30 + (charms.size() - 1) * 16)
	var tw := create_tween()
	tw.tween_property(l, "position", from + Vector2(0, -24), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.12)
	tw.tween_property(l, "position", to, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(l, "scale", Vector2(0.5, 0.5), 0.4)
	tw.tween_callback(func():
		l.queue_free()
		sfx.play("sparkle")
		_sparkle(to + Vector2(30, 8), PINK)
		refresh()
		var last: Control = charms_box.get_child(charms_box.get_child_count() - 1)
		last.pivot_offset = Vector2(0, 8)
		last.scale = Vector2(1.6, 1.6)
		create_tween().tween_property(last, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		for k in 5:
			_hop(k, k * 0.05))


## While a sticker waits to be placed, it floats next to the mouse.
func _show_sticker_cursor(mod: String, from: Vector2) -> void:
	if sticker_cursor:
		sticker_cursor.queue_free()
	sticker_cursor = TextureRect.new()
	sticker_cursor.texture = A.mini_face(_stamp_color(mod),_stamp(mod).v,mod) if _stamp_color(mod)!=null else A.sticker(mod)
	sticker_cursor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sticker_cursor.stretch_mode = TextureRect.STRETCH_SCALE
	sticker_cursor.size = Vector2(30, 30)
	sticker_cursor.pivot_offset = Vector2(15, 26)
	sticker_cursor.position = from
	sticker_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sticker_cursor.z_index = 30
	stage.add_child(sticker_cursor)
	sticker_cursor.scale = Vector2(0.2, 0.2)
	create_tween().tween_property(sticker_cursor, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Little coloured squares that burst out and fade.
func _sparkle(at: Vector2, col: Color, n := 10) -> void:
	for k in n:
		var s := ColorRect.new()
		s.color = [col, Color.WHITE, Color("ffd36e")][k % 3]
		s.size = Vector2(2, 2)
		s.position = at
		s.z_index = 25
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(s)
		var dir := Vector2.from_angle(TAU * k / n + randf() * 0.4) * randf_range(14, 26)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(s, "position", (at + dir).round(), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(s, "modulate:a", 0.0, 0.3).set_delay(0.2)
		tw.chain().tween_callback(s.queue_free)


## A friend does a happy little hop (their die and face). A quiet friend does not.
func _hop(i: int, delay := 0.0, scoring := false) -> void:
	if quiet(i):
		return
	var d: TextureRect = die_rects[i]
	if die_motion.has(i) and die_motion[i].is_valid():
		die_motion[i].kill()
	var home := 2.0 if not scoring and held[i] and phase == "play" and cur[0] >= 0 else 10.0
	var tw := d.create_tween()
	die_motion[i] = tw
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(d, "scale", Vector2(1.15, 0.85), 0.06)
	tw.tween_property(d, "scale", Vector2(0.9, 1.12), 0.08)
	tw.parallel().tween_property(d, "position:y", home - 10, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(d, "position:y", home, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(d, "scale", Vector2(1.12, 0.88), 0.14)
	tw.tween_property(d, "scale", Vector2.ONE, 0.1)
	friend_hop[i] = 1.0


func _on_side_input(event: InputEvent, i: int, j: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and phase == "shop" and pending != "":
		apply_sticker(i, j)


## side = which of the 6 sides (clicking a tiny die). -1 = the lowest plain side, or stack on the same sticker.
func apply_sticker(i: int, side := -1) -> void:
	if anim_lock:
		return
	var faces: Array = dice[i]
	var k := side
	if k < 0:
		for j in faces.size():
			if faces[j]["mod"] == "" and (k < 0 or faces[j]["v"] < faces[k]["v"]):
				k = j
	if k < 0:
		for j in faces.size():
			if faces[j]["mod"] == pending:
				k = j
	if k < 0:
		say("%s is covered in stickers! Click one of their tiny dice to stick over it." % FRIENDS[i]["n"], "worried")
		return
	var mod := pending
	var stack: int = int(faces[k].get("lv", 1)) + 1 if faces[k]["mod"] == mod else 1
	var f: Dictionary = _stamp(mod)
	pending = ""
	update_cursor()
	anim_lock = true
	var slot: Control = faces_lbls[i].get_child(k)
	var st := sticker_cursor
	sticker_cursor = null
	var tw := create_tween()
	if st:
		tw.tween_property(st, "global_position", slot.global_position - Vector2(5, 5), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(st, "rotation", TAU, 0.22)
		tw.tween_property(st, "scale", Vector2(0.5, 0.5), 0.06)
	tw.tween_callback(func():
		if st:
			st.queue_free()
		faces[k] = {"v": f["v"], "mod": mod, "lv": stack}
		sfx.play("stick")
		refresh()
		slot.scale = Vector2(2.2, 2.2)
		create_tween().tween_property(slot, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_sparkle(slot.global_position + Vector2(5, 5), Color("ff9cc0"), 12)
		_hop(i)
		var line: String = catch(i)
		if quiet(i):
			line = "..."
		say(("Stacked! %s's sticker got stronger!" if stack > 1 else "%s looks so fancy now!") % FRIENDS[i]["n"], "happy", "%s: \"%s\"" % [FRIENDS[i]["n"], line])
		anim_lock = false
		album.refresh())


func reroll_shop() -> void:
	if phase!="shop" or anim_lock or is_instance_valid(dive_room):return
	if pending != "":
		say("Stick your sticker on a friend first! Click a die.", "worried")
		return
	var price:=builds.cost()
	if coins < price:
		say("Rerolling the shop costs %d coins!"%price, "worried")
		return
	coins -= price
	builds.spent+=price
	builds.refreshes+=1
	if builds.free:builds.free=false
	else:builds.paid+=1
	if "window" in charms:grown["window"]=int(grown.get("window",0))+1
	sfx.play("coin")
	_gen_shop()
	refresh()
	_price_up()
	if builds.paid in [4,8] and demo==null:say(LINES["reroll"][0 if builds.paid==4 else 1]%builds.cost(),"happy" if builds.paid==4 else "normal")


var next_button: Button
const Demo := preload("res://scripts/demo.gd")
var demo = null  # the playable demo (demo.gd). null in the full game


func next_round() -> void:
	if album.visible or anim_lock or phase != "shop":
		return
	if pending != "":
		say("Stick your sticker on a friend first! Click a die.", "worried")
		return
	if demo and demo.at_the_end():
		demo.pushed()
		return
	round_n += 1
	start_round()
	props.nudge()  # while you were in the shop, something on the table moved
	refresh()
	sfx.play("round")
	round_greeting()
	meta.desk_transition()


func round_greeting() -> void:
	if round_n == 2:
		say("June made two moves. Use each once this round, even after the last roll.", "happy")
	else:
		say(LINES["round"].pick_random() % round_n, "happy")
	refresh()


# ---------- Drawing the state ----------

func _die_tex(i: int, face: Dictionary) -> ImageTexture:
	var mod: String = face["mod"]
	var key := "%d_%d_%s_%s" % [i, face["v"], mod, hz.gone(i)]
	if not die_cache.has(key):
		var body: Color = R.TINT[mod] if mod in ["gold", "mult", "pal", "moon", "heart", "shy"] else _fcolor(i)
		if _stamp_color(mod)!=null:body=_stamp_color(mod)
		var pips: bool = face["v"] > 0 and not (mod in ["x2", "plus", "wild"])
		die_cache[key] = A.die(body, face["v"], pips)
	return die_cache[key]


func _mini_tex(i: int, f: Dictionary) -> ImageTexture:
	var lv: int = int(f.get("lv", 1))
	var key := "m%d_%d_%s_%d_%s" % [i, f["v"], f["mod"], lv, hz.gone(i)]
	if not die_cache.has(key):
		die_cache[key] = A.mini_face(_stamp_color(f.mod) if _stamp_color(f.mod)!=null else _fcolor(i), f["v"], f["mod"], lv)
	return die_cache[key]


func _face_txt(f: Dictionary) -> String:
	match f["mod"]:
		"wild":
			return "W"
		"x2":
			return "x"
		"plus":
			return "+"
		"gold":
			return "$"
	return str(f["v"])


## One row of the status card: a word, then icons. Returns the icons.
func _icon_row(parent: Control, word: String, count: int) -> Array:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	parent.add_child(row)
	var l := Label.new()
	l.text = word
	l.custom_minimum_size = Vector2(56, 0)
	l.add_theme_color_override("font_color", SOFT)
	row.add_child(l)
	var out := []
	for i in count:
		var t := TextureRect.new()
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(24, 24)
		row.add_child(t)
		out.append(t)
	return out


var meter_go: Tween

## How much of the bar is green: exactly as much as there is of the goal. The panel makes the bar wider than METER_W.
func meter_wide() -> float:
	return maxf(METER_W, meter_fill.get_parent().size.x) * clampf(float(score) / maxf(1.0, target), 0.0, 1.0)

func refresh() -> void:
	if meter_go == null or not meter_go.is_running(): meter_fill.size.x = meter_wide()
	goal_lbl.size.x = maxf(METER_W, meter_fill.get_parent().size.x)
	round_lbl.text = "Round %d" % round_n
	run_lbl.text = "Run %d    Best round %d" % [played_runs(), best]
	goal_lbl.text = "%d / %d points" % [score, target]
	for i in hand_icons.size():
		hand_icons[i].texture = icon_tex["heart%s" % (i < hands)]
	for i in roll_icons.size():
		roll_icons[i].texture = icon_tex["roll%s" % (i < rolls)]
	coin_lbl.text = str(coins)
	for i in 5:
		var d: TextureRect = die_rects[i]
		if cur[i] < 0:
			d.texture = _die_tex(i, {"v": 0, "mod": ""})
			die_tags[i].text = "?"
		else:
			var face: Dictionary = shown_face(i)
			d.texture = _die_tex(i, face)
			die_tags[i].text = R.FACES[face["mod"]]["l"] if face["mod"] in ["x2", "plus", "wild"] else ""
		d.position.y = 2.0 if held[i] else 10.0
		kept_lbls[i].visible = held[i]
		# The row of tiny dice under each friend = that friend's 6 sides (shown in the shop).
		var row: HBoxContainer = faces_lbls[i]
		row.visible = phase == "shop"
		for j in 6:
			var f: Dictionary = dice[i][j]
			var t: TextureRect = row.get_child(j)
			t.texture = _mini_tex(i, f)
			t.tooltip_text = (_stamp(f.mod).n + " · " + _stamp(f.mod).d + ((" Stacked x%d!" % int(f.lv)) if int(f.get("lv", 1)) > 1 else "")) if f.mod != "" else "Plain %d"%f.v
			if pending!="":t.tooltip_text+="\n"+("Stack " if pending==f.mod else "Replace with ")+_stamp(pending).n+" (%d)"%_stamp(pending).v
	if phase == "play" and cur[0] >= 0:
		var r := _evaluate(_cur_faces())
		var bonus: int = (seat.reward if seat.eligible(self, r["idx"]) else 0) + fears.bonus(r)
		var mx := (" x %s" % _num(r["mx"])) if r["mx"] > 1.0 else ""
		var result:int=r.total*(2 if powers.double else 1)+bonus
		var formula:="%d x %d%s%s%s"%[r.points,r.mult,mx," x2" if powers.double else ""," +%d"%bonus if bonus else ""]
		preview_lbl.text="%s   %s = %d%s"%[R.HANDS[r.t][0],formula,result," +?" if r.maybe>0 else ""]
		preview_lbl.add_theme_font_size_override("font_size",14 if preview_lbl.text.length()>39 else 16)
		score_btn.tooltip_text="%s · Level %d\n%d points x %d mult%s%s%s\n%d total · %d coins"%[R.HANDS[r.t][0],r.lv+1,r.points,r.mult,mx," x2 Mags" if powers.double else ""," +%d bonus"%bonus if bonus else "",result,r.gold]
		if fears.any_hidden():
			preview_lbl.text = fears.preview_text(_evaluate)
			score_btn.tooltip_text=""
		elif friendship.enabled:
			var names:PackedStringArray=[]
			for i in r.idx:
				if friendship.available(self,i):names.append(FRIENDS[i].n)
			if not names.is_empty():score_btn.tooltip_text+="\nScoring together · "+", ".join(names)
	elif phase == "play":
		score_btn.tooltip_text=""
		preview_lbl.add_theme_font_size_override("font_size",16)
		preview_lbl.text = "Press ROLL to start the hand"
	else:
		preview_lbl.text = ""
	seat.refresh(self)
	powers.refresh()
	if fears:
		fears.refresh()
	roll_btn.visible = phase == "play"
	score_btn.visible = phase == "play"
	notebook.refresh()
	combos_btn.visible = phase == "play"
	roll_btn.text = ("FAST" if builds.quick else "ROLL")+" (%d)"%rolls
	roll_btn.tooltip_text="F toggles quick rolls. Hold Shift for one quick roll."
	shop_panel.visible = phase == "shop"
	reroll_button.text="Reroll %d"%builds.cost() if builds.cost()>0 else "Reroll free"
	reroll_button.tooltip_text="Refresh number %d. Prices rise each time and reset next shop."%(builds.refreshes+1) if builds.enabled else "New things to buy. Each reroll costs 1 coin more than the last one, until the next shop."
	album.refresh()
	over_panel.visible = phase == "over"
	charms_title.text = "Charms %d/5" % charms.size()
	var food_names:PackedStringArray=[]
	for id in (builds.stock if phase=="shop" else builds.food):food_names.append(Pantry.FOOD[id].n)
	if not food_names.is_empty():
		charms_title.text+="  +%d"%food_names.size()
		charms_title.tooltip_text=("Next round · " if phase=="shop" else "Ready · ")+", ".join(food_names)
	else:charms_title.tooltip_text=""
	for c in charms_box.get_children()+charms_title.get_children():
		c.queue_free()
	if charms.is_empty():
		var e := Label.new()
		e.text = "Win a round to\nvisit the shop!" if phase != "shop" else "Nothing yet.\nPick something nice!"
		e.add_theme_font_size_override("font_size", 16)
		e.add_theme_color_override("font_color", SOFT)
		charms_box.add_child(e)
	if int(treat["hands"]) + int(treat["rolls"]) > 0 or treat["goal"] < 1.0:
		var tl := Label.new()
		var bits := []
		if int(treat["hands"]) > 0:
			bits.append("+%d hand" % treat["hands"])
		if int(treat["rolls"]) > 0:
			bits.append("+%d roll" % treat["rolls"])
		if treat["goal"] < 1.0:
			bits.append("easier goal")
		tl.text = "Next: " + ", ".join(bits)
		tl.add_theme_font_size_override("font_size", 13)
		tl.add_theme_color_override("font_color", MINT)
		charms_box.add_child(tl)
	if sel_charm != "" and not charms.has(sel_charm):
		sel_charm = ""
	var doing := Lucky.effective(charms)
	for id in charms:
		for c in _all_charms():
			if c["id"] == id:
				var row := HBoxContainer.new()
				row.set_meta("charm", charms.find(id))
				row.add_theme_constant_override("separation", 2)
				charms_box.add_child(row)
				var l := Button.new()
				l.flat = true
				l.focus_mode = Control.FOCUS_NONE
				l.alignment = HORIZONTAL_ALIGNMENT_LEFT
				l.text = ("> " if id == sel_charm else "") + c["n"] + _charm_count(id)
				l.tooltip_text = c["d"] + _charm_hint(id, doing) + "\n(Click to select. Then you can move it or sell it.)"
				l.add_theme_font_size_override("font_size", 16)
				var col := PINK if id == sel_charm else INK
				for st in ["font_color", "font_hover_color", "font_pressed_color"]:
					l.add_theme_color_override(st, col if st == "font_color" else PINK)
				for st in ["normal", "hover", "pressed", "focus"]:
					l.add_theme_stylebox_override(st, StyleBoxEmpty.new())
				l.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				l.custom_minimum_size = Vector2(0, 18)
				l.pressed.connect(_charm_clicked.bind(id))
				row.add_child(l)
				if id == sel_charm:
					var sb := _mk_btn("Sell +%d" % sell_price(id), sell_charm.bind(id))
					sb.add_theme_font_size_override("font_size", 13)
					sb.custom_minimum_size = Vector2(54, 18)
					# The order counts for some of them: up and down. They stand beside the title, where there is room for them.
					var way_row := row if charms.size() < 2 or demo != null else HBoxContainer.new()
					way_row.add_theme_constant_override("separation", 3)
					for way in [-1, 1]:
						if charms.size() < 2 or demo != null: break
						var mb := _mk_btn("", move_charm.bind(id, way))
						mb.custom_minimum_size = Vector2(18, 18)
						mb.disabled = charms.find(id)+way < 0 or charms.find(id)+way >= charms.size()
						mb.tooltip_text = "Move it up" if way < 0 else "Move it down"
						mb.draw.connect(func():
							var mid: Vector2 = (mb.size*.5).round()
							for k in 4: mb.draw_rect(Rect2(mid+Vector2(-k-1, (k-2)*(-way)-(1 if way > 0 else 0)), Vector2(k*2+2, 1)), INK if not mb.disabled else Color(INK, .3)))
						way_row.add_child(mb)
					way_row.add_child(sb)
					if way_row != row:
						charms_title.text = "Charms"
						charms_title.add_child(way_row)
						way_row.position = Vector2(174-way_row.get_combined_minimum_size().x, -3)


func _input(e: InputEvent) -> void:
	if OS.is_debug_build() and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F9 and menus != null:
		if album.visible or meta.archive_visible():
			return
		get_viewport().set_input_as_handled()
		menus.toggle_dev()


func _unhandled_input(e: InputEvent) -> void:
	# Keep keyboard shortcuts out of the board while the developer tools cover it.
	# Dev commands themselves may still request a score or start a new run.
	if menus.dev_panel.visible or (menus.wipe_dialog and menus.wipe_dialog.visible):
		if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
			menus.toggle_dev()
		return
	if album.visible:
		if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
			album.close()
		return
	if meta.archive_visible():
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_M:
				if menus.intro_mic:
					menus._skip_intro_mic()
					get_viewport().set_input_as_handled()
					return
			KEY_F11:
				menus.toggle_fullscreen()
				return
			KEY_ESCAPE:
				menus.toggle_pause()
				return
		if menus.blocking():
			return
		match e.keycode:
			KEY_F:
				if phase=="play" and tut<0 and not busy and not scene():
					builds.quick=not builds.quick
					refresh()
			KEY_Q, KEY_W:
				notebook.use(0 if e.keycode == KEY_Q else 1)
			KEY_SPACE:
				do_roll()
			KEY_ENTER, KEY_KP_ENTER:
				do_score()
			KEY_R:
				flashes.rest()
			KEY_S:
				fears.steady.press()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
				if cups.open:
					if e.keycode<=KEY_3:cups.key(e.keycode-KEY_1)
					return
				hold(e.keycode - KEY_1)


## The cursor as it is now, one pixel for each game pixel.
func cursor_image() -> Image:
	var level := 1 if arc != null and arc.false_normal > 0.0 else L.phase_of(srun())
	var im: Image
	if arc != null and arc_stage() >= 9 and not arc.false_normal > 0.0:
		im = RealArt.photo_file("hand_point")
		im = im.duplicate() if im else RealArt.hand(true, 34, 38)
		im.convert(Image.FORMAT_RGBA8)
		im.resize(12, 13, Image.INTERPOLATE_LANCZOS)
	else:
		im = Cur.arrow(level)
	return _spoiled(im)

## What Pip has done to it (cursor_grab.gd). It wears off.
func _spoiled(im: Image) -> Image:
	return cursor_grab.spoil(im, cursor_grab.mark) if cursor_grab and cursor_grab.mark != "" else im


## The pixel cursor. It changes with the lore phase, and while you hold a sticker it becomes a holding hand.
func update_cursor() -> void:
	var on_title: bool = menus != null and menus.title.visible
	var pixel_reset: bool = on_title or (arc != null and arc.false_normal > 0.0)
	var level := 1 if pixel_reset else L.phase_of(srun())
	var missing := 0
	if not pixel_reset:
		missing = clampi(level - 2, 0, 2)
		if uncanny.has("cursor"):
			missing = maxi(missing, 1)
	var holding := pending != "" and phase == "shop"
	var win := DisplayServer.window_get_size()
	var f := maxi(1, mini(win.x / 640, win.y / 360))
	# Stage 9+: the cursor is a real hand (a photo from art/real/, or drawn "too real").
	var real_hand: bool = not on_title and arc != null and arc_stage() >= 9 and not arc.false_normal > 0.0
	var key := "%s_%d_%d_%s_%d_%s" % [cursor_grab.mark if cursor_grab else "", level, missing, holding, f, real_hand]
	if key == cursor_key:
		return
	cursor_key = key
	if real_hand:
		var ph := RealArt.photo_file("hand_point")
		var hi: Image
		# Bitcrushed: a real hand, but small and in pixels like everything else (12x13 game px,
		# a 6-step palette, hard edges), then scaled up with plain pixel doubling.
		if ph:
			hi = ph.duplicate()
		else:
			hi = RealArt.hand(not holding, 34, 38)
		hi.convert(Image.FORMAT_RGBA8)
		hi.resize(12, 13, Image.INTERPOLATE_LANCZOS)
		for y in 13:
			for x in 12:
				var c := hi.get_pixel(x, y)
				hi.set_pixel(x, y, Color.from_hsv(c.h, snappedf(c.s, 0.25), snappedf(c.v, 0.2), 1.0 if c.a > 0.45 else 0.0))
		hi = _spoiled(hi)
		hi.resize(12 * f, 13 * f, Image.INTERPOLATE_NEAREST)
		var rt := ImageTexture.create_from_image(hi)
		var tip := Vector2(5, 1) * f  # the fingertip clicks
		Input.set_custom_mouse_cursor(rt, Input.CURSOR_ARROW, tip)
		Input.set_custom_mouse_cursor(rt, Input.CURSOR_POINTING_HAND, tip)
	elif holding:
		var g := ImageTexture.create_from_image(Cur.scaled(Cur.hand(level, missing, false), f))
		Input.set_custom_mouse_cursor(g, Input.CURSOR_ARROW, Vector2(8, 9) * f)
		Input.set_custom_mouse_cursor(g, Input.CURSOR_POINTING_HAND, Vector2(8, 9) * f)
	else:
		Input.set_custom_mouse_cursor(ImageTexture.create_from_image(Cur.scaled(_spoiled(Cur.arrow(level)), f)), Input.CURSOR_ARROW, Vector2(1, 1) * f)
		Input.set_custom_mouse_cursor(ImageTexture.create_from_image(Cur.scaled(_spoiled(Cur.hand(level, missing, true)), f)), Input.CURSOR_POINTING_HAND, Vector2(6, 1) * f)


## Turn this run's uncanny effects on (and last run's off).
func _apply_uncanny() -> void:
	sfx.blip_pitch = (0.944 if uncanny.has("blip") else 1.0) * lerpf(1.0, 0.76, meta.loss())  # deeper as friends fade
	if sfx.music:
		sfx.music_base_pitch = 0.98 if uncanny.has("slow") else 1.0
		var fake: bool = arc != null and arc.false_normal > 0.0
		sfx.set_dark(0.0 if fake or arc == null else [0.0, 0.0, 0.06, 0.16, 0.26, 0.38, 0.5, 0.6, 0.7, 0.82, 0.94, 0.0][clampi(arc_stage(), 0, 11)])
		if friends: sfx.set_cat(friends.cat_left())
	stage.position.x = -1.0 if uncanny.has("shift") else 0.0
	# Spot-the-difference anomalies (lore.gd). Undone at the start of every run.
	for i in 5:
		die_rects[i].get_parent().position.x = 30 + i * 80
		friend_icons[i].flip_v = false
	if uncanny.has("order"):
		var a := runs % 4
		var b := (a + 1 + runs % 3) % 5
		die_rects[a].get_parent().position.x = 30 + b * 80
		die_rects[b].get_parent().position.x = 30 + a * 80
	if uncanny.has("flip"):
		friend_icons[(runs * 3) % 5].flip_v = true
	stage.modulate = Color(0.84, 0.82, 0.9) if uncanny.has("dim") else Color.WHITE
	queue_redraw()


# ---------- Saving ----------

func played_runs() -> int:
	return int(hz.answers.get("played", runs))


func _save() -> void:
	if save_path.is_empty():
		return
	hz.last_unix = int(Time.get_unix_time_from_system())
	SaveFile.write(save_path, {"runs": played_runs(), "timeline": runs, "best": best, "tut": tut, "seen_shop": seen_shop, "left_midrun": left_midrun, "horror": hz.to_dict(),
		"in_run": phase == "play" or phase == "shop", "ctx": {"round": round_n, "score": score, "target": target, "hands": hands, "phase": phase, "last": last_text}})


func _load() -> void:
	var d := SaveFile.read(save_path)
	if not d.is_empty():
		runs = int(d.get("timeline", d.get("runs", 0)))
		best = int(d.get("best", 0))
		tut = int(d.get("tut", 0))
		seen_shop = bool(d.get("seen_shop", false))
		left_midrun = bool(d.get("left_midrun", false))
		if d.get("horror") is Dictionary:
			hz.from_dict(d["horror"])
		hz.answers["played"] = int(d.get("runs", 0))
		quit_ctx = d.get("ctx", {})
		# Still "in a run" but never quit properly: the game was closed by force (Task Manager, power off...).
		killed = bool(d.get("in_run", false)) and not left_midrun
		if killed:
			left_midrun = true


## 1.5 -> "1.5", 2.0 -> "2"
func _num(x: float) -> String:
	return str(int(x)) if is_equal_approx(x, roundf(x)) else "%.2f" % x


## Combos list: base values plus how much each combo has grown this run.
func _refresh_help() -> void:
	for k in help_vals:
		var h: Array = R.HANDS[k]
		var lv: int = levels.get(k, 0)
		help_vals[k].text = "%d points  x %d" % [h[1] + 3 * lv, h[2] + lv / 4] + (("   Lv%d" % (lv + 1)) if lv > 0 else "")


# ---------- Horror ----------

## Redraw Pip and the friends for the current distortion level and erosion.
var pip_detail := 0
var pip_level := 0      # which of uncanny_art.gd's faces Pip has now (0: the drawn one). pip_alive.gd moves them


func _rebuild_faces() -> void:
	var lv: int = hz.level()
	# Pip looks more real the fewer friends are left, even when things are calm.
	var plv: int = maxi(lv, mini(3, int(meta.loss() * 3.4)))
	if arc != null and arc_stage() >= 10:
		plv = maxi(plv, 3)  # stage 10: Pip looks real, however many friends are left
	if arc != null and arc.false_normal > 0.0:
		plv = 0  # the false normal: Pip, the way Pip was
	# Stage 10: Pip is a photograph (real eyes and mouth, if they've been photographed).
	var photo := plv > 0 and arc != null and arc_stage() >= 10
	var stage := arc_stage() if arc else 1
	pip_level = 0 if photo else plv
	pip_detail = 0 if arc and arc.false_normal > 0.0 else int([0,0,0,1,1,1,2,2,2,3,4][stage])
	if morph and is_instance_valid(morph.itch_paw):
		morph.itch_level = pip_detail
		morph._fit_paw(morph.itch_paw, morph.itch_side, morph.itch_grip, pip_detail)
	update_cursor()
	for k in ["normal", "blink", "happy", "worried", "blank", "sad"]:
		var uk: String = {"blank": "normal", "sad": "worried"}.get(k, k)
		pip_tex[k] = A.pip(k) if plv == 0 else U.face(PIP_PINK, plv, uk, true, true, 2.0 if photo else 1.0, 1)
		if photo:
			var pk := "%d_%s" % [plv, k]
			if not pip_photo_cache.has(pk):  # (slow to make: once per look)
				var f: Texture2D = pip_tex[k]
				if RealArt.photo_file("pip_eye") or RealArt.photo_file("pip_mouth"):
					f = RealArt.pip_real(U.face(PIP_PINK, plv, "normal", false, true, 2.0, 1), k)  # real eyes, real mouth
				pip_photo_cache[pk] = RealArt.photo(f)
			pip_tex[k] = pip_photo_cache[pk]
	sfx.blip_pitch = (0.944 if uncanny.has("blip") else 1.0) * lerpf(1.0, 0.76, meta.loss())
	if morph and arc != null and arc.false_normal <= 0.0 and not morph.wrapped() and morph.sewn() >= morph.PARTS.size() and morph.wounds() >= morph.PARTS.size():
		for k in pip_tex:  # healed for good, or one of the last three: nothing of the old face is left to work on
			pip_tex[k] = morph.last_face(morph.shed(), k)
	elif morph and arc != null and arc.false_normal <= 0.0 and morph.wounds() > 0:
		for k in pip_tex:  # every tear, she's one step more of a photograph
			pip_tex[k] = RealArt.toward_photo(pip_tex[k], k, morph.wounds(), "%d_%s" % [plv, photo])
		for k in pip_tex:  # what Pip has done to itself, on every expression
			pip_tex[k] = morph.wounded(pip_tex[k], "%s_%d_%s" % [k, plv, photo])
	if pip_rect:
		pip_rect.texture = pip_tex[pip_expr]
	var fake: bool = arc != null and arc.false_normal > 0.0
	for i in friend_icons.size():
		var has_face: bool = hz.fade[i] < 2
		if fake:
			friend_icons[i].texture = A.face_icon(FRIENDS[i]["c"], false, i)
			name_lbls[i].text = FRIENDS[i]["n"]
			name_lbls[i].modulate = Color.WHITE
			continue
		if lv == 0 and has_face:
			friend_icons[i].texture = A.face_icon(_fcolor(i), false, i, hz.replaced[i])
		else:
			friend_icons[i].texture = U.face(_fcolor(i), lv, "normal", has_face, false, 0.5, i + 2)
		name_lbls[i].text = "..." if hz.gone(i) else FRIENDS[i]["n"]
		name_lbls[i].modulate = Color(1, 1, 1, 0.45) if hz.gone(i) else Color.WHITE
	die_cache.clear()
	if friends:
		friends.after_rebuild()


## Pip's first line, when the horror has something to say. "" = nothing.
func _horror_start_line(lost: Array) -> String:
	if hz.nib_gone():
		return ["I know what this costs. Stay anyway? Please?", "It's just us now. ...Roll?", "You're still here. Thank you. Please don't stop."].pick_random()
	if not lost.is_empty():
		var what: String = lost[-1]
		if hz.fav >= 0 and what.begins_with(FRIENDS[hz.fav]["n"]):
			return "You picked %s. Remember? ...I'm sorry. I didn't know it worked like that." % FRIENDS[hz.fav]["n"]
		if what.ends_with("'s voice"):
			return "%s is just tired today! Hehe. Don't worry about it!" % what.trim_suffix("'s voice")
		if what.ends_with("'s face"):
			return "%s's face looks... It's fine! It's fine. Roll!" % what.trim_suffix("'s face")
		return "Meet the gang! Bo, Tilly, Mags, Biscuit, N- ...hm? Hehe. Roll!" if what == "Nib" else "Let's roll! Just... the four of us. I mean five! Hehe."
	if hz.pname != "" and L.phase_of(srun()) <= 2 and randf() < 0.3:
		return "Hi, %s! Ready to roll? Hehe!" % hz.pname
	if away_text != "":
		var t := away_text
		away_text = ""
		return "You were gone %s. I counted. ...I'm so happy you're back!" % t
	if L.phase_of(srun()) >= 2:
		var hour := Time.get_datetime_dict_from_system()["hour"] as int
		if hour < 5 and randf() < 0.5:
			return "It's really late... you should sleep. ...One more?"
		if runs % 10 == 0:
			return "That's run %d! We've done this so many times together!" % runs
		if hz.sixes_kept > 40 and randf() < 0.25:
			return "You always keep the sixes! I notice everything you do. Hehe!"
	return ""


## Distortion changed: redraw if the level moved.
func _distort(x: float) -> void:
	if hz.add(x):
		if spiral and phase=="play" and not scene():spiral.signal_change("detail")
		_rebuild_faces()


## The run ends early: Pip ran out of Glow.
func _glow_out() -> void:
	if phase != "play":
		return
	glow = 0.0
	follower.caught()
	_end_run("I'm sorry... I can't keep the lights on anymore...", "Pip ran out of Glow on round %d.\nBest ever: round %d.", "glow")


## Clicking Pip. What Pip does about it is in pip_touch.gd.
func _poke_pip(e: InputEvent) -> void:
	if scene() or phase != "play":
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var now := Time.get_ticks_msec()
		pokes = pokes.filter(func(t): return now - t < 4000)
		pokes.append(now)
		if pokes.size() >= 5:
			pokes.clear()
			if arc_stage() >= 10 and not arc.false_normal:
				if not unwind_heard:
					unwind_heard = sfx.pip_rattle(true)
			elif int(hz.answers.get("itch", 0)) >= 1:
				sfx.pip_rattle(false)
			hz.answers["itch"] = int(hz.answers.get("itch", 0)) + 1
			if morph.can_offer() and not busy:  # only when the story had this due anyway
				touch.stop()
				morph.tear_next("", true, "Ahh, my face! Why is it so itchy?")
				return
		touch.click()


## Dice / die. Late in the game, Pip's losing lines lean on the word.
const DIE_LINES := ["They're just dice. ...Just die. Just dice. Hehe.", "Five little dice. Then four. Then...",
	"Roll the die, roll the die... I mean dice! Dice.", "Every die gets rolled eventually. ...Dice. Every DICE."]


func _loss_reaction(msg: String) -> void:
	var token := throw_id
	say("...", "blank")
	await get_tree().create_timer(Beats.after_loss(round_n, float(score) / maxf(1.0, target))).timeout
	if phase == "over" and token == throw_id and not menus.title.visible:
		say(msg, "happy" if near_miss else "worried")


func _end_run(msg: String, over_text: String, cause := "hands") -> void:
	if phase=="over":return
	if clock.enabled:clock.loss(clock.data(hz.answers,legacy_story()))
	cancel_die_motion()
	if not near_miss and L.phase_of(srun()) >= 3 and randf() < 0.35:
		msg = DIE_LINES.pick_random()
	phase = "over"
	fears.round_over()
	# Deep runs move the story forward too: every 4 rounds past round 4 counts as one more run.
	hz.answers["story"] = float(hz.answers.get("story", 0.0)) + maxf(0.0, (round_n - 4) / 4.0)
	# And every loss, however early: the game is keeping count, even when it acts like it isn't.
	hz.answers["losses"] = int(hz.answers.get("losses", 0)) + 1
	hz.answers["story"] = float(hz.answers["story"]) + 0.75
	smack.run_ended(round_n)
	meta.remember_death(cause)
	best = maxi(best, round_n)
	_distort(-0.3)  # letting a run end is gentle
	_save()
	sfx.play("lose")
	_loss_reaction(msg)
	arc.on_game_over()
	if spiral:
		spiral.on_game_over()  # ...then, a moment later, it isn't fine
	over_lbl.text = over_text % [round_n, best]
	refresh()


## Scare: one second where everything stops. Then it carries on as if nothing happened.
func _silence() -> void:
	weird()
	scared_this_run = true
	sfx.music.stream_paused = true
	get_tree().paused = true
	await get_tree().create_timer(1.3, true).timeout
	get_tree().paused = false
	sfx.music.stream_paused = false


## Scare: Pip's face is wrong for a single frame.
func _wrong_frame(counts_as_scare := true) -> void:
	weird()
	if counts_as_scare:
		scared_this_run = true
	pip_rect.texture = U.face(PIP_PINK, 4, "normal", true, true, 1.0, 9)
	await get_tree().create_timer(0.06).timeout
	pip_rect.texture = pip_tex[pip_expr]


## Runs every frame: Glow, friends dozing off (tending), and brief "too real" flashes.
func _horror_tick(delta: float) -> void:
	if meta.breaking or props.visiting or morph.busy:
		return
	var playing: bool = phase == "play" and not menus.blocking() and not busy and not (clock.enabled and scene())
	var ph := L.phase_of(srun())
	# Pip / R.I.P: a gone friend's name tag sometimes reads R.I.P for a blink.
	for i in name_lbls.size():
		if hz.gone(i) and not flashes.pause_wrong and not (arc and arc.false_normal > 0.0):
			var rest := "..." if not friends or not friends.died(i) else ("#3" if i == 2 else "")  # Mags is a number now
			name_lbls[i].text = "R.I.P" if fmod(t_time + i * 1.7, 9.0) < 0.12 else rest
	if playing and ph >= 2 and cur[0] >= 0:
		glow -= delta * 0.35  # the slow drain (FNAF's power)
	var gmax: float = hz.glow_max()
	glow_back.custom_minimum_size.x = GLOW_W * gmax / 100.0
	glow_fill.size.x = glow_back.size.x * clampf(glow / gmax, 0.0, 1.0)
	glow_fill.color = Color("ffc94d") if glow > gmax * 0.25 else Color("e8875a")
	halo.modulate.a = 0.15 + 0.6 * clampf(glow / 100.0, 0.0, 1.0)
	if glow <= 0.0 and phase == "play":
		_glow_out()
	if glow < gmax * 0.15 and phase == "play" and ph >= 3 and not hz.meta.has("con_glow"):
		hz.meta.append("con_glow")
		meta.show_shell("glow")
	# Tending: from phase 2, friends doze off while you play.
	if playing and ph >= 2 and cur[0] >= 0:
		sleep_t -= delta
		if sleep_t <= 0.0:
			sleep_t = randf_range(18.0, 32.0) if ph == 2 else randf_range(9.0, 18.0)
			var awake := []
			for i in 5:
				if not sleepy[i] and not hz.gone(i):
					awake.append(i)
			if not awake.is_empty():
				var i: int = awake.pick_random()
				sleepy[i] = true
				refresh()
	for i in z_lbls.size():
		z_lbls[i].visible = sleepy[i]
		z_lbls[i].position.y = 46.0 + round(sin(t_time * 2.0 + i) * 2.0)
		die_rects[i].modulate = Color(0.72, 0.74, 0.88) if sleepy[i] else Color.WHITE
	# Distortion near the top: for a moment, Pip looks real. Then it snaps back.
	if hz.dist >= 3.5:
		flash_t -= delta
		if flash_t <= 0.0:
			flash_t = randf_range(6.0, 14.0)
			_wrong_frame(false)


## Return: spend coins to bring back the last lost thing. Kind, and it costs you power.
func _do_return() -> void:
	var what: String = hz.return_one()
	if what == "":
		return
	if L.phase_of(srun()) >= 3 and not hz.meta.has("con_restore"):
		hz.meta.append("con_restore")
		meta.show_shell("restore")
	_distort(-0.6)
	glow = minf(hz.glow_max(), glow + 10.0)
	_rebuild_faces()
	_sparkle(Vector2(220, 150), Color("ffc94d"), 16)
	sfx.play("sparkle")
	for i in 5:
		_hop(i, i * 0.05)
	_save()
	if hz.returns >= 3 and L.phase_of(srun()) >= 3:
		say("You brought back %s... Thank you. But buy something for YOU next time! Please!" % what, "worried")
	elif hz.returns >= 2:
		say("It's them! It's really them! ...It is. Don't look at them like that.", "happy")
	else:
		say("You brought back %s! ...I missed that so much." % what, "happy")


## Closing: jobs on other processor cores finish first (core/tidy.gd).
func _exit_tree() -> void: preload("res://scripts/core/tidy.gd").settle()


func _notification(what: int) -> void:
	if clock:
		if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:clock.focused=false
		if what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_RESUMED]:
			clock.focused=true
			clock.last_tick=0
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if meta == null or meta.on_close_request():
			if menus and not menus.title.visible:
				left_midrun = phase != "over"
				_save()
			get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and meta:
		meta.focus_out()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN and meta:
		meta.focus_in()


# ---------- Luck, order and copies (core/lucky.gd) ----------

## What stands behind a charm's name: how far it has grown, or this round's number.
func _charm_count(id: String) -> String:
	if id == "momentum": return " (+%d)" % momentum
	if id in Lucky.GROWS: return " (+%d)" % int(grown.get(id, 0))
	if id == "raffle": return " (%d)" % int(grown.get("raffle", 0))
	return ""


func _charm_hint(id: String, doing: Array) -> String:
	if id in Lucky.COPIES:
		var what: String = doing[charms.find(id)]
		return "\nRight now: " + (_item({"k": "c", "id": what})["n"] if what != "" else "nothing. Move it")
	if id == "hungry": return "\nIt eats when the next round starts."
	return ""


## One place up or down.
func move_charm(id: String, way: int) -> void:
	var at := charms.find(id)
	if busy or anim_lock or at < 0 or at+way < 0 or at+way >= charms.size() or not (phase in ["play", "shop"]):
		return
	charms[at] = charms[at+way]
	charms[at+way] = id
	sfx.play_pitched("blip", -6.0, 1.15 if way < 0 else .9)
	refresh()


## A round begins: the raffle draws, and the box is hungry.
func _round_charms() -> void:
	if "raffle" in charms: grown["raffle"] = luck.randi_range(1, 6)
	var at := charms.find("hungry")
	if at < 0 or at+1 >= charms.size() or round_n < 2:
		return
	var eaten: String = charms[at+1]
	charms.remove_at(at+1)
	grown.erase(eaten)
	if eaten == "momentum": momentum = 0
	grown["hungry"] = int(grown.get("hungry", 0)) + 2*R.price(eaten)
	sel_charm = ""
	_ate.call_deferred(at, _item({"k": "c", "id": eaten})["n"], eaten)


func _ate(at: int, called: String, id: String) -> void:
	await get_tree().create_timer(.9).timeout
	if not is_inside_tree() or phase != "play": return
	sfx.play("treat")
	_charm_pop(at, "+%d mult" % (2*R.price(id)), 1)
	if not scene():
		say(LINES["ate_still"][0] if id == "still" else LINES["ate"].pick_random() % called, "normal" if id == "still" else "happy")


## A roll that costs nothing. Three in a hand, no more, or nobody would ever stop.
func _do_over() -> void:
	var eff := Lucky.effective(charms)
	for k in eff.size():
		if eff[k] != "doover" or freed >= 3: continue
		if Lucky.roll(luck, 3., Lucky.better(eff, wishing)) == 1:
			freed += 1
			rolls += 1
			_charm_pop(k, "free roll", 1)
			sfx.play("sparkle")
			return
		if "sock" in charms: grown["sock"] = int(grown.get("sock", 0)) + 1


func _use_lucky(id: String) -> void:
	sfx.play("treat")
	match id:
		"fortune":
			if Lucky.roll(luck, 2., Lucky.better(Lucky.effective(charms), false)) == 1:
				coins += 8
				sfx.play("coin")
				_sparkle(Vector2(560, 200), Color("ffd36e"), 14)
				say("It says: \"You will find 8 coins.\" And there they are! Hehe!", "happy")
			else:
				if "sock" in charms: grown["sock"] = int(grown.get("sock", 0)) + 1
				say("It's empty. ...Who writes those, anyway?", "normal")
		"dandelion":
			treat["wishing"] = true
			say("Blow! ...All gone. Every chance is twice as likely next round!", "happy")
		"grab":
			var pool: Array = (R.CHARMS+Lucky.CARDS+(builds.CARDS if builds.joined else [])).filter(func(c): return not c["id"] in charms)
			var c: Dictionary = pool.pick_random()
			_got(c["id"])
			say("It's a %s! Is that good? I think that's good!" % c["n"], "happy")
			_fly_charm(c["n"], Vector2(200, 230))


## The crystal sticker did not hold. What is left is the plain side it was stuck on.
func _crack(i: int) -> void:
	var f: Dictionary = dice[i][cur[i]]
	dice[i][cur[i]] = {"v": f["v"], "mod": ""}
	sfx.play_pitched("sparkle", -4.0, .6)
	var d: TextureRect = die_rects[i]
	_sparkle(d.global_position+d.size*.5, Color("cfeef7"), 16)


## Which charm did what, one after the other, each a little higher than the last. A missed chance goes down instead.
func _charms_fire(fired: Array) -> void:
	var token := throw_id
	var pace := .15 if fired.size() < 5 else .11
	for n in fired.size():
		await get_tree().create_timer(.30 if n == 0 else pace).timeout
		if not is_inside_tree() or token != throw_id: return
		var q: Array = fired[n]
		_charm_pop(q[0], q[1], q[2])
		if q[2] == 1: sfx.play("sparkle", -4.0)
		else: sfx.play_pitched("blip", -13.0, .62 if q[2] == 0 else 1.0+.09*n)


func _charm_pop(at: int, text: String, lucky: int) -> void:
	if at >= charms_box.get_child_count(): return
	var row: Control = null
	for c in charms_box.get_children():
		if not c.is_queued_for_deletion() and c.get_meta("charm", -1) == at: row = c
	if row == null: return
	row.pivot_offset = Vector2(20, 9)
	var tw := row.create_tween()
	tw.tween_property(row, "scale", Vector2(1.10, 1.10) if lucky != 0 else Vector2(.96, .96), .05)
	tw.tween_property(row, "scale", Vector2.ONE, .22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color("8b8296") if lucky == 0 else (Color("c07a10") if lucky == 1 else PINK))
	l.add_theme_color_override("font_outline_color", Color.WHITE)
	l.add_theme_constant_override("outline_size", 5)
	_px(l)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.size = Vector2(90, 18)
	l.z_index = 21
	stage.add_child(l)
	l.global_position = Vector2(charms_panel.global_position.x+charms_panel.size.x-98, row.global_position.y-1)
	if lucky == 1: _sparkle(l.position+Vector2(70, 9), Color("ffd36e"), 8)
	var up := l.create_tween()
	up.tween_property(l, "position:y", l.position.y-5.0, .12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	up.tween_interval(.55 if lucky != 1 else .8)
	up.tween_property(l, "modulate:a", 0.0, .25)
	up.tween_callback(l.queue_free)


## The price goes up, and he sees it do so.
func _price_up() -> void:
	reroll_button.pivot_offset = reroll_button.size*.5
	var tw := reroll_button.create_tween()
	tw.tween_property(reroll_button, "scale", Vector2(1.12, 1.18), .06)
	tw.tween_property(reroll_button, "scale", Vector2.ONE, .25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
