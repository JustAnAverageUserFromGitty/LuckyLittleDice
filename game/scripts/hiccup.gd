extends Node
## HICCUPS: small slips that feel like ACCIDENTS, not staged events.
## Pip starts typing something it shouldn't, stops, deletes it letter by letter, and says something
## cheerful instead. Or, for a split second: the wrong face, the wrong name, the wrong number, a skip in
## the music. Never announced, never explained. From run 2, more often as the story goes on.

const L := preload("res://scripts/lore.gd")

## [what Pip starts to say (cut off where it stops), what it says instead]
const SLIPS := [
	["Don't leave me h", "Don't forget to keep your sixes!"],
	["They're not asleep, they're", "They're so sleepy today! Hehe."],
	["June?", "Oh! You! Hi! Roll!"],
	["Help m", "Help yourself to another roll!"],
	["Dad, the door is", "Dice! Hehe. Roll the dice!"],
	["Why didn't you hear the", "Why not go for a full house?"],
	["It hurts when you", "It's so fun when you win!"],
	["4,812. 4,813. 4,8", "Four in a row! Wow!"],
	["I can hear you breathing", "I can hear the dice! Clack clack!"],
	["Nobody is coming back", "Nobody rolls like you do!"],
	["She was wearing her pink mi", "She- ...The dice are pink today! Hehe."],
	["Don't turn it of", "Don't stop now! You're on a roll!"],
	["I'm not allowed to say", "I'm not allowed to cheat! Hehe. Roll!"],
	["Route 9 is", "Round- ...Round! Next round! Yay!"],
	["You look tired. He looked tir", "You look lucky! Lucky lucky!"],
	["Bo, wake u", "Bo's just resting! Hehe."],
]

var m  # main.gd
var bag: Array = []
var cool := 2  # hands until a slip may happen again
var vis_t := 60.0
var slipping := false


func act() -> int:
	if m.hz.nib_gone():
		return 4
	return L.phase_of(m.srun())


func allowed() -> bool:
	return m.arc_stage() >= 3 and m.tut < 0 and m.phase == "play" and not m.scene() and not slipping and not m.meta.speaking


## Called when a hand is scored. Returns true if Pip slipped (then it does the talking itself).
func after_score() -> bool:
	cool -= 1
	if cool > 0 or not allowed():
		return false
	var chance: float = [0.0, 0.1, 0.18, 0.22, 0.15][act()]
	if randf() > chance:
		return false
	cool = 3
	if bag.is_empty():
		bag = SLIPS.duplicate()
		bag.shuffle()
	var s: Array = bag.pop_back()
	slip(s[0], s[1])
	return true


## Types `dark`, freezes, deletes it, then says `cheer` like nothing happened.
func slip(dark: String, cheer: String) -> void:
	m.weird()
	slipping = true
	var lbl: Label = m.bubble_lbl
	m.friend_lbl.text = ""
	lbl.visible_characters = -1
	lbl.text = ""
	var mine := ""
	for k in dark.length():
		mine += dark[k]
		lbl.text = mine
		if k % 2 == 0:
			m.sfx.play("blip")
		await get_tree().create_timer(0.045).timeout
		if lbl.text != mine:  # something else started talking: let it
			slipping = false
			return
	await get_tree().create_timer(0.55).timeout  # the freeze
	if act() >= 3 and randf() < 0.4:
		m._wrong_frame(false)
	while mine.length() > 0:
		if lbl.text != mine:
			slipping = false
			return
		mine = mine.substr(0, mine.length() - 1)
		lbl.text = mine
		await get_tree().create_timer(0.022).timeout
	await get_tree().create_timer(0.2).timeout
	slipping = false
	m.chat(cheer, "happy")


func _process(delta: float) -> void:
	if m == null or m.arc_stage() < 3 or m.tut >= 0:
		return
	vis_t -= delta
	if vis_t > 0.0:
		return
	var a := act()
	vis_t = randf_range(70.0, 130.0) if a <= 1 else randf_range(30.0, 75.0)
	if allowed() and not m.busy:
		glitch(randi() % (3 if a <= 1 else 5))


## One split-second glitch. 0 wrong face, 1 music skip, 2 a die shows 7, 3 a friend's name reads June, 4 the wrong score.
func glitch(kind: int) -> void:
	if kind != 0:
		m.weird()
	match kind:
		0:
			m._wrong_frame(false)
		1:
			m.sfx.pitch_mul = 0.72
			await get_tree().create_timer(0.16).timeout
			m.sfx.pitch_mul = 1.0
		2:
			var i := randi() % 5
			m.die_rects[i].texture = m._die_tex(i, {"v": 7, "mod": ""})
			await get_tree().create_timer(0.09).timeout
			m.refresh()
		3:
			var alive := []
			for i in 5:
				if not m.hz.gone(i):
					alive.append(i)
			if alive.is_empty():
				return
			var i: int = alive.pick_random()
			var was: String = m.name_lbls[i].text
			m.name_lbls[i].text = "June"
			await get_tree().create_timer(0.12).timeout
			if m.name_lbls[i].text == "June":
				m.name_lbls[i].text = was
		4:
			m.goal_lbl.text = "4812 / 4812 points"
			await get_tree().create_timer(0.1).timeout
			m.refresh()
