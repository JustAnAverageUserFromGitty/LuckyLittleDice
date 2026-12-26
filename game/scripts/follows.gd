extends Node
## Something of the room comes along. One to two and a half minutes after an F9 room, back at the dice: one quiet sound from in there,
## at one ear, and for three seconds the game's own window is called something else. Once per visit. Never a jumpscare: this is the 2D game.
## It touches nothing but the game's own sound and its own title. The titles are Proposed (2026-12-22).
const AFTER := {
	"F001": ["res://audio/place/pipe1.wav", "is the light still on"],
	"F002": ["res://audio/shock/soft.wav", "count the shadows"],
	"F007": ["res://audio/wash/tock1.wav", "it isn't plugged in"],
	"F051": ["res://audio/place/door2.wav", "one more floor"],
	"F065": ["res://audio/shock/knuckle1.wav", "somebody knocked"],
	"F071": ["res://audio/foley/creak4.wav", "a little closer"],
	"F081": ["res://audio/fire/chirp.wav", "is something burning"],
	"F083": ["res://audio/cabin/ding.wav", "please stay seated"],
	"F094": ["res://audio/place/door0.wav", "nothing happened"],
	"F095": ["res://audio/shock/glass.wav", "he is late"],
	"MARCO": ["res://audio/place/mutter1.wav", "polo"],
	"SCOPO": ["res://audio/place/kid1.wav", "they are still outside"],
	"TRYPANO": ["res://audio/trypano/clock.wav", "now serving"],
}
var m
var id := ""
var left := 0.0
var shown := -1.0
var ear: AudioStreamPlayer2D
var log_ := []

func come(main, room: String, after := -1.0) -> void:
	m = main
	id = room if AFTER.has(room) else ""
	left = after if after>=0 else randf_range(60.0,150.0)

func _process(dt: float) -> void:
	if shown>=0:
		shown -= dt
		if shown<0 and get_window().title==AFTER[log_[-1]][1]:
			get_window().title = m.meta.base_title()
		return
	if id=="" or m==null or is_instance_valid(m.meta.hall) or is_instance_valid(m.dive_room) or m.phase!="play" or get_tree().paused:
		return
	left -= dt
	if left>0:
		return
	var q: Array = AFTER[id]
	log_.append(id)
	id = ""
	ear = AudioStreamPlayer2D.new()
	add_child(ear)
	ear.stream = load(q[0])
	ear.position = Vector2(-60.0 if randf()<.5 else 700.0,180)      # only one of his ears
	ear.panning_strength = 3.0
	ear.volume_db = linear_to_db(maxf(m.sfx.sfx_vol,.0001))-16.0
	ear.pitch_scale = randf_range(.92,1.0)
	ear.finished.connect(ear.queue_free)
	ear.play()
	if m.menus.outside_ok and not m.menus.streamer:
		get_window().title = q[1]
		shown = 3.0
