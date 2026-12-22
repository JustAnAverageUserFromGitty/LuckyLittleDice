extends Node
## FLASHES and CREEP (docs/horror-notes.md, Part 2f).
##  - Flashes: a picture shows for a split second in the middle of play, then is gone, as if it never
##    happened. Usually hidden inside the dice roll, when the screen is already busy, so you are never
##    sure what you saw. Never explained, never mentioned by Pip.
##  - Idle dread: stop touching anything and the music slowly drains away. Usually nothing happens.
##  - The cue (phase 3+): a little music box plays a few seconds BEFORE a flash, so you learn to dread it.
##    In phase 4 the cue lies: sometimes nothing comes after it, sometimes a flash comes without it.
##  - Staring (phase 2+): everything that always moves stops at once, and they all look at you. Then it goes on.
##  - The pause menu stops being safe (phase 3+): behind it, everyone is staring, and the friends you lost
##    are back, as if they're only there when the game isn't watching. Unpause and it's normal again.
## Flashes can be turned off in Settings ("Flashing images") for players sensitive to flashing.

const U := preload("res://scripts/uncanny_art.gd")
const A := preload("res://scripts/art.gd")
const J := preload("res://scripts/june.gd")
const L := preload("res://scripts/lore.gd")
const HorrorScript := preload("res://scripts/horror.gd")

## id -> what it shows (the developer panel lists these).
const KINDS := {
	"empty": "the table at night, nobody on it",
	"negative": "the screen you're looking at, inverted",
	"eye": "one big wet eye, looking at you",
	"real": "Pip's face, too real, filling the screen",
	"crossed": "the Five, faded ones crossed out, the NEXT one circled",
	"tally": "a wall of tally marks, the last one red",
	"words": "a few words on black",
	"june": "June's unfinished drawing",
	"you": "you, lit by your screen, seen from inside the game",
	"seven": "seven chairs around the table. Six taken. The empty one faces you",
}
## Which flashes each phase can use. Phase 1 gets exactly one flash, ever (see on_new_run).
const BY_PHASE := {
	2: ["empty", "negative", "eye", "tally", "real"],
	3: ["empty", "negative", "eye", "tally", "real", "crossed", "words", "june"],
	4: ["empty", "negative", "eye", "tally", "real", "crossed", "words", "june", "you", "seven"],
}
const WORDS := ["STOP ROLLING", "IT HURTS", "JUNE?", "4,812", "ONE MORE", "DON'T LOOK AT ME",
	"THEY CAN HEAR YOU", "WHO IS ROLLING", "I'M STILL HERE", "%s, PLEASE"]

var m  # main.gd
var layer: CanvasLayer
var pic: TextureRect
var words_lbl: Label
var neg: ColorRect
var back: ColorRect
var timer := 60.0  # seconds of play until the next flash is armed
var armed := false
var armed_t := 0.0
var showing := false
var idle := 0.0
var idle_said := false
var forced := ""  # developer panel: next flash kind
# PACING (horror-notes Part 2i): build, then release.
var calm := false  # this whole run is calm: nothing strange (lore.calm)
var quiet_until := 0.0  # after any strange moment, a quiet gap before the next one
## THE DREAD METER (after Left 4 Dead's AI Director and Alien: Isolation's menace gauge).
## Every strange thing adds to it, bigger things add more; it drains while nothing happens.
## When it hits the phase's ceiling: RELAX. Nothing strange for a good while, and the follower backs off.
## Build up -> peak -> fade -> relax, over and over. Phases raise the ceiling and lengthen the cycle.
var dread := 0.0
var relaxing := false
# Debug campaign only. Dread budgets atmospheric effects, never estimates a player's feelings.
var recovery_duration:=90.
var recovery_left:=0.
var saved_pacing:Dictionary={}

func trial_begin():
	if saved_pacing.is_empty():
		saved_pacing={"dread":dread,"relaxing":relaxing,"quiet":quiet_until,"rest":rest_until,"slot":m.hz.get_instance_id()}
	elif saved_pacing.slot!=m.hz.get_instance_id():
		saved_pacing={"dread":0.,"relaxing":false,"quiet":0.,"rest":0.,"slot":m.hz.get_instance_id()}
	dread=0.
	recovery_left=0.
	relaxing=false
	quiet_until=_now()+20.
	rest_until=0.

func trial_end():
	if saved_pacing.is_empty():return
	dread=saved_pacing.dread
	relaxing=saved_pacing.relaxing
	quiet_until=saved_pacing.quiet
	rest_until=saved_pacing.rest
	saved_pacing.clear()
	recovery_left=0.

func recovering()->bool:
	return relaxing and m.campaign.live()

func incidental(amount:float):
	if m.campaign.live():beat(0.,amount)
	else:dread+=amount

func story_beat(gap:float,menace:float):
	if not m.campaign.live():
		beat(gap,menace)
		return
	# Protect the line without spending a major opportunity or feeding the meter.
	m.campaign.quiet=0.
	if not relaxing:quiet_until=maxf(quiet_until,_now()+m.clock.GAP)
