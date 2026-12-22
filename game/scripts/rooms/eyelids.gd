extends ColorRect
## His own eyelids, over everything the camera filter has already done to the picture. The lids redraw what is behind them, so
## they need a fresh copy taken AFTER the filter: without it the filter is missing for as long as they are on screen.
var copy:=BackBufferCopy.new()

func put(room:Node)->ColorRect:
	size=Vector2(640,360)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var m:=ShaderMaterial.new()
	m.shader=preload("res://scripts/rooms/eyelids.gdshader")
	material=m
	copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
	room.add_child(copy)
	room.add_child(self)
	visibility_changed.connect(func():copy.visible=visible)
	return self
