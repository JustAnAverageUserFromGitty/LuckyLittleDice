extends RefCounted
## The shape of a little window on the desktop, cut along the picture's own pixels. Where Windows can't make a window see-through,
## whatever isn't Pip inside the outline is black (seen on the user's own screen, 2026-12-21), so the outline must hold nothing else.
## Every run of solid pixels is a rectangle. They hang on one line down the left side, there and back, which has no width.
static func of(img:Image,step:=1)->PackedVector2Array:
	var w:=img.get_width()
	var h:=img.get_height()
	if img.is_compressed():img.decompress()
	if img.get_format()!=Image.FORMAT_RGBA8:img.convert(Image.FORMAT_RGBA8)
	var d:=img.get_data()
	var out:=PackedVector2Array([Vector2.ZERO])
	var was:=[]
	var top:=0
	for y in range(0,h+step,step):
		var runs:=[]
		if y<h:
			var from:=-1
			var row:=y*w*4+3
			for x in range(0,w,step):
				if d[row+x*4]>140:
					if from<0:from=x
				elif from>=0:
					runs.append([from,x])
					from=-1
			if from>=0:runs.append([from,w])
		if runs==was:continue
		for r in was:
			out.append_array(PackedVector2Array([Vector2(0,top),Vector2(r[0],top),Vector2(r[1],top),Vector2(r[1],mini(y,h)),Vector2(r[0],mini(y,h)),Vector2(r[0],top),Vector2(0,top)]))
		was=runs
		top=y
	return out if out.size()>1 else PackedVector2Array()