# Part 2j
var good_day := false  # this calm run, something lost is back. Just for today.
var motif_break_due := false  # this calm run, the safe tune will lie (phase 4, once per file, ever)
var rested_hand := false  # you put the dice down this hand
var rest_until := 0.0  # resting: dread drains three times as fast for a minute
var eyes_until := 0.0
var copy_said := false
var dev_next := ""  # developer panel: "good_day" or "motif_break" on the next run
var _safe_at := -100.0
var dev_sins := false  # developer panel: every face shows its twisted form
var stare_t := 90.0  # seconds of play until the next stare
var stare_left := 0.0
var pause_wrong := false


func build() -> void:
	layer = CanvasLayer.new()
	layer.layer = 90  # above the game and menus, below nothing that matters (it's on screen for 50 ms)
	add_child(layer)
	back = ColorRect.new()
	back.color = Color.BLACK
	back.size = Vector2(640, 360)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(back)
	pic = TextureRect.new()
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size = Vector2(640, 360)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(pic)
	words_lbl = Label.new()
	words_lbl.size = Vector2(640, 360)
	words_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words_lbl.add_theme_font_size_override("font_size", 32)
	words_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(words_lbl)
	neg = ColorRect.new()
	neg.size = Vector2(640, 360)
	neg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	COLOR = vec4(vec3(1.0) - c.gbr * vec3(1.0, 0.9, 0.9), 1.0);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	neg.material = mat
	layer.add_child(neg)
	_hide()
	timer = randf_range(40.0, 90.0)


func _hide() -> void:
	for n in [back, pic, words_lbl, neg]:
		n.visible = false
	showing = false


func enabled() -> bool:
	return m.menus == null or m.menus.flashes_ok


## Called from main.new_run() right after the calm roll, before erosion and drawing.
## Ends yesterday's Good Day (gives back what was lent, without a word) and maybe starts one today.
func prepare_run() -> void:
	var gd = m.hz.answers.get("good_day", null)
	if gd is Dictionary:
		m.hz.fade[int(gd["f"])] = int(gd["fade"])
		m.hz.answers.erase("good_day")
	good_day = false
	motif_break_due = false
	copy_said = false
	var ph := L.phase_of(m.srun())
	var want := dev_next
	dev_next = ""
	if want != "":
		calm = true
	if not calm or ph < 2:
		return
	# THE GOOD DAY: at most once per phase, on a calm run, if anything has been lost yet.
	var lost_any: bool = m.hz.steps > 0 or int(m.hz.answers.get("morph", 0)) > 0
	if want == "good_day" or (want == "" and lost_any and not m.hz.meta.has("good_day_%d" % ph) and randf() < 0.5):
		m.hz.meta.append("good_day_%d" % ph)
		good_day = true
		var f := -1
		for i in 5:
			if m.hz.fade[i] > 0 and (f < 0 or m.hz.fade[i] > m.hz.fade[f]):
				f = i
		if f >= 0:
			m.hz.answers["good_day"] = {"f": f, "fade": m.hz.fade[f]}  # (saved: closing the game can't keep them)
			m.hz.fade[f] = 0
		return
	# THE SAFE SOUND, BROKEN ONCE: phase 4, a calm run, once per file. Ever.
	if want == "motif_break" or (want == "" and ph >= 4 and not m.hz.meta.has("motif_broken") and randf() < 0.5 and _big_time_ok()):
		motif_break_due = true


func _big_time_ok() -> bool:
	if m.campaign.enabled:return m.campaign.window()
	return Time.get_unix_time_from_system() - float(m.hz.answers.get("big_at", 0.0)) >= 2700.0


## The safe tune. Calm runs, relax windows, the shop. Never more than once in 30 seconds.
func play_safe(force := false) -> void:
	if not force and _now() - _safe_at < 30.0:
		return
	_safe_at = _now()
	m.sfx.play("safe", -12.0)


## The one time the safe tune lies. Saved, so it never happens again on this file.
func motif_break() -> void:
	motif_break_due = false
	if not m.hz.meta.has("motif_broken"):
		m.hz.meta.append("motif_broken")
	if m.campaign.live():m.campaign.reserve("motif")
	else:m.hz.answers["big_at"] = Time.get_unix_time_from_system()
	play_safe(true)
	await get_tree().create_timer(3.4).timeout
	var was := calm
	calm = false
	flash("you", 0.12)
	await get_tree().create_timer(0.5).timeout
	stare(5.0)
	m.say("...I'm sorry. I thought this one was safe.", "worried")
	calm = was
	beat(120.0, 45.0)
	m._save()


