extends SceneTree
## The father's phone (archive.gd, texts.gd): -s tests/messages_test.gd            every number, thread, answer, saving, closing
##                                            -s tests/messages_test.gd -- shots x  pictures: user://msg_*.png
const T := preload("res://scripts/texts.gd")
var m
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.tut=-1
	if "shots" in OS.get_cmdline_user_args():await pictures()
	else:await check()
	quit()

func said(a)->String:
	var out:=""
	for l in a.flow.find_children("*","Label",true,false):
		if not l.is_queued_for_deletion():out+=l.text+"\n"
	return out

func finish(a):
	while not a.queue.is_empty():a._process(6.)

func check():
	# every number is written down somewhere the player can find it, and every written number works
	var written:=""
	for k in m.tapes.LABEL:
		assert(m.tapes.TAPES.has(k))
		assert(m.tapes.lines(k)[0].contains(m.tapes.LABEL[k]))
		written+=m.tapes.LABEL[k]
	for n in m.hz.NOTES:written+=n.t
	assert(T.ORDER.size()==T.WHO.size())
	for id in T.ORDER:
		assert(written.contains(T.WHO[id].n) and T.WHO[id].n.begins_with("555-01"))
		assert(T.by_number(T.WHO[id].n)==id and T.by_number(T.WHO[id].n.replace("-",""))==id)
	assert(T.by_number("555-0999")=="" and T.by_number("")=="" and T.by_number("999999995550110")=="")
	m.meta.open_chat()
	var a=m.meta.archive
	assert(a.tab==1 and a.who=="pip" and a.options().size()==2)
	assert(not a.knows("ray") and a.rows.size()==1)
	a.submit("5550199")
	assert(a.who=="pip" and a.input.placeholder_text=="Not in service")
	var lines:=0
	for turn in 2:
		for id in T.ORDER:
			m.hz.answers.get("texts",{}).erase(id)
			a.submit(T.WHO[id].n)
			assert(a.who==id and a.knows(id))
			var talk:Array=T.WHO[id].talk
			for k in talk.size():
				finish(a)
				assert(a.options()==[talk[k][1],talk[k][3]] and a.buttons[0].visible)
				for b in a.buttons:
					var px:int=b.get_theme_font_size("font_size")
					assert(a.font.get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<194.,b.text)
				var i:int=turn if k%2==0 else 1-turn
				a.pick(i)
				a.pick(i)           # a second click while they are typing does nothing
				assert(m.hz.answers.texts[id].length()==k+1)
				finish(a)
				for l in talk[k][2+i*2]:
					lines+=1
					assert(l=="..." or said(a).contains(l),l)
			assert(a.options().is_empty() and not a.buttons[0].visible and said(a).contains(T.WHO[id].end))
			# open it again: the same talk, from the save
			var before:=said(a)
			a.open("pip")
			a.open(id)
			if said(a)!=before:print("BEFORE ",before,"\nAFTER ",said(a))
			assert(said(a)==before,id)
	assert(lines>90)
	a.open("pip")
	for k in 12:
		finish(a)
		a.pick(k%2)
	finish(a)
	assert(not said(a).contains("i don't have that one"))
	var data=JSON.parse_string(FileAccess.get_file_as_string(m.save_path))
	assert(data.horror.answers.texts.ray.length()==5 and not str(data).contains("beach"))
	# half an answer, then the window is closed: nothing is lost, Esc always works
	m.hz.answers.texts.erase("sal")
	a.submit("555 0110")
	finish(a)
	a.pick(0)
	var esc:=InputEventKey.new()
	esc.keycode=KEY_ESCAPE
	esc.pressed=true
	m.meta._input(esc)
	assert(not m.meta.archive_visible())
	m.meta.open_chat()
	a.open("sal")
	assert(said(a).contains("same address?") and m.hz.answers.texts.sal=="0")
	m.meta._close_console()
	# the maker's log still opens in the same window
	m.hz.meta.append("devlog")
	m.meta.open_console("pip.exe",m.meta.devlog_lines())
	assert(a.tab==0 and a.terminal.visible and not a.pane.visible)
	a.records.pressed.emit()
	assert(a.tab==1 and a.records.visible)
	m.meta._close_console()
	print("PASS messages: 6 people, ",lines," answers, saved, reopened, closed")

func snap(n):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://msg%s.png"%n)

func pictures():
	m.hz.meta.append("devlog")
	m.meta.open_chat()
	var a=m.meta.archive
	for k in 70:await process_frame
	await snap(0)
	a.pick(1)
	for k in 150:await process_frame
	await snap(1)
	for id in T.ORDER:a.submit(T.WHO[id].n)
	a.open("ray")
	await snap(2)
	for k in 200:await process_frame
	a.pick(0)
	for k in 240:await process_frame
	a.pick(0)
	for k in 60:await process_frame
	await snap(3)
	a.open("oye")
	for k in 5:
		while not a.queue.is_empty():a._process(6.)
		a.pick(1)
	while not a.queue.is_empty():a._process(6.)
	await snap(4)
	a.open("mom")
	for k in 120:await process_frame
	await snap(5)
	a.pick(0)
	for k in 90:await process_frame
	await snap(6)
	a.select(0)
	for k in 60:await process_frame
	await snap(7)
	print("PASS pictures")
