extends SceneTree
const P := preload("res://phobias/preferences.gd")
const Lab := preload("res://phobias/pip_lab.tscn")
func _init():
	run.call_deferred()

func run():
	var board := SubViewport.new()
	board.size = Vector2i(640,360)
	board.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(board)
	assert(P.DB.intro(8).size()==5)
	assert(P.DB.later().size()==24)
	var ids := {}
	for row in P.Catalog.ROWS:
		assert(not ids.has(row.id))
		ids[row.id] = ["standard","gentle"]
		assert(P.new().eligibility(row)=="standard")
		for tag in row.tags:
			var check := P.new()
			check.set_limit(tag,"avoid")
			assert(check.eligibility(row)=="avoid")
	assert(ids.size()==100)
	var file := "user://pip_test_only.json"
	var p := P.new(file)
	p.reset()
	var first = P.Catalog.ROWS[0]
	p.set_limit(first.category,"gentle")
	assert(p.pick({first.id:["standard"]}).mode=="summary")
	assert(p.pick({first.id:["gentle"]}).mode=="gentle")
	p.set_limit(first.category,"avoid")
	p = P.new(file)
	assert(p.eligibility(first)=="avoid")
	for i in 50:
		var result := p.pick(ids)
		assert(result.category!=first.category and result.category!=p.previous)
		p.record_visit(result)
	p.reset()
	p.finish_intro()
	assert(p.offer("round",2,false).is_empty())
	assert(p.offer("round",2,true,true).is_empty())
	for i in range(2,101,2):
		for window in P.DB.WINDOWS:
			var q := p.offer(window,i,true)
			if q.is_empty():
				continue
			assert(p.offer(window,i+2,true).is_empty())
			assert(p.answer(q,-1))
			assert(not p.answer(q,0))
			assert(p.offer(window,i+1,true).is_empty())
	assert(P.new(file).answers.size()==24)
	var out := FileAccess.open(file,FileAccess.WRITE)
	out.store_string("{}")
	out.close()
	assert(P.new(file).pick(ids).mode=="summary")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	for n in [3,5,8]:
		var lab = Lab.instantiate()
		lab.model = P.new()
		lab.study = true
		lab.variant = n
		board.add_child(lab)
		assert(lab.intro.size()==n)
		if n==5:
			await shot(board,"intro")
		for i in n:
			assert(not lab.model.finished)
			lab._reply(0)
		assert(lab.model.finished)
		lab._settings()
		lab._cycle(first.category)
		lab._interests()
		lab._prefer(P.DB.intro()[0],1)
		assert(lab.model.answers.intro_lantern=="space")
		assert(lab.model.limits[first.category]=="gentle")
		lab._resume()
		lab._trial()
		lab._roll()
		lab._hold(0)
		lab._steady()
		assert(lab.anchor==1)
		var old = lab.faces[1].v
		lab._roll()
		if n==5:
			await shot(board,"table")
		lab._restore()
		assert(lab.faces[1].v==old and not lab.charge)
		lab._score()
		assert(lab.current.is_empty())
		lab._roll()
		lab._score()
		assert(not lab.current.is_empty())
		lab._reply(-1)
		lab._reset()
		for button in lab.get_children():
			if button is Button and button.text=="Skip to game" and not button.is_queued_for_deletion():
				button.pressed.emit()
				break
		assert(lab.model.finished and not lab.model.chats)
		lab._draw_preview()
		lab.free()
		print("Passed variant ",n)
	print("PIP LAB PASS")
	quit()

func shot(board,kind):
	if DisplayServer.get_name()=="headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	assert(board.get_texture().get_image().save_png("res://../docs/pip-"+kind+".png")==OK)