## PUT THE DICE DOWN, JUST FOR A ROUND (R). Costs a roll. Pip closes their eyes for a moment, the
## Glow comes back a little, and the dread drains fast. Never explained. Pip rarely says anything.
func rest() -> void:
	if m.phase != "play" or m.busy or m.rolls <= 0 or rested_hand or m.menus.blocking():
		return
	rested_hand = true
	m.rolls -= 1
	m.glow = minf(m.hz.glow_max(), m.glow + 8.0)
	dread = maxf(0.0, dread - 25.0)
	rest_until = _now() + 60.0
	quiet_until = maxf(quiet_until, _now() + 30.0)
	m.hz.answers["rests"] = int(m.hz.answers.get("rests", 0)) + 1
	eyes_until = _now() + 2.4  # Pip closes their eyes for a little while
	play_safe()
	if randf() < 0.15:
		m.chat(["...thank you.", "That was nice. Just sitting here.", "Mm."].pick_random(), "happy")
	m.refresh()


## RUNS YOU DIDN'T PLAY: while the game was closed, a run happened. It played like you.
## Only from the game's own save data (your best round, the friend you lean on, your sixes).
func ghost_run() -> void:
	m.hz.answers["big_at"] = Time.get_unix_time_from_system()
	if m.campaign.live():m.campaign.reserve("ghost_run")
	m.runs += 1
	var fav := 0
	for i in 5:
		if m.hz.use[i] > m.hz.use[fav]:
			fav = i
	var r := maxi(2, m.best - randi_range(0, 2))
	var how := "Kept every six" if m.hz.sixes_kept > 20 else "Kept the high ones"
	m.hz.ledger.append({"t": "Round %d. %s. Leaned on %s." % [r, how, m.FRIENDS[fav]["n"]], "run": m.runs, "ghost": true})
	m.hz.answers["ghost_runs"] = int(m.hz.answers.get("ghost_runs", 0)) + 1
	m.hz.answers["ghost_line"] = true


## THE COPY REMEMBERS WRONG: a replaced friend "remembers" something the Ledger disagrees with.
func copy_memory() -> String:
	var lost := []
	for e in m.hz.ledger:
		if e.has("f") and not e.get("ghost", false):
			lost.append(e)
	if not lost.is_empty() and randf() < 0.65:
		var e: Dictionary = lost.pick_random()
		var real_f := int(e["f"])
		var wrong := (real_f + randi_range(1, 4)) % 5
		var what: String = str(e["t"]).replace(m.FRIENDS[real_f]["n"], m.FRIENDS[wrong]["n"])
		return "Remember run %d? When we lost %s? I was right there." % [int(e["run"]) + randi_range(1, 3), what]
	var deaths: Array = m.meta.G.get("deaths", [])
	if not deaths.is_empty():
		return "Remember last time? You got to round %d. I was so proud." % (int(deaths[-1]["round"]) + 2)
	return ""


## Called from main.new_run(). Phase 1 is cozy, except for one flash, once, on the second run:
## the table with nobody on it. Most players won't be sure they saw it.
func on_new_run() -> void:
	idle = 0.0
	idle_said = false
	quiet_until = _now() + 20.0  # every run starts with a breath
	if calm and L.phase_of(m.srun()) >= 2:
		get_tree().create_timer(1.5).timeout.connect(func(): play_safe(true))
	if motif_break_due:
		get_tree().create_timer(14.0).timeout.connect(func():
			if m.phase in ["play", "shop"] and not m.menus.title.visible:
				motif_break())
	var ph := L.phase_of(m.srun())
	if m.arc_stage() >= 6 and not m.hz.meta.has("first_flash"):  # the first picture belongs to "what is going on?"
		m.hz.meta.append("first_flash")
		forced = "empty"
		armed = true
		armed_t = 0.0
	else:
		timer = minf(timer, _gap(ph))


## Seconds between flashes. NOT closer and closer: late game gets rarer and more varied, so each
## one still lands (they used to come every 18-45 s by phase 4, which numbed players).
func _gap(ph: int) -> float:
	match ph:
		1:
			return 99999.0
		2:
			return 99999.0  # the bug stages: no pictures yet
		3:
			return randf_range(60.0, 120.0)
	return randf_range(80.0, 160.0)


# ---------- Pacing helpers (used by flashes, follower, props, main) ----------

func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


## May something strange happen right now? Not on a calm run, not inside a quiet gap or a relax
## window, and never in the shop. The shop is the one place that stays safe for real (RE save rooms:
## a safe room that gets attacked stops being a relief). It is never broken.
func can_beat() -> bool:
	return not calm and not recovering() and _now() >= quiet_until and m.phase != "shop" and not m.scene() and m.clock.essential(m)==""


