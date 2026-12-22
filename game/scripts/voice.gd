extends Node
## VOICES: real human recordings, degraded at RUNTIME by the arc stage (never baked into the files).
##
## Drop WAVs into game/audio/voice/raw/ (the full list, with directions, is in docs/voice-script.md):
##   pip_<line_id>.wav        Pip's lines (the ids below). Matched to what Pip says by its text.
##   june_memo_<nnn>.wav      June's tapes (june_memo_001.wav ... june_memo_031.wav)
##   june_memo_031_dontgo.wav just "please don't go." from tape 031, on its own (Pip uses it, see below)
##   maker_log_<nn>.wav       the Maker's voice notes (maker_log_01.wav ...)
## A missing file is fine: Pip falls back to the blip voice, and a tape is text only. Nothing breaks.
##
## The degrading is done here, per play: a real bitcrush (sample-and-hold + fewer bits) on a copy of
## the sound, then a bus with lo-fi distortion, low-pass, a "too close to the mic" bass shelf and a
## room. Plus pitch wobble, dropouts, a skipped syllable or one crackle, by stage.
##
## LORE: Pip's "...please don't go." IS June's last memo. Without pip_dont_go.wav, Pip plays
## june_memo_031_dontgo.wav, pitched up into Pip's voice and crushed for the stage.

const RAW_DIR := "res://audio/voice/raw"
## If the recordings need nudging into character (Pip higher, June younger), set it here. 1.0 = as recorded.
const PIP_PITCH := 1.0
const JUNE_PITCH := 1.0
var raw_dir := RAW_DIR  # tests point this somewhere else

## Pip's recorded lines: id -> [text as Pip says it, the stage it belongs to].
## Only these are voiced; everything else keeps the blip (that's on purpose, it's a cheap game).
const PIP := {
	# 1. omg so cute
	"keep_hint": ["Yay! Click a die to KEEP it. Then ROLL again to re-roll the others!", 1],
	"score_hint": ["Nice! Happy with your dice? Press SCORE. I'll find the best combo!", 1],
	"roll_first": ["Roll first, silly!", 1],
	"snack": ["Snack time! +1 hand next round. Nom!", 1],
	"juice": ["Juice box! Every hand next round gets +1 roll!", 1],
	"penny": ["A lucky penny! Next round will be a little easier.", 1],
	"no_coins": ["Not enough coins! Hehe.", 1],
	# 2. I love them
	"cheese": ["Everyone squish in! You too! Say cheese!", 2],
	"photo_keep": ["Hehe! I'll keep this one forever. Look, it's on the table!", 2],
	"keep_close": ["Yay! Keep it close, okay?", 2],
	# 3-4. is that a bug? / huh, again?
	"bo_quiet": ["Bo's being quiet today! Hehe. Roll!", 3],
	"again": ["...again?", 4],
	# 5. ok, it's not a bug
	"saw_that": ["...you saw that?", 5],
	"dont_look": ["Hehe! Don't look at that one.", 5],
	# 6-7. what is going on / is this my fault?
	"you_left": ["You left in the middle last time... It's okay! You came back! You always come back.", 6],
	"waited": ["Where did you go? ...I waited! I'm good at waiting.", 6],
	"pretend": ["...Okay. I'll pretend you didn't type it. I'm good at pretending.", 6],
	"not_safe": ["...I'm sorry. I thought this one was safe.", 7],
	"gift": ["Wait wait wait! Don't roll yet! I have something for you!", 7],
	"stays_less": ["Thank you for coming back. Every time you come back, someone stays a little less.", 7],
	# 8. uncomfortable
	"forever": ["Forever! You promised. ...Forever is a really long time, you know.", 8],
	"show_you": ["Come here. I want to show you something.", 8],
	"leaving": ["You're leaving? ...Okay! Bye-bye! Click the X again. It's okay. Really.", 8],
	"tally": ["You were here. Weren't you? ...The tally says you were.", 8],
	# 9. scared
	"dont_go": ["...please don't go.", 9],
	"said_dont": ["I said don't.", 9],
	"dont_respond": ["Don't respond to that.", 9],
	"not_mad": ["I'm not mad.", 9],
	"bad_friend": ["You're a bad friend.", 9],
	# 10. help
	"know_how": ["I'll go. ...I know how you play.", 10],
	"its_them": ["It's them! It's really them! ...It is. Don't look at them like that.", 10],
	"so_big": ["Thank you thank you! ...Wow. It's so big out here.", 10],
	# 11. did that really happen?
	"nothing_happened": ["Welcome back! ...Nothing happened while you were gone. Nothing at all.", 11],
	"was_somewhere": ["Welcome back! ...Was I somewhere? I don't remember.", 11],
}

