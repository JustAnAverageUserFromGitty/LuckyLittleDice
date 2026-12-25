extends SceneTree
## The table, the shop and the menus: no words run out of their box, none lie over others, nothing sticks out of the picture.
##   -s tests/table_fit.gd -- [shots]        with a renderer. Every line of Pip's in scripts/ is really put into his bubble.
var m
var bad:={}
var n:=0
func _init():run()

func words_of(c:Control)->String:
	if c is Label:return c.text
	if c is RichTextLabel:return c.get_parsed_text()
	if c is Button:return c.text
	return ""

## The rectangle the letters really take, on the screen, and how much of them does not fit.
func check(where:String):
	var seen_:=[]
	var stack:=[root]
	var view:Rect2=root.get_visible_rect()
	while not stack.is_empty():
		var q=stack.pop_back()
		for c in q.get_children():
			if c is Window or c is SubViewport or c is Node3D:continue
			if c is CanvasItem and (not c.visible or c.modulate.a<.05) or c is CanvasLayer and not c.visible:continue
			stack.append(c)
		if not q is Control or not q.is_visible_in_tree():continue
		var text:=words_of(q).strip_edges()
		if text=="" or q.modulate.a*q.self_modulate.a<.08:continue
		var box:Rect2=q.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,q.size)
		var over_:=Vector2.ZERO
		if q is Label:
			var f:Font=q.get_theme_font("font") if q.label_settings==null or q.label_settings.font==null else q.label_settings.font
			var s:int=q.get_theme_font_size("font_size") if q.label_settings==null else q.label_settings.font_size
			var line:float=q.get_line_height()+q.get_theme_constant("line_spacing")
			over_.y=q.get_line_count()*line-q.get_theme_constant("line_spacing")-q.size.y
			if q.autowrap_mode==TextServer.AUTOWRAP_OFF:
				for l in text.split("\n"):over_.x=maxf(over_.x,f.get_string_size(l,HORIZONTAL_ALIGNMENT_LEFT,-1,s).x-q.size.x)
			if q.max_lines_visible>=0 and q.get_line_count()>q.max_lines_visible:note(where,"CUT  %d of %d lines"%[q.max_lines_visible,q.get_line_count()],q,text)
		elif q is RichTextLabel:over_.y=q.get_content_height()-q.size.y if not q.scroll_active else 0.
		elif q is Button:
			var f:Font=q.get_theme_font("font")
			var pad:float=q.get_theme_stylebox("normal").get_minimum_size().x
			if q.autowrap_mode==TextServer.AUTOWRAP_OFF:over_.x=f.get_string_size(q.text,HORIZONTAL_ALIGNMENT_LEFT,-1,q.get_theme_font_size("font_size")).x+pad-q.size.x
		if over_.x>2. or over_.y>3.:note(where,"SPILL %.0f x %.0f"%[maxf(over_.x,0.),maxf(over_.y,0.)],q,text)
		var inside:=box
		# whoever is in a list that scrolls is cut on purpose
		var p=q.get_parent()
		var lists:=false
		while p!=null and p is Control:
			if p is ScrollContainer or p.clip_contents:lists=true
			p=p.get_parent()
		if not lists and (box.position.x<view.position.x-2. or box.position.y<view.position.y-2. or box.end.x>view.end.x+2. or box.end.y>view.end.y+2.) and q.rotation==0.:note(where,"OUT  %s"%box,q,text)
		if not lists:seen_.append([q,inside,text])
	n+=1

func note(where:String,what:String,q:Control,text:String):
	var id:=what.left(5)+str(q.get_path()).right(60)+text.left(40)
	if bad.has(id):return
	bad[id]=true
	print("%s  %s  [%s]  %s  «%s»"%[where,what,str(q.get_path()).right(70),q.size,text.replace("\n"," / ").left(110)])

func shot(id:String):
	if not OS.get_cmdline_user_args().has("shots"):return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg("user://fit_%s.jpg"%id,.92)

func some(k:=3):for i in k:await process_frame

## Every text in quotes in the scripts that is handed to say().
func lines_()->Array:
	var found:={}
	var re:=RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var stack:=["res://scripts"]
	while not stack.is_empty():
		var d:String=stack.pop_back()
		if d.ends_with("/rooms"):continue
		for q in DirAccess.get_directories_at(d):stack.append(d+"/"+q)
		for q in DirAccess.get_files_at(d):
			if not q.ends_with(".gd"):continue
			for l in FileAccess.get_file_as_string(d+"/"+q).split("\n"):
				if not ("say(" in l or "pick_random" in l or "lines" in l.to_lower() or l.strip_edges().begins_with("\"")):continue
				for x in re.search_all(l):
					var s:String=x.get_string(1).c_unescape()
					if s.length()>=46 and " " in s and not "res://" in s and not "user://" in s and not "{" in s:found[s]=q
	return found.keys().map(func(k):return [k,found[k]])

func run():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	root.add_child(m)
	await create_timer(.6).timeout
	m.menus.outside_ok=false
	m.mic.allowed=false
	check("title")
	await shot("title")
	if m.menus.get("warning")!=null:m.menus.warning.hide()                 # it lies over all of them
	for id in ["pause_panel","settings_panel","ledger_panel","tapes_panel"]:
		var p=m.menus.get(id)
		if p==null:continue
		p.show()
		await some()
		check(id)
		await shot(id)
		p.hide()
	m.queue_free()
	await some(4)
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	await create_timer(.8).timeout
	check("play")
	await shot("play")
	var all_:=lines_()
	print("LINES ",all_.size())
	all_.sort_custom(func(a,b):return a[0].length()>b[0].length())
	for i in all_.size():
		var l:String=all_[i][0]
		if "%" in l:l=l.replace("%s","Whimpdex").replace("%d","128")
		m.bubble_lbl.text=l
		m.bubble_lbl.visible_characters=-1
		if i<30:
			# The bubble grows with what he says: does everything under it still have its place?
			await some(3)
			check("longest line")
			if i in [0,8]:await shot("line%d"%i)
		if i%40==0 or m.bubble_lbl.get_line_count()>2:await some(2)         # the bubble grows with it
		var was:=bad.size()
		if m.bubble_lbl.is_visible_in_tree():
			var h:float=m.bubble_lbl.get_line_count()*(m.bubble_lbl.get_line_height()+m.bubble_lbl.get_theme_constant("line_spacing"))-m.bubble_lbl.get_theme_constant("line_spacing")
			if h>m.bubble_lbl.size.y+3.:
				note("bubble "+all_[i][1],"SPILL %.0f"%(h-m.bubble_lbl.size.y),m.bubble_lbl,l)
				if bad.size()<8 and bad.size()>was:
					await some(2)
					await shot("line%d"%i)
	m.bubble_lbl.text="..."
	# the shop with everything that is ever in it
	m.phase="shop"
	var R=m.R
	for joined in [false,true]:
		m.builds.joined=joined
		for k in 90:
			m.round_n=1+k%12
			m.coins=[3,28,140][k%3]
			m.charms=[["pairs","flip","odd"],["pairs","skip","jar","flip","odd"],[]][k%3].duplicate()
			m._gen_shop()
			m._build_shop()
			m.refresh()
			await some(2)
			check("shop")
			if k<2:await shot("shop%d%d"%[int(joined),k])
	print("PASS table_fit %d looks, %d places"%[n,bad.size()] if bad.is_empty() else "FAIL table_fit %d places"%bad.size())
	quit()
