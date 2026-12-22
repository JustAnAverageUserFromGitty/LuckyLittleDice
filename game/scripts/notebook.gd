extends RefCounted
## Two of June's pencilled rules per round. Move face indices, never change stickers.
const NAMES := ["Flip kept", "Step free", "Rewind free", "Copy left", "Fold edges", "Step kept"]
const HOW := [
	"Turn kept dice over. On plain dice, 1 swaps with 6, 2 with 5, 3 with 4.",
	"Advance each free die one side. Six wraps to one.",
	"Restore the free dice to their faces before your last reroll.",
	"Each free die copies the side of its left neighbor. The first looks at the last.",
	"Free outside dice copy the center die's side.",
	"Move kept dice back one side. One wraps to six."]
const NOTES := [
	"Bo showed me the other side of a one. I thought he'd hidden it there.",
	"Tilly made a rule. When you get to the end, come back for everyone else.",
	"Mags wrote down the last roll. She said I could change my mind.",
	"Biscuit copies the kid beside him. Today I sat on his left.",
	"Nib folds the ends of the paper in. Now we all fit in the picture.",
	"Bo counts backwards on the stairs so I know how close he is."]
const PAIRS := [[0,1], [2,3], [4,5], [1,2], [0,4], [3,5], [2,0], [5,1], [3,4]]
var buttons := []
var pair := []
var spent := [false, false]
var previous := []
var m

func build(game) -> void:
	m = game
	for slot in 2:
		var b: Button = m._mk_btn("", use.bind(slot))
		b.position = Vector2(20 + 155 * slot, 314)
		b.size = Vector2(148, 28)
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_disabled_color", Color("654b60"))
		b.add_theme_stylebox_override("disabled", m._box(Color("ecdfd7"), Color("846c79"), 2, 4))
		b.hide()
		m.stage.add_child(b)
		buttons.append(b)

func begin() -> void:
	pair = []
	spent = [false, false]
	if m.round_n >= 2:
		var index: int = (m.round_n - 2 + 2 * (m.played_runs() - 1)) % PAIRS.size()
		pair = PAIRS[index]

func plan(kind: int) -> Array:
	var faces: Array = m.cur.duplicate()
	if faces.has(-1):
		return faces
	for i in 5:
		if m.sleepy[i]:
			continue
		if m.held[i]:
			if kind == 0:
				faces[i] = 5 - int(m.cur[i])
			elif kind == 5:
				faces[i] = (int(m.cur[i]) + 5) % 6
		else:
			match kind:
				1: faces[i] = (int(m.cur[i]) + 1) % 6
				2:
					if previous.size() == 5:
						faces[i] = previous[i]
				3: faces[i] = m.cur[(i + 4) % 5]
				4:
					if i == 0 or i == 4:
						faces[i] = m.cur[2]
	return faces

func refresh() -> void:
	var active: bool = m.phase == "play" and not pair.is_empty()
	m.keys_lbl.visible = m.phase == "play" and not active
	for slot in 2:
		var b: Button = buttons[slot]
		b.visible = active
		if not active:
			continue
		var kind: int = pair[slot]
		var key: String = ["Q", "W"][slot]
		b.text = key + "  " + NAMES[kind] if not spent[slot] else NAMES[kind] + "  / used"
		b.disabled = spent[slot] or m.busy or m.cur.has(-1)
		b.tooltip_text = HOW[kind] + "\nOnce per round. Free means not kept. Stickers stay on their own dice."
		if not b.disabled:
			var after := plan(kind)
			var shown := PackedStringArray()
			var dark: Array = m.fears.hidden_after(kind) if m.fears else [false, false, false, false, false]
			for i in 5:
				var face: Dictionary = m.dice[i][after[i]]
				shown.append("?" if dark[i] else "*" if face.mod == "wild" else str(face.v))
			b.tooltip_text += "\nAfter move   " + "   ".join(shown)

func use(slot: int) -> void:
	if pair.is_empty() or spent[slot] or m.busy or m.phase != "play" or m.scene() or m.cur.has(-1):
		return
	var kind: int = pair[slot]
	var after := plan(kind)
	if after == m.cur:
		m.say("Reroll first. Mags needs a roll to remember." if kind == 2 and previous.is_empty() else HOW[kind], "normal")
		return
	spent[slot] = true
	m.cancel_die_motion()
	m.busy = true
	refresh()
	var token: int = m.throw_id
	var dark: Array = m.fears.hidden_after(kind)
	var changed := []
	var tw: Tween = m.create_tween().set_parallel()
	m.die_motion[-1] = tw
	for i in 5:
		if after[i] == m.cur[i]:
			continue
		changed.append(i)
		var d: TextureRect = m.die_rects[i]
		d.pivot_offset = d.size * 0.5
		tw.tween_property(d, "scale", Vector2(0.08, 1.08), 0.115).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	m.sfx.play("hold", -6.0)
	await tw.finished
	if token != m.throw_id:
		return
	m.cur = after
	m.fears.hidden = dark
	m.refresh()
	var settle: Tween = m.create_tween().set_parallel()
	m.die_motion[-1] = settle
	for i in changed:
		settle.tween_property(m.die_rects[i], "scale", Vector2.ONE, 0.17).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await settle.finished
	if token != m.throw_id:
		return
	m.busy = false
	m.refresh()
	var a: Dictionary = m.hz.answers
	var pages: Array = a.get("pages_read", [])
	if not pages.has(kind):
		pages.append(kind)
		a["pages_read"] = pages
		m.say("June wrote this in the margin.", "normal", NOTES[kind])
		if pages.size() == 3:
			m.tapes.unlock("014", true)
			m.say("There's a recording tucked in here. Tape 014.", "normal", NOTES[kind])
		m._save()