## Something strange just happened. gap: hold everything else off for a while. menace: how much
## dread it adds (a footstep 8, a flash 18, a stare 25, a scare 30, a big moment 45).
func beat(gap := 35.0, menace := 15.0) -> void:
	var trial:bool=m.campaign.live()
	if trial and (calm or relaxing):return
	if OS.is_debug_build():
		var frames:=get_stack()
		var index:=2 if frames.size()>2 and frames[1].function=="big_mark" else 1
		var source:="unknown source"
		if frames.size()>index:
			source=str(frames[index].source).get_file().get_basename()+"."+str(frames[index].function)
		last_beat_debug=source+" +%.1f"%menace
		if index==2:
			last_major_debug=source
			last_major_stamp=float(m.hz.answers.get("big_at",0.))
	quiet_until = maxf(quiet_until, _now() + gap)
	dread += menace
	var ph := L.phase_of(m.srun())
	if dread >= _ceiling(ph) and not relaxing:
		if trial:
			dread=_ceiling(ph)
			relaxing=true
			recovery_left=recovery_duration
			quiet_until=_now() # active recovery replaces this beat's wall-clock quiet gap
			m.campaign.note("relief","start")
			return
		# Peak. Pull everything back: a long, real relax window. The follower retreats.
		relaxing = true
		var relax := {2: 100.0, 3: 130.0}.get(ph, 160.0) as float
		quiet_until = maxf(quiet_until, _now() + relax)
		if m.follower:
			m.follower.timer = maxf(m.follower.timer, relax + 60.0)
		get_tree().create_timer(8.0).timeout.connect(func(): play_safe())  # the relax window announces itself


## How much dread a phase allows before it must relax. Later = higher peaks, longer cycles.
func _ceiling(ph: int) -> float:
	return {2: 40.0, 3: 60.0}.get(ph, 80.0) as float


func _dread_tick(delta: float) -> void:
	if m.campaign.live():
		if not m.clock.focused or get_tree().paused or m.menus.blocking_menu() or m.campaign.current!="" or delta>.5:return
		if m.phase not in ["play","shop"] or m.scene() or m.tut>=0:return
		dread=minf(dread,_ceiling(L.phase_of(m.srun())))
		if relaxing:
			recovery_left=maxf(0.,recovery_left-delta)
			dread=minf(dread,_ceiling(L.phase_of(m.srun()))*recovery_left/recovery_duration)
			if recovery_left<=0.:
				relaxing=false
				m.campaign.note("relief","end")
			return
	var drain := 0.35 * (3.0 if _now() < rest_until else 1.0)  # resting drains it faster
	dread = maxf(0.0, dread - delta * drain)  # about 3 minutes to drain from a phase 4 peak
	if relaxing and dread <= 5.0 and _now() >= quiet_until:
		relaxing = false


## BIG moments (rule 6: no more than one per hour of play; we allow one per 45 minutes).
func big_ok() -> bool:
	if m.campaign.enabled:return m.campaign.window()
	if calm:
		return false
	var at := float(m.hz.answers.get("big_at", 0.0))
	return Time.get_unix_time_from_system() - at >= 2700.0


func big_mark() -> void:
	if m.campaign.live():m.campaign.reserve("major")
	else:m.hz.answers["big_at"] = Time.get_unix_time_from_system()
	beat(90.0, 45.0)


## Count how often something has been shown (saved per file). Used to retire worn-out effects.
func seen(id: String) -> void:
	var d: Dictionary = m.hz.answers.get("seen", {})
	d[id] = int(d.get(id, 0)) + 1
	m.hz.answers["seen"] = d


## Pick from a list, favouring what this player has seen least.
func fresh(ids: Array) -> String:
	var d: Dictionary = m.hz.answers.get("seen", {})
	var best := ""
	var best_w := -1.0
	for id in ids:
		var w := randf() / (1.0 + pow(float(d.get(id, 0)), 1.5))
		if w > best_w:
			best_w = w
			best = id
	return best


func _process(delta: float) -> void:
	if m == null or m.menus == null:
		return
	if stare_left > 0.0 and not pause_wrong:
		stare_left -= delta
		if stare_left <= 0.0:
			_stare_off()
	if pause_wrong and not m.menus.pause_panel.visible:
		pause_wrong = false
		_stare_off()
	var playing: bool = m.phase in ["play", "shop"] and not m.menus.blocking() and not m.menus.title.visible and not m.scene()
	_dread_tick(delta)
	if eyes_until > 0.0:
		if _now() < eyes_until and not m.staring:
			m.pip_rect.texture = m.pip_tex["blink"]
		else:
			eyes_until = 0.0
			m.pip_rect.texture = m.pip_tex[m.pip_expr]
	_idle_tick(delta, playing)
	if not playing or showing or recovering() or m.clock.essential(m)!="":
		return
	var ph := L.phase_of(m.srun())
	_stare_tick(delta, ph)
	if not armed:
		if not can_beat():
			return  # the clock waits during calm runs and quiet gaps
		timer -= delta
		if timer <= 0.0:
			timer = _gap(ph)
			var cue := ph >= 3 and not (ph >= 4 and randf() < 0.2)  # late: some flashes come with no warning
			if cue:
				m.sfx.play("chime", -9.0)
				if ph >= 4 and randf() < 0.3:
					return  # the cue lied. Nothing comes. This time.
			armed = true
			armed_t = -randf_range(1.5, 5.0) if cue else 0.0  # never the same gap after the cue
		return
	if armed_t < 0.0:
		armed_t += delta
		return
	# Armed: wait for the next roll (the busy screen hides it). If no roll comes, flash anyway.
	armed_t += delta
	if armed_t > 12.0:
		flash()
		timer = _gap(ph)


