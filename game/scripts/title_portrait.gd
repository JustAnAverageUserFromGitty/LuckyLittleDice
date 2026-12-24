extends RefCounted
## M042 review candidate. No slot I/O. Apply once per show with the three
## dictionaries already read by the title. Only completed changes carry over.
const Art=preload("res://scripts/art.gd")
const Morph=preload("res://scripts/pip_morph.gd")

static func face(data:Dictionary)->Texture2D:
	var a:Dictionary=data.get("horror",{}).get("answers",{})
	var count:=clampi(int(a.get("sewn",0)),0,mini(Morph.PARTS.size(),int(a.get("wounds",0))))
	if a.get("ended","")=="erased":count=0
	var happy:=Art.pip("happy")
	if not count:return happy
	var shed:=clampi(int(a.get("shed",0)),0,Morph.SHEDS)
	if shed>0 and count>=Morph.PARTS.size():
		var last:=ImageTexture.create_from_image(Morph.last_face(shed,"happy").get_image())
		last.set_meta("shed",shed)                 # pip_alive.gd moves this one
		return last
	# Only the file's own completed final change can reveal the photographic face.
	if count<Morph.PARTS.size() or int(a.get("rip_stage",0))<10:
		var pixel:=happy.get_image()
		pixel.convert(Image.FORMAT_RGBA8)
		pixel.resize(136,136,Image.INTERPOLATE_NEAREST)
		for eye in [0,2]:
			Morph.paint_part(pixel,eye,1,1.0,false,1.)
		var tx:=ImageTexture.create_from_image(pixel)
		tx.set_meta("sewn_eyes",true)              # pip_alive.gd moves these two
		return tx
	return Morph.last_face(0,"happy")

static func label_for(slot:int,d:Dictionary)->String:
	var prefix:="File %d    " % slot
	if d.is_empty():return prefix+"New File"
	var h:Dictionary=d.get("horror",{})
	var run:=int(d.get("runs",0))
	match str(h.get("answers",{}).get("ended","")):
		"away":return prefix+"Pip is asleep"
		"retained":return prefix+"Run %d    ...again?" % run
		"erased":
			var who:=str(h.get("pname","")).strip_edges().to_upper()
			return "%s    %d runs" % [who if who!="" else "???",run]
	return prefix+"Run %d    Best round %d" % [run,int(d.get("best",0))]

static func preview(menu,index:int):
	if menu.secret_on or menu.jun_t>0:return
	var b:Button=menu.file_btns[index]
	menu.title_pip.texture=b.get_meta("portrait")

static func reset(menu):
	if not menu.secret_on and menu.jun_t<=0:
		menu.title_pip.texture=Art.pip("happy")

static func apply(menu,slots:Array):
	var box:VBoxContainer=menu.file_btns[0].get_parent().get_parent()
	box.position.x=116
	box.custom_minimum_size.x=408
	box.get_child(box.get_child_count()-1).add_theme_constant_override("separation",16)
	for i in 3:
		var b:Button=menu.file_btns[i]
		b.get_parent().add_theme_constant_override("separation",16)
		b.text=label_for(i+1,slots[i])
		b.set_meta("portrait",face(slots[i]))
		b.clip_text=true
		b.remove_theme_font_size_override("font_size")
		var font:=b.get_theme_font("font")
		var px:=b.get_theme_font_size("font_size")
		var available:=408-80-16
		while px>10 and font.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>available:
			px-=1
		b.add_theme_font_size_override("font_size",px)
		b.tooltip_text=""
		if font.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>available:
			# Long erased names may wrap. Keep the complete text accessible.
			b.tooltip_text=b.text
			var split:=b.text.rfind("    ")
			if split>0:
				var suffix:=b.text.substr(split)
				var name:=b.text.left(split)
				while name.length()>1 and font.get_string_size(name+"…"+suffix,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>available:
					name=name.left(-1)
				b.text=name+"…"+suffix
		var select:=preview.bind(menu,i)
		if not b.mouse_entered.is_connected(select):
			b.mouse_entered.connect(select)
			b.focus_entered.connect(select)
			b.mouse_exited.connect(reset.bind(menu))
			b.focus_exited.connect(reset.bind(menu))
	menu.title_pip.texture=Art.pip("happy")
