extends SceneTree
## One big sheet of all the art, so it can be checked at a glance: tests/shot_art_sheet.png
## (Pip's expressions, dice, the Five, the distortion levels, a replaced friend, flash pictures, the follower.)

const A := preload("res://scripts/art.gd")
const U := preload("res://scripts/uncanny_art.gd")
const F := preload("res://scripts/flashes.gd")
const FO := preload("res://scripts/follower.gd")
const COLS := [Color("9fe1cb"), Color("fac775"), Color("b5d4f4"), Color("f5c4b3"), Color("cecbf6")]


func _blit(sheet: Image, tex_or_img, at: Vector2i, scale: int) -> void:
	var im: Image = tex_or_img.get_image() if tex_or_img is Texture2D else tex_or_img
	im = im.duplicate()
	if im.is_compressed():
		im.decompress()
	im.convert(Image.FORMAT_RGBA8)
	im.resize(im.get_width() * scale, im.get_height() * scale, Image.INTERPOLATE_NEAREST)
	sheet.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), at)


func _init() -> void:
	var sheet := Image.create_empty(1400, 1000, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("fbeede"))
	var x := 10
	for e in ["normal", "happy", "blink", "worried", "stare"]:
		_blit(sheet, A.pip(e), Vector2i(x, 10), 2)
		x += 80
	x = 10
	for v in range(1, 7):
		_blit(sheet, A.die(COLS[v % 5], v, true), Vector2i(x, 100), 2)
		x += 56
	x = 10
	for i in 5:
		_blit(sheet, A.face_icon(COLS[i], false, i), Vector2i(x, 170), 4)
		_blit(sheet, A.face_icon(COLS[i], true, i), Vector2i(x, 225), 4)
		var c: Color = COLS[i]
		_blit(sheet, A.face_icon(Color.from_hsv(fposmod(c.h + 0.035, 1.0), c.s * 1.08, c.v), false, i, true), Vector2i(x, 280), 4)
		x += 56
	_blit(sheet, A.coin(), Vector2i(300, 170), 4)
	x = 10
	for lv in 5:
		_blit(sheet, U.face(Color("f7a8c4"), lv, "normal", true, true, 1.0, 1), Vector2i(x, 350), 2 if lv < 4 else 1)
		_blit(sheet, U.face(Color("f7a8c4"), lv, "happy", true, true, 1.0, 1), Vector2i(x, 500), 2 if lv < 4 else 1)
		x += 145
	x = 10
	for k in ["eye", "you", "empty"]:
		_blit(sheet, F.picture(k), Vector2i(x, 650), 2)
		x += 330
	_blit(sheet, FO.figure(true), Vector2i(1010, 640), 3)
	_blit(sheet, FO.figure(false), Vector2i(1140, 640), 3)
	sheet.save_png("res://tests/shot_art_sheet.png")
	print("ART_SHEET_OK")
	quit()