## main.do_roll() calls this as the dice start tumbling.
func on_roll() -> void:
	if m.campaign.live() and not can_beat():return
	if armed and not showing and armed_t >= 0.0:
		armed = false
		# Half-way through the tumble, while everything is moving.
		get_tree().create_timer(randf_range(0.08, 0.25)).timeout.connect(func(): flash())


## Show one flash. kind "" = pick one that fits the phase. dur 0 = the phase's normal split second.
func flash(kind := "", dur := 0.0) -> void:
	# A roll can arm a delayed flash just before a recovery or discovery.
	if kind=="" and m.campaign.live() and not can_beat():return
	if showing or not enabled():
		armed = false
		return
	armed = false
	var ph := maxi(2, L.phase_of(m.srun()))
	if kind == "":
		kind = forced if forced != "" else fresh(BY_PHASE[ph])
	forced = ""
	seen("flash_" + kind)
	beat(40.0, 18.0)
	if dur <= 0.0:
		dur = {2: 0.045, 3: randf_range(0.05, 0.075), 4: randf_range(0.06, 0.12)}[ph]
	showing = true
	_set_up(kind)
	m.weird()
	var t0 := Time.get_ticks_msec()
	await get_tree().process_frame  # at least one whole frame, however fast the screen is
	while Time.get_ticks_msec() - t0 < dur * 1000.0:
		await get_tree().process_frame
	_hide()
	# Late: sometimes a second one right after (the eye blinks back), or the music stops for a breath.
	if ph >= 4 and randf() < 0.25 and dur < 0.2:
		await get_tree().create_timer(randf_range(0.12, 0.3)).timeout
		showing = true
		_set_up(kind)
		await get_tree().process_frame
		await get_tree().process_frame
		_hide()
	if ph >= 3 and randf() < 0.35 and m.sfx.music:
		m.sfx.music.stream_paused = true
		await get_tree().create_timer(0.6).timeout
		m.sfx.music.stream_paused = m.sfx.music_vol <= 0.001


func _set_up(kind: String) -> void:
	back.visible = true
	match kind:
		"negative":
			back.visible = false
			neg.visible = true
		"words":
			var w: String = WORDS.pick_random()
			if w.contains("%s"):
				w = w % (m.hz.pname.to_upper() if m.hz.pname != "" else "PLEASE")
				w = w.replace("PLEASE, PLEASE", "PLEASE")
			words_lbl.text = w
			words_lbl.add_theme_color_override("font_color", Color("e8e0e4") if randf() < 0.6 else Color("c8283c"))
			words_lbl.visible = true
		"real":
			pic.texture = U.face(m.PIP_PINK, 4, "normal", true, true, 1.0, randi() % 50 + 1)
			pic.visible = true
		"june":
			pic.texture = ImageTexture.create_from_image(J.drawing(true))
			back.color = Color("f4efe4")
			pic.visible = true
		_:
			pic.texture = ImageTexture.create_from_image(picture(kind, m))
			pic.visible = true
	if kind != "june":
		back.color = Color.BLACK


# ---------- The pictures (drawn small, shown 4x: chunky pixels like the rest of the game) ----------

const W := 160
const H := 90


static func picture(kind: String, main = null) -> Image:
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind) + 7
	match kind:
		"empty":
			_empty(im)
		"eye":
			_eye(im, rng)
		"crossed":
			_crossed(im, main)
		"tally":
			_tally(im, rng)
		"you":
			_you(im, rng)
		"seven":
			_seven(im, main)
	return im


## Seven chairs around a round table, seen from above in the dark. Pip, the Five (the faded ones grey),
## and a seventh seat at the bottom, nearest the screen, pulled out. Waiting.
static func _seven(im: Image, main) -> void:
	im.fill(Color("08060c"))
	var c := Vector2(80, 44)
	for y in H:
		for x in W:
			var d := Vector2((x - c.x) / 30.0, (y - c.y) / 22.0).length()
			if d < 1.0:
				im.set_pixel(x, y, Color("3a2a22").lerp(Color("1c140f"), d))
	var cols := [Color("f2a0c0")]
	for i in 5:
		var col: Color = Color("6b6470")
		if main and main.hz and not main.hz.gone(i):
			col = (main.FRIENDS[i]["c"] as Color).darkened(0.35)
		elif not main:
			col = Color("8a8090")
		cols.append(col)
	for k in 7:
		var a := PI / 2.0 + (k - 6) * TAU / 7.0  # the empty seat (k=6) at the bottom, nearest you
		var p := c + Vector2(cos(a) * 44.0, sin(a) * 32.0)
		for y in range(-5, 6):
			for x in range(-5, 6):
				if x * x + y * y <= 22:
					var px := Vector2i(int(p.x) + x, int(p.y) + y)
					if px.x >= 0 and px.x < W and px.y >= 0 and px.y < H:
						if k < 6:
							im.set_pixelv(px, cols[k])
						elif x * x + y * y >= 13:
							im.set_pixelv(px, Color("5a4a40"))  # an empty seat, just its rim