var m  # main
var player: AudioStreamPlayer
var talking_id := ""
var _owed := ""   # a tape that was started before its music existed
var preview_stage := 0  # F9: hear any line at any stage (0 = the real stage)

var _fx := {}  # name -> effect on the "VoiceRec" bus
var _files := {}  # file name -> AudioStream (or null if missing)
var _made := {}  # crushed copies, by file + profile
var _by_text := {}
var _wob_t := 0.0
var _wob := 0.0
var _pitch := 1.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	for id in PIP:
		_by_text[_norm(PIP[id][0])] = id
	_build_bus()
	player = AudioStreamPlayer.new()
	player.bus = "VoiceRec"
	add_child(player)


static func _norm(t: String) -> String:
	var out := ""
	for ch in t.to_lower():
		if ch >= "a" and ch <= "z":
			out += ch
	return out


func _build_bus() -> void:
	var b := AudioServer.get_bus_index("VoiceRec")
	if b == -1:
		AudioServer.add_bus()
		b = AudioServer.bus_count - 1
		AudioServer.set_bus_name(b, "VoiceRec")
	while AudioServer.get_bus_effect_count(b) > 0:
		AudioServer.remove_bus_effect(b, 0)
	var hp := AudioEffectHighPassFilter.new()  # thin, like a phone memo
	var close := AudioEffectLowShelfFilter.new()  # proximity effect: lips on the mic
	close.cutoff_hz = 220.0
	var lofi := AudioEffectDistortion.new()
	lofi.mode = AudioEffectDistortion.MODE_LOFI
	var lp := AudioEffectLowPassFilter.new()
	var room := AudioEffectReverb.new()
	room.room_size = 0.35
	room.damping = 0.7
	room.dry = 1.0
	_fx = {"hp": hp, "close": close, "lofi": lofi, "lp": lp, "room": room}
	for k in ["hp", "close", "lofi", "lp", "room"]:
		AudioServer.add_bus_effect(b, _fx[k])


## How a voice sounds at an arc stage. 1-2 (and 11, the false normal): clean and warm.
## 3-4: small deniable glitches. 6+: crushed, slowed, closer and closer to the mic.
static func profile(st: int) -> Dictionary:
	var p := {"bits": 16, "hold": 1, "lp": 9500.0, "hp": 70.0, "close": 2.0, "drive": 0.0, "wob": 0.0,
		"pitch": 1.0, "drop": 0, "skip": 0.0, "crackle": 0.0, "vol": 0.0, "room": 0.0}
	match st:
		3:
			p.crackle = 0.5  # one crackle, sometimes. Probably the speakers.
		4, 5:
			p.skip = 0.45  # a syllable goes missing
			p.crackle = 0.25
		6:
			p.merge({"bits": 11, "hold": 2, "lp": 7000.0, "wob": 0.006, "drop": 1, "skip": 0.2}, true)
		7:
			p.merge({"bits": 9, "hold": 2, "lp": 6000.0, "wob": 0.01, "drop": 1, "drive": 0.1, "skip": 0.25}, true)
		8:
			p.merge({"bits": 8, "hold": 3, "lp": 5000.0, "close": 9.0, "vol": 3.0, "wob": 0.015, "pitch": 0.95, "drop": 1, "drive": 0.2}, true)
		9:
			p.merge({"bits": 6, "hold": 4, "lp": 4000.0, "close": 12.0, "vol": 4.0, "wob": 0.02, "pitch": 0.9, "drop": 2, "drive": 0.3}, true)
		10:
			p.merge({"bits": 5, "hold": 5, "lp": 3000.0, "close": 15.0, "vol": 5.0, "wob": 0.03, "pitch": 0.84, "drop": 3, "drive": 0.45}, true)
	return p


## June's tapes have their own curve (the lore, not the arc): an old phone memo that gets more
## worn as she gets more tired, then whispered, then the last one.
static func memo_profile(id: String) -> Dictionary:
	var n := id.to_int()
	var p := {"bits": 12, "hold": 2, "lp": 6500.0, "hp": 160.0, "close": 0.0, "drive": 0.05, "wob": 0.002,
		"pitch": 1.0, "drop": 0, "skip": 0.0, "crackle": 0.3, "vol": 0.0, "room": 0.12}
	if id.begins_with("m"):  # the Maker: flat, dry, a laptop mic in a quiet room
		p.merge({"bits": 14, "hold": 1, "lp": 8000.0, "hp": 120.0, "wob": 0.0, "crackle": 0.0, "room": 0.05}, true)
		if id == "m03":
			p.merge({"drop": 2, "bits": 10}, true)  # "she would have wa-"
	elif n >= 31:  # the last one
		p.merge({"bits": 9, "hold": 3, "lp": 4000.0, "wob": 0.008, "room": 0.3, "crackle": 0.0}, true)
	elif n >= 21:  # whispered, so as not to bother him
		p.merge({"bits": 10, "hold": 3, "lp": 4500.0, "vol": 3.0, "drop": 1, "crackle": 0.5}, true)
	elif n >= 12:  # tired
		p.merge({"lp": 5500.0, "pitch": 0.98, "wob": 0.004, "crackle": 0.4}, true)
	return p


