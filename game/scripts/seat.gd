extends RefCounted
## June's sixth chair. A request is optional, visible before rolling, and paid once.
const FIRST := [
	"I leave a gap in every story. That's where you come in.",
	"Scoot over. I want the one taking the picture in it too.",
	"Five cups. Six straws. You can share mine.",
	"*drops a chewed place card in your lap*",
	"I saved you the end seat. It's easier to leave from there."]
const AGAIN := [
	"You came back! Now I can tell you how it ends.",
	"I got your sleeve in this one. That's a start.",
	"I counted again. Six. I forgot to count me.",
	"*puts the card back, very gently, right side up*",
	"Can we sit here a bit without saying anything?"]
const EMPTY := [
	"Bo's bookmark is still on the first page.",
	"Tilly set the timer. Nobody went back for the camera.",
	"Five cups. One straw still in its paper.",
	"There's a damp card under your chair. It says YOU.",
	"The end chair is facing the door."]

var guest := -1
var rule := 0
var reward := 0
var paid := false
var label: Label

func build(m) -> void:
	label = m._label(Vector2(22, 208), 14, m.INK)
	label.size = Vector2(396, 20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.hide()

func begin(m) -> void:
	guest = -1
	paid = false
	label.hide()
	if m.round_n < 3 or m.round_n % 4 == 1:
		return
	var a: Dictionary = m.hz.answers
	var start := int(a.get("seat_next", 0)) % 5
	for offset in 5:
		var i := (start + offset) % 5
		if not m.hz.gone(i):
			guest = i
			break
	if guest < 0:
		return
	a["seat_next"] = (guest + 1) % 5
	rule = (m.round_n - 3 - int((m.round_n - 2) / 4)) % 3
	reward = clampi(roundi(m.target * 0.08), 10, 90)

func eligible(m, scoring: Array) -> bool:
	if paid or guest < 0 or m.hz.gone(guest) or not m.held[guest]:
		return false
	match rule:
		0: return m.held.count(true) == 1
		1: return scoring.has(guest)
		_: return m.held.count(true) == 2

func refresh(m) -> void:
	label.visible = guest >= 0 and m.phase == "play" and not paid and not m.hz.gone(guest)
	if not label.visible:
		return
	var who: String = m.FRIENDS[guest]["n"]
	var task: String = ["Keep only %s", "Keep %s in the combo", "Keep %s and one friend"][rule] % who
	label.text = "Save a seat   /   %s   +%d" % [task, reward]

func claim(m, scoring: Array) -> int:
	if not eligible(m, scoring):
		return 0
	paid = true
	var a: Dictionary = m.hz.answers
	var visits: Array = a.get("seats", [0, 0, 0, 0, 0])
	visits[guest] = int(visits[guest]) + 1
	a["seats"] = visits
	a["last_seat"] = guest
	var count := int(a.get("seat_count", 0)) + 1
	a["seat_count"] = count
	if count == 1:
		m.tapes.unlock("006", true)
	elif count == 3:
		m.tapes.unlock("m05", true)
	m._hop(guest)
	return reward

func speak(m) -> void:
	var a: Dictionary = m.hz.answers
	var quote: String = FIRST[guest] if int(a.seats[guest]) == 1 else AGAIN[guest]
	var line := "June drew that extra chair.  +%d" % reward
	if int(a.seat_count) == 1:
		line = "+%d! June left a tape. Look in Pause." % reward
	elif int(a.seat_count) == 3:
		line = "+%d. Dad left a tape too. He called it a sample." % reward
	elif m.arc_stage() >= 6:
		line = "That makes %d times. He only asked me to count." % int(a.seat_count)
	m.say(line, "normal", "%s: %s" % [m.FRIENDS[guest]["n"], quote])

func absence(m, i: int) -> String:
	var visits: Array = m.hz.answers.get("seats", [])
	return EMPTY[i] if visits.size() == 5 and int(visits[i]) > 0 else ""