static func _fill(im: Image, r: Rect2i, c: Color) -> void:
	im.fill_rect(r.intersection(Rect2i(0, 0, W, H)), c)


## The table, at night, with nobody on it. Same shapes as the real game, lights off.
static func _empty(im: Image) -> void:
	var dark := func(c: String) -> Color: return Color(c).darkened(0.72)
	im.fill(dark.call("fbeede"))
	for x in range(0, W, 4):
		_fill(im, Rect2i(x, 0, 2, H), dark.call("f8e6d2"))
	_fill(im, Rect2i(2, 25, 107, 64), dark.call("c99a73"))
	_fill(im, Rect2i(3, 26, 104, 61), dark.call("a8dcc8"))
	# Five small square marks where the dice used to sit.
	for i in 5:
		_fill(im, Rect2i(10 + i * 20, 33, 12, 12), dark.call("8fcab5"))
	# Pip's corner: empty, one dim speck of light.
	_fill(im, Rect2i(124, 8, 2, 2), Color("ffc94d").darkened(0.5))


## One real eye, close up, in a patch of skin: pores, a brow, the lid's shadow, veins, a wet shine.
static func _eye(im: Image, rng: RandomNumberGenerator) -> void:
	var skin := Color("d9a48c")
	for y in H:
		for x in W:
			var v := Vector2((x - 80.0) / 95.0, (y - 47.0) / 55.0).length()
			var c := skin.darkened(clampf(v - 0.35, 0.0, 1.0) * 0.9)  # light falls off to the edges
			c = c.lerp(Color("b86a62"), 0.08 + rng.randf() * 0.05)
			if rng.randf() < 0.05:
				c = c.darkened(0.1)  # pores
			im.set_pixel(x, y, c)
	# The brow: a soft dark band, thicker on the inside, with lighter hairs along it.
	for bx in range(40, 126):
		var u := (bx - 82.0) / 42.0
		var by := 15.0 + u * u * 7.0 - u * 2.0
		var thick := 5.0 - absf(u + 0.3) * 2.5
		for t in int(maxf(1.0, thick)):
			var yy := int(by + t - thick / 2.0)
			var c := im.get_pixel(bx, clampi(yy, 0, H - 1)).lerp(Color("3a2620"), 0.75)
			U._dot(im, bx, yy, c)
		if rng.randf() < 0.45:
			U._dot(im, bx + 1, int(by - thick / 2.0) - 1, Color("5a3a2e"))
	U._real_eye(im, 80.0, 48.0, 22.0, 4, "normal", rng, 0)


## The Five as circles. Gone ones crossed out in red; the one who fades NEXT has a red ring round it.
static func _crossed(im: Image, main) -> void:
	im.fill(Color("0e0a0c"))
	var cols := [Color("9fe1cb"), Color("fac775"), Color("b5d4f4"), Color("f5c4b3"), Color("cecbf6")]
	var hz = main.hz if main else HorrorScript.new()
	var nxt: int = hz._target() if hz.has_method("_target") else 0
	for i in 5:
		var ctr := Vector2i(20 + i * 30, 45)
		for y in range(-11, 12):
			for x in range(-11, 12):
				if x * x + y * y <= 110:
					im.set_pixel(ctr.x + x, ctr.y + y, cols[i].darkened(0.55 if hz.fade[i] > 0 else 0.1))
		if hz.fade[i] >= 3 or (hz.fade[i] > 0 and i != nxt):
			for k in range(-12, 13):
				for t in 2:
					im.set_pixel(ctr.x + k, ctr.y + k + t, Color("c8283c"))
					im.set_pixel(ctr.x + k, ctr.y - k + t, Color("c8283c"))
		if i == nxt:
			for a in 64:
				var ang := a / 64.0 * TAU
				im.set_pixel(ctr.x + int(round(cos(ang) * 14.0)), ctr.y + int(round(sin(ang) * 14.0)), Color("c8283c"))


## A wall of tally marks, in groups of five. The very last one is red.
static func _tally(im: Image, rng: RandomNumberGenerator) -> void:
	im.fill(Color("e9dfcf"))
	var ink := Color("3d2a40")
	var last := Vector2i.ZERO
	for row in 8:
		var y := 4 + row * 11
		var x := 3 + rng.randi_range(0, 2)
		while x < W - 12:
			for k in 4:
				for yy in 8:
					im.set_pixel(x + k * 2, y + yy, ink)
			for d in 9:
				im.set_pixel(x - 1 + d, y + 7 - int(d * 0.8), ink)
			last = Vector2i(x + 10, y)
			x += 13
	for yy in 8:
		im.set_pixel(last.x, last.y + yy, Color("c8283c"))