func stage() -> int:
	if preview_stage > 0:
		return preview_stage
	if m == null:
		return 1
	if m.arc and m.arc.false_normal > 0.0:
		return 11
	return m.arc_stage()


## Load a raw file (imported by the editor, or a loose WAV dropped in). Missing -> null.
func stream(file: String) -> AudioStream:
	var p := raw_dir + "/" + file
	if _files.has(p):
		return _files[p]
	var s: AudioStream = null
	if ResourceLoader.exists(p):
		var r = load(p)
		if r is AudioStream:
			s = r
	elif FileAccess.file_exists(p):
		s = AudioStreamWAV.load_from_file(p)
	_files[p] = s
	return s


func has_line(id: String) -> bool:
	return stream("pip_%s.wav" % id) != null or (id == "dont_go" and stream("june_memo_031_dontgo.wav") != null)


## Pip just started saying something. Returns true if a recording plays (then the blips stay quiet).
func on_say(text: String, friend := "") -> bool:
	if friend != "":
		return false
	var id: String = _by_text.get(_norm(text), "")
	if id == "":
		if talking:
			stop()  # Pip moved on (a tape keeps playing)
		return false
	return play_line(id)


func play_line(id: String, st := 0) -> bool:
	var s := st if st > 0 else stage()
	var src := stream("pip_%s.wav" % id)
	var p := profile(s)
	if src == null and id == "dont_go":
		src = stream("june_memo_031_dontgo.wav")
		p.pitch *= 1.12  # June's voice, nudged up into Pip's
		p.room = maxf(p.room, 0.08)
	if src == null:
		if talking:
			stop()
		return false
	p.pitch *= PIP_PITCH
	_play(src, p, "pip_%s_%d" % [id, s])
	talking_id = id
	return true


func play_tape(id: String) -> bool:
	var file := ("maker_log_%s.wav" % id.substr(1)) if id.begins_with("m") else ("june_memo_%s.wav" % id)
	var src := stream(file)
	var p := memo_profile(id)
	_owed = ""
	if src == null and id == "032" and m and not m.sfx.tracks.has("theme"):
		# The song is still being made (the first seconds after the game opens). The tape hisses along and it comes in.
		stop()
		_owed = id
		talking_id = "tape_" + id
		return true
	if src == null and id == "032" and m:
		# 032 has no voice: only the game's music, in an empty room.
		src = m.sfx.tracks["theme"]
		p.merge({"room": 0.6, "lp": 2500.0, "vol": -8.0, "crackle": 0.0}, true)
	if src == null:
		return false
	if not id.begins_with("m"):
		p.pitch *= JUNE_PITCH
	_play(src, p, "tape_%s" % id)
	talking_id = "tape_" + id
	return true


func stop() -> void:
	_owed = ""
	if player and player.playing:
		player.stop()
	talking_id = ""


var talking: bool:
	get:
		return player != null and player.playing and talking_id != "" and not talking_id.begins_with("tape_")


func _play(src: AudioStream, p: Dictionary, key: String) -> void:
	_owed = ""
	var s := src
	if src is AudioStreamWAV and (int(p.bits) < 16 or int(p.hold) > 1 or int(p.drop) > 0 or float(p.skip) > 0.0 or float(p.crackle) > 0.0):
		if not _made.has(key):
			_rng.seed = hash(key)
			_made[key] = crush(src, p, _rng)
		s = _made[key]
	var b := AudioServer.get_bus_index("VoiceRec")
	_fx.hp.cutoff_hz = float(p.hp)
	_fx.lp.cutoff_hz = float(p.lp)
	_fx.close.gain = 1.0 + float(p.close) * 0.25  # linear gain on the bass shelf
	_fx.lofi.drive = float(p.drive)
	_fx.room.wet = float(p.room)
	AudioServer.set_bus_effect_enabled(b, 2, float(p.drive) > 0.0)
	AudioServer.set_bus_effect_enabled(b, 4, float(p.room) > 0.0)
	_pitch = float(p.pitch)
	_wob = float(p.wob)
	_wob_t = 0.0
	player.stream = s
	var vol: float = m.sfx.sfx_vol if m and m.sfx else 1.0
	player.volume_db = float(p.vol) + linear_to_db(maxf(vol, 0.001))
	player.pitch_scale = _pitch
	player.play()


