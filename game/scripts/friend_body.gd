extends Control
## A friend Pip has killed, left lying on the table (friends.gd). Asked for by the user on 2026-12-22.
## It tips over when the hands let go, comes to rest on its side, and from then on it never moves again: no bob, no blink, no hop.
const SIZE := 40.
const REST := Vector2(27, 83)      # the middle of it, seen from the friend's place at the table
const LIES := [1.38, -1.52, 1.66, -1.30, 0.]       # which side each of them fell on
const BLOOD := [0., 1., 1., 0., 0.]                # nobody bleeds from being held shut
static var dust := []              # Nib: [where, how big, colour]. friend_end.gd fills it with the real ones
var who := 0
var pic: Texture2D

func _init(i := 0, picture_: Texture2D = null) -> void:
	who = i
	pic = picture_
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func _draw() -> void:
	var floor_ := REST+Vector2(0, 19.4)
	if who == 4:                                   # all that there was in the hand when it opened
		if dust.is_empty():                        # another day: the same little heap, about where it fell
			var r := RandomNumberGenerator.new()
			r.seed = 44
			for k in 26:
				var s := r.randf_range(1.2, 3.6)
				dust.append([Vector2(16.+r.randfn(0., 7.5), 72.+s*1.5), s, Color("cecbf6").lerp(Color("8d85b8"), r.randf())])
		for d in dust: draw_rect(Rect2(d[0]-Vector2(d[1]*.5-.7, d[1]*.5-1.1), Vector2.ONE*d[1]), Color(0, 0, 0, .14))
		for d in dust: draw_rect(Rect2(d[0]-Vector2.ONE*d[1]*.5, Vector2.ONE*d[1]), d[2])
		return
	# Exactly how friend_end.gd leaves it, so nothing jumps when the one becomes the other
	for k in 4:
		draw_set_transform(floor_, 0., Vector2(SIZE/62., .26))
		draw_circle(Vector2.ZERO, 27.-k*3., Color(0, 0, 0, .12), true, -1, true)
	pool(self, floor_+Vector2(0, 1), BLOOD[who]*.52, who)
	if pic == null: return
	draw_set_transform(REST+Vector2(0, 1.8), LIES[who])
	var flat := SIZE*Vector2(.90, 1.06)            # flatter towards the table: nothing holds it up from inside
	draw_texture_rect(pic, Rect2(-flat*.5, flat), false)
	draw_set_transform(Vector2.ZERO)

## The same dark pool as while it happened (friend_end.gd)
static func pool(on: CanvasItem, at: Vector2, size_: float, i: int) -> void:
	if size_ <= .02: return
	var out := PackedVector2Array()
	for k in 40:
		var a := TAU*k/40.
		var r := 38.*size_*(.72+.28*sin(a*3.+i)+.16*sin(a*7.+i*2.))
		out.append(Vector2(cos(a)*r*1.1+4.*size_, sin(a)*r*.30))
	on.draw_set_transform(at)
	on.draw_colored_polygon(out, Color(.23, .0, .015, .88))
	for k in 3: on.draw_circle(Vector2(-9+8*k, -2.-k)*size_, 1.2*size_, Color(1, .8, .78, .22), true, -1, true)
	on.draw_set_transform(Vector2.ZERO)