## You. Seen from inside the screen, lit only by it: a pale face in the dark, sockets in shadow,
## the screen's glow reflected in both eyes, hair falling into the dark. Cheap-camera static.
static func _you(im: Image, rng: RandomNumberGenerator) -> void:
	im.fill(Color("06040a"))
	var c := Vector2(80, 48)
	var light := Vector3(0.0, 0.25, 1.0).normalized()  # the screen: in front, a little below
	var glow := Color("d9c4e6")
	for y in H:
		for x in W:
			var px := (x - c.x) / 19.0
			var py := (y - c.y) / 25.0
			var d := px * px + py * py
			var shoulders := y > 74 and absf(x - c.x) < 16 + (y - 74) * 2.2
			if d <= 1.0:
				var n := Vector3(px, py, sqrt(1.0 - d))
				var lam := clampf(n.dot(light), 0.0, 1.0)
				var col := glow.darkened(1.0 - pow(lam, 1.6) * 0.72)
				# Eye sockets, under the brow ridge: dark.
				for e in [-7.0, 7.0]:
					var sd := Vector2((x - c.x - e) / 5.5, (y - c.y + 4.0) / 3.6).length()
					if sd < 1.0:
						col = col.darkened(0.55 * (1.0 - sd))
				if absf(x - c.x) <= 1 and y > c.y - 2 and y < c.y + 6:
					col = col.lightened(0.12)  # bridge of the nose catches the light
				if y == int(c.y) + 6 and absf(x - c.x) < 3:
					col = col.darkened(0.45)  # under the nose
				if y == int(c.y) + 12 and absf(x - c.x) < 5:
					col = col.darkened(0.5)  # mouth, a flat line
				im.set_pixel(x, y, col)
			elif shoulders:
				im.set_pixel(x, y, glow.darkened(0.93))
	# Hair: falls down both sides, over the top.
	for k in 900:
		var ang := rng.randf_range(PI * 1.05, PI * 1.95)
		var r := rng.randf_range(0.92, 1.12)
		var hx := c.x + cos(ang) * 19.0 * r
		var hy := c.y + sin(ang) * 25.0 * r
		for t in rng.randi_range(2, 14):
			var side := signf(hx - c.x)
			var px2 := int(hx + side * t * 0.25)
			var py2 := int(hy + t)
			if px2 >= 0 and px2 < W and py2 >= 0 and py2 < H:
				im.set_pixel(px2, py2, Color("0e0a10").lerp(Color("1c1620"), rng.randf()))
	for e in [-7, 7]:
		_fill(im, Rect2i(int(c.x) + e - 1, int(c.y) - 4, 3, 2), Color("0a0608"))
		im.set_pixel(int(c.x) + e, int(c.y) - 4, Color("ffe8f0"))  # the screen, reflected in your eyes
		im.set_pixel(int(c.x) + e + 1, int(c.y) - 4, Color("b8d0ff"))
	for k in 380:
		var sx := rng.randi_range(0, W - 1)
		var sy := rng.randi_range(0, H - 1)
		im.set_pixel(sx, sy, im.get_pixel(sx, sy).lightened(0.12))


# ---------- Idle dread ----------

## Stop touching the game and the music drains away. Usually nothing happens. That's the point.
func _idle_tick(delta: float, playing: bool) -> void:
	var ph := L.phase_of(m.srun())
	if not playing or ph < 2 or showing or calm or recovering() or m.phase == "shop" or m.clock.essential(m)!="":
		_set_duck(1.0, delta)
		idle = 0.0  # (sitting through a scene isn't going still)
		return
	idle += delta
	if m.staring:
		_set_duck(0.3, delta * 2.0)
	elif idle > 25.0:
		_set_duck(0.0, delta * 0.15)  # about 7 seconds to silence
	else:
		_set_duck(1.0, delta)
	if idle > 50.0 and not idle_said and ph >= 3:
		idle_said = true
		m.chat(["...are you still there?", "You stopped. ...Why did you stop?", "I can hear you breathing. Hehe. Roll?"].pick_random(), "normal")
	# HELD BACK for the late game, once per file: stop for a moment, and it plays for you. Like you.
	if idle > 9.0 and ph >= 4 and m.phase == "play" and not m.busy and m.rolls > 0 \
			and not m.hz.meta.has("autoplay") and big_ok() and not m.scene():
		autoplay()


