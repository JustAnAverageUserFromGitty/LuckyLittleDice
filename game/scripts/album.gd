extends Control
## A quiet optional interlude. All photographs come from the game's own sprites.
const NOTES := [
	"Bo always stood behind the camera.\nJune set a timer so he could be in one too.",
	"Tilly made two prints of every picture.\nOne to keep. One to give away.",
	"Mags numbered the backs in pencil.\nTwo copies of every face. Only one of June.",
	"Biscuit brought the envelope back unopened.\nIt was addressed to the girl who lived here.",
	"Nib unfolded the last photo.\nOn the back, beside your name, someone wrote a price."]
var m
var page := 0
var cards := []
var deck := []
var first := -1
var matches := 0
var locked := false
var serial := 0
var caption: Label
var heading: Label
var link: Button
var earned := false

func build(game, shop_column: Control) -> void:
	m = game
	hide()
	size = Vector2(640, 360)
	mouse_filter = Control.MOUSE_FILTER_STOP
	link = m._mk_btn("Album", open)
	link.custom_minimum_size = Vector2(72, 38)
	link.add_theme_font_size_override("font_size", 15)
	shop_column.add_child(link)
	link.hide()
	var shade := ColorRect.new()
	shade.size = size
	shade.color = Color("22172ad9")
	add_child(shade)
	var page_bg := Panel.new()
	page_bg.position = Vector2(73, 21)
	page_bg.size = Vector2(494, 318)
	page_bg.add_theme_stylebox_override("panel", m._box(Color("fff6e8"), Color("493249"), 3, 9))
	add_child(page_bg)
	heading = m._label(Vector2(99, 36), 20, m.INK, self)
	var back: Button = m._mk_btn("Back", close)
	back.position = Vector2(462, 33)
	back.size = Vector2(81, 28)
	add_child(back)
	for i in 8:
		var b: Button = m._mk_btn("", pick.bind(i))
		b.position = Vector2(100 + (i % 4) * 112, 74 + (i / 4) * 95)
		b.size = Vector2(102, 86)
		b.expand_icon = true
		b.add_theme_color_override("icon_disabled_color", Color.WHITE)
		b.add_theme_stylebox_override("disabled", m._box(Color("fffaf2"), Color("689789"), 2, 5))
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.add_theme_font_size_override("font_size", 26)
		b.add_theme_stylebox_override("normal", m._box(Color("a4d6ca"), Color("493249"), 2, 5))
		add_child(b)
		cards.append(b)
	caption = m._label(Vector2(95, 266), 16, m.INK, self)
	caption.size = Vector2(450, 64)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func reset() -> void:
	close()
	earned = false

func refresh() -> void:
	page = int(m.hz.answers.get("album_page", 0))
	link.visible = m.phase == "shop" and m.round_n >= 2 and not earned and page < NOTES.size()
	link.disabled = m.anim_lock or m.pending != ""
	for child in link.get_parent().get_children():
		if child != link:
			child.custom_minimum_size.y = 38 if link.visible else 62

func open() -> void:
	if not link.visible or link.disabled or m.scene() or m.phase != "shop" or visible:
		return
	serial += 1
	first = -1
	matches = 0
	locked = false
	deck.clear()
	for j in 4:
		var i := (j + page) % 5
		deck.append(i)
		deck.append(i)
	deck.shuffle()
	heading.text = "June's album    /    %02d" % (page + 1)
	caption.text = "Find four pairs. Take your time.\nFinish the page for one extra roll per hand next round."
	for b in cards:
		b.disabled = false
		b.icon = null
		b.text = "?"
		b.scale = Vector2.ONE
	show()

func close() -> void:
	serial += 1
	hide()

func pick(i: int) -> void:
	if not visible or locked or first == i or cards[i].disabled or earned:
		return
	var token := serial
	locked = true
	var b: Button = cards[i]
	var who: int = deck[i]
	b.pivot_offset = b.size * 0.5
	var flip := b.create_tween()
	flip.tween_property(b, "scale:x", 0.06, 0.09)
	await flip.finished
	if token != serial:
		return
	b.text = ""
	b.icon = m.A.face_icon(m.FRIENDS[who]["c"], false, who)
	b.create_tween().tween_property(b, "scale:x", 1.0, 0.13).set_trans(Tween.TRANS_SINE)
	m.sfx.play("hold", -9.0)
	if first < 0:
		first = i
		locked = false
		return
	var other: Button = cards[first]
	if deck[first] == who:
		b.disabled = true
		other.disabled = true
		matches += 1
		m.sfx.play("hop", -6.0)
		caption.text = "%s   /   %d of 4 pairs" % [m.FRIENDS[who]["n"], matches]
		if matches == 4:
			earned = true
			caption.text = NOTES[page] + "\n+1 roll per hand next round"
			m.hz.answers["album_page"] = page + 1
			m.treat["rolls"] += 1
			m._save()
			refresh()
	else:
		await get_tree().create_timer(0.72).timeout
		if token != serial:
			return
		for c in [b, other]:
			c.icon = null
			c.text = "?"
	first = -1
	locked = false

