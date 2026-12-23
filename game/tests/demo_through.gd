extends SceneTree
## A stranger plays the demo from the first screen to the end card, with real mouse clicks on what is really on the screen, and one lost run on the way:
##   -s tests/demo_through.gd -- demo shots x [size 1280x800]    Pictures: user://through_N.png. Fails if nothing changes for 40 seconds.
var m
var n:=0
var clicks:=0
var last_sig:=""
var calm:=0.
var losses:=0
var told:={}
var room_at:=0.
var spent:=0.
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	await wait(1.5)
	while spent<1500.:
		await wait(.35)
		if await step():break
		var sig:=str([m.phase,m.round_n,m.cur,m.hands,m.rolls,m.runs,m.bubble_lbl.text,m.menus.title.visible,m.menus.warning.visible,m.menus.opening.visible,m.menus.opening.words.text,is_instance_valid(m.meta.hall),str(m.demo.door.said,m.demo.door.card!=null) if is_instance_valid(m.demo.door) else ""])
		calm=0. if sig!=last_sig else calm+.35
		last_sig=sig
		if calm>40.:
			await snap("stuck")
			print("STUCK ",sig," scene ",m.scene()," busy ",m.busy," blocking ",m.menus.blocking())
			print("FAIL stuck")
			quit(1)
			return
	print("PASS through: ",clicks," clicks, ",losses," lost runs, ",int(spent)," s of play")
	quit()

func wait(s:float):
	for k in int(s*30.):await process_frame
	spent+=s

func snap(what:String):
	if told.has(what):return
	told[what]=true
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://through_%02d_%s.png"%[n,what])
	n+=1

func click(b:Control)->void:
	var at:=root.get_final_transform()*b.get_global_rect().get_center()
	for down in [true,false]:
		var move:=InputEventMouseMotion.new()
		move.position=at
		move.global_position=at
		root.push_input(move)
		var e:=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		e.position=at
		e.global_position=at
		root.push_input(e)
		await process_frame
	clicks+=1

func buttons(of:Node)->Array:
	return of.find_children("*","Button",true,false).filter(func(b):return b.is_visible_in_tree() and not b.disabled)

func step()->bool:
	var u=m.menus
	if u.warning.visible:
		await snap("warning")
		var b:=buttons(u.warning)
		print("WARNING ",b.map(func(x):return x.text))
		await click(b[-1])
	elif u.opening.visible:
		print("FAIL the demo asks Pip's questions")
		quit(1)
		return true
		var b:=buttons(u.opening)
		await snap("opening_%d"%told.size())
		if b.is_empty():return false
		print("OPENING ",u.opening.words.text.left(90)," ",b.map(func(x):return x.text))
		await click(b[0])
	elif u.mic_panel.visible or u.mic_test.visible:
		await snap("mic")
		print("MIC in the demo")
	elif u.title.visible:
		await snap("title")
		await click(u.file_btns[0])
	elif m.june_version.visible:          # exactly 109 points in one hand
		await snap("june")
		print("JUNE at round ",m.round_n)
		await click(buttons(m.june_version.root)[-1])
	elif m.meta.asking and m.meta.blocker.is_visible_in_tree():
		var b:=buttons(m.meta.ask_row)
		if b.is_empty():return false
		await snap("asks_%d_%d"%[m.runs,m.round_n])
		print("ASKS ",m.meta.speech_line.left(80)," ",b.map(func(x):return x.text))
		await click(b[0])
	elif is_instance_valid(m.meta.hall):
		room_at+=.35
		if m.meta.hall.visible and room_at>6.:
			await snap("room_%d"%m.round_n)
			print("ROOM at round ",m.round_n)
			room_at=0.
			m.meta.hall._finish("completed")
	elif is_instance_valid(m.demo.door) and m.demo.door.pressed_at>=0.:
		if m.demo.door.card!=null and m.demo.door.after!=null:
			await wait(3.5)
			await snap("end")
			return true
	elif m.phase=="over":
		if told.has("over_%d"%m.runs):return false
		await wait(4.)
		losses+=1
		await snap("over")
		var b:=buttons(m.over_panel)
		print("OVER at round ",m.round_n," ",b.map(func(x):return x.text))
		await click(b[0])
	elif m.busy or m.scene() or m.anim_lock:return false
	elif m.phase=="play":
		await snap("round_%d"%m.round_n)
		if m.cur[0]<0:await click(m.roll_btn)
		else:
			var r:Dictionary=m._evaluate(m._cur_faces())
			var keep:Array=r.idx.filter(func(i):return not m.held[i])
			if m.rolls>0 and r.idx.size()<5 and not (keep.is_empty() and m.held.all(func(h):return h)):
				if not keep.is_empty():await click(m.die_rects[keep[0]])
				else:
					var free:=range(5).filter(func(i):return not m.held[i])
					await click(m.die_rects[free[0]] if free.all(func(i):return m.sleepy[i]) else m.roll_btn)       # only sleepers left: wake one, as Pip says
			else:
				if losses>0 and m.hands<=2:m.score=maxi(m.score,m.target-1)       # the first run is honest
				if losses==0 and m.round_n>=4 and m.hands==1:m.score=0
				await click(m.score_btn)
	elif m.phase=="shop":
		await snap("shop_%d"%m.round_n)
		if m.pending!="":await click(m.die_rects[1])
		else:
			for j in m.shop.size():
				if m._item(m.shop[j]).c<=m.coins and m.charms.size()<5 and m.shop[j].k in ["c","f"] and randf()<.8:
					await click(m.shop_row.get_child(j))
					return false
			await click(m.next_button)
	return false