## It plays a hand for you, the way you play: rolls, then keeps the dice you always keep.
## (The fear of being predicted: it doesn't need you any more. It has you memorised.)
func autoplay() -> void:
	m.hz.meta.append("autoplay")
	big_mark()
	idle = 0.0
	m.say("I'll go. ...I know how you play.", "normal")
	await get_tree().create_timer(1.4).timeout
	if m.phase != "play" or m.rolls <= 0:
		return
	m.do_roll(true)  # (it's Pip's turn: her own roll goes through)
	await get_tree().create_timer(1.0).timeout
	if m.phase != "play" or m.cur[0] < 0:
		return
	# Keep what you'd keep: the most common number, and if you love sixes, the sixes.
	var count := {}
	for i in 5:
		if m.fears.hidden[i]:
			continue  # she can't see in the dark either
		var v: int = m.dice[i][m.cur[i]]["v"]
		count[v] = int(count.get(v, 0)) + 1
	var keep := -1
	for v in count:
		if keep < 0 or count[v] > count[keep] or (count[v] == count[keep] and v > keep):
			keep = v
	if m.hz.sixes_kept > 20 and count.has(6):
		keep = 6
	for i in 5:
		if int(m.dice[i][m.cur[i]]["v"]) == keep and not m.held[i] and not m.fears.hidden[i]:
			m.hold(i, true)
			await get_tree().create_timer(0.35).timeout
	await get_tree().create_timer(0.8).timeout
	m.say("...See? Just like you. You can watch, if you want.", "normal")


# ---------- Staring ----------

func _stare_gap(ph: int) -> float:
	match ph:
		2:
			return randf_range(80.0, 160.0)
		3:
			return randf_range(100.0, 170.0)
	return randf_range(130.0, 220.0)


func _stare_tick(delta: float, ph: int) -> void:
	if m.staring:
		return
	if ph < 3 or m.phase != "play" or m.busy or not can_beat():
		return
	stare_t -= delta
	if stare_t <= 0.0:
		stare_t = _stare_gap(ph)
		stare(randf_range(3.5, 5.5))


## Everyone stops and looks out of the screen at you. dur <= 0: until _stare_off().
func stare(dur: float) -> void:
	m.staring = true
	seen("stare")
	beat(45.0, 25.0)
	stare_left = dur
	m.weird()
	var ph := L.phase_of(m.srun())
	for i in 5:
		# Under a faded face, sometimes, for a moment: what's left of them. (Part 2k)
		if (m.hz.fade[i] > 0 and ph >= 3 and randf() < 0.3) or dev_sins:
			m.friend_icons[i].texture = A.face_icon(m.FRIENDS[i]["c"], true, i, false, true)
		elif not m.hz.gone(i) or pause_wrong:
			m.friend_icons[i].texture = A.face_icon(m.FRIENDS[i]["c"], true, i)
		m.die_rects[i].rotation = 0.0
	if m.hz.level() == 0 and m.meta.loss() == 0.0 and not m.pip_changed():
		m.pip_rect.texture = A.pip("stare")
	else:
		m.pip_rect.texture = m.pip_tex["normal"]


func _stare_off() -> void:
	if not m.staring:
		return
	m.staring = false
	stare_left = 0.0
	m._rebuild_faces()
	m.props.nudge()  # while everyone was looking at you, something on the table moved
	if L.phase_of(m.srun()) >= 4 and randf() < 0.15:
		m.hz.replaced[randi() % 5] = true  # and one of them is not the one who was there before
		m._rebuild_faces()


# ---------- The pause menu stops being safe ----------

## menus.toggle_pause() calls this when the pause menu opens.
func on_pause() -> void:
	var ph := L.phase_of(m.srun())
	if ph < 3 or m.phase == "over" or m.staring or calm:
		return
	var first: bool = not m.hz.meta.has("pause_wrong")
	if m.campaign.live() and not big_ok():return
	if not first and (randf() > 0.3 or not big_ok()):
		return
	if first:
		m.hz.meta.append("pause_wrong")
	big_mark()
	pause_wrong = true
	stare(0.0)
	# The ones you lost are here too. Only while nobody is playing.
	for i in 5:
		m.name_lbls[i].text = m.FRIENDS[i]["n"]
		m.name_lbls[i].modulate = Color.WHITE


func _set_duck(goal: float, step: float) -> void:
	var s = m.sfx
	if s == null:
		return
	if m.hush < 1.0:  # a dare, the box or the cups are holding their breath
		goal = minf(goal, m.hush)
		step *= 3.0
	var d: float = move_toward(s.duck, goal, step * 2.0)
	if not is_equal_approx(d, s.duck):
		s.duck = d
		s.apply_volume()


var pacing_probe: CanvasLayer
var last_beat_debug:=""
var last_major_debug:=""
var last_major_stamp:=-1.

func _input(e: InputEvent) -> void:
	if OS.is_debug_build() and e is InputEventKey and e.keycode == KEY_F7:
		if e.pressed and not e.echo and m and m.hz and not m.menus.title.visible:
			if not pacing_probe:
				pacing_probe = preload("res://scripts/core/pacing_probe.gd").new()
				add_child(pacing_probe)
			pacing_probe.visible = not pacing_probe.visible
		return
	if e is InputEventMouseMotion and e.relative.length() < 2.0:
		return
	if e is InputEventMouseMotion or e is InputEventMouseButton or e is InputEventKey:
		idle = 0.0