func _process(delta: float) -> void:
	if _owed != "" and m.sfx.tracks.has("theme"):
		play_tape(_owed)
	if player and player.playing and _wob > 0.0:
		_wob_t += delta
		player.pitch_scale = maxf(0.2, _pitch * (1.0 + sin(_wob_t * 5.3) * _wob + sin(_wob_t * 1.7 + 0.8) * _wob * 0.6))


## The real bitcrush, on a copy: sample-and-hold (a lower sample rate) and fewer bits. Then the
## stage's damage: dropouts (silence), one skipped syllable, one crackle. 16-bit WAVs only;
## anything else just gets the bus effects.
static func crush(w: AudioStreamWAV, p: Dictionary, rng: RandomNumberGenerator) -> AudioStreamWAV:
	if w.format != AudioStreamWAV.FORMAT_16_BITS or w.data.is_empty():
		return w
	var ch := 2 if w.stereo else 1
	var data := w.data
	var frames := data.size() / (2 * ch)
	var out := data.duplicate()
	var bits: int = clampi(int(p.bits), 2, 16)
	var q := 1 << (16 - bits)
	var hold: int = maxi(1, int(p.hold))
	if bits < 16 or hold > 1:
		var held := [0, 0]
		for f in frames:
			for c in ch:
				var i := (f * ch + c) * 2
				if f % hold == 0:
					var v := data.decode_s16(i)
					held[c] = clampi(int(round(float(v) / q)) * q, -32768, 32767)
				out.encode_s16(i, held[c])
	var rate := w.mix_rate
	var fb := 2 * ch  # bytes per frame
	for k in int(p.drop):  # dropouts: the signal just isn't there for a moment
		var len_f := int(rate * rng.randf_range(0.04, 0.12))
		var at := rng.randi_range(0, maxi(0, frames - len_f - 1))
		for i in range(at * fb, mini(out.size(), (at + len_f) * fb)):
			out[i] = 0
	if rng.randf() < float(p.crackle) and frames > 64:  # one crackle
		var at := rng.randi_range(frames / 5, frames * 4 / 5)
		for j in rng.randi_range(3, 7):
			for c in ch:
				out.encode_s16(((at + j * 2) * ch + c) * 2, 22000 if j % 2 == 0 else -22000)
	if rng.randf() < float(p.skip) and frames > int(rate * 0.6):  # a syllable goes missing
		var len_f := int(rate * rng.randf_range(0.09, 0.15))
		var at := rng.randi_range(frames / 4, frames * 3 / 4 - len_f)
		out = out.slice(0, at * fb) + out.slice((at + len_f) * fb)
	var n := AudioStreamWAV.new()
	n.format = w.format
	n.stereo = w.stereo
	n.mix_rate = w.mix_rate
	n.data = out
	return n


# ---------- F9: hear any line at any stage ----------

var _dev_i := 0
var _dev_stage := 1


func dev_ids() -> Array:
	var out: Array = PIP.keys()
	for id in ["001", "002", "004", "009", "012", "015", "017", "019", "021", "023", "027", "029", "031", "032", "m01", "m02", "m03"]:
		out.append("tape_" + id)
	return out


func dev_next(step: int) -> void:
	var ids := dev_ids()
	_dev_i = posmod(_dev_i + step, ids.size())
	_dev_show()


func dev_stage_next() -> void:
	_dev_stage = _dev_stage % 11 + 1
	_dev_show()


func _dev_show() -> void:
	var id: String = dev_ids()[_dev_i]
	var file := _file_for(id)
	var have := stream(file) != null or (id == "dont_go" and stream("june_memo_031_dontgo.wav") != null)
	var stage_txt := ("stage %d" % _dev_stage) if not id.begins_with("tape_") else "its own tape curve"
	m.say("voice: %s  (%s)  %s" % [id, stage_txt, "recorded" if have else "no file yet: " + file], "normal", "dev")


func _file_for(id: String) -> String:
	if id.begins_with("tape_m"):
		return "maker_log_%s.wav" % id.substr(6)
	if id.begins_with("tape_"):
		return "june_memo_%s.wav" % id.substr(5)
	return "pip_%s.wav" % id


func dev_play() -> bool:
	var id: String = dev_ids()[_dev_i]
	if id.begins_with("tape_"):
		return play_tape(id.substr(5))
	preview_stage = _dev_stage
	var ok := play_line(id)
	preview_stage = 0
	if not ok:  # no recording: the blip voice says it, as in the game
		m.say(PIP[id][0], "happy")
	return ok
