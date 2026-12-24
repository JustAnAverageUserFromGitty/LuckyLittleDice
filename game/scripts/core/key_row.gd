extends HBoxContainer
## Which keys do what in a 3D room: a row of small keycaps. The demo shows it in both its rooms (demo_guide.gd), the full game once (room.gd).
const KEYS:=[["W A S D","walk"],["Mouse","look"],["Shift","run"],["Ctrl","crouch"],["E","use"],["Esc","stop"]]

func _init():
	add_theme_constant_override("separation",5)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	for pair in KEYS:
		var cap:=PanelContainer.new()
		var look:=StyleBoxFlat.new()
		look.bg_color=Color(.93,.92,.87,.92)
		look.border_color=Color(.45,.44,.42)
		look.border_width_bottom=2
		look.set_corner_radius_all(3)
		look.content_margin_left=6
		look.content_margin_right=6
		cap.add_theme_stylebox_override("panel",look)
		cap.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var l:=Label.new()
		l.text=pair[0]
		l.add_theme_font_size_override("font_size",13)
		l.add_theme_color_override("font_color",Color("1d1c22"))
		cap.add_child(l)
		add_child(cap)
		var w:=Label.new()
		w.text=pair[1]+"  "
		w.add_theme_font_size_override("font_size",13)
		w.add_theme_color_override("font_color",Color("e8e6dd"))
		w.add_theme_constant_override("outline_size",4)
		w.add_theme_color_override("font_outline_color",Color(0,0,0,.8))
		add_child(w)

## Readable on a white wall too.
func _draw():draw_rect(Rect2(-9,-5,size.x+13,size.y+10),Color(.03,.03,.05,.58))

## In the middle of a picture 640 wide. As small as it must be to fit.
func lay(y:=252.):
	var wide:=get_combined_minimum_size().x
	scale=Vector2.ONE*minf(1.,620./maxf(wide,1.))
	position=Vector2(320.-wide*scale.x*.5,y).round()
